// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/nav_section.dart';
import '../theme/phishguard_theme.dart';
import 'brand_logo.dart';

/// Responsive top navigation bar with PhishGuard branding and section links.
class PhishGuardTopNavBar extends StatelessWidget {
  const PhishGuardTopNavBar({
    super.key,
    required this.activeSection,
    required this.onSelectSection,
    required this.onOpenMobileMenu,
  });

  final PhishGuardSection activeSection;
  final ValueChanged<PhishGuardSection> onSelectSection;
  final VoidCallback onOpenMobileMenu;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final showInlineNav = width >= PhishGuardBreakpoints.tablet;

    return Container(
      decoration: BoxDecoration(
        color: PhishGuardColors.background.withValues(alpha: 0.94),
        border: const Border(
          bottom: BorderSide(color: PhishGuardColors.border),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: PhishGuardSpacing.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: showInlineNav ? 24 : 16,
                vertical: 12,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => onSelectSection(PhishGuardSection.check),
                    borderRadius: BorderRadius.circular(PhishGuardRadii.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      child: PhishGuardLogo(compact: !showInlineNav),
                    ),
                  ),
                  const Spacer(),
                  if (showInlineNav)
                    NavigationSemanticsRow(
                      activeSection: activeSection,
                      onSelectSection: onSelectSection,
                    )
                  else
                    Semantics(
                      button: true,
                      label: 'Open navigation menu',
                      child: IconButton(
                        key: const ValueKey('mobile_nav_menu_button'),
                        tooltip: 'Menu',
                        onPressed: onOpenMobileMenu,
                        icon: const Icon(Icons.menu_rounded),
                        color: PhishGuardColors.navy,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NavigationSemanticsRow extends StatelessWidget {
  const NavigationSemanticsRow({
    super.key,
    required this.activeSection,
    required this.onSelectSection,
  });

  final PhishGuardSection activeSection;
  final ValueChanged<PhishGuardSection> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final section in PhishGuardSection.values)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Semantics(
              button: true,
              selected: section == activeSection,
              label: section.label,
              child: TextButton(
                key: ValueKey('nav_item_${section.name}'),
                onPressed: () => onSelectSection(section),
                style: TextButton.styleFrom(
                  backgroundColor: section == activeSection
                      ? PhishGuardColors.primarySoft
                      : Colors.transparent,
                  foregroundColor: section == activeSection
                      ? PhishGuardColors.primaryDark
                      : PhishGuardColors.textSecondary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 9,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                  ),
                  textStyle: textTheme.labelLarge?.copyWith(
                    fontSize: 13.5,
                    fontWeight: section == activeSection
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                ),
                child: Text(section.label),
              ),
            ),
          ),
      ],
    );
  }
}

/// Mobile navigation drawer listing all 5 PhishGuard sections.
class PhishGuardNavDrawer extends StatelessWidget {
  const PhishGuardNavDrawer({
    super.key,
    required this.activeSection,
    required this.onSelectSection,
  });

  final PhishGuardSection activeSection;
  final ValueChanged<PhishGuardSection> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Drawer(
      backgroundColor: PhishGuardColors.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 4, 4, 16),
                child: PhishGuardLogo(showSubtitle: true),
              ),
              const Divider(),
              const SizedBox(height: 12),
              for (final section in PhishGuardSection.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: ListTile(
                    key: ValueKey('drawer_item_${section.name}'),
                    selected: section == activeSection,
                    selectedTileColor: PhishGuardColors.primarySoft,
                    selectedColor: PhishGuardColors.primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(PhishGuardRadii.md),
                    ),
                    leading: Icon(section.icon, size: 20),
                    title: Text(
                      section.label,
                      style: textTheme.titleSmall?.copyWith(
                        color: section == activeSection
                            ? PhishGuardColors.primaryDark
                            : PhishGuardColors.navy,
                      ),
                    ),
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectSection(section);
                    },
                  ),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PhishGuardColors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(PhishGuardRadii.md),
                ),
                child: Text(
                  'Yugmora Hackathon 2026 · PS5\n'
                  'Phase 1 UI foundation. Scam detection workflows (n8n) '
                  'and Gnani AI voice are pending.',
                  style: textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
