import 'package:flutter/material.dart';

import '../../features/shopping/product_category.dart';
import '../design.dart';

/// A pastel rounded square carrying an aisle's clean line icon, matching the
/// Figma `Category Tile`, `List Detail` section badge, and `Shopping Mode`
/// aisle badge.
class AisleBadge extends StatelessWidget {
  final ProductCategory category;
  final double size;
  final double radius;
  final double iconSize;

  const AisleBadge({
    super.key,
    required this.category,
    this.size = 28,
    this.radius = Radii.sm,
    this.iconSize = 16,
  });

  /// 64×64 rounded-16 tile used in the Home screen category grid.
  const AisleBadge.tile({super.key, required this.category})
    : size = 64,
      radius = Radii.card,
      iconSize = 28;

  /// 32×32 rounded-10 badge used in Shopping Mode aisle headers.
  const AisleBadge.shop({super.key, required this.category})
    : size = 32,
      radius = 10,
      iconSize = 18;

  /// 28×28 rounded-8 badge used in List Detail aisle headers.
  const AisleBadge.compact({super.key, required this.category})
    : size = 28,
      radius = Radii.sm,
      iconSize = 16;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.aisleTile(category),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(
        _iconFor(category),
        size: iconSize,
        color: palette.isDark ? palette.aisle(category) : palette.ink,
      ),
    );
  }

  static IconData _iconFor(ProductCategory category) => switch (category) {
    ProductCategory.produce => Icons.eco_outlined,
    ProductCategory.bakery => Icons.bakery_dining_outlined,
    ProductCategory.meatAndFish => Icons.set_meal_outlined,
    ProductCategory.dairyAndEggs => Icons.local_drink_outlined,
    ProductCategory.frozen => Icons.ac_unit_rounded,
    ProductCategory.pantry => Icons.kitchen_outlined,
    ProductCategory.drinks => Icons.local_cafe_outlined,
    ProductCategory.household => Icons.water_drop_outlined,
    ProductCategory.other => Icons.shopping_basket_outlined,
  };
}
