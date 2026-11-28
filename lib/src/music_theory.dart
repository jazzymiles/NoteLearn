import 'dart:math';

enum NoteLetter { c, d, e, f, g, a, b }

extension NoteLetterX on NoteLetter {
  int get baseSemitone => switch (this) {
    NoteLetter.c => 0,
    NoteLetter.d => 2,
    NoteLetter.e => 4,
    NoteLetter.f => 5,
    NoteLetter.g => 7,
    NoteLetter.a => 9,
    NoteLetter.b => 11,
  };
}

enum ClefType { treble, bass, alto, tenor }

extension ClefTypeX on ClefType {
  String get label => switch (this) {
    ClefType.treble => 'Treble',
    ClefType.bass => 'Bass',
    ClefType.alto => 'Alto',
    ClefType.tenor => 'Tenor',
  };

  int get bottomLineDiatonic => switch (this) {
    ClefType.treble => 30,
    ClefType.bass => 18,
    ClefType.alto => 24,
    ClefType.tenor => 22,
  };

  List<int> get sharpPositions => switch (this) {
    ClefType.treble => const [8, 5, 9, 6, 3, 7, 4],
    ClefType.bass => const [6, 3, 7, 4, 1, 5, 2],
    ClefType.alto => const [7, 4, 8, 5, 2, 6, 3],
    ClefType.tenor => const [2, 6, 3, 7, 4, 8, 5],
  };

  List<int> get flatPositions => switch (this) {
    ClefType.treble => const [4, 7, 3, 6, 2, 5, 1],
    ClefType.bass => const [2, 5, 1, 4, 0, 3, -1],
    ClefType.alto => const [3, 6, 2, 5, 1, 4, 0],
    ClefType.tenor => const [5, 8, 4, 7, 3, 6, 2],
  };

  int get glyphAnchorPosition => switch (this) {
    ClefType.treble => 2,
    ClefType.bass => 6,
    ClefType.alto => 4,
    ClefType.tenor => 6,
  };
}

enum NotationSystem { english, german, solfege, russian, numeric }

extension NotationSystemX on NotationSystem {
  String get label => switch (this) {
    NotationSystem.english => 'C D E F G A B',
    NotationSystem.german => 'C D E F G A H',
    NotationSystem.solfege => 'Do Re Mi Fa Sol La Si',
    NotationSystem.russian => 'Do Re Mi (RU)',
    NotationSystem.numeric => '1 2 3 4 5 6 7',
  };

  String get preview => switch (this) {
    NotationSystem.english => 'C4, F♯4, B♭3',
    NotationSystem.german => 'C4, Fis4, B3 / H3',
    NotationSystem.solfege => 'Do4, Fa♯4, Si♭3',
    NotationSystem.russian => 'До4, Фа♯4, Си♭3',
    NotationSystem.numeric => '1, 4♯, 7♭',
  };

  String labelForLetter(NoteLetter letter, {int accidental = 0}) {
    final base = switch (this) {
      NotationSystem.english => const {
        NoteLetter.c: 'C',
        NoteLetter.d: 'D',
        NoteLetter.e: 'E',
        NoteLetter.f: 'F',
        NoteLetter.g: 'G',
        NoteLetter.a: 'A',
        NoteLetter.b: 'B',
      }[letter]!,
      NotationSystem.german => _germanName(letter, accidental),
      NotationSystem.solfege => const {
        NoteLetter.c: 'Do',
        NoteLetter.d: 'Re',
        NoteLetter.e: 'Mi',
        NoteLetter.f: 'Fa',
        NoteLetter.g: 'Sol',
        NoteLetter.a: 'La',
        NoteLetter.b: 'Si',
      }[letter]!,
      NotationSystem.russian => const {
        NoteLetter.c: 'До',
        NoteLetter.d: 'Ре',
        NoteLetter.e: 'Ми',
        NoteLetter.f: 'Фа',
        NoteLetter.g: 'Соль',
        NoteLetter.a: 'Ля',
        NoteLetter.b: 'Си',
      }[letter]!,
      NotationSystem.numeric => const {
        NoteLetter.c: '1',
        NoteLetter.d: '2',
        NoteLetter.e: '3',
        NoteLetter.f: '4',
        NoteLetter.g: '5',
        NoteLetter.a: '6',
        NoteLetter.b: '7',
      }[letter]!,
    };

    if (this == NotationSystem.german) {
      return base;
    }

    return '$base${accidentalSymbol(accidental)}';
  }
}

String _germanName(NoteLetter letter, int accidental) {
  if (letter == NoteLetter.b && accidental == -1) {
    return 'B';
  }

  final base = switch (letter) {
    NoteLetter.c => 'C',
    NoteLetter.d => 'D',
    NoteLetter.e => 'E',
    NoteLetter.f => 'F',
    NoteLetter.g => 'G',
    NoteLetter.a => 'A',
    NoteLetter.b => 'H',
  };

  if (accidental == 1) {
    return '${base}is';
  }

  if (accidental == -1) {
    return switch (letter) {
      NoteLetter.e => 'Es',
      NoteLetter.a => 'As',
      _ => '${base}es',
    };
  }

  return base;
}

class Pitch {
  const Pitch({
    required this.letter,
    required this.octave,
    this.accidental = 0,
  });

  final NoteLetter letter;
  final int octave;
  final int accidental;

  int get naturalMidiNumber => (octave + 1) * 12 + letter.baseSemitone;

  int get midiNumber => naturalMidiNumber + accidental;

  int get diatonicIndex => (octave * 7) + letter.index;

  int get pitchClass => (midiNumber % 12 + 12) % 12;

  String displayName(NotationSystem notation) {
    final base = notation.labelForLetter(letter, accidental: accidental);
    return '$base$octave';
  }

  @override
  bool operator ==(Object other) {
    return other is Pitch &&
        other.letter == letter &&
        other.octave == octave &&
        other.accidental == accidental;
  }

  @override
  int get hashCode => Object.hash(letter, octave, accidental);
}

Pitch? pitchFromMidiNumber(int midiNote) {
  if (midiNote < 0 || midiNote > 127) {
    return null;
  }
  final octave = (midiNote ~/ 12) - 1;
  final pitchClass = midiNote % 12;
  // Prefer natural notes before looking for an enharmonic sharp spelling.
  for (final accidental in [0, 1]) {
    for (final letter in NoteLetter.values) {
      if (letter.baseSemitone + accidental == pitchClass) {
        return Pitch(letter: letter, octave: octave, accidental: accidental);
      }
    }
  }
  return null;
}

Pitch? pitchFromMidiNumberInKey(int midiNote, int keySignature) {
  final natural = pitchFromMidiNumber(midiNote);
  if (natural == null) return null;

  // Prefer the spelling of a scale degree, including B-sharp and C-flat
  // whose written octave differs from the physical key's octave.
  for (
    var octave = natural.octave - 1;
    octave <= natural.octave + 1;
    octave++
  ) {
    for (final letter in NoteLetter.values) {
      final pitch = Pitch(
        letter: letter,
        octave: octave,
        accidental: accidentalForLetter(keySignature, letter),
      );
      if (pitch.midiNumber == midiNote) return pitch;
    }
  }

  // A chromatic note outside the scale follows the key's accidental direction.
  if (keySignature < 0 && natural.accidental != 0) {
    final nextNatural = pitchFromMidiNumber(midiNote + 1)!;
    return Pitch(
      letter: nextNatural.letter,
      octave: nextNatural.octave,
      accidental: -1,
    );
  }
  return natural;
}

Pitch? pitchForMidiNoteNearTarget(
  int midiNote,
  Pitch target, {
  int keySignature = 0,
}) {
  final pitchClass = (midiNote % 12 + 12) % 12;
  if (pitchClass == target.pitchClass) {
    return target;
  }

  final octaveBase = target.midiNumber - target.pitchClass;
  final candidates = [
    octaveBase + pitchClass - 12,
    octaveBase + pitchClass,
    octaveBase + pitchClass + 12,
  ];
  candidates.sort(
    (left, right) => (left - target.midiNumber).abs().compareTo(
      (right - target.midiNumber).abs(),
    ),
  );
  return pitchFromMidiNumberInKey(candidates.first, keySignature);
}

class QuizNote {
  const QuizNote({
    required this.pitch,
    required this.staffPosition,
    required this.clef,
    required this.keySignature,
  });

  final Pitch pitch;
  final int staffPosition;
  final ClefType clef;
  final int keySignature;
}

enum ExercisePreset { firstNotes, treble, bass }

class QuizSettings {
  QuizSettings({
    ClefType clef = ClefType.treble,
    int keySignature = 0,
    Iterable<ClefType>? clefs,
    Iterable<int>? keySignatures,
    required this.notation,
    required this.lowerStaffRange,
    required this.upperStaffRange,
    required this.advanceDelayMs,
    this.autoAdvance = true,
    ExercisePreset? preset,
  }) : clefs = _selection(clefs ?? [clef]),
       keySignatures = _selection(keySignatures ?? [keySignature]),
       _preset = preset {
    if (this.keySignatures.any((key) => key < -7 || key > 7)) {
      throw ArgumentError('Key signatures must be between -7 and 7.');
    }
  }

  static List<T> _selection<T>(Iterable<T> values) {
    final unique = values.toSet();
    if (unique.isEmpty) throw ArgumentError('Select at least one option.');
    return List<T>.unmodifiable(unique);
  }

  static const lowerStaffRangeOptions = [-3, -2, -1, 0];
  static const upperStaffRangeOptions = [0, 1, 2, 3];

  final List<ClefType> clefs;
  final List<int> keySignatures;
  // Single-option access remains useful for previews and legacy preferences.
  ClefType get clef => clefs.first;
  int get keySignature => keySignatures.first;
  final NotationSystem notation;
  final int lowerStaffRange;
  final int upperStaffRange;
  final int advanceDelayMs;
  final bool autoAdvance;
  final ExercisePreset? _preset;

  // Old or partially written preferences must retain their selected clefs,
  // keys and range instead of having a stale preset silently replace them.
  ExercisePreset? get preset {
    final selectedPreset = _preset;
    if (selectedPreset == null) return null;
    final expectedClef = selectedPreset == ExercisePreset.bass
        ? ClefType.bass
        : ClefType.treble;
    return clefs.length == 1 &&
            clef == expectedClef &&
            keySignatures.length == 1 &&
            keySignature == 0 &&
            lowerStaffRange == 0 &&
            upperStaffRange == 0
        ? selectedPreset
        : null;
  }

  int get minStaffPosition => lowerStaffRange * 2;
  int get maxStaffPosition =>
      preset == ExercisePreset.firstNotes ? 4 : 8 + (upperStaffRange * 2);

  factory QuizSettings.initial() => QuizSettings(
    clef: ClefType.treble,
    keySignature: 0,
    notation: NotationSystem.russian,
    lowerStaffRange: -2,
    upperStaffRange: 2,
    advanceDelayMs: 1000,
  );

  KeySignatureDefinition get definition => keySignatureDefinition(keySignature);

  QuizSettings withPreset(ExercisePreset preset) => QuizSettings(
    clef: preset == ExercisePreset.bass ? ClefType.bass : ClefType.treble,
    keySignature: 0,
    notation: notation,
    lowerStaffRange: 0,
    upperStaffRange: 0,
    advanceDelayMs: advanceDelayMs,
    autoAdvance: autoAdvance,
    preset: preset,
  );

  QuizSettings copyWith({
    ClefType? clef,
    int? keySignature,
    Iterable<ClefType>? clefs,
    Iterable<int>? keySignatures,
    NotationSystem? notation,
    int? lowerStaffRange,
    int? upperStaffRange,
    int? advanceDelayMs,
    bool? autoAdvance,
  }) {
    final customExercise =
        clef != null ||
        clefs != null ||
        keySignature != null ||
        keySignatures != null ||
        lowerStaffRange != null ||
        upperStaffRange != null;
    return QuizSettings(
      clefs: clefs ?? (clef == null ? this.clefs : [clef]),
      keySignatures:
          keySignatures ??
          (keySignature == null ? this.keySignatures : [keySignature]),
      notation: notation ?? this.notation,
      lowerStaffRange: lowerStaffRange ?? this.lowerStaffRange,
      upperStaffRange: upperStaffRange ?? this.upperStaffRange,
      advanceDelayMs: advanceDelayMs ?? this.advanceDelayMs,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      preset: customExercise ? null : preset,
    );
  }
}

QuizNote? generateRandomQuizNote(
  QuizSettings settings,
  Random random, {
  int? minMidiNote,
  int? maxMidiNote,
}) {
  final minPosition = settings.minStaffPosition;
  final maxPosition = settings.maxStaffPosition;
  final combinations = <(ClefType, int, List<int>)>[];
  for (final clef in settings.clefs) {
    for (final key in settings.keySignatures) {
      final positions = <int>[];
      for (var position = minPosition; position <= maxPosition; position++) {
        final midi = _pitchForStaffPosition(clef, key, position).midiNumber;
        if ((minMidiNote == null || midi >= minMidiNote) &&
            (maxMidiNote == null || midi <= maxMidiNote)) {
          positions.add(position);
        }
      }
      if (positions.isNotEmpty) combinations.add((clef, key, positions));
    }
  }
  if (combinations.isEmpty) return null;
  // Give each playable clef/key combination equal weight, then choose a note.
  final (clef, key, positions) =
      combinations[random.nextInt(combinations.length)];
  final staffPosition = positions[random.nextInt(positions.length)];
  final pitch = _pitchForStaffPosition(clef, key, staffPosition);

  return QuizNote(
    pitch: pitch,
    staffPosition: staffPosition,
    clef: clef,
    keySignature: key,
  );
}

Pitch _pitchForStaffPosition(
  ClefType clef,
  int keySignature,
  int staffPosition,
) {
  final diatonic = clef.bottomLineDiatonic + staffPosition;
  return pitchFromDiatonicIndex(
    diatonic,
    accidental: accidentalForLetter(
      keySignature,
      diatonicLetterFromIndex(diatonic),
    ),
  );
}

int staffPositionForPitch(Pitch pitch, ClefType clef) {
  return pitch.diatonicIndex - clef.bottomLineDiatonic;
}

Pitch pitchFromDiatonicIndex(int diatonicIndex, {int accidental = 0}) {
  final letter = diatonicLetterFromIndex(diatonicIndex);
  // Remove the nonnegative letter remainder before integer division, so
  // octave -1 is preserved instead of being truncated toward octave zero.
  final octave = (diatonicIndex - letter.index) ~/ 7;
  return Pitch(letter: letter, octave: octave, accidental: accidental);
}

NoteLetter diatonicLetterFromIndex(int diatonicIndex) {
  final safeIndex = diatonicIndex % 7;
  return NoteLetter.values[safeIndex];
}

const List<NoteLetter> _sharpOrder = [
  NoteLetter.f,
  NoteLetter.c,
  NoteLetter.g,
  NoteLetter.d,
  NoteLetter.a,
  NoteLetter.e,
  NoteLetter.b,
];

const List<NoteLetter> _flatOrder = [
  NoteLetter.b,
  NoteLetter.e,
  NoteLetter.a,
  NoteLetter.d,
  NoteLetter.g,
  NoteLetter.c,
  NoteLetter.f,
];

int accidentalForLetter(int keySignature, NoteLetter letter) {
  if (keySignature > 0) {
    return _sharpOrder.take(keySignature).contains(letter) ? 1 : 0;
  }

  if (keySignature < 0) {
    return _flatOrder.take(keySignature.abs()).contains(letter) ? -1 : 0;
  }

  return 0;
}

Set<int> scalePitchClassesForKeySignature(int keySignature) {
  return {
    for (final letter in NoteLetter.values)
      Pitch(
        letter: letter,
        octave: 4,
        accidental: accidentalForLetter(keySignature, letter),
      ).pitchClass,
  };
}

String? writtenAccidental(Pitch pitch, int keySignature) {
  if (pitch.accidental == accidentalForLetter(keySignature, pitch.letter)) {
    return null;
  }
  return pitch.accidental == 0 ? '♮' : accidentalSymbol(pitch.accidental);
}

String accidentalSymbol(int accidental) => switch (accidental) {
  1 => '♯',
  -1 => '♭',
  _ => '',
};

class KeySignatureDefinition {
  const KeySignatureDefinition({
    required this.accidentals,
    required this.label,
    required this.relativeMinor,
  });

  final int accidentals;
  final String label;
  final String relativeMinor;
}

const keySignatureDefinitions = [
  KeySignatureDefinition(
    accidentals: -7,
    label: 'C♭ major',
    relativeMinor: 'A♭ minor · 7♭',
  ),
  KeySignatureDefinition(
    accidentals: -6,
    label: 'G♭ major',
    relativeMinor: 'E♭ minor · 6♭',
  ),
  KeySignatureDefinition(
    accidentals: -5,
    label: 'D♭ major',
    relativeMinor: 'B♭ minor · 5♭',
  ),
  KeySignatureDefinition(
    accidentals: -4,
    label: 'A♭ major',
    relativeMinor: 'F minor · 4♭',
  ),
  KeySignatureDefinition(
    accidentals: -3,
    label: 'E♭ major',
    relativeMinor: 'C minor · 3♭',
  ),
  KeySignatureDefinition(
    accidentals: -2,
    label: 'B♭ major',
    relativeMinor: 'G minor · 2♭',
  ),
  KeySignatureDefinition(
    accidentals: -1,
    label: 'F major',
    relativeMinor: 'D minor · 1♭',
  ),
  KeySignatureDefinition(
    accidentals: 0,
    label: 'C major',
    relativeMinor: 'A minor · 0',
  ),
  KeySignatureDefinition(
    accidentals: 1,
    label: 'G major',
    relativeMinor: 'E minor · 1♯',
  ),
  KeySignatureDefinition(
    accidentals: 2,
    label: 'D major',
    relativeMinor: 'B minor · 2♯',
  ),
  KeySignatureDefinition(
    accidentals: 3,
    label: 'A major',
    relativeMinor: 'F♯ minor · 3♯',
  ),
  KeySignatureDefinition(
    accidentals: 4,
    label: 'E major',
    relativeMinor: 'C♯ minor · 4♯',
  ),
  KeySignatureDefinition(
    accidentals: 5,
    label: 'B major',
    relativeMinor: 'G♯ minor · 5♯',
  ),
  KeySignatureDefinition(
    accidentals: 6,
    label: 'F♯ major',
    relativeMinor: 'D♯ minor · 6♯',
  ),
  KeySignatureDefinition(
    accidentals: 7,
    label: 'C♯ major',
    relativeMinor: 'A♯ minor · 7♯',
  ),
];

KeySignatureDefinition keySignatureDefinition(int accidentals) {
  return keySignatureDefinitions.firstWhere(
    (definition) => definition.accidentals == accidentals,
    orElse: () => keySignatureDefinitions[7],
  );
}
