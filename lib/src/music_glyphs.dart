import 'music_theory.dart';

/// SMuFL symbols from the bundled Bravura font. All glyph origins sit on the
/// musical anchor's alphabetic baseline; one staff space equals a quarter em.
abstract final class MusicGlyphs {
  static const fontFamily = 'Bravura';
  static const trebleClef = '\uE050';
  static const bassClef = '\uE062';
  static const cClef = '\uE05C';
  static const sharp = '\uE262';
  static const flat = '\uE260';
  static const natural = '\uE261';
  static const noteheadBlack = '\uE0A4';

  static String clef(ClefType clef) => switch (clef) {
    ClefType.treble => trebleClef,
    ClefType.bass => bassClef,
    ClefType.alto || ClefType.tenor => cClef,
  };

  /// SMuFL Bravura glyph bounding box `(left, bottom, right, top)` in staff spaces.
  static (double, double, double, double) clefBounds(ClefType clef) =>
      switch (clef) {
        ClefType.treble => (0.0, -2.632, 2.684, 4.392),
        ClefType.bass => (-0.02, -2.54, 2.736, 1.048),
        ClefType.alto || ClefType.tenor => (0.0, -2.024, 2.796, 2.024),
      };

  static String accidental(String accidental) => switch (accidental) {
    '♯' => sharp,
    '♭' => flat,
    '♮' => natural,
    _ => accidental,
  };
}
