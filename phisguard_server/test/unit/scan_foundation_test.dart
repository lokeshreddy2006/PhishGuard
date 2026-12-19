import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:phisguard_server/src/generated/protocol.dart';
import 'package:phisguard_server/src/scans/human_review_endpoint.dart';
import 'package:phisguard_server/src/scans/n8n_integration_service.dart';
import 'package:phisguard_server/src/scans/scan_validation.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

class _MockTransport implements N8nHttpTransport {
  _MockTransport(this.handler);

  final Future<N8nHttpResponse> Function({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  })
  handler;

  @override
  Future<N8nHttpResponse> postJson({
    required Uri uri,
    required Map<String, String> headers,
    required String body,
    required Duration timeout,
  }) => handler(uri: uri, headers: headers, body: body, timeout: timeout);
}

void main() {
  final fixedNow = DateTime.utc(2026, 12, 19, 12, 0, 0);

  group('ScanValidation', () {
    test('rejects short SMS message', () {
      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.sms,
            messageText: 'hi',
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'message_too_short',
          ),
        ),
      );
    });

    test('rejects oversized message exceeding 5000 chars', () {
      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.whatsapp,
            messageText: 'a' * 5001,
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'message_too_long',
          ),
        ),
      );
    });

    test('rejects invalid sender email and missing email metadata', () {
      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.email,
            messageText: '[DEMO] Please verify your synthetic account.',
            senderEmail: 'not-an-email',
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'invalid_sender_email',
          ),
        ),
      );

      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.email,
            messageText: '[DEMO] Please verify your synthetic account.',
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'missing_email_metadata',
          ),
        ),
      );
    });

    test('rejects job offer without company/email or short details', () {
      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.jobOffer,
            messageText: 'Too short',
            senderDisplay: 'Northstar Sample',
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'message_too_short',
          ),
        ),
      );

      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.jobOffer,
            messageText: '[DEMO] Remote role with refundable deposit request.',
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'missing_job_metadata',
          ),
        ),
      );
    });

    test('validates suspicious URL format and defangs output', () {
      expect(
        () => ScanValidation.validateRequest(
          ScanRequest(
            channel: ScanChannel.suspiciousLink,
            messageText: '',
            targetUrl: 'ftp://bad.example/file',
            isSynthetic: true,
          ),
        ),
        throwsA(
          isA<ScanValidationException>().having(
            (e) => e.code,
            'code',
            'invalid_url',
          ),
        ),
      );

      expect(
        ScanValidation.defangUrl('https://portal-demo.example/login'),
        'hxxps://portal-demo[.]example/login',
      );
      expect(
        ScanValidation.defangUrl('http://test.example/a'),
        'hxxp://test[.]example/a',
      );
    });

    test('redacts OTP-like numeric sequences and truncates review excerpt', () {
      final excerpt = ScanValidation.buildRedactedExcerpt(
        ScanRequest(
          channel: ScanChannel.sms,
          messageText:
              '[DEMO] Never share code 482910 or PIN 1234 with anyone. '
              'Details: ${'x' * 250}',
          isSynthetic: true,
        ),
      );
      expect(excerpt, contains('[REDACTED-NUM]'));
      expect(excerpt, isNot(contains('482910')));
      expect(excerpt, isNot(contains('1234')));
      expect(excerpt.length, ScanValidation.maxRedactedExcerptLength);
      expect(excerpt, endsWith('...'));
    });

    test('generates valid non-sequential case IDs', () {
      final id = ScanValidation.generateCaseId();
      expect(ScanValidation.isValidCaseId(id), isTrue);
      expect(ScanValidation.isValidCaseId('123'), isFalse);
    });
  });

  group('N8nIntegrationService', () {
    final sampleRequest = ScanRequest(
      channel: ScanChannel.email,
      messageText: '[DEMO] Confirm your payroll profile at example link.',
      senderEmail: 'alerts@demo-mail.example',
      subject: 'Synthetic Alert',
      isSynthetic: true,
    );

    test('returns analysisUnavailable when webhook URL is not configured', () async {
      const service = N8nIntegrationService(config: N8nConfig());
      final outcome = await service.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );

      expect(outcome.result.status, ScanStatus.analysisUnavailable);
      expect(outcome.result.n8nConfigured, isFalse);
      expect(outcome.result.errorCode, 'n8n_not_configured');
      expect(outcome.result.evidenceItems, isEmpty);
      expect(outcome.result.linkFindings, isEmpty);
      expect(outcome.result.summary, contains('not been verified'));
    });

    test('handles timeout gracefully', () async {
      final service = N8nIntegrationService(
        config: const N8nConfig(webhookUrl: 'https://n8n.example/webhook'),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async {
          throw TimeoutException('Timed out');
        }),
      );

      final outcome = await service.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );

      expect(outcome.result.status, ScanStatus.analysisUnavailable);
      expect(outcome.result.n8nConfigured, isTrue);
      expect(outcome.result.errorCode, 'n8n_timeout');
    });

    test('handles network error gracefully', () async {
      final service = N8nIntegrationService(
        config: const N8nConfig(webhookUrl: 'https://n8n.example/webhook'),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async {
          throw const SocketException('Connection refused');
        }),
      );

      final outcome = await service.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );

      expect(outcome.result.status, ScanStatus.analysisUnavailable);
      expect(outcome.result.errorCode, 'n8n_network_error');
    });

    test('handles non-2xx HTTP responses gracefully', () async {
      final service = N8nIntegrationService(
        config: const N8nConfig(webhookUrl: 'https://n8n.example/webhook'),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async {
          return const N8nHttpResponse(statusCode: 502, body: 'Bad Gateway');
        }),
      );

      final outcome = await service.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );

      expect(outcome.result.status, ScanStatus.analysisUnavailable);
      expect(outcome.result.errorCode, 'n8n_http_error');
    });

    test('rejects invalid JSON and schema mismatches', () async {
      final badJson = N8nIntegrationService(
        config: const N8nConfig(webhookUrl: 'https://n8n.example/webhook'),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async => const N8nHttpResponse(statusCode: 200, body: '{not-json')),
      );
      final jsonOutcome = await badJson.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );
      expect(jsonOutcome.result.status, ScanStatus.analysisUnavailable);
      expect(jsonOutcome.result.errorCode, 'n8n_invalid_response');

      final wrongSchema = N8nIntegrationService(
        config: const N8nConfig(webhookUrl: 'https://n8n.example/webhook'),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async => N8nHttpResponse(
          statusCode: 200,
          body: jsonEncode({
            'schemaVersion': '9.9',
            'status': 'analysis_completed',
            'summary': 'Mismatch',
            'reviewNeeded': false,
          }),
        )),
      );
      final schemaOutcome = await wrongSchema.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );
      expect(schemaOutcome.result.status, ScanStatus.analysisUnavailable);
      expect(schemaOutcome.result.errorCode, 'n8n_schema_mismatch');
    });

    test('parses valid analysis_completed response and defangs links', () async {
      Map<String, String>? capturedHeaders;
      Map<String, Object?>? capturedBody;

      final service = N8nIntegrationService(
        config: const N8nConfig(
          webhookUrl: 'https://n8n.example/webhook/scan',
          authToken: 'secret-test-token',
        ),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async {
          capturedHeaders = headers;
          capturedBody = jsonDecode(body) as Map<String, Object?>;
          return N8nHttpResponse(
            statusCode: 200,
            body: jsonEncode({
              'schemaVersion': '1.0',
              'status': 'analysis_completed',
              'summary': 'Urgency wording detected; link reputation is unknown.',
              'evidenceItems': [
                {
                  'code': 'urgency_language',
                  'label': 'Urgent wording',
                  'detail': 'Pressures immediate action.',
                  'severity': 'caution',
                  'source': 'ai_analysis',
                },
              ],
              'linkFindings': [
                {
                  'url': 'https://portal-demo.example/reset',
                  'reputationStatus': 'unrecognized_value',
                  'source': 'threat_intel',
                  'detail': 'Threat intelligence unavailable.',
                },
              ],
              'reviewNeeded': false,
            }),
          );
        }),
      );

      final outcome = await service.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );

      expect(
        capturedHeaders?[HttpHeaders.authorizationHeader],
        'Bearer secret-test-token',
      );
      expect(capturedHeaders?['X-PhishGuard-Schema-Version'], '1.0');
      expect(capturedBody?['schemaVersion'], '1.0');
      expect(capturedBody?['channel'], 'email');
      expect(capturedBody?['isSynthetic'], isTrue);

      expect(outcome.result.status, ScanStatus.analysisCompleted);
      expect(outcome.result.reviewNeeded, isFalse);
      expect(outcome.result.evidenceItems, hasLength(1));
      expect(outcome.result.evidenceItems.first.severity, EvidenceSeverity.caution);
      expect(outcome.result.linkFindings, hasLength(1));
      expect(
        outcome.result.linkFindings.first.defangedUrl,
        'hxxps://portal-demo[.]example/reset',
      );
      expect(
        outcome.result.linkFindings.first.reputationStatus,
        ReputationStatus.unknown,
      );
    });

    test('promotes reviewNeeded=true to needsHumanReview with reason', () async {
      final service = N8nIntegrationService(
        config: const N8nConfig(webhookUrl: 'https://n8n.example/webhook'),
        transport: _MockTransport(({
          required uri,
          required headers,
          required body,
          required timeout,
        }) async => N8nHttpResponse(
          statusCode: 200,
          body: jsonEncode({
            'schemaVersion': '1.0',
            'status': 'analysis_completed',
            'summary': 'Evidence is inconclusive; human review recommended.',
            'evidenceItems': [],
            'linkFindings': [],
            'reviewNeeded': true,
            'reviewReason': 'Conflicting threat intelligence signals.',
          }),
        )),
      );

      final outcome = await service.analyze(
        request: sampleRequest,
        requestId: 'PG-AAAA-BBBB',
        now: fixedNow,
      );

      expect(outcome.result.status, ScanStatus.needsHumanReview);
      expect(outcome.result.reviewNeeded, isTrue);
      expect(
        outcome.reviewReason,
        'Conflicting threat intelligence signals.',
      );
    });
  });

  group('ReviewerAuthorization', () {
    test('rejects unauthenticated caller', () {
      const auth = ReviewerAuthorization(allowedUserIds: {'rev-1'});
      expect(
        () => auth.requireReviewer(null),
        throwsA(
          isA<ReviewAccessException>().having(
            (e) => e.code,
            'code',
            'unauthenticated',
          ),
        ),
      );
    });

    test('locks queue when neither scope nor allowlist is configured', () {
      const auth = ReviewerAuthorization();
      expect(
        () => auth.requireReviewer(
          AuthenticationInfo('user-1', const {}, authId: 'auth-1'),
        ),
        throwsA(
          isA<ReviewAccessException>().having(
            (e) => e.code,
            'code',
            'reviewer_role_not_configured',
          ),
        ),
      );
    });

    test('rejects authenticated user not on allowlist', () {
      const auth = ReviewerAuthorization(allowedUserIds: {'rev-1'});
      expect(
        () => auth.requireReviewer(
          AuthenticationInfo('user-2', const {}, authId: 'auth-2'),
        ),
        throwsA(
          isA<ReviewAccessException>().having(
            (e) => e.code,
            'code',
            'forbidden',
          ),
        ),
      );
    });

    test('allows user in allowlist or carrying reviewer scope', () {
      const allowlistAuth = ReviewerAuthorization(allowedUserIds: {'rev-1'});
      expect(
        allowlistAuth.requireReviewer(
          AuthenticationInfo('rev-1', const {}, authId: 'auth-1'),
        ),
        'rev-1',
      );

      const scopedAuth = ReviewerAuthorization();
      expect(
        scopedAuth.requireReviewer(
          AuthenticationInfo(
            'scoped-user',
            {const Scope(kReviewerScopeName)},
            authId: 'auth-2',
          ),
        ),
        'scoped-user',
      );
    });
  });
}
