import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'gnani_stt_service.dart';

/// Simple sliding-window in-memory rate limiter for the voice STT proxy.
/// Protects server quota from accidental bursts or abuse on a single instance.
class VoiceRateLimiter {
  VoiceRateLimiter({
    this.maxRequests = 10,
    this.window = const Duration(minutes: 1),
  });

  final int maxRequests;
  final Duration window;
  final Map<String, List<DateTime>> _hits = {};

  /// Returns `true` if [key] is allowed under the current rate limit.
  bool allow(String key, {DateTime? now}) {
    final current = now ?? DateTime.now().toUtc();
    final cutoff = current.subtract(window);
    final entries = _hits.putIfAbsent(key, () => []);
    entries.removeWhere((t) => t.isBefore(cutoff));
    if (entries.length >= maxRequests) {
      return false;
    }
    entries.add(current);
    return true;
  }
}

/// Checks whether voice requests require authentication in the current mode.
///
/// Enforces authentication automatically outside local `development`/`test`
/// modes, or whenever `PHISHGUARD_REQUIRE_VOICE_AUTH=true`.
bool isVoiceAuthRequired({
  required String runMode,
  Map<String, String>? environment,
}) {
  final env = environment ?? Platform.environment;
  final explicit = env['PHISHGUARD_REQUIRE_VOICE_AUTH']?.trim().toLowerCase();
  if (explicit == 'true') return true;
  if (explicit == 'false') return false;
  return runMode != 'development' && runMode != 'test';
}

/// Server-side proxy endpoint for Gnani AI Speech-to-Text (STT v3).
///
/// Keeps Gnani API keys strictly on the server. Logs metadata only — never
/// audio bytes, transcripts, or API keys.
class VoiceEndpoint extends Endpoint {
  static final VoiceRateLimiter _rateLimiter = VoiceRateLimiter();

  Future<VoiceTranscriptionResult> transcribeAudio(
    Session session,
    String fileName,
    String audioBase64,
    String? languageCode,
  ) async {
    final config = GnaniConfig.fromServer(
      passwordLookup: (k) => session.passwords[k],
    );

    if (isVoiceAuthRequired(runMode: session.serverpod.runMode) &&
        session.authenticated == null) {
      session.log(
        'voice_transcribe status=error errorCode=unauthenticated',
        level: LogLevel.warning,
      );
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'unauthenticated',
        message: 'Sign in to use voice transcription.',
        providerConfigured: config.isConfigured,
      );
    }

    final callerKey = session.authenticated?.userIdentifier ?? 'anonymous';
    if (!_rateLimiter.allow(callerKey)) {
      session.log(
        'voice_transcribe status=error errorCode=rate_limited',
        level: LogLevel.warning,
      );
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'rate_limited',
        message:
            'Too many transcription requests. Please wait a minute and try again.',
        providerConfigured: config.isConfigured,
      );
    }

    Uint8List audioBytes;
    try {
      audioBytes = base64Decode(audioBase64.trim());
    } catch (_) {
      return VoiceTranscriptionResult(
        status: 'error',
        transcript: '',
        errorCode: 'invalid_audio_encoding',
        message: 'Could not decode uploaded audio data.',
        providerConfigured: config.isConfigured,
      );
    }

    final service = GnaniSttService(config: config);
    final result = await service.transcribe(
      fileName: fileName,
      audioBytes: audioBytes,
      languageCode: languageCode,
    );

    session.log(
      'voice_transcribe status=${result.status} '
      'configured=${result.providerConfigured} '
      'errorCode=${result.errorCode ?? 'none'}',
      level: LogLevel.info,
    );

    return result;
  }
}
