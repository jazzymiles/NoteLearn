import 'package:intl/intl.dart' show NumberFormat;

import '../l10n/generated/app_strings.dart';
import 'app_preferences.dart';
import 'midi_bridge.dart';
import 'music_theory.dart';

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

  String exerciseModeLabel(ExerciseMode mode) => switch (mode) {
    ExerciseMode.notes => modeNotes,
    ExerciseMode.chordQuiz => modeChordQuiz,
    ExerciseMode.chordsStaff => modeChordsStaff,
    ExerciseMode.chordsSymbol => modeChordsSymbol,
    ExerciseMode.earNotes => modeEarNotes,
    ExerciseMode.earChords => modeEarChords,
  };

  String mobileExerciseModeLabel(ExerciseMode mode) => switch (mode) {
    ExerciseMode.notes => modeNotesShort,
    ExerciseMode.chordQuiz => modeChordQuiz,
    ExerciseMode.chordsStaff => modeChordsStaffShort,
    ExerciseMode.chordsSymbol => modeChordsSymbolShort,
    ExerciseMode.earNotes => modeEarNotesShort,
    ExerciseMode.earChords => modeEarChordsShort,
  };

  String chordCategoryLabel(ChordCategory category) => switch (category) {
    ChordCategory.triads => chordCategoryTriads,
    ChordCategory.sevenths => chordCategorySevenths,
    ChordCategory.ninths => chordCategoryNinths,
  };

  String chordQualityLabel(ChordQuality quality) => switch (quality) {
    ChordQuality.major => chordMajor,
    ChordQuality.minor => chordMinor,
    ChordQuality.diminished => chordDiminished,
    ChordQuality.augmented => chordAugmented,
    ChordQuality.sus2 => chordSus2,
    ChordQuality.sus4 => chordSus4,
    ChordQuality.sixth => chordSixth,
    ChordQuality.minor6 => chordMinor6,
    ChordQuality.dominant7 => chordDominant7,
    ChordQuality.major7 => chordMajor7,
    ChordQuality.minor7 => chordMinor7,
    ChordQuality.halfDiminished7 => chordHalfDiminished7,
    ChordQuality.diminished7 => chordDiminished7,
    ChordQuality.minorMajor7 => chordMinorMajor7,
    ChordQuality.augmented7 => chordAugmented7,
    ChordQuality.add9 => chordAdd9,
    ChordQuality.dominant9 => chordDominant9,
    ChordQuality.major9 => chordMajor9,
    ChordQuality.minor9 => chordMinor9,
  };

  String chordInversionLabel(ChordInversion inversion) => switch (inversion) {
    ChordInversion.root => inversionRoot,
    ChordInversion.first => inversionFirst,
    ChordInversion.second => inversionSecond,
    ChordInversion.third => inversionThird,
  };

  String activeMidiSourceLabel({
    required bool midiConnected,
    required MidiSourceInfo? selectedSource,
    required List<MidiSourceInfo> sources,
  }) {
    if (!midiConnected) return onScreenKeyboard;
    if (selectedSource != null) return selectedSource.name;
    if (sources.length == 1) return sources.first.name;
    return allMidiDevices;
  }

  String formatMidiMonitor({
    required Set<int> heldMidiNotes,
    required MidiNoteEvent? lastMidiNote,
    required int keySignature,
    required NotationSystem notation,
    QuizChord? referenceChord,
  }) {
    if (heldMidiNotes.length >= 2) {
      final sorted = heldMidiNotes.toList()..sort();
      final names = sorted
          .map(
            (m) =>
                (referenceChord?.spellMidiNote(m) ??
                        pitchFromMidiNumberInKey(m, keySignature))
                    ?.displayName(notation),
          )
          .whereType<String>()
          .join(' – ');
      final detected = detectPlayedChord(
        sorted,
        keySignature: keySignature,
        referenceChord: referenceChord,
      );
      if (detected != null) {
        return 'MIDI · ${detected.symbol(notation)} ($names)';
      }
      return 'MIDI · $names';
    }
    if (lastMidiNote != null) {
      final playedPitch = pitchFromMidiNumberInKey(
        lastMidiNote.midiNote,
        keySignature,
      );
      if (playedPitch != null) {
        return 'MIDI · ${playedPitch.displayName(notation)} · vel ${lastMidiNote.velocity}';
      }
    }
    return midiMonitorIdle;
  }

  String chordVoicingModeLabel(ChordVoicingMode mode) => switch (mode) {
    ChordVoicingMode.anyInversion => voicingAnyInversion,
    ChordVoicingMode.slashBass => voicingSlashBass,
  };

  String chordDescription(
    QuizChord chord,
    NotationSystem notation, {
    bool includeInversion = true,
  }) {
    final rootLabel = notation.labelForLetter(
      chord.root.letter,
      accidental: chord.root.accidental,
    );
    final base = '$rootLabel ${chordQualityLabel(chord.quality).toLowerCase()}';
    if (!includeInversion || chord.inversion == ChordInversion.root) {
      return base;
    }
    return '$base · ${chordInversionLabel(chord.inversion)}';
  }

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
