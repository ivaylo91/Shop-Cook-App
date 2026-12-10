import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/design.dart';
import '../../core/ui/illustration.dart';

/// A recipe's picture, or a quiet placeholder when there is none or it fails
/// to load.
///
/// Shared by the meal screen and the library so a recipe looks the same
/// wherever it appears.
class RecipeThumbnail extends StatelessWidget {
  final String url;
  final bool isVideo;
  final double width;
  final double height;
  final double radius;
  final Art? fallbackArt;
  final Color? fallbackColor;

  const RecipeThumbnail({
    super.key,
    required this.url,
    required this.isVideo,
    this.width = 96,
    this.height = 72,
    this.radius = Radii.chip,
    this.fallbackArt,
    this.fallbackColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final fallback = Container(
      width: width,
      height: height,
      color: fallbackColor ?? palette.sunken,
      // FaIcon has no box of its own; without this it sits in the corner.
      alignment: Alignment.center,
      child: fallbackArt != null
          ? Illustration(fallbackArt!, size: height - 20)
          : FaIcon(
              isVideo ? FontAwesomeIcons.play : FontAwesomeIcons.fileLines,
              size: 18,
              color: palette.inkFaint,
            ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url.isEmpty
          ? fallback
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            ),
    );
  }
}
