import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../design.dart';
import 'press_scale.dart';

/// A round 48dp button matching Figma `Icon Button` (node `3:89`):
/// pure white circle with 1px subtle border (or custom translucent fill on dark
/// hero headers).
class RoundIconButton extends StatelessWidget {
  final FaIconData? icon;
  final IconData? materialIcon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  const RoundIconButton({
    super.key,
    this.icon,
    this.materialIcon,
    required this.tooltip,
    required this.onPressed,
    this.size = 48,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  }) : assert(icon != null || materialIcon != null);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = backgroundColor ?? palette.card;
    final fg = foregroundColor ?? palette.ink;
    final border = borderColor ?? (backgroundColor == null ? palette.divider : null);

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: PressScale(
          child: Material(
            color: bg,
            shape: CircleBorder(
              side: border != null ? BorderSide(color: border) : BorderSide.none,
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: size,
                height: size,
                child: Center(
                  child: materialIcon != null
                      ? Icon(materialIcon, size: 22, color: fg)
                      : FaIcon(icon!, size: 18, color: fg),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top header for a primary tab or pushed page.
class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> leading;
  final List<Widget> trailing;

  /// Shows a back button first when the page was pushed.
  final bool back;

  /// Large left-aligned Display header (28px Bold + optional subtitle above),
  /// matching Figma's top-level tabs (Lists, Plan, Recipes).
  final bool large;

  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading = const [],
    this.trailing = const [],
    this.back = false,
    this.large = false,
  });

  @override
  Size get preferredSize => Size.fromHeight(large ? 76 : 68);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (large) {
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.lg,
            Insets.sm,
            Insets.lg,
            Insets.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.label.copyWith(color: palette.inkMuted),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.display.copyWith(color: palette.ink),
                    ),
                  ],
                ),
              ),
              for (final (i, b) in trailing.indexed) ...[
                SizedBox(width: i == 0 ? Insets.md : Insets.md),
                b,
              ],
            ],
          ),
        ),
      );
    }

    final start = [
      if (back)
        RoundIconButton(
          materialIcon: Icons.arrow_back_rounded,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
        ),
      ...leading,
    ];
    final sides = start.length > trailing.length
        ? start.length
        : trailing.length;
    final sideWidth = sides * 48.0 + (sides > 1 ? (sides - 1) * Insets.sm : 0);

    Widget side(List<Widget> buttons, MainAxisAlignment align) => SizedBox(
      width: sideWidth,
      child: Row(
        mainAxisAlignment: align,
        children: [
          for (final (i, b) in buttons.indexed) ...[
            if (i > 0) const SizedBox(width: Insets.sm),
            b,
          ],
        ],
      ),
    );

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Insets.lg,
          Insets.md,
          Insets.lg,
          Insets.xs,
        ),
        child: Row(
          children: [
            side(start, MainAxisAlignment.start),
            const SizedBox(width: Insets.sm),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.headline.copyWith(color: palette.ink),
              ),
            ),
            const SizedBox(width: Insets.sm),
            side(trailing, MainAxisAlignment.end),
          ],
        ),
      ),
    );
  }
}
