// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nav_section.dart';
import '../providers/connection_provider.dart';
import '../theme/phishguard_theme.dart';
import 'brand_logo.dart';

/// Responsive footer with navigation links, privacy note, planned stack
/// attribution, and an explicit starter Serverpod connectivity check.
class PhishGuardFooter extends ConsumerWidget {
  const PhishGuardFooter({
    super.key,
    required this.onSelectSection,
  });

  final ValueChanged<PhishGuardSection> onSelectSection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectionControllerProvider);
    final connectionNotifier = ref.read(connectionControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: PhishGuardColors.surfaceSubtle,
        border: Border(
          top: BorderSide(color: PhishGuardColors.border),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: PhishGuardSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 720;
                    final brandBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const PhishGuardLogo(compact: true, showSubtitle: true),
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 380),
                          child: Text(
                            'Built for Yugmora Hackathon 2026 (Problem '
                            'Statement 5). Phase 1 ships the responsive app '
                            'foundation and structured submission interface; '
                            'core scam detection runs in n8n in Phase 2.',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    );

                    final linksBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Navigation', style: textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 2,
                          children: [
                            for (final section in PhishGuardSection.values)
                              TextButton(
                                onPressed: () => onSelectSection(section),
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                  foregroundColor:
                                      PhishGuardColors.textSecondary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                ),
                                child: Text(section.label),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _StarterConnectionControl(
                          state: connection,
                          onCheck: connectionNotifier.verifyStarterConnection,
                        ),
                      ],
                    );

                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: brandBlock),
                          const SizedBox(width: 32),
                          Expanded(flex: 6, child: linksBlock),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        brandBlock,
                        const SizedBox(height: 24),
                        linksBlock,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '© 2026 PhishGuard · Synthetic demo data only · No API keys in client',
                      style: textTheme.bodySmall,
                    ),
                    Text(
                      'Flutter · Riverpod · Serverpod 4 · PostgreSQL · n8n · Gnani AI',
                      style: textTheme.labelSmall?.copyWith(
                        color: PhishGuardColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StarterConnectionControl extends StatelessWidget {
  const _StarterConnectionControl({
    required this.state,
    required this.onCheck,
  });

  final StarterConnectionState state;
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final (dotColor, bgColor, borderColor, textColor) = switch (state.status) {
      StarterConnectionStatus.connected => (
        PhishGuardColors.success,
        PhishGuardColors.successBg,
        PhishGuardColors.successBorder,
        PhishGuardColors.success,
      ),
      StarterConnectionStatus.unreachable => (
        PhishGuardColors.warningIcon,
        PhishGuardColors.warningBg,
        PhishGuardColors.warningBorder,
        PhishGuardColors.warningText,
      ),
      _ => (
        PhishGuardColors.textMuted,
        PhishGuardColors.surface,
        PhishGuardColors.border,
        PhishGuardColors.textSecondary,
      ),
    };

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          key: const ValueKey('verify_server_connection_button'),
          onPressed: state.status == StarterConnectionStatus.checking
              ? null
              : onCheck,
          icon: state.status == StarterConnectionStatus.checking
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.dns_outlined, size: 16),
          label: const Text('Verify starter server'),
          style: OutlinedButton.styleFrom(
            visualDensity: VisualDensity.compact,
            backgroundColor: PhishGuardColors.surface,
          ),
        ),
        if (state.detail != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    state.detail!,
                    style: textTheme.bodySmall?.copyWith(color: textColor),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
