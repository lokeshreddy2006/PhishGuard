import 'package:phisguard_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given PhishGuard Phase 2 endpoints', (
    sessionBuilder,
    endpoints,
  ) {
    test(
      'scan.submitScan without n8n configured returns honest analysisUnavailable',
      () async {
        final result = await endpoints.scan.submitScan(
          sessionBuilder,
          ScanRequest(
            channel: ScanChannel.sms,
            messageText:
                '[DEMO] Synthetic parcel hold alert for integration verification.',
            isSynthetic: true,
          ),
        );

        expect(result.schemaVersion, '1.0');
        expect(result.status, ScanStatus.analysisUnavailable);
        expect(result.n8nConfigured, isFalse);
        expect(result.errorCode, 'n8n_not_configured');
        expect(result.reviewNeeded, isFalse);
        expect(result.evidenceItems, isEmpty);
        expect(result.linkFindings, isEmpty);
        expect(result.summary, contains('not been verified'));
      },
    );

    test(
      'scan.submitScan rejects invalid short input with ScanValidationException',
      () async {
        expect(
          () => endpoints.scan.submitScan(
            sessionBuilder,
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
      },
    );

    test(
      'human_review_case table exists and persists minimal redacted rows',
      () async {
        final session = sessionBuilder.build();
        final now = DateTime.now().toUtc();
        final inserted = await HumanReviewCase.db.insertRow(
          session,
          HumanReviewCase(
            caseId: 'PG-INTG-0001',
            channel: ScanChannel.email,
            redactedExcerpt: '[DEMO] Redacted excerpt with [REDACTED-NUM].',
            reasonForReview: 'Integration test verification',
            status: ReviewStatus.pending,
            isSynthetic: true,
            createdAt: now,
            updatedAt: now,
          ),
        );

        expect(inserted.id, isNotNull);

        final found = await HumanReviewCase.db.findFirstRow(
          session,
          where: (t) => t.caseId.equals('PG-INTG-0001'),
        );
        expect(found, isNotNull);
        expect(found?.status, ReviewStatus.pending);
        expect(found?.isSynthetic, isTrue);
      },
    );

    test(
      'humanReview endpoint denies unauthenticated callers',
      () async {
        final accessStatus = await endpoints.humanReview.getAccessStatus(
          sessionBuilder,
        );
        expect(accessStatus, 'unauthenticated');

        expect(
          () => endpoints.humanReview.listPendingCases(sessionBuilder),
          throwsA(
            isA<ReviewAccessException>().having(
              (e) => e.code,
              'code',
              'unauthenticated',
            ),
          ),
        );

        expect(
          () => endpoints.humanReview.submitDecision(
            sessionBuilder,
            'PG-INTG-0001',
            ReviewDecision.inconclusive,
            'Should be rejected',
          ),
          throwsA(
            isA<ReviewAccessException>().having(
              (e) => e.code,
              'code',
              'unauthenticated',
            ),
          ),
        );
      },
    );
  });
}
