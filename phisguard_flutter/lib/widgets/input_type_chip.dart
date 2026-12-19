// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/input_type.dart';
import '../theme/phishguard_theme.dart';

/// Displays the active input channel with quick Change and Remove actions.
class InputTypeChip extends StatelessWidget {
  const InputTypeChip({
    super.key,
    required this.inputType,
    required this.onChangeRequested,
    required this.onRemoveRequested,
    this.loadedSampleTitle,
  });

  final SubmissionInputType inputType;
  final VoidCallback onChangeRequested;
  final VoidCallback onRemoveRequested;
  final String? loadedSampleTitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      label: 'Selected input type: ${inputType.label}',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: PhishGuardColors.primarySoft,
                  borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                  border: Border.all(color: PhishGuardColors.primaryBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      inputType.icon,
                      size: 16,
                      color: PhishGuardColors.primaryDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      inputType.label,
                      style: textTheme.labelMedium?.copyWith(
                        color: PhishGuardColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              if (inputType.plannedBadge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PhishGuardColors.infoBg,
                    borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                    border: Border.all(color: PhishGuardColors.infoBorder),
                  ),
                  child: Text(
                    inputType.plannedBadge!,
                    style: textTheme.labelSmall?.copyWith(
                      color: PhishGuardColors.infoText,
                    ),
                  ),
                ),
              if (loadedSampleTitle != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: PhishGuardColors.warningBg,
                    borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                    border: Border.all(color: PhishGuardColors.warningBorder),
                  ),
                  child: Text(
                    'SYNTHETIC SAMPLE',
                    style: textTheme.labelSmall?.copyWith(
                      color: PhishGuardColors.warningText,
                    ),
                  ),
                ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextButton.icon(
                key: const ValueKey('change_input_type_button'),
                onPressed: onChangeRequested,
                icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                label: const Text('Change'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  textStyle: textTheme.labelMedium,
                ),
              ),
              const SizedBox(width: 2),
              IconButton(
                key: const ValueKey('remove_input_type_button'),
                tooltip: 'Remove ${inputType.label} input',
                onPressed: onRemoveRequested,
                icon: const Icon(Icons.close_rounded, size: 18),
                color: PhishGuardColors.textMuted,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
