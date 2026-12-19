// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/input_type.dart';
import '../theme/phishguard_theme.dart';

/// Shared header card for secondary navigation views in Phase 1.
class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String badge;
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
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
              Icon(icon, size: 15, color: PhishGuardColors.primaryDark),
              const SizedBox(width: 6),
              Text(
                badge,
                style: textTheme.labelSmall?.copyWith(
                  color: PhishGuardColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(title, style: textTheme.headlineLarge),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Text(description, style: textTheme.bodyLarge),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.body,
    this.tag,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
        border: Border.all(color: PhishGuardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: PhishGuardColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: PhishGuardColors.primary),
              ),
              const Spacer(),
              if (tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: PhishGuardColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                  ),
                  child: Text(
                    tag!,
                    style: textTheme.labelSmall?.copyWith(
                      color: PhishGuardColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _ResponsiveCardGrid extends StatelessWidget {
  const _ResponsiveCardGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 860
            ? 3
            : constraints.maxWidth >= 560
            ? 2
            : 1;
        const spacing = 16.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }
}

/// Phase 1 overview for the Job Offers navigation tab.
class JobOffersOverviewSection extends StatelessWidget {
  const JobOffersOverviewSection({
    super.key,
    required this.onOpenJobOfferInput,
  });

  final VoidCallback onOpenJobOfferInput;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          badge: 'JOB OFFER CHECKER · PHASE 2 PLANNED',
          title: 'Screen suspicious job offers safely',
          description:
              'Phase 1 prepares the structured Job Offer input flow (company, '
              'recruiter email, and offer details). Automated recruiter-domain '
              'and offer-risk checks will run in n8n once backend integration '
              'is approved.',
          icon: Icons.work_outline_rounded,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onOpenJobOfferInput,
          icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
          label: const Text('Open Job Offer input'),
        ),
        const SizedBox(height: 28),
        const _ResponsiveCardGrid(
          cards: [
            _InfoCard(
              icon: Icons.payments_outlined,
              title: 'Upfront fee signals',
              body:
                  'Future n8n workflows will flag requests for security '
                  'deposits, training fees, or equipment prepayments.',
              tag: 'Planned',
            ),
            _InfoCard(
              icon: Icons.alternate_email_rounded,
              title: 'Recruiter email checks',
              body:
                  'Compare claimed company names with recruiter email domains '
                  'without contacting the sender or opening embedded links.',
              tag: 'Planned',
            ),
            _InfoCard(
              icon: Icons.description_outlined,
              title: 'Structured review packet',
              body:
                  'Offer submissions can be staged in the Check screen now '
                  'using clear fields for company, email, and offer terms.',
              tag: 'Ready in UI',
            ),
          ],
        ),
      ],
    );
  }
}

/// Phase 1 overview for the Human Review navigation tab.
class HumanReviewOverviewSection extends StatelessWidget {
  const HumanReviewOverviewSection({
    super.key,
    required this.onReturnToCheck,
  });

  final VoidCallback onReturnToCheck;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          badge: 'HUMAN REVIEW · PROTECTED ENDPOINT',
          title: 'Escalation for ambiguous messages',
          description:
              'When n8n cannot give a confident answer, Serverpod queues a '
              'minimal redacted case (never the full raw message). The '
              '`humanReview` endpoint is locked by default until authenticated '
              'reviewer roles (`phishguard:reviewer` scope or '
              '`PHISHGUARD_REVIEWER_USER_IDS`) are configured server-side.',
          icon: Icons.support_agent_outlined,
        ),
        const SizedBox(height: 28),
        const _ResponsiveCardGrid(
          cards: [
            _InfoCard(
              icon: Icons.verified_user_outlined,
              title: 'Authenticated requests',
              body:
                  'Built-in Serverpod 4 auth services are already initialized '
                  'so future reviewer roles and user submissions stay isolated.',
              tag: 'Auth scaffolded',
            ),
            _InfoCard(
              icon: Icons.visibility_off_outlined,
              title: 'Privacy-first redaction',
              body:
                  'Future escalations will guide users to remove sensitive '
                  'account details before submitting a case for review.',
              tag: 'Planned',
            ),
            _InfoCard(
              icon: Icons.assignment_outlined,
              title: 'Transparent decisions',
              body:
                  'No fake tickets or placeholder verdicts are shown here. '
                  'Queue records will appear once PostgreSQL models are added.',
              tag: 'Phase 2',
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: PhishGuardColors.infoBg,
            borderRadius: BorderRadius.circular(PhishGuardRadii.md),
            border: Border.all(color: PhishGuardColors.infoBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: PhishGuardColors.infoText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Human review endpoints stay protected and locked until '
                  'reviewer authorization and PostgreSQL migrations are active. '
                  'Return to Check to submit synthetic test messages.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: PhishGuardColors.infoText,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: onReturnToCheck,
                child: const Text('Go to Check'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Phase 1 overview for the Scam Trends navigation tab.
class ScamTrendsOverviewSection extends StatelessWidget {
  const ScamTrendsOverviewSection({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          badge: 'SCAM TRENDS · NO LIVE FEED YET',
          title: 'Aggregated patterns from real checks',
          description:
              'PhishGuard does not fabricate threat intelligence or display '
              'placeholder statistics. Once n8n detection workflows and '
              'PostgreSQL tables are active, anonymized pattern summaries will '
              'appear here.',
          icon: Icons.insights_outlined,
        ),
        const SizedBox(height: 28),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          decoration: BoxDecoration(
            color: PhishGuardColors.surface,
            borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
            border: Border.all(color: PhishGuardColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: PhishGuardColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.query_stats_rounded,
                  color: PhishGuardColors.textMuted,
                  size: 24,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Trend data awaiting Phase 2 pipeline',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  'No threat counts, percentages, or live feeds are rendered '
                  'in Phase 1 so the interface stays honest until n8n and '
                  'PostgreSQL telemetry are wired up.',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Architecture overview for the How It Works navigation tab.
class HowItWorksSection extends StatelessWidget {
  const HowItWorksSection({
    super.key,
    required this.onStartCheck,
  });

  final ValueCallback onStartCheck;

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        '01',
        'Structured input via + menu',
        'Choose SMS, WhatsApp, Telegram, Email, Job Offer, Screenshot, '
            'Suspicious Link, or Voice Input. Phase 1 validates fields locally '
            'with Riverpod without sending raw content.',
        'Built in Phase 1',
      ),
      (
        '02',
        'Serverpod 4 API & auth layer',
        'Verified requests will pass through Serverpod endpoints backed by '
            'built-in authentication and PostgreSQL persistence.',
        'Starter ready',
      ),
      (
        '03',
        'n8n core scam detection workflows',
        'All scam detection, URL checks, job-offer heuristics, and OCR '
            'orchestration will live inside n8n — never hardcoded as fake '
            'frontend scores.',
        'Phase 2',
      ),
      (
        '04',
        'Gnani AI voice & Human Review',
        'Planned voice transcription via Gnani AI and optional human reviewer '
            'escalation handle spoken alerts and edge cases.',
        'Planned',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionHeader(
          badge: 'ARCHITECTURE · YUGMORA 2026 PS5',
          title: 'How PhishGuard is built to work',
          description:
              'Designed for transparency from day one: Flutter + Riverpod for '
              'the responsive frontend, Serverpod 4 + PostgreSQL for backend '
              'services, n8n for scam detection logic, and Gnani AI for '
              'planned voice input.',
          icon: Icons.route_outlined,
        ),
        const SizedBox(height: 28),
        for (final step in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ArchitectureStepRow(
              number: step.$1,
              title: step.$2,
              description: step.$3,
              status: step.$4,
            ),
          ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () => onStartCheck(null),
              icon: const Icon(Icons.shield_outlined, size: 18),
              label: const Text('Try the message checker'),
            ),
            OutlinedButton.icon(
              onPressed: () => onStartCheck(SubmissionInputType.voiceInput),
              icon: const Icon(Icons.mic_none_rounded, size: 18),
              label: const Text('Preview Voice Input'),
            ),
          ],
        ),
      ],
    );
  }
}

typedef ValueCallback = void Function(SubmissionInputType? preferredType);

class _ArchitectureStepRow extends StatelessWidget {
  const _ArchitectureStepRow({
    required this.number,
    required this.title,
    required this.description,
    required this.status,
  });

  final String number;
  final String title;
  final String description;
  final String status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.md),
        border: Border.all(color: PhishGuardColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PhishGuardColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              number,
              style: textTheme.titleSmall?.copyWith(
                color: PhishGuardColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: textTheme.titleMedium),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: PhishGuardColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(
                          PhishGuardRadii.pill,
                        ),
                      ),
                      child: Text(
                        status,
                        style: textTheme.labelSmall?.copyWith(
                          color: PhishGuardColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(description, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
