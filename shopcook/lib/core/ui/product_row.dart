import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design.dart';
import 'illustration.dart';

/// One checkable item: a circle check, name, optional meta line, optional
/// quantity pill, and trailing action.
///
/// Matches the Figma `Product Row` component (node `3:49`):
/// 64px min-height, 26px circle checkbox, 16px Medium name (strikethrough +
/// tertiary colour when checked), 12px secondary meta line, pill badge for
/// quantity (`brand/primary-soft` unchecked, `surface/muted` checked), and a
/// trailing action slot.
class ProductRow extends StatelessWidget {
  final String name;

  /// Secondary line under the name (e.g. "За: Шницели с кайма" or notes).
  final String? details;

  /// Optional quantity badge shown as a pill before [trailing] (e.g. "1 кг").
  final String? quantityBadge;
  final bool checked;
  final ValueChanged<bool> onToggle;
  final Widget? trailing;
  final VoidCallback? onLongPress;

  /// Optional aisle illustration for legacy callers.
  final Art? art;

  const ProductRow({
    super.key,
    required this.name,
    required this.checked,
    required this.onToggle,
    this.details,
    this.quantityBadge,
    this.trailing,
    this.onLongPress,
    this.art,
  });

  /// Divider indent matching Figma `pl-[54px]` (16px padding + 26px circle + 12px gap).
  static const defaultIndent = 54.0;

  /// Where a card's separators start under rows with a picture.
  static const artIndent = 104.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final detail = details?.trim() ?? '';
    final qty = quantityBadge?.trim() ?? '';

    return MergeSemantics(
      child: Semantics(
        checked: checked,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onToggle(!checked);
          },
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Insets.lg,
                Insets.md,
                trailing != null ? Insets.xs : Insets.lg,
                Insets.md,
              ),
              child: Row(
                children: [
                  CheckDot(checked: checked, compact: true),
                  const SizedBox(width: Insets.md),
                  if (art != null) ...[
                    AnimatedOpacity(
                      opacity: checked ? 0.45 : 1,
                      duration: Motion.fast,
                      curve: Motion.enter,
                      child: Illustration(art!, size: 36),
                    ),
                    const SizedBox(width: Insets.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: Motion.fast,
                          curve: Motion.enter,
                          style: AppText.bodyStrong.copyWith(
                            fontFamily: 'Manrope',
                            color: checked ? palette.inkFaint : palette.ink,
                            decoration: checked
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: palette.inkFaint,
                          ),
                          child: Text(name, maxLines: 2),
                        ),
                        if (detail.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                              color: checked
                                  ? palette.inkFaint
                                  : palette.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (qty.isNotEmpty) ...[
                    const SizedBox(width: Insets.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Insets.md,
                        vertical: Insets.xs,
                      ),
                      decoration: BoxDecoration(
                        color: checked ? palette.sunken : palette.accentSoft,
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                      child: Text(
                        qty,
                        style: AppText.label.copyWith(
                          color: checked
                              ? palette.inkFaint
                              : palette.accentPressed,
                        ),
                      ),
                    ),
                  ],
                  if (trailing != null) ...[
                    const SizedBox(width: Insets.xs),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A circular check indicator matching Figma (`26×26` default, or `32×32` in
/// shopping mode).
class CheckDot extends StatelessWidget {
  final bool checked;
  final double size;
  final bool compact;

  const CheckDot({
    super.key,
    required this.checked,
    this.size = 26,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final circle = AnimatedContainer(
      duration: Motion.fast,
      curve: Motion.enter,
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: checked ? palette.accent : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: checked ? palette.accent : palette.inkFaint,
          width: 2,
        ),
      ),
      child: checked
          ? Icon(
              Icons.check_rounded,
              size: size * 0.62,
              color: palette.onAccent,
            )
          : null,
    );

    if (compact) return circle;
    return SizedBox(width: 44, height: 44, child: Center(child: circle));
  }
}
