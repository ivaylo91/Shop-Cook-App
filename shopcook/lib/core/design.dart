import 'package:flutter/material.dart';

import '../features/shopping/product_category.dart';

/// Design tokens for ShopCook, derived from the Figma Foundations page.
///
/// Spacing sits on an 8-point grid (4..32), typography follows a 7-step scale
/// with line-heights divisible by 4, and colour is resolved through
/// [AppPalette] so light and dark modes share semantic roles.

abstract final class Insets {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const lg2 = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class Radii {
  static const sm = 8.0;
  static const md = 12.0;
  static const chip = 12.0;
  static const card = 16.0;

  /// The hero banner and rounded dock corners.
  static const hero = 24.0;
  static const sheet = 28.0;
  static const pill = 999.0;
}

/// One vocabulary for movement, so a check-off on one screen feels like a
/// check-off on another.
abstract final class Motion {
  /// Press feedback, and anything seen tens of times a day.
  static const fast = Duration(milliseconds: 140);

  /// The default for interface motion. Nothing routine runs longer.
  static const base = Duration(milliseconds: 220);

  /// A bottom sheet coming up.
  static const sheet = Duration(milliseconds: 300);

  /// Only for the rare moment: a celebration, a chart drawing itself.
  static const slow = Duration(milliseconds: 440);

  /// A strong ease-out — cubic-bezier(0.23, 1, 0.32, 1).
  static const enter = Curves.easeOutQuint;

  /// The iOS-style drawer curve — cubic-bezier(0.32, 0.72, 0, 1).
  static const drawer = Cubic(0.32, 0.72, 0, 1);

  /// Slight overshoot, for the one thing per screen worth celebrating.
  static const emphasis = Curves.easeOutBack;

  /// How far apart neighbours start when several things enter together.
  static const stagger = Duration(milliseconds: 40);
}

extension MotionContext on BuildContext {
  /// Whether the phone is set to remove animations.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

abstract final class AppText {
  /// Display · 28/34 Bold, tracking -0.5.
  static const display = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.5,
  );

  /// Title · 22/28 SemiBold, tracking -0.3.
  static const titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 28 / 22,
    letterSpacing: -0.3,
  );

  /// Headline · 18/24 SemiBold, tracking -0.2.
  static const headline = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
    letterSpacing: -0.2,
  );

  /// Kept for compact headings and Material list tiles.
  static const title = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  /// Body Strong · 16/24 Medium.
  static const bodyStrong = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
  );

  /// Body · 16/24 Regular.
  static const body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  /// Label · 14/20 Medium.
  static const label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  /// Caption · 12/16 Medium, tracking +0.1.
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    letterSpacing: 0.1,
  );
}

/// The colour roles the app is built from, in one resolvable set.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Brightness brightness;

  /// `surface/bg` — neutral warm-green ground.
  final Color surface;

  /// `surface/card` — elevated card surface.
  final Color card;

  /// `surface/muted` — recessed fill, progress tracks, segmented wells.
  final Color sunken;

  /// `text/primary`, `text/secondary`, `text/tertiary`.
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;

  /// `brand/primary` and `text/on-primary`.
  final Color accent;
  final Color onAccent;

  /// `border/subtle`.
  final Color divider;

  const AppPalette({
    required this.brightness,
    required this.surface,
    required this.card,
    required this.sunken,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.accent,
    required this.onAccent,
    required this.divider,
  });

  static const light = AppPalette(
    brightness: Brightness.light,
    surface: Color(0xFFF5F6F2),
    card: Color(0xFFFFFFFF),
    sunken: Color(0xFFEEF1EC),
    ink: Color(0xFF15201B),
    inkMuted: Color(0xFF56635D),
    inkFaint: Color(0xFF7F8A84),
    accent: Color(0xFF1A7A57),
    onAccent: Color(0xFFFFFFFF),
    divider: Color(0xFFE3E7E2),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    surface: Color(0xFF0F1612),
    card: Color(0xFF18211C),
    sunken: Color(0xFF1F2A23),
    ink: Color(0xFFE6EFE9),
    inkMuted: Color(0xFFA9B8AF),
    inkFaint: Color(0xFF8E9D94),
    accent: Color(0xFF5CC995),
    onAccent: Color(0xFF06241A),
    divider: Color(0xFF2A362F),
  );

  bool get isDark => brightness == Brightness.dark;

  /// `brand/primary-pressed` (#135C42 light).
  Color get accentPressed =>
      isDark ? const Color(0xFF7FE0B1) : const Color(0xFF135C42);

  /// `brand/primary-soft` (#E3F2EB light).
  Color get accentSoft =>
      isDark ? const Color(0xFF183629) : const Color(0xFFE3F2EB);

  /// `accent/tomato` (#E2553D light) — cooking accent.
  Color get tomato =>
      isDark ? const Color(0xFFF07B67) : const Color(0xFFE2553D);

  /// `accent/tomato-soft` (#FDECE8 light).
  Color get tomatoSoft =>
      isDark ? const Color(0xFF38201C) : const Color(0xFFFDECE8);

  /// `accent/amber` (#C98512 light).
  Color get amber =>
      isDark ? const Color(0xFFE5A93D) : const Color(0xFFC98512);

  /// `accent/amber-soft` (#FDF3E1 light).
  Color get amberSoft =>
      isDark ? const Color(0xFF332917) : const Color(0xFFFDF3E1);

  /// `state/danger` (#C9372A light).
  Color get danger =>
      isDark ? const Color(0xFFEB6B5E) : const Color(0xFFC9372A);

  /// Deep emerald gradient for the active list hero and shopping mode header.
  LinearGradient get heroGradient => LinearGradient(
    begin: const Alignment(-0.7, -1),
    end: const Alignment(0.7, 1),
    colors: isDark
        ? const [Color(0xFF1A6B4D), Color(0xFF104935)]
        : const [Color(0xFF1F8561), Color(0xFF125C42)],
  );

  /// Subtle solid ground matching Figma's `surface/bg` (#F5F6F2).
  LinearGradient get ground => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surface, surface],
  );

  /// Deep green for text set on soft green banners.
  Color get heroInk => isDark ? ink : accentPressed;

  /// Pastel tile behind an aisle's icon — exact Figma category tokens.
  Color aisleTile(ProductCategory category) => isDark
      ? Color.alphaBlend(aisle(category).withValues(alpha: 0.20), card)
      : _aisleTilesLight[category]!;

  /// Surface for circular action buttons and inputs.
  Color get floating => card;

  /// Crisp card surface.
  Color get glass => card;

  /// Subtle hairline edge for bordered inputs and icon buttons.
  Color get glassEdge => divider;

  /// One hue per aisle, for semantic accents.
  Color aisle(ProductCategory category) =>
      (isDark ? _aislesDark : _aislesLight)[category]!;

  /// A tint laid over the plain surface, as a solid colour.
  Color wash(Color tint, double alpha) =>
      Color.alphaBlend(tint.withValues(alpha: alpha), surface);

  /// Figma `Elevation/Card` — crisp dual-layer soft shadow.
  List<BoxShadow> get cardShadow => isDark
      ? const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x0A14211A),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
          BoxShadow(
            color: Color(0x0F14211A),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ];

  /// Figma `Elevation/Floating` — emerald shadow for Hero card & Shopping FAB.
  List<BoxShadow> get floatingShadow => isDark
      ? const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ]
      : const [
          BoxShadow(
            color: Color(0x471A7A57),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ];

  /// Soft, tinted shadow. Kept for compatibility with existing callers & tests.
  List<BoxShadow> shadow(Color tint, {double opacity = 0.10}) => [
    BoxShadow(
      color: isDark
          ? const Color(0xFF000000).withValues(alpha: opacity * 3.4)
          : tint.withValues(alpha: opacity),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  @override
  AppPalette copyWith({
    Brightness? brightness,
    Color? surface,
    Color? card,
    Color? sunken,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? accent,
    Color? onAccent,
    Color? divider,
  }) {
    return AppPalette(
      brightness: brightness ?? this.brightness,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      sunken: sunken ?? this.sunken,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      inkFaint: inkFaint ?? this.inkFaint,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      divider: divider ?? this.divider,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      sunken: Color.lerp(sunken, other.sunken, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      inkFaint: Color.lerp(inkFaint, other.inkFaint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
    );
  }
}

const Map<ProductCategory, Color> _aislesLight = {
  ProductCategory.produce: Color(0xFF3A7D2C),
  ProductCategory.bakery: Color(0xFFB07B2E),
  ProductCategory.meatAndFish: Color(0xFFC2544D),
  ProductCategory.dairyAndEggs: Color(0xFF3E7BB6),
  ProductCategory.frozen: Color(0xFF2E93A8),
  ProductCategory.pantry: Color(0xFFA36A24),
  ProductCategory.drinks: Color(0xFF9E7B1C),
  ProductCategory.household: Color(0xFF4F7A94),
  ProductCategory.other: Color(0xFF56635D),
};

/// Exact Figma category pastel tokens from 🎨 Foundations.
const Map<ProductCategory, Color> _aisleTilesLight = {
  ProductCategory.produce: Color(0xFFE6F4DD),
  ProductCategory.bakery: Color(0xFFFBEEDB),
  ProductCategory.meatAndFish: Color(0xFFFCE3E3),
  ProductCategory.dairyAndEggs: Color(0xFFE2EDFB),
  ProductCategory.frozen: Color(0xFFDFF2F7),
  ProductCategory.pantry: Color(0xFFFFF0DC),
  ProductCategory.drinks: Color(0xFFFFF5D3),
  ProductCategory.household: Color(0xFFE9EFF5),
  ProductCategory.other: Color(0xFFEEF1EC),
};

const Map<ProductCategory, Color> _aislesDark = {
  ProductCategory.produce: Color(0xFF8FC169),
  ProductCategory.bakery: Color(0xFFD6A863),
  ProductCategory.meatAndFish: Color(0xFFE08C85),
  ProductCategory.dairyAndEggs: Color(0xFF7FAEDD),
  ProductCategory.frozen: Color(0xFF6AC0D0),
  ProductCategory.pantry: Color(0xFFC2A075),
  ProductCategory.drinks: Color(0xFFD9BE6C),
  ProductCategory.household: Color(0xFF85B0C7),
  ProductCategory.other: Color(0xFF9AA1AC),
};

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
