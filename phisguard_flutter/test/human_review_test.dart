// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phisguard/providers/human_review_provider.dart';
import 'package:phisguard/theme/phishguard_theme.dart';
import 'package:phisguard/widgets/human_review_dashboard.dart';
import 'package:phisguard_client/phisguard_client.dart';

Widget _wrapDashboard({
  required Future<String> Function() accessStatus,
  Future<List<HumanReviewCase>> Function()? listCases,
  Future<HumanReviewCase> Function(String, ReviewDecision, String?)?
  submitDecision,
}) {
  return ProviderScope(
    overrides: [
      reviewAccessStatusProvider.overrideWithValue(accessStatus),
      if (listCases != null)
        listPendingCasesProvider.overrideWithValue(listCases),
      if (submitDecision != null)
        submitReviewDecisionProvider.overrideWithValue(submitDecision),
    ],
    child: MaterialApp(
      theme: PhishGuardTheme.light(useGoogleFonts: false),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: HumanReviewDashboard(onReturnToCheck: () {}),
        ),
      ),
    ),
  );
}

HumanReviewCase _sampleCase(String caseId) {
  final now = DateTime.utc(2026, 12, 19, 18, 0);
  return HumanReviewCase(
    caseId: caseId,
    channel: ScanChannel.sms,
    redactedExcerpt: '[DEMO] Urgent alert. Code [REDACTED-NUM].',
    reasonForReview: 'Unknown URL reputation; manual verification required.',
    status: ReviewStatus.pending,
    isSynthetic: true,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('HumanReviewDashboard', () {
    testWidgets('shows sign-in required state when unauthenticated', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapDashboard(accessStatus: () async => 'unauthenticated'),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('review_unauthenticated_state')),
        findsOneWidget,
      );
      expect(find.text('Sign in required'), findsOneWidget);
      expect(find.byKey(const ValueKey('review_cases_list')), findsNothing);
    });

    testWidgets('shows not-configured state when reviewer allowlist is unset', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapDashboard(
          accessStatus: () async => 'reviewer_role_not_configured',
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('review_not_configured_state')),
        findsOneWidget,
      );
      expect(find.text('Reviewer role not configured'), findsOneWidget);
    });

    testWidgets('shows forbidden state for non-reviewer account', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapDashboard(accessStatus: () async => 'forbidden'),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('review_forbidden_state')),
        findsOneWidget,
      );
      expect(find.text('Not authorized'), findsOneWidget);
    });

    testWidgets(
      'shows empty queue state when authorized with no pending cases',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          _wrapDashboard(
            accessStatus: () async => 'authorized',
            listCases: () async => const [],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('review_empty_state')),
          findsOneWidget,
        );
        expect(find.text('No pending cases'), findsOneWidget);
      },
    );

    testWidgets(
      'lists redacted pending case and submits decision successfully (TEST MOCK)',
      (tester) async {
        String? submittedCaseId;
        ReviewDecision? submittedDecision;
        String? submittedNote;

        final testCase = _sampleCase('PG-REVW-0001');
        await tester.pumpWidget(
          _wrapDashboard(
            accessStatus: () async => 'authorized',
            listCases: () async => [testCase],
            submitDecision: (caseId, decision, note) async {
              submittedCaseId = caseId;
              submittedDecision = decision;
              submittedNote = note;
              return testCase.copyWith(
                status: ReviewStatus.completed,
                reviewDecision: decision,
                reviewerNote: note,
              );
            },
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('PG-REVW-0001'), findsOneWidget);
        expect(find.textContaining('[REDACTED-NUM]'), findsOneWidget);

        await tester.tap(
          find.byKey(
            const ValueKey('decision_chip_PG-REVW-0001_confirmedScam'),
          ),
        );
        await tester.enterText(
          find.byKey(const ValueKey('review_note_field_PG-REVW-0001')),
          'Synthetic phishing lure confirmed.',
        );
        final submitButton = find.byKey(
          const ValueKey('submit_decision_button_PG-REVW-0001'),
        );
        await tester.ensureVisible(submitButton);
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        expect(submittedCaseId, 'PG-REVW-0001');
        expect(submittedDecision, ReviewDecision.confirmedScam);
        expect(submittedNote, 'Synthetic phishing lure confirmed.');
        expect(
          find.byKey(const ValueKey('review_success_banner')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('review_empty_state')),
          findsOneWidget,
        );
      },
    );

    testWidgets('shows error state when endpoint throws unexpectedly', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapDashboard(
          accessStatus: () async => throw Exception('Server offline'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('review_error_state')), findsOneWidget);
      expect(find.text('Unable to load queue'), findsOneWidget);
    });
  });
}
