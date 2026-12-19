// ignore: deprecated_member_use
import 'package:flutter/material.dart';
// ignore: deprecated_member_use
import 'package:flutter/services.dart';

import '../models/input_type.dart';
import '../theme/phishguard_theme.dart';

/// Accessible panel presenting all 8 PhishGuard input types.
///
/// Rendered inside a positioned popover on desktop or a modal bottom sheet
/// on mobile viewports. Supports keyboard activation and Escape dismissal.
class AttachmentMenuPanel extends StatelessWidget {
  const AttachmentMenuPanel({
    super.key,
    required this.selectedType,
    required this.onSelected,
    this.isBottomSheet = false,
  });

  final SubmissionInputType? selectedType;
  final ValueChanged<SubmissionInputType> onSelected;
  final bool isBottomSheet;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FocusScope(
      autofocus: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(context).maybePop(),
        },
        child: Container(
          constraints: BoxConstraints(
            maxWidth: isBottomSheet ? double.infinity : 460,
          ),
          padding: EdgeInsets.fromLTRB(
            isBottomSheet ? 16 : 14,
            isBottomSheet ? 10 : 14,
            isBottomSheet ? 16 : 14,
            isBottomSheet ? 24 : 14,
          ),
          decoration: BoxDecoration(
            color: PhishGuardColors.surface,
            borderRadius: isBottomSheet
                ? const BorderRadius.vertical(top: Radius.circular(24))
                : BorderRadius.circular(PhishGuardRadii.lg),
            border: isBottomSheet
                ? null
                : Border.all(color: PhishGuardColors.borderStrong),
            boxShadow: isBottomSheet
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x1F0E1F2F),
                      blurRadius: 28,
                      offset: Offset(0, 12),
                    ),
                    BoxShadow(
                      color: Color(0x0D0E1F2F),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isBottomSheet) ...[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: PhishGuardColors.borderStrong,
                      borderRadius: BorderRadius.circular(PhishGuardRadii.pill),
                    ),
                  ),
                ),
              ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Choose what to check',
                      style: textTheme.titleSmall?.copyWith(
                        color: PhishGuardColors.navy,
                      ),
                    ),
                    if (!isBottomSheet)
                      Text(
                        'Esc to close',
                        style: textTheme.labelSmall?.copyWith(
                          color: PhishGuardColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              if (isBottomSheet)
                Flexible(
                  child: SingleChildScrollView(
                    child: _buildOptionsList(context),
                  ),
                )
              else
                _buildDesktopGrid(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionsList(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final type in SubmissionInputType.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _AttachmentOptionTile(
              type: type,
              isSelected: type == selectedType,
              onTap: () => onSelected(type),
            ),
          ),
      ],
    );
  }

  Widget _buildDesktopGrid(BuildContext context) {
    const types = SubmissionInputType.values;
    final rows = <Widget>[];
    for (var i = 0; i < types.length; i += 2) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: i + 2 < types.length ? 6 : 0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _AttachmentOptionTile(
                  type: types[i],
                  isSelected: types[i] == selectedType,
                  compact: true,
                  onTap: () => onSelected(types[i]),
                ),
              ),
              const SizedBox(width: 6),
              if (i + 1 < types.length)
                Expanded(
                  child: _AttachmentOptionTile(
                    type: types[i + 1],
                    isSelected: types[i + 1] == selectedType,
                    compact: true,
                    onTap: () => onSelected(types[i + 1]),
                  ),
                )
              else
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _AttachmentOptionTile extends StatelessWidget {
  const _AttachmentOptionTile({
    required this.type,
    required this.isSelected,
    required this.onTap,
    this.compact = false,
  });

  final SubmissionInputType type;
  final bool isSelected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${type.label}. ${type.shortDescription}',
      child: Material(
        key: ValueKey('attachment_option_${type.name}'),
        color: isSelected ? PhishGuardColors.primarySoft : Colors.transparent,
        borderRadius: BorderRadius.circular(PhishGuardRadii.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PhishGuardRadii.md),
          hoverColor: PhishGuardColors.surfaceSubtle,
          focusColor: PhishGuardColors.primarySoft,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 10 : 12,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PhishGuardRadii.md),
              border: Border.all(
                color: isSelected
                    ? PhishGuardColors.primaryBorder
                    : Colors.transparent,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? PhishGuardColors.primary
                        : PhishGuardColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    type.icon,
                    size: 19,
                    color: isSelected ? Colors.white : PhishGuardColors.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              type.label,
                              style: textTheme.titleSmall?.copyWith(
                                color: isSelected
                                    ? PhishGuardColors.primaryDark
                                    : PhishGuardColors.navy,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: PhishGuardColors.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        type.shortDescription,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: compact ? 11.5 : 12.5,
                          color: PhishGuardColors.textMuted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the attachment selector as a bottom sheet on mobile or an anchored
/// accessible popover dialog on desktop viewports.
Future<SubmissionInputType?> showAttachmentMenu({
  required BuildContext context,
  required GlobalKey anchorKey,
  required SubmissionInputType? selectedType,
}) {
  final screenSize = MediaQuery.sizeOf(context);
  final isMobile = screenSize.width < PhishGuardBreakpoints.mobile;

  if (isMobile) {
    return showModalBottomSheet<SubmissionInputType>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: screenSize.height * 0.82,
            ),
            child: AttachmentMenuPanel(
              selectedType: selectedType,
              isBottomSheet: true,
              onSelected: (type) => Navigator.of(sheetContext).pop(type),
            ),
          ),
        );
      },
    );
  }

  // Compute anchor offset for a clean messaging-style upward popover on desktop.
  final anchorBox = anchorKey.currentContext?.findRenderObject() as RenderBox?;
  final anchorOffset = anchorBox?.localToGlobal(Offset.zero) ?? Offset.zero;
  final anchorSize = anchorBox?.size ?? const Size(44, 44);
  const popoverWidth = 460.0;
  const estimatedPopoverHeight = 320.0;

  var left = anchorOffset.dx;
  if (left + popoverWidth > screenSize.width - 16) {
    left = (screenSize.width - popoverWidth - 16).clamp(16, screenSize.width);
  }

  final spaceAbove = anchorOffset.dy - 16;
  final openAbove = spaceAbove >= estimatedPopoverHeight;
  final top = openAbove
      ? (anchorOffset.dy - estimatedPopoverHeight - 10).clamp(
          16.0,
          screenSize.height - estimatedPopoverHeight - 16.0,
        )
      : (anchorOffset.dy + anchorSize.height + 10).clamp(
          16.0,
          screenSize.height - 160.0,
        );

  return showGeneralDialog<SubmissionInputType>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close input type menu',
    barrierColor: Colors.black.withValues(alpha: 0.08),
    transitionDuration: const Duration(milliseconds: 160),
    pageBuilder: (dialogContext, _, _) {
      return Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            width: popoverWidth,
            child: Material(
              color: Colors.transparent,
              child: AttachmentMenuPanel(
                selectedType: selectedType,
                onSelected: (type) => Navigator.of(dialogContext).pop(type),
              ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          alignment: openAbove ? Alignment.bottomLeft : Alignment.topLeft,
          child: child,
        ),
      );
    },
  );
}
