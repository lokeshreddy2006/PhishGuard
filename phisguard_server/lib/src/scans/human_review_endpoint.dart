import 'dart:io';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'scan_validation.dart';

/// Required scope name for authorized human reviewers.
const String kReviewerScopeName = 'phishguard:reviewer';

/// Authorization configuration helper for the human review queue.
///
/// Reviewer access stays locked by default until either:
/// - an authenticated user holds the `phishguard:reviewer` scope, or
/// - server-side `PHISHGUARD_REVIEWER_USER_IDS` / `reviewerUserIds` allowlist
///   is configured and includes the authenticated user's `userIdentifier`.
class ReviewerAuthorization {
  const ReviewerAuthorization({
    this.allowedUserIds = const {},
  });

  final Set<String> allowedUserIds;

  bool get hasAllowlist => allowedUserIds.isNotEmpty;

  factory ReviewerAuthorization.fromServer({
    Map<String, String>? environment,
    String? Function(String key)? passwordLookup,
  }) {
    final env = environment ?? Platform.environment;
    final raw =
        env['PHISHGUARD_REVIEWER_USER_IDS'] ??
        passwordLookup?.call('reviewerUserIds') ??
        '';
    final ids = raw
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    return ReviewerAuthorization(allowedUserIds: ids);
  }

  /// Checks whether [authInfo] grants reviewer access.
  /// Throws [ReviewAccessException] on every unauthorized or unconfigured path.
  String requireReviewer(AuthenticationInfo? authInfo) {
    if (authInfo == null) {
      throw ReviewAccessException(
        code: 'unauthenticated',
        message:
            'Sign in with an authorized reviewer account to access the review queue.',
      );
    }

    final hasScope = authInfo.scopes.any(
      (scope) => scope.name == kReviewerScopeName,
    );
    if (hasScope) {
      return authInfo.userIdentifier;
    }

    if (!hasAllowlist) {
      throw ReviewAccessException(
        code: 'reviewer_role_not_configured',
        message:
            'Human reviewer access is disabled until server-side reviewer '
            'roles (`$kReviewerScopeName`) or `PHISHGUARD_REVIEWER_USER_IDS` '
            'are configured.',
      );
    }

    if (!allowedUserIds.contains(authInfo.userIdentifier)) {
      throw ReviewAccessException(
        code: 'forbidden',
        message: 'Your account is not authorized to review escalated cases.',
      );
    }

    return authInfo.userIdentifier;
  }
}

/// Protected Serverpod endpoint for human-in-the-loop review operations.
///
/// Never exposes review cases to unauthenticated or non-reviewer callers.
class HumanReviewEndpoint extends Endpoint {
  /// Returns a safe, data-free access status string so the UI can explain
  /// whether the review queue is locked without exposing any cases.
  Future<String> getAccessStatus(Session session) async {
    final auth = ReviewerAuthorization.fromServer(
      passwordLookup: (key) => session.passwords[key],
    );
    try {
      auth.requireReviewer(session.authenticated);
      return 'authorized';
    } on ReviewAccessException catch (e) {
      return e.code;
    }
  }

  /// Lists pending review cases for an authorized reviewer only.
  Future<List<HumanReviewCase>> listPendingCases(Session session) async {
    final auth = ReviewerAuthorization.fromServer(
      passwordLookup: (key) => session.passwords[key],
    );
    auth.requireReviewer(session.authenticated);

    return HumanReviewCase.db.find(
      session,
      where: (t) => t.status.equals(ReviewStatus.pending),
      orderBy: (t) => t.createdAt,
      limit: 50,
    );
  }

  /// Records a reviewer decision for a pending case (authorized reviewers only).
  Future<HumanReviewCase> submitDecision(
    Session session,
    String caseId,
    ReviewDecision decision,
    String? note,
  ) async {
    final auth = ReviewerAuthorization.fromServer(
      passwordLookup: (key) => session.passwords[key],
    );
    final reviewerId = auth.requireReviewer(session.authenticated);

    final trimmedCaseId = caseId.trim();
    if (!ScanValidation.isValidCaseId(trimmedCaseId)) {
      throw ReviewAccessException(
        code: 'invalid_case_id',
        message: 'Invalid review case identifier format.',
      );
    }

    final cleanNote = note == null || note.trim().isEmpty
        ? null
        : ScanValidation.clampText(
            ScanValidation.maskPiiText(note),
            ScanValidation.maxReviewNoteLength,
          );

    final existing = await HumanReviewCase.db.findFirstRow(
      session,
      where: (t) => t.caseId.equals(trimmedCaseId),
    );
    if (existing == null) {
      throw ReviewAccessException(
        code: 'not_found',
        message: 'Review case was not found.',
      );
    }
    if (existing.status == ReviewStatus.completed) {
      throw ReviewAccessException(
        code: 'already_completed',
        message: 'This review case already has a recorded decision.',
      );
    }

    final now = DateTime.now().toUtc();
    final updated = existing.copyWith(
      status: ReviewStatus.completed,
      reviewDecision: decision,
      reviewerNote: cleanNote,
      reviewerUserId: reviewerId,
      updatedAt: now,
      reviewedAt: now,
    );

    return HumanReviewCase.db.updateRow(session, updated);
  }
}
