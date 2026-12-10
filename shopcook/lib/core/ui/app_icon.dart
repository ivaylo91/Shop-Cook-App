import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppGlyph {
  home,
  calendar,
  book,
  fridge,
  check,
  more,
  back,
  users,
  cart,
  plus,
  mic,
  scan,
  close,
  down,
  clock,
  link,
  flame,
  checklist,
  globe,
  timer,
  forward,
  search,
  play,
  bell,
  sparkles,
  chevron,
  sliders,
  chart,
  user,
  trash,
  email,
  lock,
  eye,
  eyeOff,
  alert,
}

class AppIcon extends StatelessWidget {
  final AppGlyph glyph;
  final Color? color;

  const AppIcon(this.glyph, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final name = glyph == AppGlyph.eyeOff ? 'eye_off' : glyph.name;
    final tint = color ?? IconTheme.of(context).color;
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      colorFilter: tint == null
          ? null
          : ColorFilter.mode(tint, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}
