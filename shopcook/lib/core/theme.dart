import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design.dart';
import 'ui/transitions.dart';

/// Builds the app theme for one brightness from [AppPalette].
const _field = 16.0;

ThemeData buildAppTheme(Brightness brightness) {
  final palette = brightness == Brightness.dark
      ? AppPalette.dark
      : AppPalette.light;

  final scheme =
      ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: brightness,
      ).copyWith(
        primary: palette.accent,
        onPrimary: palette.onAccent,
        error: palette.danger,
        surface: palette.surface,
        onSurface: palette.ink,
        onSurfaceVariant: palette.inkMuted,
        surfaceContainerLowest: palette.card,
        surfaceContainerLow: palette.card,
        surfaceContainer: palette.sunken,
        surfaceContainerHigh: palette.sunken,
        outlineVariant: palette.divider,
      );

  final textTheme = TextTheme(
    displaySmall: AppText.display.copyWith(color: palette.ink),
    headlineMedium: AppText.titleLarge.copyWith(color: palette.ink),
    headlineSmall: AppText.headline.copyWith(color: palette.ink),
    titleLarge: AppText.headline.copyWith(color: palette.ink),
    titleMedium: AppText.bodyStrong.copyWith(color: palette.ink),
    titleSmall: AppText.label.copyWith(
      fontWeight: FontWeight.w600,
      color: palette.ink,
    ),
    bodyLarge: AppText.bodyStrong.copyWith(color: palette.ink),
    bodyMedium: AppText.body.copyWith(color: palette.ink),
    bodySmall: AppText.caption.copyWith(color: palette.inkMuted),
    labelLarge: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w600),
    labelMedium: AppText.label.copyWith(color: palette.inkMuted),
    labelSmall: AppText.caption.copyWith(color: palette.inkFaint),
  );

  final base = ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: palette.surface,
    fontFamily: 'Manrope',
  );

  return base.copyWith(
    extensions: <ThemeExtension<dynamic>>[palette],

    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const AppPageTransitions(),
      },
    ),

    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.scrolledUnder)
            ? palette.surface
            : Colors.transparent,
      ),
      foregroundColor: palette.ink,
      systemOverlayStyle: palette.isDark
          ? SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
            )
          : SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
            ),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppText.headline.copyWith(
        fontFamily: 'Manrope',
        color: palette.ink,
      ),
      iconTheme: IconThemeData(color: palette.ink, size: 22),
      actionsIconTheme: IconThemeData(color: palette.ink, size: 22),
    ),

    cardTheme: base.cardTheme.copyWith(
      color: palette.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
      ),
    ),

    dialogTheme: base.dialogTheme.copyWith(
      backgroundColor: palette.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.hero),
      ),
      titleTextStyle: AppText.headline.copyWith(
        fontFamily: 'Manrope',
        color: palette.ink,
      ),
      contentTextStyle: AppText.body.copyWith(
        fontFamily: 'Manrope',
        color: palette.inkMuted,
      ),
    ),

    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      filled: true,
      fillColor: palette.card,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_field),
        borderSide: BorderSide(color: palette.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_field),
        borderSide: BorderSide(color: palette.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_field),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_field),
        borderSide: BorderSide(color: scheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_field),
        borderSide: BorderSide(color: scheme.error, width: 1.5),
      ),
      labelStyle: AppText.body.copyWith(color: palette.inkMuted),
      hintStyle: AppText.body.copyWith(color: palette.inkFaint),
      prefixIconColor: palette.inkMuted,
      suffixIconColor: palette.inkMuted,
    ),

    listTileTheme: ListTileThemeData(
      iconColor: palette.inkMuted,
      textColor: palette.ink,
      titleTextStyle: AppText.bodyStrong.copyWith(
        fontFamily: 'Manrope',
        color: palette.ink,
      ),
      subtitleTextStyle: AppText.caption.copyWith(
        fontFamily: 'Manrope',
        color: palette.inkMuted,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Insets.lg,
        vertical: Insets.xs,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),

    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? palette.accent
            : Colors.transparent,
      ),
      checkColor: WidgetStateProperty.all(palette.onAccent),
      side: BorderSide(color: palette.inkFaint, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      visualDensity: VisualDensity.compact,
    ),

    dividerTheme: DividerThemeData(
      color: palette.divider,
      thickness: 1,
      space: 1,
    ),

    iconTheme: IconThemeData(color: palette.inkMuted, size: 22),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
        textStyle: AppText.bodyStrong.copyWith(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.accent,
        minimumSize: const Size(0, 44),
        textStyle: AppText.label.copyWith(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.ink,
        minimumSize: const Size(0, 52),
        side: BorderSide(color: palette.divider),
        textStyle: AppText.bodyStrong.copyWith(
          fontFamily: 'Manrope',
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.pill),
        ),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: palette.inkMuted,
        minimumSize: const Size(48, 48),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: palette.accent,
      foregroundColor: palette.onAccent,
      elevation: 2,
      focusElevation: 2,
      hoverElevation: 3,
      highlightElevation: 1,
      extendedTextStyle: AppText.bodyStrong.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.isDark ? palette.sunken : palette.ink,
      contentTextStyle: AppText.label.copyWith(
        fontFamily: 'Manrope',
        color: palette.isDark ? palette.ink : palette.card,
      ),
      actionTextColor: palette.isDark ? palette.accent : const Color(0xFF7FE0B1),
      elevation: 0,
      insetPadding: const EdgeInsets.all(Insets.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
    ),

    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      dragHandleColor: palette.inkFaint,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.hero)),
      ),
    ),

    popupMenuTheme: PopupMenuThemeData(
      color: palette.card,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      textStyle: AppText.body.copyWith(
        fontFamily: 'Manrope',
        color: palette.ink,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.card),
      ),
    ),

    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: palette.accent,
      linearTrackColor: palette.sunken,
      circularTrackColor: Colors.transparent,
    ),

    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.accent,
      selectionColor: palette.accent.withValues(alpha: 0.24),
      selectionHandleColor: palette.accent,
    ),

    splashColor: palette.accent.withValues(alpha: 0.08),
    highlightColor: palette.accent.withValues(alpha: 0.05),
  );
}
