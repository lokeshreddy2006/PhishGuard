// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/submission_provider.dart';
import '../theme/phishguard_theme.dart';
import '../widgets/privacy_warning_banner.dart';
import '../widgets/sample_messages_section.dart';
import '../widgets/submission_card.dart';

/// Main PhishGuard "Check" home screen featuring the centered hero headline,
/// custom "+" submission card, privacy warning, and synthetic sample messages.
class PhishGuardHomeScreen extends ConsumerWidget {
  const PhishGuardHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final activeSampleTitle = ref.watch(
      submissionControllerProvider.select((s) => s.loadedSampleTitle),
    );
    final isMobile =
        MediaQuery.sizeOf(context).width < PhishGuardBreakpoints.mobile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Hero header
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PhishGuardSpacing.maxHeroCardWidth,
            ),
            child: Column(
              children: [
                SizedBox(height: isMobile ? 16 : 28),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: PhishGuardColors.primarySoft,
                    borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                    border: Border.all(color: PhishGuardColors.primaryBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: PhishGuardColors.primaryDark,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Phase 2 backend foundation · Yugmora 2026 PS5',
                          style: textTheme.labelSmall?.copyWith(
                            color: PhishGuardColors.primaryDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    'Is this message a scam?',
                    style: isMobile
                        ? textTheme.headlineLarge
                        : textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 590),
                  child: Text(
                    'Attach a suspicious SMS, chat, email, job offer, '
                    'screenshot, link, or voice note transcript using the + '
                    'button below to prepare it for verification.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: isMobile ? 22 : 30),

                // Central message submission card
                const SubmissionCard(),
                const SizedBox(height: 16),

                // Privacy and security warning banner
                PrivacyWarningBanner(compact: isMobile),
              ],
            ),
          ),
        ),

        SizedBox(height: isMobile ? 36 : 48),

        // Clearly labeled synthetic sample messages section
        SampleMessagesSection(
          activeSampleTitle: activeSampleTitle,
          onSelectSample: (sample) => ref
              .read(submissionControllerProvider.notifier)
              .loadSyntheticSample(sample),
        ),

        SizedBox(height: isMobile ? 28 : 40),

        // Concise Phase 1 honesty / readiness strip
        const _PhaseReadinessStrip(),
      ],
    );
  }
}

class _PhaseReadinessStrip extends StatelessWidget {
  const _PhaseReadinessStrip();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = const [
      (
        Icons.security_outlined,
        'Safe link handling',
        'URLs are defanged and displayed strictly as plain text — never fetched or opened.',
      ),
      (
        Icons.hub_outlined,
        'n8n detection next',
        'Core scam analysis stays in n8n workflows rather than hardcoded frontend logic.',
      ),
      (
        Icons.record_voice_over_outlined,
        'Gnani AI voice planned',
        'Voice input UI is ready with a manual transcript option until API setup.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
        border: Border.all(color: PhishGuardColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth >= 720;
          if (horizontal) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  Expanded(
                    child: _ReadinessTile(
                      icon: items[i].$1,
                      title: items[i].$2,
                      subtitle: items[i].$3,
                      textTheme: textTheme,
                    ),
                  ),
                  if (i < items.length - 1) const SizedBox(width: 20),
                ],
              ],
            );
          }

          return Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _ReadinessTile(
                  icon: items[i].$1,
                  title: items[i].$2,
                  subtitle: items[i].$3,
                  textTheme: textTheme,
                ),
                if (i < items.length - 1) const SizedBox(height: 16),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ReadinessTile extends StatelessWidget {
  const _ReadinessTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.textTheme,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: PhishGuardColors.primarySoft,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 18, color: PhishGuardColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleSmall),
              const SizedBox(height: 3),
              Text(subtitle, style: textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
