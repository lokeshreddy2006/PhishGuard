import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../client.dart';

/// Injectable access-status check callback (overridden in tests).
final reviewAccessStatusProvider = Provider<Future<String> Function()>(
  (ref) =>
      () => client.humanReview.getAccessStatus(),
);

/// Injectable pending-cases fetcher (overridden in tests).
final listPendingCasesProvider =
    Provider<Future<List<HumanReviewCase>> Function()>(
      (ref) =>
          () => client.humanReview.listPendingCases(),
    );

/// Injectable decision submitter (overridden in tests).
final submitReviewDecisionProvider =
    Provider<
      Future<HumanReviewCase> Function(
        String caseId,
        ReviewDecision decision,
        String? note,
      )
    >(
      (ref) =>
          (caseId, decision, note) =>
              client.humanReview.submitDecision(caseId, decision, note),
    );

/// Current access state for the protected Human Review dashboard.
enum ReviewQueuePhase {
  idle,
  loading,
  unauthenticated,
  notConfigured,
  forbidden,
  ready,
  error,
}

class HumanReviewState {
  const HumanReviewState({
    this.phase = ReviewQueuePhase.idle,
    this.cases = const [],
    this.errorMessage,
    this.successMessage,
    this.submittingCaseId,
  });

  final ReviewQueuePhase phase;
  final List<HumanReviewCase> cases;
  final String? errorMessage;
  final String? successMessage;
  final String? submittingCaseId;

  bool get isBusy =>
      phase == ReviewQueuePhase.loading || submittingCaseId != null;

  HumanReviewState copyWith({
    ReviewQueuePhase? phase,
    List<HumanReviewCase>? cases,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
    String? submittingCaseId,
    bool clearSubmitting = false,
  }) {
    return HumanReviewState(
      phase: phase ?? this.phase,
      cases: cases ?? this.cases,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      submittingCaseId: clearSubmitting
          ? null
          : (submittingCaseId ?? this.submittingCaseId),
    );
  }
}

class HumanReviewController extends Notifier<HumanReviewState> {
  @override
  HumanReviewState build() => const HumanReviewState();

  /// Checks server-side reviewer authorization and loads pending cases only
  /// when the caller is authorized.
  Future<void> refreshQueue() async {
    state = state.copyWith(
      phase: ReviewQueuePhase.loading,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final accessCheck = ref.read(reviewAccessStatusProvider);
      final status = await accessCheck();
      if (!ref.mounted) return;

      switch (status) {
        case 'unauthenticated':
          state = const HumanReviewState(
            phase: ReviewQueuePhase.unauthenticated,
          );
          return;
        case 'reviewer_role_not_configured':
          state = const HumanReviewState(
            phase: ReviewQueuePhase.notConfigured,
          );
          return;
        case 'forbidden':
          state = const HumanReviewState(
            phase: ReviewQueuePhase.forbidden,
          );
          return;
        case 'authorized':
          break;
        default:
          state = HumanReviewState(
            phase: ReviewQueuePhase.error,
            errorMessage: 'Unexpected reviewer access status: $status',
          );
          return;
      }

      final fetchCases = ref.read(listPendingCasesProvider);
      final pending = await fetchCases();
      if (!ref.mounted) return;

      state = HumanReviewState(
        phase: ReviewQueuePhase.ready,
        cases: pending,
      );
    } on ReviewAccessException catch (e) {
      if (!ref.mounted) return;
      final phase = switch (e.code) {
        'unauthenticated' => ReviewQueuePhase.unauthenticated,
        'reviewer_role_not_configured' => ReviewQueuePhase.notConfigured,
        'forbidden' => ReviewQueuePhase.forbidden,
        _ => ReviewQueuePhase.error,
      };
      state = HumanReviewState(
        phase: phase,
        errorMessage: phase == ReviewQueuePhase.error ? e.message : null,
      );
    } catch (_) {
      if (!ref.mounted) return;
      state = const HumanReviewState(
        phase: ReviewQueuePhase.error,
        errorMessage:
            'Could not load the review queue from Serverpod. '
            'Check that the server is running and try again.',
      );
    }
  }

  /// Submits a reviewer decision through the protected Serverpod endpoint and
  /// removes the completed case from the pending list on success.
  Future<bool> submitDecision({
    required String caseId,
    required ReviewDecision decision,
    String? note,
  }) async {
    state = state.copyWith(
      submittingCaseId: caseId,
      clearError: true,
      clearSuccess: true,
    );

    try {
      final submit = ref.read(submitReviewDecisionProvider);
      await submit(caseId, decision, note);
      if (!ref.mounted) return false;

      final remaining = state.cases
          .where((c) => c.caseId != caseId)
          .toList(growable: false);
      state = state.copyWith(
        phase: ReviewQueuePhase.ready,
        cases: remaining,
        clearSubmitting: true,
        successMessage:
            'Decision recorded for $caseId (${_decisionLabel(decision)}).',
      );
      return true;
    } on ReviewAccessException catch (e) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        clearSubmitting: true,
        errorMessage: e.message,
      );
      return false;
    } catch (_) {
      if (!ref.mounted) return false;
      state = state.copyWith(
        clearSubmitting: true,
        errorMessage: 'Failed to submit decision for $caseId. Please retry.',
      );
      return false;
    }
  }

  static String _decisionLabel(ReviewDecision decision) => switch (decision) {
    ReviewDecision.confirmedScam => 'Confirmed scam',
    ReviewDecision.inconclusive => 'Inconclusive',
    ReviewDecision.noThreatObserved => 'No threat observed',
  };
}

final humanReviewControllerProvider =
    NotifierProvider<HumanReviewController, HumanReviewState>(
      HumanReviewController.new,
    );
