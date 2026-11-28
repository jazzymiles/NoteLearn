part of '../main.dart';

/// Musical labels that combine translated messages with domain values.
/// Interface language is independent of the user's chosen note notation.
extension AppStringsMusic on AppStrings {
  String clefLabel(ClefType clef) => switch (clef) {
    ClefType.treble => clefTreble,
    ClefType.bass => clefBass,
    ClefType.alto => clefAlto,
    ClefType.tenor => clefTenor,
  };

  String clefDescription(ClefType clef) => switch (clef) {
    ClefType.treble => clefTrebleDescription,
    ClefType.bass => clefBassDescription,
    ClefType.alto => clefAltoDescription,
    ClefType.tenor => clefTenorDescription,
  };

  String validationModeLabel(NoteValidationMode mode) => switch (mode) {
    NoteValidationMode.anyOctave => validationAnyOctave,
    NoteValidationMode.exact => validationExact,
    NoteValidationMode.calibratedRange => validationKeyRange,
  };

  String validationModeDescription(NoteValidationMode mode) => switch (mode) {
    NoteValidationMode.anyOctave => validationAnyOctaveHint,
    NoteValidationMode.exact => validationExactHint,
    NoteValidationMode.calibratedRange => validationKeyRangeHint,
  };

  String themeLabel(AppThemeVariant theme) => switch (theme) {
    AppThemeVariant.coral => themePaper,
    AppThemeVariant.navy => themeNight,
    AppThemeVariant.darkRose => themeRose,
    AppThemeVariant.monochrome => themeGraphite,
  };

  String keyLabelModeLabel(PianoKeyLabelMode mode) => switch (mode) {
    PianoKeyLabelMode.all => keyLabelsAll,
    PianoKeyLabelMode.cOnly => keyLabelsCOnly,
    PianoKeyLabelMode.none => keyLabelsHide,
  };

  String notationLabel(NotationSystem notation) => switch (notation) {
    NotationSystem.english => notationEnglish,
    NotationSystem.german => notationGerman,
    NotationSystem.solfege => notationSolfege,
    NotationSystem.russian => notationRussian,
    NotationSystem.numeric => notationNumeric,
  };

  String advanceDelayLabel(int milliseconds) => milliseconds == 0
      ? immediately
      : delaySeconds(
          NumberFormat('0.##', localeName).format(milliseconds / 1000),
        );

  String keyName(int fifths) => majorKey(majorTonic(fifths));

  String relativeMinorName(int fifths) => minorKey(minorTonic(fifths));

  String majorTonic(int fifths) =>
      _localizedTonic(keySignatureDefinition(fifths).label.split(' ').first);

  String minorTonic(int fifths) {
    final tonic = _localizedTonic(
      keySignatureDefinition(fifths).relativeMinor.split(' ').first,
    );
    return localeName == 'de' ? tonic.toLowerCase() : tonic;
  }

  String _localizedTonic(String tonic) {
    if (localeName == 'de') {
      // German B means B-flat; B-natural is H. E-flat and A-flat are Es/As.
      const german = {
        'C♭': 'Ces',
        'G♭': 'Ges',
        'D♭': 'Des',
        'A♭': 'As',
        'E♭': 'Es',
        'B♭': 'B',
        'B': 'H',
        'F♯': 'Fis',
        'C♯': 'Cis',
        'G♯': 'Gis',
        'D♯': 'Dis',
        'A♯': 'Ais',
      };
      return german[tonic] ?? tonic;
    }
    final names = switch (localeName) {
      'ru' => const ['До', 'Ре', 'Ми', 'Фа', 'Соль', 'Ля', 'Си'],
      'fr' => const ['Do', 'Ré', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
      'es' || 'it' => const ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'],
      _ => const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
    };
    final index = 'CDEFGAB'.indexOf(tonic[0]);
    return '${names[index]}${tonic.substring(1)}';
  }
}
