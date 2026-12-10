import 'package:flutter/widgets.dart';

import '../design.dart';

import '../../features/shopping/product_category.dart';

/// The soft 3D food pictures the app is decorated with, bundled as WebP in
/// `assets/illustrations/` so they show offline.
///
/// One set, one style: everything was generated from the same prompt
/// recipe (clay-like, glossy, warm studio light, transparent ground), so a
/// screen mixing the hero basket with aisle pictures still reads as one
/// app. The aisle ones are 320 px and the large ones 640 px, square, with a
/// little room around the subject.
enum Art {
  basket,
  cooking,
  fridge,
  bag,
  produce,
  bakery,
  meat,
  dairy,
  frozen,
  pantry,
  drinks,
  household;

  String get _file => switch (this) {
    Art.bag => 'other',
    _ => name,
  };

  String get asset => 'assets/illustrations/$_file.webp';

  /// The picture for an aisle.
  static Art of(ProductCategory category) => switch (category) {
    ProductCategory.produce => Art.produce,
    ProductCategory.bakery => Art.bakery,
    ProductCategory.meatAndFish => Art.meat,
    ProductCategory.dairyAndEggs => Art.dairy,
    ProductCategory.frozen => Art.frozen,
    ProductCategory.pantry => Art.pantry,
    ProductCategory.drinks => Art.drinks,
    ProductCategory.household => Art.household,
    ProductCategory.other => Art.bag,
  };
}

/// Uses the artwork for the main ingredient when the dish name identifies
/// one. Cooked stews and sauces use the cooking illustration.
({Art art, Color tile}) dishArt(String title, AppPalette palette) {
  final main = title.toLowerCase().split(RegExp(r' [&+] | with | със? ')).first;
  final ProductCategory category;
  if (RegExp(r'curry|soup|stew|къри|супа|яхния').hasMatch(main)) {
    category = ProductCategory.other;
  } else if (RegExp(r'bread|cake|хляб|торта|печив').hasMatch(main)) {
    category = ProductCategory.bakery;
  } else if (RegExp(r'shakshuka|шакшука').hasMatch(main)) {
    category = ProductCategory.produce;
  } else {
    category = categorize(main);
  }
  return category == ProductCategory.other
      ? (art: Art.cooking, tile: palette.saffronSoft)
      : (art: Art.of(category), tile: palette.aisleTile(category));
}

/// One of the [Art] pictures at a square [size].
///
/// Decoded at the size it is shown, not the size it is stored, so a row of
/// small aisle pictures does not hold nine full bitmaps in memory.
class Illustration extends StatelessWidget {
  final Art art;
  final double size;

  const Illustration(this.art, {super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Image.asset(
      art.asset,
      width: size,
      height: size,
      cacheWidth: pixels,
      filterQuality: FilterQuality.medium,
      // Decorative: the text beside it already says what it shows.
      excludeFromSemantics: true,
      // A missing asset (a test without the bundle) leaves a gap, not an
      // error box.
      errorBuilder: (_, __, ___) => SizedBox.square(dimension: size),
    );
  }
}

class IllustrationTile extends StatelessWidget {
  final Art art;
  final double size;
  final double? imageSize;
  final double radius;
  final Color? color;

  const IllustrationTile(
    this.art, {
    super.key,
    required this.size,
    this.imageSize,
    this.radius = 14,
    this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color ?? context.palette.saffronSoft,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Illustration(art, size: imageSize ?? size),
  );
}
