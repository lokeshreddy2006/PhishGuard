// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../theme/phishguard_theme.dart';

/// Phase 5 Risk Analysis & Evidence Dashboard.
///
/// Displays structured `ScanAnalysisResult` data returned by Serverpod / n8n:
/// - Honest status header (`analysisCompleted`, `needsHumanReview`,
///   `reviewCompleted`, `analysisUnavailable`)
/// - Coverage counts (Warning, Caution, Unknown, Links) — zero fake risk scores
/// - Severity-sorted evidence cards with source chips
/// - Non-clickable, defanged link findings panel
/// - Human review escalation details when applicable
class AnalysisDashboard extends StatelessWidget {
  const AnalysisDashboard({
    super.key,
    required this.result,
    required this.onDismiss,
    required this.onReset,
  });

  final ScanAnalysisResult result;
  final VoidCallback onDismiss;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final (
      icon,
      title,
      badgeLabel,
      accentColor,
      bgColor,
      borderColor,
      cardKey,
    ) = switch (result.status) {
      ScanStatus.analysisCompleted => (
        Icons.fact_check_outlined,
        'Analysis completed',
        'COMPLETED',
        PhishGuardColors.primaryDark,
        PhishGuardColors.primarySoft,
        PhishGuardColors.primaryBorder,
        const ValueKey('analysis_completed_card'),
      ),
      ScanStatus.needsHumanReview => (
        Icons.support_agent_outlined,
        'Needs human review',
        'HUMAN REVIEW',
        PhishGuardColors.warningText,
        PhishGuardColors.warningBg,
        PhishGuardColors.warningBorder,
        const ValueKey('analysis_needs_review_card'),
      ),
      ScanStatus.reviewCompleted => (
        Icons.verified_outlined,
        'Review completed',
        'REVIEWED',
        PhishGuardColors.success,
        PhishGuardColors.successBg,
        PhishGuardColors.successBorder,
        const ValueKey('analysis_review_completed_card'),
      ),
      ScanStatus.analysisUnavailable => (
        Icons.cloud_off_outlined,
        'Analysis unavailable',
        'UNAVAILABLE',
        PhishGuardColors.infoText,
        PhishGuardColors.infoBg,
        PhishGuardColors.infoBorder,
        const ValueKey('analysis_unavailable_card'),
      ),
    };

    final warningCount = result.evidenceItems
        .where((e) => e.severity == EvidenceSeverity.warning)
        .length;
    final cautionCount = result.evidenceItems
        .where((e) => e.severity == EvidenceSeverity.caution)
        .length;
    final unknownEvidenceCount = result.evidenceItems
        .where((e) => e.severity == EvidenceSeverity.unknown)
        .length;
    final unknownLinkCount = result.linkFindings
        .where((l) => l.reputationStatus == ReputationStatus.unknown)
        .length;
    final totalUnknownCount = unknownEvidenceCount + unknownLinkCount;

    final sortedEvidence = [...result.evidenceItems]
      ..sort(
        (a, b) =>
            _severityRank(a.severity).compareTo(_severityRank(b.severity)),
      );

    final showCoverageStrip =
        result.evidenceItems.isNotEmpty ||
        result.linkFindings.isNotEmpty ||
        result.status != ScanStatus.analysisUnavailable;

    return Semantics(
      liveRegion: true,
      container: true,
      label: '$title. ${result.summary}',
      child: Container(
        key: cardKey,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: PhishGuardColors.surface,
          borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
          border: Border.all(color: borderColor, width: 1.25),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0E1F2F),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: status icon, title, badge, and schema/workflow meta.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: accentColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: textTheme.titleMedium?.copyWith(
                              color: PhishGuardColors.navy,
                            ),
                          ),
                          _StatusPill(
                            label: badgeLabel,
                            color: accentColor,
                            background: bgColor,
                            border: borderColor,
                          ),
                          _StatusPill(
                            label: result.n8nConfigured
                                ? 'n8n connected'
                                : 'n8n unavailable',
                            color: PhishGuardColors.textSecondary,
                            background: PhishGuardColors.surfaceSubtle,
                            border: PhishGuardColors.border,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        result.summary,
                        style: textTheme.bodySmall?.copyWith(
                          color: PhishGuardColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Schema v${result.schemaVersion} · '
                        'Checked ${_formatTimestamp(result.analyzedAt)}'
                        '${result.errorCode != null ? ' · Code: ${result.errorCode}' : ''}',
                        style: textTheme.labelSmall?.copyWith(
                          color: PhishGuardColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Coverage summary strip (counts only — never a fabricated score).
            if (showCoverageStrip) ...[
              const SizedBox(height: 14),
              Wrap(
                key: const ValueKey('dashboard_coverage_strip'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricTile(
                    label: 'Warnings',
                    count: warningCount,
                    color: warningCount > 0
                        ? PhishGuardColors.error
                        : PhishGuardColors.textMuted,
                    background: warningCount > 0
                        ? PhishGuardColors.errorBg
                        : PhishGuardColors.surfaceSubtle,
                    border: warningCount > 0
                        ? PhishGuardColors.errorBorder
                        : PhishGuardColors.border,
                  ),
                  _MetricTile(
                    label: 'Cautions',
                    count: cautionCount,
                    color: cautionCount > 0
                        ? PhishGuardColors.warningText
                        : PhishGuardColors.textMuted,
                    background: cautionCount > 0
                        ? PhishGuardColors.warningBg
                        : PhishGuardColors.surfaceSubtle,
                    border: cautionCount > 0
                        ? PhishGuardColors.warningBorder
                        : PhishGuardColors.border,
                  ),
                  _MetricTile(
                    label: 'Unknown',
                    count: totalUnknownCount,
                    color: PhishGuardColors.infoText,
                    background: PhishGuardColors.infoBg,
                    border: PhishGuardColors.infoBorder,
                  ),
                  _MetricTile(
                    label: 'Links',
                    count: result.linkFindings.length,
                    color: PhishGuardColors.primaryDark,
                    background: PhishGuardColors.primarySoft,
                    border: PhishGuardColors.primaryBorder,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Signal counts reflect returned evidence only. PhishGuard does '
                'not invent risk scores or mark unchecked items as safe.',
                style: textTheme.labelSmall?.copyWith(
                  color: PhishGuardColors.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],

            // Human review escalation banner.
            if (result.reviewCaseId != null) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: PhishGuardColors.warningBg,
                  borderRadius: BorderRadius.circular(PhishGuardRadii.md),
                  border: Border.all(color: PhishGuardColors.warningBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.assignment_ind_outlined,
                      size: 18,
                      color: PhishGuardColors.warningIcon,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Review case ID: ${result.reviewCaseId} '
                        '(${result.reviewQueueStatus ?? 'queued'})',
                        style: textTheme.labelMedium?.copyWith(
                          color: PhishGuardColors.warningText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else if (result.status == ScanStatus.needsHumanReview &&
                result.reviewQueueStatus == 'persistence_unavailable') ...[
              const SizedBox(height: 10),
              Text(
                'Note: Review queue storage is currently unavailable; this case '
                'was not persisted to PostgreSQL.',
                style: textTheme.bodySmall?.copyWith(
                  color: PhishGuardColors.warningText,
                ),
              ),
            ],

            // Evidence cards sorted by severity.
            if (sortedEvidence.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Text(
                'Evidence breakdown (${sortedEvidence.length})',
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              for (final item in sortedEvidence) _EvidenceCard(item: item),
            ],

            // Non-clickable defanged link findings.
            if (result.linkFindings.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.link_off_rounded,
                    size: 17,
                    color: PhishGuardColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Link findings (${result.linkFindings.length}) — '
                      'defanged & non-clickable',
                      style: textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final finding in result.linkFindings)
                _LinkFindingCard(finding: finding),
            ],

            // Honest empty-evidence notice for unavailable scans.
            if (result.evidenceItems.isEmpty &&
                result.linkFindings.isEmpty &&
                result.status == ScanStatus.analysisUnavailable) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PhishGuardColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
                  border: Border.all(color: PhishGuardColors.border),
                ),
                child: Text(
                  'No external threat-intelligence or AI checks returned '
                  'evidence. This message has not been verified as safe.',
                  style: textTheme.bodySmall?.copyWith(
                    color: PhishGuardColors.textSecondary,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                OutlinedButton(
                  onPressed: onDismiss,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Keep editing'),
                ),
                TextButton(
                  onPressed: onReset,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text('Start over'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static int _severityRank(EvidenceSeverity severity) => switch (severity) {
    EvidenceSeverity.warning => 0,
    EvidenceSeverity.caution => 1,
    EvidenceSeverity.unknown => 2,
    EvidenceSeverity.info => 3,
  };

  static String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} $hh:$mm';
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.background,
    required this.border,
  });

  final String label;
  final Color color;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.count,
    required this.color,
    required this.background,
    required this.border,
  });

  final String label;
  final int count;
  final Color color;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 82),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _EvidenceCard extends StatelessWidget {
  const _EvidenceCard({required this.item});

  final EvidenceItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (icon, label, color, bg, border) = switch (item.severity) {
      EvidenceSeverity.warning => (
        Icons.warning_amber_rounded,
        'WARNING',
        PhishGuardColors.error,
        PhishGuardColors.errorBg,
        PhishGuardColors.errorBorder,
      ),
      EvidenceSeverity.caution => (
        Icons.error_outline_rounded,
        'CAUTION',
        PhishGuardColors.warningText,
        PhishGuardColors.warningBg,
        PhishGuardColors.warningBorder,
      ),
      EvidenceSeverity.info => (
        Icons.info_outline_rounded,
        'INFO',
        PhishGuardColors.primaryDark,
        PhishGuardColors.primarySoft,
        PhishGuardColors.primaryBorder,
      ),
      EvidenceSeverity.unknown => (
        Icons.help_outline_rounded,
        'UNKNOWN',
        PhishGuardColors.infoText,
        PhishGuardColors.infoBg,
        PhishGuardColors.infoBorder,
      ),
    };

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: PhishGuardColors.surfaceElevated,
        borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: PhishGuardColors.navy,
                      ),
                    ),
                    _StatusPill(
                      label: label,
                      color: color,
                      background: bg,
                      border: border,
                    ),
                    _StatusPill(
                      label: _formatSource(item.source),
                      color: PhishGuardColors.textSecondary,
                      background: PhishGuardColors.surfaceSubtle,
                      border: PhishGuardColors.border,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(item.detail, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatSource(String source) => switch (source) {
    'ai_analysis' => 'AI analysis',
    'threat_intel' => 'Threat intel',
    _ => source,
  };
}

class _LinkFindingCard extends StatelessWidget {
  const _LinkFindingCard({required this.finding});

  final LinkFinding finding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (label, color, bg, border) = switch (finding.reputationStatus) {
      ReputationStatus.flagged => (
        'FLAGGED',
        PhishGuardColors.error,
        PhishGuardColors.errorBg,
        PhishGuardColors.errorBorder,
      ),
      ReputationStatus.suspicious => (
        'SUSPICIOUS',
        PhishGuardColors.warningText,
        PhishGuardColors.warningBg,
        PhishGuardColors.warningBorder,
      ),
      ReputationStatus.noKnownIssue => (
        'NO KNOWN ISSUE',
        PhishGuardColors.primaryDark,
        PhishGuardColors.primarySoft,
        PhishGuardColors.primaryBorder,
      ),
      ReputationStatus.unknown => (
        'UNKNOWN',
        PhishGuardColors.infoText,
        PhishGuardColors.infoBg,
        PhishGuardColors.infoBorder,
      ),
    };

    final extraSafetyNote =
        finding.reputationStatus == ReputationStatus.noKnownIssue
        ? ' (not a guarantee of safety)'
        : '';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: PhishGuardColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Intentionally plain non-interactive text so suspicious URLs are never clickable.
          Text(
            finding.defangedUrl,
            style: textTheme.bodySmall?.copyWith(
              color: PhishGuardColors.navy,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _StatusPill(
                label: label,
                color: color,
                background: bg,
                border: border,
              ),
              _StatusPill(
                label: finding.source == 'threat_intel'
                    ? 'Threat intel'
                    : finding.source,
                color: PhishGuardColors.textSecondary,
                background: PhishGuardColors.surface,
                border: PhishGuardColors.border,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${finding.detail}$extraSafetyNote',
            style: textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
