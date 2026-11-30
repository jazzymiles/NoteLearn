import 'package:flutter/material.dart';

import '../app_preferences.dart';
import 'theme_presets.dart';

ThemeData studioTheme(AppThemeVariant variant) {
  final brightness = variant == AppThemeVariant.coral
      ? Brightness.light
      : Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppPalette.accentStrong,
        brightness: brightness,
      ).copyWith(
        primary: AppPalette.ink,
        onPrimary: AppPalette.background,
        secondary: AppPalette.accentStrong,
        onSecondary: AppPalette.background,
        surface: AppPalette.surface,
        onSurface: AppPalette.ink,
        onSurfaceVariant: AppPalette.muted,
        outline: AppPalette.border,
        outlineVariant: AppPalette.border,
        error: AppPalette.warning,
      );
  const fallbackFamilies = ['Apple Symbols', '.AppleSystemUIFont'];
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: 'Avenir Next',
    fontFamilyFallback: fallbackFamilies,
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppPalette.background,
    canvasColor: AppPalette.surface,
    dividerColor: AppPalette.border,
    textTheme: base.textTheme
        .copyWith(
          headlineMedium: const TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.9,
            height: 1.2,
          ),
          headlineSmall: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.6,
            height: 1.25,
          ),
          titleLarge: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.4,
          ),
          titleMedium: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          titleSmall: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          bodyLarge: const TextStyle(fontSize: 14, height: 1.5),
          bodyMedium: const TextStyle(fontSize: 13, height: 1.5),
          bodySmall: const TextStyle(fontSize: 11, height: 1.45),
          labelLarge: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          labelMedium: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          labelSmall: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        )
        .apply(
          bodyColor: AppPalette.ink,
          displayColor: AppPalette.ink,
          fontFamily: 'Avenir Next',
          fontFamilyFallback: fallbackFamilies,
        ),
    dividerTheme: DividerThemeData(
      color: AppPalette.border,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        backgroundColor: AppPalette.ink,
        foregroundColor: AppPalette.background,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppPalette.ink,
        side: BorderSide(color: AppPalette.border),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppPalette.muted,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppPalette.muted,
        iconSize: 19,
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppPalette.ink,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: TextStyle(fontSize: 12, color: AppPalette.background),
      waitDuration: const Duration(milliseconds: 450),
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: AppPalette.accentStrong,
      inactiveTrackColor: AppPalette.border,
      thumbColor: AppPalette.accentStrong,
      overlayColor: AppPalette.accentSoft,
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppPalette.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppPalette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppPalette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppPalette.accentStrong),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppPalette.ink,
      contentTextStyle: TextStyle(color: AppPalette.background),
    ),
  );
}

class AppPalette {
  static AppThemePalette get _palette => paletteForTheme(appThemeVariant.value);
  static Color get background => _palette.background;
  static Color get surface => _palette.card;
  static Color get sidebar => _palette.sidebar;
  static Color get statusBar => _palette.statusBar;
  static Color get border => _palette.border;
  static Color get muted => _palette.muted;
  static Color get accentSoft => _palette.accentSoft;
  static Color get sunrise => _palette.sunrise;
  static Color get coral => _palette.coral;
  static Color get deepCoral => _palette.deepCoral;
  static Color get orange => _palette.orange;
  static Color get rose => _palette.rose;
  static Color get cream => _palette.cream;
  static Color get highlight => _palette.highlight;
  static Color get accentStrong => _palette.accentStrong;
  static Color get ink => _palette.ink;
  static Color get notationInk => _palette.notationInk;
  static Color get practiceSurface => _palette.practiceSurface;
  static Color get paperControl => _palette.paperControl;
  static Color get settingsSurface => _palette.settingsSurface;
  static Color get glass => _palette.glass;
  static Color get overlay => _palette.overlay;
  static Color get card => _palette.card;
  static Color get staffSurface => _palette.staffSurface;
  static Color get warning => _palette.warning;
  static Color get success => _palette.success;
  static Color get shadow => _palette.shadow;
  static Color get scaleHighlight => _palette.scaleHighlight;
  static Color get scaleHighlightDark => _palette.scaleHighlightDark;
  static Color get keybed => _palette.keybed;
  static Color get whiteKey => _palette.whiteKey;
  static Color get whiteKeyBottom => _palette.whiteKeyBottom;
  static Color get whiteKeyHover => _palette.whiteKeyHover;
  static Color get blackKey => _palette.blackKey;
  static Color get blackKeyBottom => _palette.blackKeyBottom;
  static Color get blackKeyHover => _palette.blackKeyHover;
  static Color get whiteKeyInk => _palette.whiteKeyInk;
  static Color get blackKeyInk => _palette.blackKeyInk;
}
