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

String accidentalSymbol(int accidental) => switch (accidental) {
  1 => '♯',
  -1 => '♭',
  _ => '',
};

/// Non-negative pitch class `0..11` for any integer MIDI note number.
int midiPitchClass(int midiNote) => (midiNote % 12 + 12) % 12;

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

  int get pitchClass => midiPitchClass(midiNumber);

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

const int minReadableStaffPosition = -6;
const int maxReadableStaffPosition = 14;

/// Staff-position range per clef, including A0–B0 in Bass clef (-13) and
/// C7–C8 in Treble clef (+26) so all 88 piano keys are reachable without
/// absurd cross-clef ledger towers.
(int, int) staffPositionBoundsForClef(ClefType clef) => switch (clef) {
  ClefType.treble => (-6, 26),
  ClefType.bass => (-13, 14),
  ClefType.alto || ClefType.tenor => (-6, 14),
};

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
