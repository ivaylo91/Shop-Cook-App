import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../design.dart';
import 'press_scale.dart';
import 'app_icon.dart';

/// A round 44 dp button floating on the ground: back, search, plan.
///
/// White and nearly opaque, so it reads as something to press rather than
/// as part of the page behind it.
class RoundIconButton extends StatelessWidget {
  final FaIconData? icon;
  final AppGlyph? glyph;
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
    this.glyph,
    this.materialIcon,
    required this.tooltip,
    required this.onPressed,
    this.size = 44,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  }) : assert(icon != null || glyph != null || materialIcon != null);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final fg = foregroundColor ?? palette.ink;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: PressScale(
          child: Material(
            color: backgroundColor ?? palette.floating,
            shape: CircleBorder(
              side: borderColor == null
                  ? BorderSide.none
                  : BorderSide(color: borderColor!),
            ),
            shadowColor: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: palette.shadow(palette.accent, opacity: 0.08),
                ),
                child: materialIcon != null
                    ? Icon(materialIcon, size: 20, color: fg)
                    : glyph == null
                    ? FaIcon(icon, size: 17, color: fg)
                    : AppIcon(glyph!, color: fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A screen title with optional back navigation, subtitle, and actions.
class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget> leading;
  final List<Widget> trailing;
  final bool back;
  final bool display;
  final AppGlyph backGlyph;

  const ScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading = const [],
    this.trailing = const [],
    this.back = false,
    this.display = false,
    this.backGlyph = AppGlyph.back,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(back ? 4 : 16, 0, 8, 0),
        child: Row(
          children: [
            if (back)
              IconButton(
                icon: AppIcon(backGlyph, color: palette.ink),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
              ),
            ...leading,
            if (back || leading.isNotEmpty) const SizedBox(width: 4),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        (display
                                ? AppText.displayMedium
                                : AppText.title.copyWith(
                                    fontSize: 22,
                                    height: 28 / 22,
                                  ))
                            .copyWith(color: palette.ink),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: palette.inkFaint),
                    ),
                ],
              ),
            ),
            ...trailing,
          ],
        ),
      ),
    );
  }
}
