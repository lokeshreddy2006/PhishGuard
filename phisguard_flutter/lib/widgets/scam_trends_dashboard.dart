// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../providers/trends_provider.dart';
import '../theme/phishguard_theme.dart';

/// Phase 8 aggregated Scam Trends dashboard.
///
/// Displays counts only derived from `human_review_case` rows — never raw
/// messages, excerpts, URLs, or fabricated community statistics.
class ScamTrendsDashboard extends ConsumerStatefulWidget {
  const ScamTrendsDashboard({super.key});

  @override
  ConsumerState<ScamTrendsDashboard> createState() =>
      _ScamTrendsDashboardState();
}

class _ScamTrendsDashboardState extends ConsumerState<ScamTrendsDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(trendsControllerProvider.notifier).refreshTrends();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(trendsControllerProvider);
    final controller = ref.read(trendsControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: PhishGuardColors.primarySoft,
            borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
            border: Border.all(color: PhishGuardColors.primaryBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.insights_outlined,
                size: 15,
                color: PhishGuardColors.primaryDark,
              ),
              const SizedBox(width: 6),
              Text(
                'SCAM TRENDS · AGGREGATED COUNTS ONLY',
                style: textTheme.labelSmall?.copyWith(
                  color: PhishGuardColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Community Scam Trends', style: textTheme.headlineLarge),
            OutlinedButton.icon(
              key: const ValueKey('trends_refresh_button'),
              onPressed: state.phase == TrendsPhase.loading
                  ? null
                  : controller.refreshTrends,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh trends'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Text(
            'Counts are aggregated on the server from escalated review cases '
            'only. No raw messages, personal details, or unredacted URLs are '
            'displayed or sent to Discord.',
            style: textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 20),
        switch (state.phase) {
          TrendsPhase.idle || TrendsPhase.loading => const Center(
            key: ValueKey('trends_loading_state'),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: CircularProgressIndicator(),
            ),
          ),
          TrendsPhase.error => Container(
            key: const ValueKey('trends_error_state'),
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: PhishGuardColors.errorBg,
              borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
              border: Border.all(color: PhishGuardColors.errorBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trends unavailable',
                  style: textTheme.titleLarge?.copyWith(
                    color: PhishGuardColors.error,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.errorMessage ?? 'Unable to load trend summary.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: PhishGuardColors.error,
                  ),
                ),
              ],
            ),
          ),
          TrendsPhase.ready => _TrendsBody(summary: state.summary!),
        },
      ],
    );
  }
}

class _TrendsBody extends StatelessWidget {
  const _TrendsBody({required this.summary});

  final ScamTrendSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (summary.totalEscalatedCases == 0) {
      return Container(
        key: const ValueKey('trends_empty_state'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        decoration: BoxDecoration(
          color: PhishGuardColors.surface,
          borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
          border: Border.all(color: PhishGuardColors.border),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.query_stats_rounded,
              size: 36,
              color: PhishGuardColors.textMuted,
            ),
            const SizedBox(height: 12),
            Text('No escalated cases yet', style: textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              summary.dataNotice,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final maxCount = summary.channelBuckets.isEmpty
        ? 1
        : summary.channelBuckets.first.count.clamp(1, 1000000);

    return Column(
      key: const ValueKey('trends_ready_state'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: summary.realCases == 0
                ? PhishGuardColors.warningBg
                : PhishGuardColors.infoBg,
            borderRadius: BorderRadius.circular(PhishGuardRadii.md),
            border: Border.all(
              color: summary.realCases == 0
                  ? PhishGuardColors.warningBorder
                  : PhishGuardColors.infoBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 18,
                color: summary.realCases == 0
                    ? PhishGuardColors.warningIcon
                    : PhishGuardColors.infoText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  summary.dataNotice,
                  style: textTheme.bodySmall?.copyWith(
                    color: summary.realCases == 0
                        ? PhishGuardColors.warningText
                        : PhishGuardColors.infoText,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _TrendStatCard(
              label: 'Total escalated',
              value: summary.totalEscalatedCases,
            ),
            _TrendStatCard(
              label: 'Synthetic demo',
              value: summary.syntheticCases,
            ),
            _TrendStatCard(
              label: 'Pending review',
              value: summary.pendingCases,
            ),
            _TrendStatCard(
              label: 'Confirmed scam',
              value: summary.confirmedScamCases,
            ),
            _TrendStatCard(
              label: 'Inconclusive',
              value: summary.inconclusiveCases,
            ),
            _TrendStatCard(
              label: 'No threat observed',
              value: summary.noThreatObservedCases,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PhishGuardColors.surface,
            borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
            border: Border.all(color: PhishGuardColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('By channel', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              for (final bucket in summary.channelBuckets)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            bucket.channel.name.toUpperCase(),
                            style: textTheme.labelMedium,
                          ),
                          const Spacer(),
                          Text('${bucket.count}', style: textTheme.labelMedium),
                        ],
                      ),
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: bucket.count / maxCount,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(
                          PhishGuardRadii.pill,
                        ),
                        backgroundColor: PhishGuardColors.surfaceSubtle,
                        color: PhishGuardColors.primary,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrendStatCard extends StatelessWidget {
  const _TrendStatCard({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 138),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.md),
        border: Border.all(color: PhishGuardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: textTheme.headlineMedium?.copyWith(
              color: PhishGuardColors.primaryDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
