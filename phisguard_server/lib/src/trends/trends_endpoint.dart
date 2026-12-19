import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Returns aggregated, privacy-safe counts derived strictly from persisted
/// `human_review_case` rows. Never returns raw messages, excerpts, or user IDs.
class TrendsEndpoint extends Endpoint {
  Future<ScamTrendSummary> getTrendsSummary(Session session) async {
    final rows = await HumanReviewCase.db.find(session);

    var syntheticCases = 0;
    var realCases = 0;
    var pendingCases = 0;
    var completedCases = 0;
    var confirmedScamCases = 0;
    var inconclusiveCases = 0;
    var noThreatObservedCases = 0;
    final channelCounts = <ScanChannel, int>{};

    for (final row in rows) {
      if (row.isSynthetic) {
        syntheticCases++;
      } else {
        realCases++;
      }
      if (row.status == ReviewStatus.pending) {
        pendingCases++;
      } else {
        completedCases++;
      }
      switch (row.reviewDecision) {
        case ReviewDecision.confirmedScam:
          confirmedScamCases++;
        case ReviewDecision.inconclusive:
          inconclusiveCases++;
        case ReviewDecision.noThreatObserved:
          noThreatObservedCases++;
        case null:
          break;
      }
      channelCounts[row.channel] = (channelCounts[row.channel] ?? 0) + 1;
    }

    final buckets =
        channelCounts.entries
            .map((e) => ChannelTrendBucket(channel: e.key, count: e.value))
            .toList()
          ..sort((a, b) => b.count.compareTo(a.count));

    final String notice;
    if (rows.isEmpty) {
      notice =
          'No escalated cases recorded yet. Counts are zero until scans are queued for review.';
    } else if (realCases == 0) {
      notice =
          'Showing synthetic/demo test cases only — not real community scam statistics.';
    } else {
      notice =
          'Aggregated from escalated review cases ($syntheticCases synthetic, $realCases non-synthetic). '
          'No raw message content or personal data is included.';
    }

    return ScamTrendSummary(
      totalEscalatedCases: rows.length,
      syntheticCases: syntheticCases,
      realCases: realCases,
      pendingCases: pendingCases,
      completedCases: completedCases,
      confirmedScamCases: confirmedScamCases,
      inconclusiveCases: inconclusiveCases,
      noThreatObservedCases: noThreatObservedCases,
      channelBuckets: buckets,
      dataNotice: notice,
      generatedAt: DateTime.now().toUtc(),
    );
  }
}
