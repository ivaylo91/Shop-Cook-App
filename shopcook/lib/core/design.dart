import 'package:flutter/material.dart';

import '../features/shopping/product_category.dart';

/// Shared spacing, typography, and colors for the ShopCook interface.
abstract final class Insets {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;

  /// Between [lg] and [xl], for the recipe page's wider margins.
  static const lg2 = 20.0;
}

abstract final class Radii {
  static const chip = 12.0;
  static const card = 24.0;

  /// The one banner at the top of a screen, a touch rounder than a card.
  static const hero = 28.0;
  static const pill = 999.0;

  static const sm = 8.0;
  static const md = 12.0;

  /// The top corners of a sheet laid over a picture.
  static const sheet = 28.0;
}

/// One vocabulary for movement, so a check-off on one screen feels like a
/// check-off on another.
///
/// [fast] is for state that should feel instant (a tick, a tint change),
/// [base] for anything that moves or resizes, and [slow] for a deliberate
/// moment the user is meant to notice.
abstract final class Motion {
  /// Press feedback, and anything seen tens of times a day.
  static const fast = Duration(milliseconds: 140);

  /// The default for interface motion. Nothing routine runs longer.
  static const base = Duration(milliseconds: 220);

  /// A bottom sheet coming up. Longer than [base] because it travels
  /// further, and its curve spends most of that settling.
  static const sheet = Duration(milliseconds: 300);

  /// Only for the rare moment: a celebration, a chart drawing itself.
  static const slow = Duration(milliseconds: 440);

  /// A strong ease-out — cubic-bezier(0.23, 1, 0.32, 1) — for everything
  /// that enters, leaves or answers a touch. It moves most in its first
  /// frames, which is when the user is watching. There is deliberately no
  /// ease-in: starting slowly delays exactly that moment.
  static const enter = Curves.easeOutQuint;

  /// The iOS-style drawer curve — cubic-bezier(0.32, 0.72, 0, 1) — for
  /// sheets: off quickly, then a long settle, as if pulled up by hand.
  static const drawer = Cubic(0.32, 0.72, 0, 1);

  /// Slight overshoot, for the one thing per screen worth celebrating.
  static const emphasis = Curves.easeOutBack;

  /// How far apart neighbours start when several things enter together.
  static const stagger = Duration(milliseconds: 40);
}

extension MotionContext on BuildContext {
  /// Whether the phone is set to remove animations. Movement and scaling
  /// are dropped then; fades stay, since they explain a change without
  /// moving anything.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

abstract final class AppText {
  static const display = TextStyle(
    fontFamily: 'Literata',
    fontSize: 34,
    fontWeight: FontWeight.w600,
    height: 40 / 34,
    letterSpacing: -1,
  );
  static final displayMedium = display.copyWith(
    fontSize: 28,
    height: 34 / 28,
    letterSpacing: -0.5,
  );
  static final displaySmall = display.copyWith(
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: -0.2,
  );
  static const title = TextStyle(
    fontFamily: 'Onest',
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
  );
  static const body = TextStyle(
    fontFamily: 'Onest',
    fontSize: 15,
    height: 22 / 15,
  );
  static const bodyLarge = TextStyle(
    fontFamily: 'Onest',
    fontSize: 17,
    height: 24 / 17,
  );
  static const caption = TextStyle(
    fontFamily: 'Onest',
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
  );
  static const overline = TextStyle(
    fontFamily: 'Onest',
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.8,
  );

  /// A page title below the display sizes, in the heading face.
  static const titleLarge = TextStyle(
    fontFamily: 'Literata',
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 28 / 22,
    letterSpacing: -0.2,
  );
  static const headline = title;
  static const bodyStrong = TextStyle(
    fontFamily: 'Onest',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 24 / 16,
  );
  static const label = TextStyle(
    fontFamily: 'Onest',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );
  static const number = TextStyle(
    fontFamily: 'Onest',
    fontSize: 44,
    height: 48 / 44,
    fontWeight: FontWeight.w600,
    letterSpacing: -1.5,
  );
}

/// The colour roles the app is built from, in one resolvable set.
///
/// Text colours are opaque rather than alpha-blended onto the ground. An
/// alpha value looks right on exactly one surface and drifts everywhere
/// else, and it cannot be checked for contrast without knowing what sits
/// behind it; these are picked to clear 4.5:1 on their own surface in both
/// modes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  /// Which mode this set belongs to. Aisle hues and shadows resolve from it.
  final Brightness brightness;

  /// 60% — the neutral ground everything sits on.
  final Color surface;
  final Color card;

  /// A recessed fill, for wells, skeletons and unfilled progress tracks.
  final Color sunken;

  /// 30% — text, at three levels of emphasis rather than three colours.
  final Color ink;
  final Color inkMuted;
  final Color inkFaint;

  /// 10% — the accent, kept for actions, checks and progress.
  final Color accent;
  final Color onAccent;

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
    surface: Color(0xFFF8F4EC),
    card: Color(0xFFFFFFFF),
    sunken: Color(0xFFEFE8DA),
    ink: Color(0xFF1A1D17),
    inkMuted: Color(0xFF55594E),
    inkFaint: Color(0xFF686B5F),
    accent: Color(0xFF1F6A45),
    onAccent: Color(0xFFFFFFFF),
    divider: Color(0xFFE6DECF),
  );

  static const dark = AppPalette(
    brightness: Brightness.dark,
    surface: Color(0xFF121410),
    card: Color(0xFF1B1E19),
    sunken: Color(0xFF252922),
    ink: Color(0xFFF1EEE6),
    inkMuted: Color(0xFFB9BBAF),
    inkFaint: Color(0xFF8F9386),
    accent: Color(0xFF6BCB98),
    onAccent: Color(0xFF0B2417),
    divider: Color(0xFF30352D),
  );

  bool get isDark => brightness == Brightness.dark;

  Color get lineStrong =>
      isDark ? const Color(0xFF454B41) : const Color(0xFFCFC5B2);
  Color get inverse =>
      isDark ? const Color(0xFFEDE8DC) : const Color(0xFF1C2B22);
  Color get onInverse => isDark ? surface : Colors.white;
  Color get hero => isDark ? const Color(0xFF1F3B2C) : inverse;
  Color get onHero => isDark ? ink : Colors.white;
  Color get accentSoft => isDark ? hero : const Color(0xFFDCEDE2);
  Color get onAccentSoft =>
      isDark ? const Color(0xFFA6E3C1) : const Color(0xFF17573A);
  Color get saffron => const Color(0xFFF3B23C);
  Color get onSaffron => const Color(0xFF2A1E05);
  Color get saffronSoft =>
      isDark ? const Color(0xFF3E3215) : const Color(0xFFFCEBC6);
  Color get onSaffronSoft =>
      isDark ? const Color(0xFFF6CF7F) : const Color(0xFF5A3E06);
  Color get danger =>
      isDark ? const Color(0xFFF08A72) : const Color(0xFFC8422A);
  Color get dangerSoft =>
      isDark ? const Color(0xFF43231C) : const Color(0xFFFBE1DA);
  Color get onDanger => isDark ? const Color(0xFF43231C) : Colors.white;
  Color get tomato => danger;
  Color get accentPressed => onAccentSoft;
  List<BoxShadow> get cardShadow => shadow(ink, opacity: 0.06);
  Color get heroInk => onAccentSoft;
  Color get floating => card;
  Color get glass => card;
  Color get glassEdge => divider;

  Color aisleTile(ProductCategory category) =>
      (isDark ? _aisleTilesDark : _aisleTilesLight)[category]!;

  /// One hue per aisle, so sections are recognisable at a glance while
  /// scanning. Used only as a tinted chip and icon, never as a large fill —
  /// nine saturated blocks would wreck the 60/30/10 balance.
  Color aisle(ProductCategory category) =>
      (isDark ? _aislesDark : _aislesLight)[category]!;

  /// A tint laid over the plain surface, as a solid colour.
  ///
  /// For a tinted fill that sits on a screen's backdrop: a see-through tint
  /// would let the backdrop's pattern show under whatever is written on it.
  Color wash(Color tint, double alpha) =>
      Color.alphaBlend(tint.withValues(alpha: alpha), surface);

  /// Soft, tinted shadow. Never pure grey on a coloured ground — and never
  /// tinted at all in dark mode, where a coloured shadow reads as a glow.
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
      // Brightness has no midpoint; snap it so aisle hues and shadows never
      // resolve from a half-blended mode.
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
  ProductCategory.produce: Color(0xFF3E8B3A),
  ProductCategory.bakery: Color(0xFFA86A1F),
  ProductCategory.meatAndFish: Color(0xFFB8423C),
  ProductCategory.dairyAndEggs: Color(0xFF2F6DAE),
  ProductCategory.frozen: Color(0xFF20829A),
  ProductCategory.pantry: Color(0xFF86602C),
  ProductCategory.drinks: Color(0xFF7150A8),
  ProductCategory.household: Color(0xFF3F7A79),
  ProductCategory.other: Color(0xFF55594E),
};

const Map<ProductCategory, Color> _aislesDark = {
  ProductCategory.produce: Color(0xFF8BCB72),
  ProductCategory.bakery: Color(0xFFE0AE6A),
  ProductCategory.meatAndFish: Color(0xFFEC8F88),
  ProductCategory.dairyAndEggs: Color(0xFF86B4E6),
  ProductCategory.frozen: Color(0xFF72C6D8),
  ProductCategory.pantry: Color(0xFFCDA676),
  ProductCategory.drinks: Color(0xFFB79BE2),
  ProductCategory.household: Color(0xFF89C2C1),
  ProductCategory.other: Color(0xFFB9BBAF),
};

const Map<ProductCategory, Color> _aisleTilesLight = {
  ProductCategory.produce: Color(0xFFE3F1DC),
  ProductCategory.bakery: Color(0xFFF7E8D2),
  ProductCategory.meatAndFish: Color(0xFFFBE2E0),
  ProductCategory.dairyAndEggs: Color(0xFFE1ECF8),
  ProductCategory.frozen: Color(0xFFDBF0F4),
  ProductCategory.pantry: Color(0xFFF3E7D5),
  ProductCategory.drinks: Color(0xFFECE4F7),
  ProductCategory.household: Color(0xFFDDEFEE),
  ProductCategory.other: Color(0xFFEFE8DA),
};

const Map<ProductCategory, Color> _aisleTilesDark = {
  ProductCategory.produce: Color(0xFF22301E),
  ProductCategory.bakery: Color(0xFF33291C),
  ProductCategory.meatAndFish: Color(0xFF3A2321),
  ProductCategory.dairyAndEggs: Color(0xFF1E2A38),
  ProductCategory.frozen: Color(0xFF1B3036),
  ProductCategory.pantry: Color(0xFF30281D),
  ProductCategory.drinks: Color(0xFF2C2438),
  ProductCategory.household: Color(0xFF1F3131),
  ProductCategory.other: Color(0xFF252922),
};

extension AppPaletteContext on BuildContext {
  /// The palette for the current theme. Falls back to [AppPalette.light]
  /// only if a widget is built outside the app's theme, as in a bare test.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
