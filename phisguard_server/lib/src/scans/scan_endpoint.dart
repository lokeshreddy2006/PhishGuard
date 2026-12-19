import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'discord_alert_service.dart';
import 'n8n_integration_service.dart';
import 'scan_validation.dart';

/// Serverpod endpoint that validates scan requests, forwards them to n8n, and
/// optionally persists a minimal redacted record when human review is needed.
///
/// Raw user message text is never logged and never persisted for normal scans.
class ScanEndpoint extends Endpoint {
  /// Accepts a synthetic or user-drafted [ScanRequest], validates it, and
  /// delegates scam detection to the configured n8n workflow.
  Future<ScanAnalysisResult> submitScan(
    Session session,
    ScanRequest request,
  ) async {
    final validated = ScanValidation.validateRequest(request);
    final requestId = ScanValidation.generateCaseId();

    final service = N8nIntegrationService(
      config: N8nConfig.fromServer(
        passwordLookup: (key) => session.passwords[key],
      ),
    );

    final outcome = await service.analyze(
      request: validated,
      requestId: requestId,
    );
    final result = outcome.result;

    // Log only non-sensitive metadata (no raw message content or URLs).
    session.log(
      'scan_completed channel=${validated.channel.name} '
      'status=${result.status.name} '
      'n8nConfigured=${result.n8nConfigured} '
      'errorCode=${result.errorCode ?? 'none'}',
      level: LogLevel.info,
    );

    if (result.status != ScanStatus.needsHumanReview) {
      return result;
    }

    // Persist only minimal redacted metadata when human review is requested.
    try {
      final now = DateTime.now().toUtc();
      final reviewCase = HumanReviewCase(
        caseId: requestId,
        channel: validated.channel,
        redactedExcerpt: ScanValidation.buildRedactedExcerpt(validated),
        reasonForReview: ScanValidation.clampText(
          ScanValidation.maskPiiText(
            outcome.reviewReason ?? 'Flagged by n8n workflow for human review.',
          ),
          ScanValidation.maxReviewReasonLength,
        ),
        status: ReviewStatus.pending,
        isSynthetic: validated.isSynthetic,
        createdAt: now,
        updatedAt: now,
      );
      await HumanReviewCase.db.insertRow(session, reviewCase);

      // Best-effort Discord alert via n8n (allowlisted metadata only).
      final discordService = DiscordAlertService(
        config: DiscordAlertConfig.fromServer(
          passwordLookup: (key) => session.passwords[key],
        ),
      );
      final alertResult = await discordService.notifyReviewQueued(
        caseId: requestId,
        channel: validated.channel,
        isSynthetic: validated.isSynthetic,
      );
      session.log(
        'discord_alert caseId=$requestId sent=${alertResult.sent} '
        'reason=${alertResult.reason ?? 'none'}',
        level: LogLevel.info,
      );

      return result.copyWith(
        reviewCaseId: requestId,
        reviewQueueStatus: 'queued',
      );
    } catch (_) {
      session.log(
        'review_queue_persistence_unavailable requestId=$requestId',
        level: LogLevel.warning,
      );
      return result.copyWith(
        reviewCaseId: null,
        reviewQueueStatus: 'persistence_unavailable',
      );
    }
  }
}
