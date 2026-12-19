// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/phishguard_theme.dart';

/// Accessible security and privacy advisory banner displayed below the composer.
class PrivacyWarningBanner extends StatelessWidget {
  const PrivacyWarningBanner({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label:
          'Privacy and security reminder. Do not share passwords, OTPs, banking '
          'PINs, or government ID numbers. PhishGuard never opens suspicious links '
          'automatically and does not log raw message content in the frontend.',
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 14 : 18,
          vertical: compact ? 12 : 14,
        ),
        decoration: BoxDecoration(
          color: PhishGuardColors.warningBg,
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          border: Border.all(color: PhishGuardColors.warningBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.privacy_tip_outlined,
                color: PhishGuardColors.warningIcon,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Privacy & security reminder',
                    style: textTheme.titleSmall?.copyWith(
                      color: PhishGuardColors.warningText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Never paste passwords, OTP codes, banking PINs, card numbers, '
                    'or private ID numbers. Suspicious URLs are never opened or '
                    'fetched automatically. Phase 1 keeps drafts strictly in '
                    'local memory for preview.',
                    style: textTheme.bodySmall?.copyWith(
                      color: PhishGuardColors.warningText,
                      height: 1.48,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
