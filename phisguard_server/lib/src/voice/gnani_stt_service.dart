import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../generated/protocol.dart';

/// Official Gnani AI STT v3 REST endpoint (short clips up to 30 seconds).
const String kDefaultGnaniSttUrl = 'https://api.vachana.ai/stt/v3';
const String kDefaultGnaniModel = 'prisma-v3.0';
const String kDefaultGnaniLanguage = 'indic-auto';

const int kMaxAudioBytes = 5 * 1024 * 1024; // 5 MB
const Set<String> kAllowedAudioExtensions = {
  'wav',
  'mp3',
  'm4a',
  'ogg',
  'webm',
  'flac',
};

/// Server-side configuration for Gnani AI STT.
///
/// Credentials are loaded exclusively from environment variables or
/// `config/passwords.yaml` and are never exposed to Flutter or Git.
class GnaniConfig {
  const GnaniConfig({
    this.apiKey,
    this.apiUrl = kDefaultGnaniSttUrl,
    this.model = kDefaultGnaniModel,
    this.timeout = const Duration(seconds: 15),
  });

  final String? apiKey;
  final String apiUrl;
  final String model;
  final Duration timeout;

  bool get isConfigured {
    final key = apiKey?.trim();
    if (key == null || key.isEmpty) return false;
    final uri = Uri.tryParse(apiUrl.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  factory GnaniConfig.fromServer({
    Map<String, String>? environment,
    String? Function(String key)? passwordLookup,
  }) {
    final env = environment ?? Platform.environment;

    String? pick(String envKey, String passwordKey) {
      final fromEnv = env[envKey]?.trim();
      if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;
      final fromPw = passwordLookup?.call(passwordKey)?.trim();
      if (fromPw != null && fromPw.isNotEmpty) return fromPw;
      return null;
    }

    return GnaniConfig(
      apiKey:
          pick('PHISHGUARD_GNANI_API_KEY', 'gnaniApiKey') ??
          env['GNANI_API_KEY']?.trim(),
      apiUrl:
          pick('PHISHGUARD_GNANI_API_URL', 'gnaniApiUrl') ??
          kDefaultGnaniSttUrl,
      model: pick('PHISHGUARD_GNANI_MODEL', 'gnaniModel') ?? kDefaultGnaniModel,
    );
  }
}

class GnaniHttpResponse {
  const GnaniHttpResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

abstract interface class GnaniHttpTransport {
  Future<GnaniHttpResponse> postMultipart({
    required Uri uri,
    required Map<String, String> headers,
    required Uint8List bodyBytes,
    required Duration timeout,
  });
}

class IoGnaniHttpTransport implements GnaniHttpTransport {
  const IoGnaniHttpTransport();

  @override
  Future<GnaniHttpResponse> postMultipart({
    required Uri uri,
    required Map<String, String> headers,
    required Uint8List bodyBytes,
    required Duration timeout,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      for (final entry in headers.entries) {
        request.headers.set(entry.key, entry.value);
      }
      request.contentLength = bodyBytes.length;
      request.add(bodyBytes);

      final response = await request.close().timeout(timeout);
      final body = await utf8.decoder.bind(response).join().timeout(timeout);
      return GnaniHttpResponse(statusCode: response.statusCode, body: body);
    } finally {
      client.close(force: true);
    }
  }
}

/// Validates and forwards audio clips to Gnani AI STT v3.
class GnaniSttService {
  const GnaniSttService({
    required this.config,
    this.transport = const IoGnaniHttpTransport(),
  });

  final GnaniConfig config;
  final GnaniHttpTransport transport;

  Future<VoiceTranscriptionResult> transcribe({
    required String fileName,
    required Uint8List audioBytes,
    String? languageCode,
  }) async {
    final extension = _extractExtension(fileName);
    if (!kAllowedAudioExtensions.contains(extension)) {
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'unsupported_audio',
        message:
            'Unsupported audio format. Allowed: '
            '${kAllowedAudioExtensions.join(', ')}. Use manual transcript entry instead.',
        providerConfigured: config.isConfigured,
      );
    }

    if (audioBytes.isEmpty) {
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'empty_audio',
        message: 'The audio payload is empty.',
        providerConfigured: config.isConfigured,
      );
    }

    if (audioBytes.length > kMaxAudioBytes) {
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'audio_too_large',
        message:
            'Audio file exceeds the 5 MB limit. Use a shorter clip or manual entry.',
        providerConfigured: config.isConfigured,
      );
    }

    if (!config.isConfigured) {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_not_configured',
        message:
            'Gnani AI voice transcription is not configured on the server yet. '
            'Add `gnaniApiKey` privately to `config/passwords.yaml` (or set '
            '`PHISHGUARD_GNANI_API_KEY`). Use the manual transcript field meanwhile.',
        providerConfigured: false,
      );
    }

    final lang = (languageCode != null && languageCode.trim().isNotEmpty)
        ? languageCode.trim()
        : kDefaultGnaniLanguage;
    final boundary =
        '----PhishGuardGnani${DateTime.now().microsecondsSinceEpoch}';
    final bodyBytes = _buildMultipartBody(
      boundary: boundary,
      fileName: fileName,
      extension: extension,
      audioBytes: audioBytes,
      model: config.model,
      languageCode: lang,
    );

    GnaniHttpResponse response;
    try {
      response = await transport.postMultipart(
        uri: Uri.parse(config.apiUrl.trim()),
        headers: {
          HttpHeaders.contentTypeHeader:
              'multipart/form-data; boundary=$boundary',
          HttpHeaders.acceptHeader: 'application/json',
          'X-API-Key-ID': config.apiKey!.trim(),
        },
        bodyBytes: bodyBytes,
        timeout: config.timeout,
      );
    } on TimeoutException {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_timeout',
        message:
            'Gnani AI transcription timed out. Please retry or type the transcript manually.',
        providerConfigured: true,
      );
    } catch (_) {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_network_error',
        message:
            'Could not reach Gnani AI right now. Use manual transcript entry instead.',
        providerConfigured: true,
      );
    }

    if (response.statusCode == 401 || response.statusCode == 403) {
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'gnani_auth_error',
        message:
            'Gnani AI rejected the server API key (HTTP ${response.statusCode}).',
        providerConfigured: true,
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_http_error',
        message:
            'Gnani AI returned HTTP ${response.statusCode}. Try again or type manually.',
        providerConfigured: true,
      );
    }

    return parseResponse(response.body, requestedLanguage: lang);
  }

  VoiceTranscriptionResult parseResponse(
    String rawBody, {
    required String requestedLanguage,
  }) {
    Object? decoded;
    try {
      decoded = jsonDecode(rawBody);
    } catch (_) {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_invalid_response',
        message: 'Gnani AI returned invalid JSON.',
        providerConfigured: true,
      );
    }

    if (decoded is! Map) {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_invalid_response',
        message: 'Gnani AI returned an unexpected response format.',
        providerConfigured: true,
      );
    }

    final map = Map<String, Object?>.from(decoded);
    final rawTranscript =
        map['transcript'] ?? map['text'] ?? map['transcription'];
    if (rawTranscript is! String || rawTranscript.trim().isEmpty) {
      return VoiceTranscriptionResult(
        status: 'unavailable',
        transcript: '',
        errorCode: 'gnani_empty_transcript',
        message:
            'Gnani AI did not return a transcript. Try a clearer clip or enter text manually.',
        providerConfigured: true,
      );
    }

    final detectedLang = map['language_code'] ?? map['languageCode'];
    return VoiceTranscriptionResult(
      status: 'completed',
      transcript: rawTranscript.trim(),
      languageCode: detectedLang is String && detectedLang.trim().isNotEmpty
          ? detectedLang.trim()
          : requestedLanguage,
      message:
          'Transcript ready. Review and edit before submitting for scam analysis.',
      providerConfigured: true,
    );
  }

  static Uint8List _buildMultipartBody({
    required String boundary,
    required String fileName,
    required String extension,
    required Uint8List audioBytes,
    required String model,
    required String languageCode,
  }) {
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final mime = switch (extension) {
      'wav' => 'audio/wav',
      'mp3' => 'audio/mpeg',
      'm4a' => 'audio/mp4',
      'ogg' => 'audio/ogg',
      'webm' => 'audio/webm',
      'flac' => 'audio/flac',
      _ => 'application/octet-stream',
    };

    final builder = BytesBuilder(copy: false);
    void writeField(String name, String value) {
      builder.add(
        utf8.encode(
          '--$boundary\r\n'
          'Content-Disposition: form-data; name="$name"\r\n\r\n'
          '$value\r\n',
        ),
      );
    }

    writeField('model', model);
    writeField('language_code', languageCode);
    builder.add(
      utf8.encode(
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="audio_file"; filename="$safeName"\r\n'
        'Content-Type: $mime\r\n\r\n',
      ),
    );
    builder.add(audioBytes);
    builder.add(utf8.encode('\r\n--$boundary--\r\n'));
    return builder.takeBytes();
  }

  static String _extractExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot < 0 || dot == fileName.length - 1) return '';
    return fileName.substring(dot + 1).toLowerCase();
  }
}
