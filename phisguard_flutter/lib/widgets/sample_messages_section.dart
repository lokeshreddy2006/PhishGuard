// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/sample_message.dart';
import '../theme/phishguard_theme.dart';

/// Displays clearly labeled synthetic sample messages that populate the composer.
class SampleMessagesSection extends StatelessWidget {
  const SampleMessagesSection({
    super.key,
    required this.onSelectSample,
    this.activeSampleTitle,
  });

  final ValueChanged<SampleMessage> onSelectSample;
  final String? activeSampleTitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'Try a synthetic sample message',
              style: textTheme.titleLarge?.copyWith(fontSize: 17),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: PhishGuardColors.surfaceSubtle,
                borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                border: Border.all(color: PhishGuardColors.border),
              ),
              child: Text(
                'DEMO DATA ONLY',
                style: textTheme.labelSmall?.copyWith(
                  color: PhishGuardColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Select any fictional example below to test the submission flow '
          'without pasting real personal messages. Unconfigured n8n workflows '
          'always return an honest unavailable status.',
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 880
                ? 3
                : width >= 560
                ? 2
                : 1;
            const spacing = 12.0;
            final itemWidth = (width - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final sample in kSyntheticSampleMessages)
                  SizedBox(
                    width: itemWidth,
                    child: _SampleMessageCard(
                      sample: sample,
                      isActive: sample.title == activeSampleTitle,
                      onTap: () => onSelectSample(sample),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SampleMessageCard extends StatelessWidget {
  const _SampleMessageCard({
    required this.sample,
    required this.isActive,
    required this.onTap,
  });

  final SampleMessage sample;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isActive,
      label: 'Load synthetic ${sample.inputType.label} sample: ${sample.title}',
      child: Material(
        key: ValueKey('sample_card_${sample.id}'),
        color: isActive
            ? PhishGuardColors.primarySoft.withValues(alpha: 0.6)
            : PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          hoverColor: PhishGuardColors.surfaceSubtle.withValues(alpha: 0.65),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PhishGuardRadii.md),
              border: Border.all(
                color: isActive
                    ? PhishGuardColors.primary
                    : PhishGuardColors.border,
                width: isActive ? 1.4 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      sample.inputType.icon,
                      size: 16,
                      color: PhishGuardColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      sample.inputType.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: PhishGuardColors.primaryDark,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Synthetic',
                      style: textTheme.labelSmall?.copyWith(
                        color: PhishGuardColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  sample.title,
                  style: textTheme.titleSmall?.copyWith(
                    color: PhishGuardColors.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sample.preview,
                  style: textTheme.bodySmall?.copyWith(
                    color: PhishGuardColors.textMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
