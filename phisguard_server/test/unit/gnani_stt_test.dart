import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:phisguard_server/src/voice/gnani_stt_service.dart';
import 'package:test/test.dart';

class _MockGnaniTransport implements GnaniHttpTransport {
  _MockGnaniTransport(this.handler);

  final Future<GnaniHttpResponse> Function({
    required Uri uri,
    required Map<String, String> headers,
    required Uint8List bodyBytes,
    required Duration timeout,
  })
  handler;

  @override
  Future<GnaniHttpResponse> postMultipart({
    required Uri uri,
    required Map<String, String> headers,
    required Uint8List bodyBytes,
    required Duration timeout,
  }) => handler(
    uri: uri,
    headers: headers,
    bodyBytes: bodyBytes,
    timeout: timeout,
  );
}

void main() {
  final sampleWavBytes = Uint8List.fromList([82, 73, 70, 70, 1, 2, 3, 4]);

  group('GnaniSttService', () {
    test('returns unavailable when API key is not configured', () async {
      const service = GnaniSttService(config: GnaniConfig());
      final result = await service.transcribe(
        fileName: 'clip.wav',
        audioBytes: sampleWavBytes,
      );

      expect(result.status, 'unavailable');
      expect(result.providerConfigured, isFalse);
      expect(result.errorCode, 'gnani_not_configured');
      expect(result.transcript, isEmpty);
    });

    test(
      'rejects unsupported audio formats and empty/oversized clips',
      () async {
        const service = GnaniSttService(
          config: GnaniConfig(apiKey: 'test-key-only'),
        );

        final badFormat = await service.transcribe(
          fileName: 'notes.txt',
          audioBytes: sampleWavBytes,
        );
        expect(badFormat.status, 'error');
        expect(badFormat.errorCode, 'unsupported_audio');

        final empty = await service.transcribe(
          fileName: 'clip.wav',
          audioBytes: Uint8List(0),
        );
        expect(empty.status, 'error');
        expect(empty.errorCode, 'empty_audio');

        final oversize = await service.transcribe(
          fileName: 'big.wav',
          audioBytes: Uint8List(kMaxAudioBytes + 1),
        );
        expect(oversize.status, 'error');
        expect(oversize.errorCode, 'audio_too_large');
      },
    );

    test(
      'sends X-API-Key-ID header and parses valid mocked transcript',
      () async {
        Map<String, String>? capturedHeaders;
        Uri? capturedUri;

        final service = GnaniSttService(
          config: const GnaniConfig(apiKey: 'test-key-only'),
          transport: _MockGnaniTransport(({
            required uri,
            required headers,
            required bodyBytes,
            required timeout,
          }) async {
            capturedUri = uri;
            capturedHeaders = headers;
            return GnaniHttpResponse(
              statusCode: 200,
              body: jsonEncode({
                'transcript': 'Urgent alert: share no OTPs.',
                'language_code': 'en-IN',
              }),
            );
          }),
        );

        final result = await service.transcribe(
          fileName: 'sample.wav',
          audioBytes: sampleWavBytes,
        );

        expect(capturedUri?.toString(), kDefaultGnaniSttUrl);
        expect(capturedHeaders?['X-API-Key-ID'], 'test-key-only');
        expect(result.status, 'completed');
        expect(result.transcript, 'Urgent alert: share no OTPs.');
        expect(result.languageCode, 'en-IN');
      },
    );

    test('handles timeout, auth errors, and invalid JSON gracefully', () async {
      final timeoutSvc = GnaniSttService(
        config: const GnaniConfig(apiKey: 'test-key-only'),
        transport: _MockGnaniTransport(
          ({
            required uri,
            required headers,
            required bodyBytes,
            required timeout,
          }) async => throw TimeoutException('timeout'),
        ),
      );
      final timeoutRes = await timeoutSvc.transcribe(
        fileName: 'sample.wav',
        audioBytes: sampleWavBytes,
      );
      expect(timeoutRes.errorCode, 'gnani_timeout');

      final authSvc = GnaniSttService(
        config: const GnaniConfig(apiKey: 'test-key-only'),
        transport: _MockGnaniTransport(
          ({
            required uri,
            required headers,
            required bodyBytes,
            required timeout,
          }) async => const GnaniHttpResponse(statusCode: 401, body: 'nope'),
        ),
      );
      final authRes = await authSvc.transcribe(
        fileName: 'sample.wav',
        audioBytes: sampleWavBytes,
      );
      expect(authRes.errorCode, 'gnani_auth_error');

      final badJsonSvc = GnaniSttService(
        config: const GnaniConfig(apiKey: 'test-key-only'),
        transport: _MockGnaniTransport(
          ({
            required uri,
            required headers,
            required bodyBytes,
            required timeout,
          }) async => const GnaniHttpResponse(statusCode: 200, body: '{bad'),
        ),
      );
      final badJsonRes = await badJsonSvc.transcribe(
        fileName: 'sample.wav',
        audioBytes: sampleWavBytes,
      );
      expect(badJsonRes.errorCode, 'gnani_invalid_response');
    });
  });
}
