import '../theory/chords.dart';
import '../theory/key_signature.dart';
import '../theory/pitch.dart';

enum ExercisePreset { firstNotes, treble, bass }

enum ExerciseMode {
  notes,
  chordQuiz,
  chordsStaff,
  chordsSymbol,
  earNotes,
  earChords,
}

extension ExerciseModeX on ExerciseMode {
  bool get isChordMode => switch (this) {
    ExerciseMode.notes || ExerciseMode.earNotes => false,
    ExerciseMode.chordQuiz ||
    ExerciseMode.chordsStaff ||
    ExerciseMode.chordsSymbol ||
    ExerciseMode.earChords => true,
  };

  bool get isEarMode =>
      this == ExerciseMode.earNotes || this == ExerciseMode.earChords;

  bool get hidesRevealHint => this == ExerciseMode.chordQuiz || isEarMode;

  bool get hasMobileChoiceDeck =>
      this == ExerciseMode.chordQuiz || this == ExerciseMode.earChords;

  static const List<ExerciseMode> mobileValues = [
    ExerciseMode.notes,
    ExerciseMode.chordQuiz,
    ExerciseMode.chordsStaff,
    ExerciseMode.chordsSymbol,
    ExerciseMode.earNotes,
    ExerciseMode.earChords,
  ];

  static const List<ExerciseMode> desktopValues = [
    ExerciseMode.notes,
    ExerciseMode.chordQuiz,
    ExerciseMode.chordsStaff,
    ExerciseMode.chordsSymbol,
    ExerciseMode.earNotes,
    ExerciseMode.earChords,
  ];
}

enum ChordExercisePreset { diatonicTriads, triadInversions, seventhChords }

class QuizSettings {
  QuizSettings({
    ClefType clef = ClefType.treble,
    int keySignature = 0,
    Iterable<ClefType>? clefs,
    Iterable<int>? keySignatures,
    required this.notation,
    required this.advanceDelayMs,
    this.autoAdvance = true,
    this.includeAccidentals = false,
    this.exerciseMode = ExerciseMode.notes,
    Iterable<ChordQuality>? chordQualities,
    Iterable<ChordInversion>? chordInversions,
    this.chordVoicingMode = ChordVoicingMode.anyInversion,
    ExercisePreset? preset,
    ChordExercisePreset? chordPreset,
  }) : clefs = _selection(clefs ?? [clef]),
       keySignatures = _selection(keySignatures ?? [keySignature]),
       chordQualities = _selection(
         chordQualities ?? const [ChordQuality.major, ChordQuality.minor],
       ),
       chordInversions = _selection(
         chordInversions ?? const [ChordInversion.root],
       ),
       _preset = preset,
       _chordPreset = chordPreset {
    if (this.keySignatures.any((key) => key < -7 || key > 7)) {
      throw ArgumentError('Key signatures must be between -7 and 7.');
    }
  }

  static List<T> _selection<T>(Iterable<T> values) {
    final unique = values.toSet();
    if (unique.isEmpty) throw ArgumentError('Select at least one option.');
    return List<T>.unmodifiable(unique);
  }

  final List<ClefType> clefs;
  final List<int> keySignatures;
  ClefType get clef => clefs.first;
  int get keySignature => keySignatures.first;
  final NotationSystem notation;
  final int advanceDelayMs;
  final bool autoAdvance;
  final bool includeAccidentals;
  final ExerciseMode exerciseMode;
  final List<ChordQuality> chordQualities;
  final List<ChordInversion> chordInversions;
  final ChordVoicingMode chordVoicingMode;
  final ExercisePreset? _preset;
  final ChordExercisePreset? _chordPreset;

  ExercisePreset? get preset {
    final selectedPreset = _preset;
    if (selectedPreset == null ||
        includeAccidentals ||
        exerciseMode.isChordMode) {
      return null;
    }
    final expectedClef = selectedPreset == ExercisePreset.bass
        ? ClefType.bass
        : ClefType.treble;
    return clefs.length == 1 &&
            clef == expectedClef &&
            keySignatures.length == 1 &&
            keySignature == 0
        ? selectedPreset
        : null;
  }

  ChordExercisePreset? get chordPreset {
    final selected = _chordPreset;
    if (selected == null ||
        includeAccidentals ||
        !exerciseMode.isChordMode ||
        clefs.length != 1 ||
        clef != ClefType.treble ||
        keySignatures.length != 1 ||
        keySignature != 0) {
      return null;
    }
    final (expectedQualities, expectedInversions) = _chordPresetSpec(selected);
    final qSet = chordQualities.toSet();
    final iSet = chordInversions.toSet();
    return qSet.length == expectedQualities.length &&
            qSet.containsAll(expectedQualities) &&
            iSet.length == expectedInversions.length &&
            iSet.containsAll(expectedInversions)
        ? selected
        : null;
  }

  static (Set<ChordQuality>, Set<ChordInversion>) _chordPresetSpec(
    ChordExercisePreset preset,
  ) => switch (preset) {
    ChordExercisePreset.diatonicTriads => (
      const {
        ChordQuality.major,
        ChordQuality.minor,
        ChordQuality.diminished,
      },
      const {ChordInversion.root},
    ),
    ChordExercisePreset.triadInversions => (
      const {ChordQuality.major, ChordQuality.minor},
      const {
        ChordInversion.root,
        ChordInversion.first,
        ChordInversion.second,
      },
    ),
    ChordExercisePreset.seventhChords => (
      const {
        ChordQuality.dominant7,
        ChordQuality.major7,
        ChordQuality.minor7,
        ChordQuality.halfDiminished7,
      },
      const {
        ChordInversion.root,
        ChordInversion.first,
        ChordInversion.second,
        ChordInversion.third,
      },
    ),
  };

  factory QuizSettings.initial() => QuizSettings(
    clef: ClefType.treble,
    keySignature: 0,
    notation: NotationSystem.russian,
    advanceDelayMs: 1000,
  );

  KeySignatureDefinition get definition => keySignatureDefinition(keySignature);

  QuizSettings withPreset(ExercisePreset preset) => QuizSettings(
    clef: preset == ExercisePreset.bass ? ClefType.bass : ClefType.treble,
    keySignature: 0,
    notation: notation,
    advanceDelayMs: advanceDelayMs,
    autoAdvance: autoAdvance,
    includeAccidentals: false,
    exerciseMode: exerciseMode == ExerciseMode.earNotes
        ? ExerciseMode.earNotes
        : ExerciseMode.notes,
    chordQualities: chordQualities,
    chordInversions: chordInversions,
    chordVoicingMode: chordVoicingMode,
    preset: preset,
  );

  QuizSettings withChordPreset(
    ChordExercisePreset preset, {
    ExerciseMode? mode,
  }) {
    final (qualities, inversions) = _chordPresetSpec(preset);
    final nextMode =
        mode ??
        (exerciseMode.isChordMode ? exerciseMode : ExerciseMode.chordsStaff);
    return QuizSettings(
      clef: ClefType.treble,
      keySignature: 0,
      notation: notation,
      advanceDelayMs: advanceDelayMs,
      autoAdvance: autoAdvance,
      includeAccidentals: false,
      exerciseMode: nextMode,
      chordQualities: qualities,
      chordInversions: inversions,
      chordVoicingMode: inversions.length > 1
          ? ChordVoicingMode.slashBass
          : chordVoicingMode,
      chordPreset: preset,
    );
  }

  QuizSettings copyWith({
    ClefType? clef,
    int? keySignature,
    Iterable<ClefType>? clefs,
    Iterable<int>? keySignatures,
    NotationSystem? notation,
    int? advanceDelayMs,
    bool? autoAdvance,
    bool? includeAccidentals,
    ExerciseMode? exerciseMode,
    Iterable<ChordQuality>? chordQualities,
    Iterable<ChordInversion>? chordInversions,
    ChordVoicingMode? chordVoicingMode,
    bool clearPreset = false,
  }) {
    final customNoteExercise =
        clearPreset ||
        clef != null ||
        clefs != null ||
        keySignature != null ||
        keySignatures != null ||
        includeAccidentals != null ||
        (exerciseMode != null && exerciseMode != ExerciseMode.notes);
    final customChordExercise =
        clearPreset ||
        clef != null ||
        clefs != null ||
        keySignature != null ||
        keySignatures != null ||
        includeAccidentals != null ||
        chordQualities != null ||
        chordInversions != null;
    return QuizSettings(
      clefs: clefs ?? (clef == null ? this.clefs : [clef]),
      keySignatures:
          keySignatures ??
          (keySignature == null ? this.keySignatures : [keySignature]),
      notation: notation ?? this.notation,
      advanceDelayMs: advanceDelayMs ?? this.advanceDelayMs,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      includeAccidentals: includeAccidentals ?? this.includeAccidentals,
      exerciseMode: exerciseMode ?? this.exerciseMode,
      chordQualities: chordQualities ?? this.chordQualities,
      chordInversions: chordInversions ?? this.chordInversions,
      chordVoicingMode: chordVoicingMode ?? this.chordVoicingMode,
      preset: customNoteExercise ? null : preset,
      chordPreset: customChordExercise ? null : chordPreset,
    );
  }
}

int pianoOctaveForMidi(int midi) => (midi ~/ 12 - 1).clamp(0, 7);
int firstMidiOfPianoOctave(int octave) => octave == 0 ? 21 : (octave + 1) * 12;
int lastMidiOfPianoOctave(int octave) =>
    octave == 7 ? 108 : (octave + 2) * 12 - 1;

bool pianoOctavesContain(int mask, int midi) =>
    midi >= 21 && midi <= 108 && mask & (1 << pianoOctaveForMidi(midi)) != 0;

/// Returns the bitmask of piano octaves (0..7) reachable by [settings].
int availableOctavesForSettings(QuizSettings settings) {
  var mask = 0;
  for (final clef in settings.clefs) {
    final (minPos, maxPos) = staffPositionBoundsForClef(clef);
    for (final key in settings.keySignatures) {
      for (var p = minPos; p <= maxPos; p++) {
        final midi = pitchForStaffPosition(clef, key, p).midiNumber;
        if (midi >= 21 && midi <= 108) {
          mask |= 1 << pianoOctaveForMidi(midi);
        }
      }
    }
  }
  return mask;
}

/// Default octaves for [settings] (notes directly on the 5-line staff, or the
/// first five notes when [ExercisePreset.firstNotes] is active).
int defaultOctavesForSettings(QuizSettings settings) {
  final maxPosition = settings.preset == ExercisePreset.firstNotes ? 4 : 8;
  var mask = 0;
  for (final clef in settings.clefs) {
    for (final key in settings.keySignatures) {
      for (var p = 0; p <= maxPosition; p++) {
        final midi = pitchForStaffPosition(clef, key, p).midiNumber;
        if (midi >= 21 && midi <= 108) {
          mask |= 1 << pianoOctaveForMidi(midi);
        }
      }
    }
  }
  final available = availableOctavesForSettings(settings);
  final resolved = mask & available;
  return resolved != 0 ? resolved : available;
}

/// Intersects [selectedOctaveMask] with the reachable octaves for [settings],
/// falling back to [defaultOctavesForSettings] when unset or disjoint.
int resolveActiveOctaves(QuizSettings settings, int? selectedOctaveMask) {
  final available = availableOctavesForSettings(settings);
  if (selectedOctaveMask == null) {
    return defaultOctavesForSettings(settings);
  }
  final active = selectedOctaveMask & available;
  return active != 0 ? active : defaultOctavesForSettings(settings);
}
