import 'package:flutter/material.dart';

import '../../core/design.dart';

/// A recipe's picture, or a warm Figma gradient tile with a clean icon when
/// there is no image or it fails to load.
class RecipeThumbnail extends StatelessWidget {
  final String url;
  final bool isVideo;
  final double width;
  final double height;
  final double radius;

  /// Optional stable seed so each recipe gets a consistent warm fallback hue.
  final String? seed;

  const RecipeThumbnail({
    super.key,
    required this.url,
    required this.isVideo,
    this.width = 88,
    this.height = 88,
    this.radius = 14,
    this.seed,
  });

  static const _gradients = [
    [Color(0xFFED9E61), Color(0xFFC75938)], // Terracotta
    [Color(0xFFFCCC66), Color(0xFFE58C33)], // Warm amber
    [Color(0xFFBFD98C), Color(0xFF73A659)], // Fresh herb
  ];

  static const _icons = [
    Icons.restaurant_rounded,
    Icons.local_fire_department_outlined,
    Icons.restaurant_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final hash = (seed ?? url).hashCode.abs();
    final idx = hash % _gradients.length;
    final colors = _gradients[idx];
    final iconSize = (width < height ? width : height) * 0.38;

    final fallback = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        _icons[idx],
        size: iconSize.clamp(18.0, 48.0),
        color: Colors.white.withValues(alpha: 0.92),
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
