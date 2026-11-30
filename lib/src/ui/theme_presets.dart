import 'package:flutter/material.dart';

import '../app_preferences.dart';

final ValueNotifier<AppThemeVariant> appThemeVariant = ValueNotifier(
  AppThemeVariant.coral,
);

class AppThemePalette {
  const AppThemePalette({
    required this.background,
    required this.sidebar,
    required this.statusBar,
    required this.border,
    required this.muted,
    required this.accentSoft,
    required this.sunrise,
    required this.coral,
    required this.deepCoral,
    required this.orange,
    required this.rose,
    required this.cream,
    required this.highlight,
    required this.accentStrong,
    required this.ink,
    required this.notationInk,
    required this.practiceSurface,
    required this.paperControl,
    required this.settingsSurface,
    required this.glass,
    required this.overlay,
    required this.card,
    required this.staffSurface,
    required this.warning,
    required this.success,
    required this.shadow,
    required this.scaleHighlight,
    required this.scaleHighlightDark,
    required this.keybed,
    required this.whiteKey,
    required this.whiteKeyBottom,
    required this.whiteKeyHover,
    required this.blackKey,
    required this.blackKeyBottom,
    required this.blackKeyHover,
    required this.whiteKeyInk,
    required this.blackKeyInk,
  });

  final Color background;
  final Color sidebar;
  final Color statusBar;
  final Color border;
  final Color muted;
  final Color accentSoft;
  final Color sunrise;
  final Color coral;
  final Color deepCoral;
  final Color orange;
  final Color rose;
  final Color cream;
  final Color highlight;
  final Color accentStrong;
  final Color ink;
  final Color notationInk;
  final Color practiceSurface;
  final Color paperControl;
  final Color settingsSurface;
  final Color glass;
  final Color overlay;
  final Color card;
  final Color staffSurface;
  final Color warning;
  final Color success;
  final Color shadow;
  final Color scaleHighlight;
  final Color scaleHighlightDark;
  final Color keybed;
  final Color whiteKey;
  final Color whiteKeyBottom;
  final Color whiteKeyHover;
  final Color blackKey;
  final Color blackKeyBottom;
  final Color blackKeyHover;
  final Color whiteKeyInk;
  final Color blackKeyInk;
}

AppThemePalette paletteForTheme(AppThemeVariant variant) => switch (variant) {
  AppThemeVariant.coral => _coralPalette,
  AppThemeVariant.navy => _navyPalette,
  AppThemeVariant.darkRose => _darkRosePalette,
  AppThemeVariant.monochrome => _monochromePalette,
};

const _coralPalette = AppThemePalette(
  background: Color(0xFFF8F7F3),
  sidebar: Color(0xFFEFEEE9),
  statusBar: Color(0xFFEBEAE3),
  border: Color(0xFFDDDFD6),
  muted: Color(0xFF71766F),
  accentSoft: Color(0xFFF1E0D7),
  sunrise: Color(0xFFEFEEE9),
  coral: Color(0xFFAF543E),
  deepCoral: Color(0xFF292C29),
  orange: Color(0xFFAF543E),
  rose: Color(0xFFC9826C),
  cream: Color(0xFFFCFCF8),
  highlight: Color(0xFFAF543E),
  accentStrong: Color(0xFFAF543E),
  ink: Color(0xFF292C29),
  notationInk: Color(0xFF292C29),
  practiceSurface: Color(0xFFF8F7F3),
  paperControl: Color(0xFFE5E8DF),
  settingsSurface: Color(0xFFEFEEE9),
  glass: Color(0xFFFFFEFA),
  overlay: Color(0xFFE5E8DF),
  card: Color(0xFFFFFEFA),
  staffSurface: Color(0xFFFFFEFA),
  warning: Color(0xFFA54734),
  success: Color(0xFF16A34A),
  shadow: Color(0x10292C29),
  scaleHighlight: Color(0xFF588C76),
  scaleHighlightDark: Color(0xFF38674F),
  keybed: Color(0xFFC8CBC3),
  whiteKey: Color(0xFFFCFDF9),
  whiteKeyBottom: Color(0xFFE8EAE3),
  whiteKeyHover: Color(0xFFF0E4D7),
  blackKey: Color(0xFF30342F),
  blackKeyBottom: Color(0xFF161916),
  blackKeyHover: Color(0xFF50534E),
  whiteKeyInk: Color(0xFF666D63),
  blackKeyInk: Color(0xFFBEC3B9),
);

const _navyPalette = AppThemePalette(
  background: Color(0xFF18232D),
  sidebar: Color(0xFF1C2A36),
  statusBar: Color(0xFF141F28),
  border: Color(0xFF364957),
  muted: Color(0xFFA6B6BF),
  accentSoft: Color(0xFF2E495B),
  sunrise: Color(0xFF1C2A36),
  coral: Color(0xFFA6C6DA),
  deepCoral: Color(0xFFE9EEE9),
  orange: Color(0xFFA6C6DA),
  rose: Color(0xFFC2DFEB),
  cream: Color(0xFFFCFCF8),
  highlight: Color(0xFFC2DFEB),
  accentStrong: Color(0xFFA6C6DA),
  ink: Color(0xFFE9EEE9),
  notationInk: Color(0xFFE9EEE9),
  practiceSurface: Color(0xFF18232D),
  paperControl: Color(0xFF2D424E),
  settingsSurface: Color(0xFF1C2A36),
  glass: Color(0xFF21303C),
  overlay: Color(0xFF2D424E),
  card: Color(0xFF21303C),
  staffSurface: Color(0xFF1D2B37),
  warning: Color(0xFFF1A28C),
  success: Color(0xFF30D67B),
  shadow: Color(0x20000000),
  scaleHighlight: Color(0xFFA4D2BA),
  scaleHighlightDark: Color(0xFF588C76),
  keybed: Color(0xFF121B23),
  whiteKey: Color(0xFFFCFDF9),
  whiteKeyBottom: Color(0xFFE5E7E0),
  whiteKeyHover: Color(0xFFF2F3EE),
  blackKey: Color(0xFF1B2631),
  blackKeyBottom: Color(0xFF0E151C),
  blackKeyHover: Color(0xFF2B3B4B),
  whiteKeyInk: Color(0xFF4E544D),
  blackKeyInk: Color(0xFFA1B4C2),
);

const _darkRosePalette = AppThemePalette(
  background: Color(0xFF22161D),
  sidebar: Color(0xFF2B1C25),
  statusBar: Color(0xFF1C1218),
  border: Color(0xFF4C3341),
  muted: Color(0xFFC5A4B3),
  accentSoft: Color(0xFF472A39),
  sunrise: Color(0xFF2B1C25),
  coral: Color(0xFFE598B2),
  deepCoral: Color(0xFFF5EAEF),
  orange: Color(0xFFE598B2),
  rose: Color(0xFFF0B5C9),
  cream: Color(0xFFFCFAF9),
  highlight: Color(0xFFF0B5C9),
  accentStrong: Color(0xFFE598B2),
  ink: Color(0xFFF5EAEF),
  notationInk: Color(0xFFF7EDF2),
  practiceSurface: Color(0xFF22161D),
  paperControl: Color(0xFF3C2531),
  settingsSurface: Color(0xFF2B1C25),
  glass: Color(0xFF31202A),
  overlay: Color(0xFF3C2531),
  card: Color(0xFF31202A),
  staffSurface: Color(0xFF2A1B24),
  warning: Color(0xFFF6B08E),
  success: Color(0xFF34D67F),
  shadow: Color(0x24000000),
  scaleHighlight: Color(0xFFA4D4BC),
  scaleHighlightDark: Color(0xFF588C76),
  keybed: Color(0xFF191015),
  whiteKey: Color(0xFFFCFDF9),
  whiteKeyBottom: Color(0xFFE5E7E0),
  whiteKeyHover: Color(0xFFF2F3EE),
  blackKey: Color(0xFF261820),
  blackKeyBottom: Color(0xFF140C11),
  blackKeyHover: Color(0xFF3C2733),
  whiteKeyInk: Color(0xFF4E544D),
  blackKeyInk: Color(0xFFC8ABB8),
);

const _monochromePalette = AppThemePalette(
  background: Color(0xFF1A1C1E),
  sidebar: Color(0xFF222426),
  statusBar: Color(0xFF161819),
  border: Color(0xFF3D413E),
  muted: Color(0xFFA4AAA4),
  accentSoft: Color(0xFF363C36),
  sunrise: Color(0xFF222426),
  coral: Color(0xFFEFEEE7),
  deepCoral: Color(0xFFEFEEE7),
  orange: Color(0xFFD4D8D0),
  rose: Color(0xFFB3BAB3),
  cream: Color(0xFFFCFCF8),
  highlight: Color(0xFFEFEEE7),
  accentStrong: Color(0xFFD4D8D0),
  ink: Color(0xFFEFEEE7),
  notationInk: Color(0xFFEFEEE7),
  practiceSurface: Color(0xFF1A1C1E),
  paperControl: Color(0xFF363C36),
  settingsSurface: Color(0xFF222426),
  glass: Color(0xFF242628),
  overlay: Color(0xFF363C36),
  card: Color(0xFF242628),
  staffSurface: Color(0xFF202224),
  warning: Color(0xFFF1A28C),
  success: Color(0xFF34D37B),
  shadow: Color(0x20000000),
  scaleHighlight: Color(0xFFA4D2BA),
  scaleHighlightDark: Color(0xFF588C76),
  keybed: Color(0xFF141517),
  whiteKey: Color(0xFFFCFDF9),
  whiteKeyBottom: Color(0xFFE5E7E0),
  whiteKeyHover: Color(0xFFF2F3EE),
  blackKey: Color(0xFF1F2123),
  blackKeyBottom: Color(0xFF111214),
  blackKeyHover: Color(0xFF34373A),
  whiteKeyInk: Color(0xFF4E544D),
  blackKeyInk: Color(0xFFA8AEA8),
);
