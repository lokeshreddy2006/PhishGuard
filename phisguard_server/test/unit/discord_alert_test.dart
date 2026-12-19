import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:phisguard_server/src/generated/protocol.dart';
import 'package:phisguard_server/src/scans/discord_alert_service.dart';
import 'package:test/test.dart';

class _MockDiscordTransport implements DiscordHttpTransport {
  _MockDiscordTransport(this.handler);

  final Future<int> Function({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  })
  handler;

  @override
  Future<int> postJson({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  }) => handler(uri: uri, headers: headers, body: body, timeout: timeout);
}

void main() {
  group('DiscordAlertService', () {
    test('returns unconfigured cleanly when webhook URL is unset', () async {
      const service = DiscordAlertService(config: DiscordAlertConfig());
      final res = await service.notifyReviewQueued(
        caseId: 'PG-TEST-0001',
        channel: ScanChannel.sms,
        isSynthetic: true,
      );

      expect(res.sent, isFalse);
      expect(res.reason, 'discord_alert_not_configured');
    });

    test('sends only allowlisted metadata and bearer auth header', () async {
      Map<String, String>? capturedHeaders;
      Map<String, Object?>? capturedBody;

      final service = DiscordAlertService(
        config: const DiscordAlertConfig(
          webhookUrl: 'https://n8n.example/webhook/phishguard-discord-alert',
          authToken: 'test-token-only',
        ),
        transport: _MockDiscordTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async {
          capturedHeaders = headers;
          capturedBody = jsonDecode(body) as Map<String, Object?>;
          return 200;
        }),
      );

      final res = await service.notifyReviewQueued(
        caseId: 'PG-TEST-0002',
        channel: ScanChannel.email,
        isSynthetic: true,
      );

      expect(res.sent, isTrue);
      expect(
        capturedHeaders?[HttpHeaders.authorizationHeader],
        'Bearer test-token-only',
      );
      expect(
        capturedBody?.keys.toSet(),
        {'caseId', 'channel', 'status', 'isSynthetic'},
      );
      expect(capturedBody?['caseId'], 'PG-TEST-0002');
      expect(capturedBody?['channel'], 'email');
      expect(capturedBody?['isSynthetic'], isTrue);
    });

    test('swallows timeout and HTTP failures gracefully', () async {
      final timeoutSvc = DiscordAlertService(
        config: const DiscordAlertConfig(
          webhookUrl: 'https://n8n.example/webhook/phishguard-discord-alert',
        ),
        transport: _MockDiscordTransport(
          ({
            required uri,
            required headers,
            required body,
            required timeout,
          }) async => throw TimeoutException('slow'),
        ),
      );
      final timeoutRes = await timeoutSvc.notifyReviewQueued(
        caseId: 'PG-TEST-0003',
        channel: ScanChannel.sms,
        isSynthetic: true,
      );
      expect(timeoutRes.sent, isFalse);
      expect(timeoutRes.reason, 'timeout');

      final httpSvc = DiscordAlertService(
        config: const DiscordAlertConfig(
          webhookUrl: 'https://n8n.example/webhook/phishguard-discord-alert',
        ),
        transport: _MockDiscordTransport(
          ({
            required uri,
            required headers,
            required body,
            required timeout,
          }) async => 500,
        ),
      );
      final httpRes = await httpSvc.notifyReviewQueued(
        caseId: 'PG-TEST-0004',
        channel: ScanChannel.sms,
        isSynthetic: true,
      );
      expect(httpRes.sent, isFalse);
      expect(httpRes.reason, 'http_500');
    });
  });
}
