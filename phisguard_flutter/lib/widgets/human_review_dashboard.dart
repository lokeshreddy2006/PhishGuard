// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phisguard_client/phisguard_client.dart';

import '../providers/human_review_provider.dart';
import '../screens/sign_in_screen.dart';
import '../theme/phishguard_theme.dart';

/// Phase 6 protected Human Review Queue UI.
///
/// Server-side authorization is enforced by `client.humanReview.*`. Ordinary
/// or unauthenticated callers never receive pending case records.
class HumanReviewDashboard extends ConsumerStatefulWidget {
  const HumanReviewDashboard({
    super.key,
    required this.onReturnToCheck,
  });

  final VoidCallback onReturnToCheck;

  @override
  ConsumerState<HumanReviewDashboard> createState() =>
      _HumanReviewDashboardState();
}

class _HumanReviewDashboardState extends ConsumerState<HumanReviewDashboard> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(humanReviewControllerProvider.notifier).refreshQueue();
      }
    });
  }

  void _openSignIn() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => Scaffold(
          appBar: AppBar(title: const Text('Reviewer Sign In')),
          body: SignInScreen(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      size: 40,
                      color: PhishGuardColors.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Signed in. Return to refresh the review queue.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(routeContext).pop();
                        ref
                            .read(humanReviewControllerProvider.notifier)
                            .refreshQueue();
                      },
                      child: const Text('Return to Human Review'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(humanReviewControllerProvider);
    final controller = ref.read(humanReviewControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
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
                Icons.support_agent_outlined,
                size: 15,
                color: PhishGuardColors.primaryDark,
              ),
              const SizedBox(width: 6),
              Text(
                'HUMAN REVIEW · PROTECTED QUEUE',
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
            Text('Human Review Queue', style: textTheme.headlineLarge),
            OutlinedButton.icon(
              key: const ValueKey('review_refresh_button'),
              onPressed: state.isBusy ? null : controller.refreshQueue,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Refresh queue'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Text(
            'Escalated cases display only the minimal redacted excerpt and '
            'metadata stored in PostgreSQL. Full raw messages are never stored.',
            style: textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 20),

        // Inline feedback banners
        if (state.successMessage != null) ...[
          _NoticeBanner(
            key: const ValueKey('review_success_banner'),
            icon: Icons.check_circle_outline_rounded,
            message: state.successMessage!,
            color: PhishGuardColors.success,
            background: PhishGuardColors.successBg,
            border: PhishGuardColors.successBorder,
          ),
          const SizedBox(height: 14),
        ],
        if (state.errorMessage != null) ...[
          _NoticeBanner(
            key: const ValueKey('review_error_banner'),
            icon: Icons.error_outline_rounded,
            message: state.errorMessage!,
            color: PhishGuardColors.error,
            background: PhishGuardColors.errorBg,
            border: PhishGuardColors.errorBorder,
          ),
          const SizedBox(height: 14),
        ],

        // State-specific body
        switch (state.phase) {
          ReviewQueuePhase.idle || ReviewQueuePhase.loading => const Center(
            key: ValueKey('review_loading_state'),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Checking reviewer authorization...'),
                ],
              ),
            ),
          ),
          ReviewQueuePhase.unauthenticated => _AccessBlockedCard(
            key: const ValueKey('review_unauthenticated_state'),
            icon: Icons.lock_outline_rounded,
            title: 'Sign in required',
            body:
                'The Human Review queue is protected by Serverpod '
                'authentication. Sign in with an authorized reviewer account '
                'to inspect pending cases.',
            primaryLabel: 'Sign in as reviewer',
            onPrimary: _openSignIn,
            onReturnToCheck: widget.onReturnToCheck,
          ),
          ReviewQueuePhase.notConfigured => _AccessBlockedCard(
            key: const ValueKey('review_not_configured_state'),
            icon: Icons.admin_panel_settings_outlined,
            title: 'Reviewer role not configured',
            body:
                'Server-side reviewer authorization is locked by default. '
                'Configure `PHISHGUARD_REVIEWER_USER_IDS` (or `reviewerUserIds` '
                'in `config/passwords.yaml`) or assign the `phishguard:reviewer` '
                'scope privately, then restart Serverpod.',
            primaryLabel: 'Recheck access',
            onPrimary: controller.refreshQueue,
            onReturnToCheck: widget.onReturnToCheck,
          ),
          ReviewQueuePhase.forbidden => _AccessBlockedCard(
            key: const ValueKey('review_forbidden_state'),
            icon: Icons.block_rounded,
            title: 'Not authorized',
            body:
                'Your signed-in account does not hold the `phishguard:reviewer` '
                'scope and is not listed in the server reviewer allowlist. '
                'Pending cases remain hidden.',
            primaryLabel: 'Recheck access',
            onPrimary: controller.refreshQueue,
            onReturnToCheck: widget.onReturnToCheck,
          ),
          ReviewQueuePhase.error => _AccessBlockedCard(
            key: const ValueKey('review_error_state'),
            icon: Icons.cloud_off_outlined,
            title: 'Unable to load queue',
            body:
                state.errorMessage ??
                'Could not reach the Serverpod review endpoint.',
            primaryLabel: 'Try again',
            onPrimary: controller.refreshQueue,
            onReturnToCheck: widget.onReturnToCheck,
          ),
          ReviewQueuePhase.ready =>
            state.cases.isEmpty
                ? Container(
                    key: const ValueKey('review_empty_state'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 40,
                    ),
                    decoration: BoxDecoration(
                      color: PhishGuardColors.surface,
                      borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
                      border: Border.all(color: PhishGuardColors.border),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.inbox_outlined,
                          size: 36,
                          color: PhishGuardColors.textMuted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No pending cases',
                          style: textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'All escalated synthetic cases have been reviewed, '
                          'or none have been queued yet.',
                          style: textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : Column(
                    key: const ValueKey('review_cases_list'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final reviewCase in state.cases)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _ReviewCaseCard(
                            reviewCase: reviewCase,
                            isSubmitting:
                                state.submittingCaseId == reviewCase.caseId,
                            onSubmit: (decision, note) =>
                                controller.submitDecision(
                                  caseId: reviewCase.caseId,
                                  decision: decision,
                                  note: note,
                                ),
                          ),
                        ),
                    ],
                  ),
        },
      ],
    );
  }
}

class _AccessBlockedCard extends StatelessWidget {
  const _AccessBlockedCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    required this.onReturnToCheck,
  });

  final IconData icon;
  final String title;
  final String body;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final VoidCallback onReturnToCheck;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
        border: Border.all(color: PhishGuardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: PhishGuardColors.infoBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: PhishGuardColors.infoText, size: 22),
          ),
          const SizedBox(height: 14),
          Text(title, style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(body, style: textTheme.bodyMedium),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: onPrimary,
                child: Text(primaryLabel),
              ),
              OutlinedButton(
                onPressed: onReturnToCheck,
                child: const Text('Go to Check'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCaseCard extends StatefulWidget {
  const _ReviewCaseCard({
    required this.reviewCase,
    required this.isSubmitting,
    required this.onSubmit,
  });

  final HumanReviewCase reviewCase;
  final bool isSubmitting;
  final Future<bool> Function(ReviewDecision decision, String? note) onSubmit;

  @override
  State<_ReviewCaseCard> createState() => _ReviewCaseCardState();
}

class _ReviewCaseCardState extends State<_ReviewCaseCard> {
  ReviewDecision _decision = ReviewDecision.inconclusive;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final c = widget.reviewCase;

    return Container(
      key: ValueKey('review_case_card_${c.caseId}'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: PhishGuardColors.surface,
        borderRadius: BorderRadius.circular(PhishGuardRadii.lg),
        border: Border.all(color: PhishGuardColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                c.caseId,
                style: textTheme.titleMedium?.copyWith(
                  fontFamily: 'monospace',
                  color: PhishGuardColors.navy,
                ),
              ),
              _Tag(label: c.channel.name.toUpperCase()),
              if (c.isSynthetic)
                const _Tag(
                  label: 'SYNTHETIC',
                  background: PhishGuardColors.warningBg,
                  color: PhishGuardColors.warningText,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text('Redacted excerpt', style: textTheme.labelMedium),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: PhishGuardColors.surfaceSubtle,
              borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
              border: Border.all(color: PhishGuardColors.border),
            ),
            child: Text(
              c.redactedExcerpt,
              style: textTheme.bodySmall?.copyWith(
                color: PhishGuardColors.navy,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Reason for review: ${c.reasonForReview}',
            style: textTheme.bodySmall?.copyWith(
              color: PhishGuardColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          Text('Reviewer decision', style: textTheme.labelMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in ReviewDecision.values)
                ChoiceChip(
                  key: ValueKey(
                    'decision_chip_${c.caseId}_${option.name}',
                  ),
                  label: Text(_labelForDecision(option)),
                  selected: _decision == option,
                  onSelected: widget.isSubmitting
                      ? null
                      : (_) => setState(() => _decision = option),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: ValueKey('review_note_field_${c.caseId}'),
            controller: _noteController,
            enabled: !widget.isSubmitting,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Reviewer note (optional, no secrets)',
              hintText: 'Summarize why this decision was selected...',
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              key: ValueKey('submit_decision_button_${c.caseId}'),
              onPressed: widget.isSubmitting
                  ? null
                  : () => widget.onSubmit(
                      _decision,
                      _noteController.text.trim().isEmpty
                          ? null
                          : _noteController.text.trim(),
                    ),
              icon: widget.isSubmitting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_rounded, size: 17),
              label: Text(
                widget.isSubmitting ? 'Submitting...' : 'Submit decision',
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _labelForDecision(ReviewDecision d) => switch (d) {
    ReviewDecision.confirmedScam => 'Confirmed scam',
    ReviewDecision.inconclusive => 'Inconclusive',
    ReviewDecision.noThreatObserved => 'No threat observed',
  };
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.label,
    this.background = PhishGuardColors.surfaceSubtle,
    this.color = PhishGuardColors.textSecondary,
  });

  final String label;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
        border: Border.all(color: PhishGuardColors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    super.key,
    required this.icon,
    required this.message,
    required this.color,
    required this.background,
    required this.border,
  });

  final IconData icon;
  final String message;
  final Color color;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(PhishGuardRadii.md),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
