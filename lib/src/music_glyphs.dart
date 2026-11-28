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

  static String accidental(String accidental) => switch (accidental) {
    '♯' => sharp,
    '♭' => flat,
    '♮' => natural,
    _ => accidental,
  };
}
