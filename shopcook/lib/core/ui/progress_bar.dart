import 'package:flutter/material.dart';

import '../design.dart';
import '../localization.dart';

/// An animated progress track, rounded at both ends.
class AppProgressBar extends StatelessWidget {
  final int done;
  final int total;
  final double height;
  final Color? color;
  final Color? trackColor;

  const AppProgressBar({
    super.key,
    required this.done,
    required this.total,
    this.height = 6,
    this.color,
    this.trackColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = color ?? palette.accent;
    final track = trackColor ?? palette.sunken;
    final fraction = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);

    return Semantics(
      label: context.l10n.progressPickedUp(done, total),
      value: '${(fraction * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        // No begin: the first build starts at the value itself.
        tween: Tween(end: fraction),
        duration: context.reduceMotion ? Duration.zero : Motion.base,
        curve: Motion.enter,
        builder: (context, value, _) => ClipRRect(
          borderRadius: BorderRadius.circular(Radii.pill),
          child: LinearProgressIndicator(
            value: value,
            minHeight: height,
            backgroundColor: track,
            valueColor: AlwaysStoppedAnimation(tint),
          ),
        ),
      ),
    );
  }
}
