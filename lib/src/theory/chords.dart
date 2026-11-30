import 'key_signature.dart';
import 'pitch.dart';

enum ChordCategory { triads, sevenths, ninths }

enum ChordQuality {
  major,
  minor,
  diminished,
  augmented,
  sus2,
  sus4,
  sixth,
  minor6,
  dominant7,
  major7,
  minor7,
  halfDiminished7,
  diminished7,
  minorMajor7,
  augmented7,
  add9,
  dominant9,
  major9,
  minor9,
}

extension ChordQualityX on ChordQuality {
  ChordCategory get category => switch (this) {
    ChordQuality.major ||
    ChordQuality.minor ||
    ChordQuality.diminished ||
    ChordQuality.augmented ||
    ChordQuality.sus2 ||
    ChordQuality.sus4 => ChordCategory.triads,
    ChordQuality.sixth ||
    ChordQuality.minor6 ||
    ChordQuality.dominant7 ||
    ChordQuality.major7 ||
    ChordQuality.minor7 ||
    ChordQuality.halfDiminished7 ||
    ChordQuality.diminished7 ||
    ChordQuality.minorMajor7 ||
    ChordQuality.augmented7 => ChordCategory.sevenths,
    ChordQuality.add9 ||
    ChordQuality.dominant9 ||
    ChordQuality.major9 ||
    ChordQuality.minor9 => ChordCategory.ninths,
  };

  int get noteCount => structure.length;

  bool get isSeventh => noteCount == 4 && category == ChordCategory.sevenths;

  /// Whether this quality does not exist strictly inside a natural major scale
  /// and needs one harmonic-minor / altered accidental in key-only mode.
  bool get needsHarmonicAccidentalInMajor => switch (this) {
    ChordQuality.augmented ||
    ChordQuality.diminished7 ||
    ChordQuality.minorMajor7 ||
    ChordQuality.augmented7 => true,
    _ => false,
  };

  List<(int diatonicSteps, int semitones)> get structure => switch (this) {
    ChordQuality.major => const [(0, 0), (2, 4), (4, 7)],
    ChordQuality.minor => const [(0, 0), (2, 3), (4, 7)],
    ChordQuality.diminished => const [(0, 0), (2, 3), (4, 6)],
    ChordQuality.augmented => const [(0, 0), (2, 4), (4, 8)],
    ChordQuality.sus2 => const [(0, 0), (1, 2), (4, 7)],
    ChordQuality.sus4 => const [(0, 0), (3, 5), (4, 7)],
    ChordQuality.sixth => const [(0, 0), (2, 4), (4, 7), (5, 9)],
    ChordQuality.minor6 => const [(0, 0), (2, 3), (4, 7), (5, 9)],
    ChordQuality.dominant7 => const [(0, 0), (2, 4), (4, 7), (6, 10)],
    ChordQuality.major7 => const [(0, 0), (2, 4), (4, 7), (6, 11)],
    ChordQuality.minor7 => const [(0, 0), (2, 3), (4, 7), (6, 10)],
    ChordQuality.halfDiminished7 => const [(0, 0), (2, 3), (4, 6), (6, 10)],
    ChordQuality.diminished7 => const [(0, 0), (2, 3), (4, 6), (6, 9)],
    ChordQuality.minorMajor7 => const [(0, 0), (2, 3), (4, 7), (6, 11)],
    ChordQuality.augmented7 => const [(0, 0), (2, 4), (4, 8), (6, 10)],
    ChordQuality.add9 => const [(0, 0), (2, 4), (4, 7), (8, 14)],
    ChordQuality.dominant9 => const [(0, 0), (2, 4), (4, 7), (6, 10), (8, 14)],
    ChordQuality.major9 => const [(0, 0), (2, 4), (4, 7), (6, 11), (8, 14)],
    ChordQuality.minor9 => const [(0, 0), (2, 3), (4, 7), (6, 10), (8, 14)],
  };

  Set<int> get pitchClassOffsets => {
    for (final (_, semitones) in structure) semitones % 12,
  };

  String get symbolSuffix => switch (this) {
    ChordQuality.major => '',
    ChordQuality.minor => 'm',
    ChordQuality.diminished => 'dim',
    ChordQuality.augmented => 'aug',
    ChordQuality.sus2 => 'sus2',
    ChordQuality.sus4 => 'sus4',
    ChordQuality.sixth => '6',
    ChordQuality.minor6 => 'm6',
    ChordQuality.dominant7 => '7',
    ChordQuality.major7 => 'maj7',
    ChordQuality.minor7 => 'm7',
    ChordQuality.halfDiminished7 => 'm7♭5',
    ChordQuality.diminished7 => 'dim7',
    ChordQuality.minorMajor7 => 'm(maj7)',
    ChordQuality.augmented7 => '7♯5',
    ChordQuality.add9 => 'add9',
    ChordQuality.dominant9 => '9',
    ChordQuality.major9 => 'maj9',
    ChordQuality.minor9 => 'm9',
  };
}

enum ChordInversion { root, first, second, third }

enum ChordVoicingMode { anyInversion, slashBass }

class QuizChord {
  const QuizChord({
    required this.root,
    required this.quality,
    required this.inversion,
    required this.notes,
    required this.clef,
    required this.keySignature,
  });

  final Pitch root;
  final ChordQuality quality;
  final ChordInversion inversion;
  final List<QuizNote> notes;
  final ClefType clef;
  final int keySignature;

  Pitch get bassPitch => notes.first.pitch;

  Set<int> get midiNumbers => {for (final note in notes) note.pitch.midiNumber};

  Set<int> get pitchClasses => {
    for (final note in notes) note.pitch.pitchClass,
  };

  String symbol(NotationSystem notation, {bool includeSlashBass = true}) {
    final symbolNotation = notation == NotationSystem.german
        ? NotationSystem.german
        : NotationSystem.english;
    final rootText = symbolNotation.labelForLetter(
      root.letter,
      accidental: root.accidental,
    );
    final base = '$rootText${quality.symbolSuffix}';
    if (!includeSlashBass || inversion == ChordInversion.root) {
      return base;
    }
    final bassText = symbolNotation.labelForLetter(
      bassPitch.letter,
      accidental: bassPitch.accidental,
    );
    return '$base/$bassText';
  }

  String notesSummary(NotationSystem notation) =>
      notes.map((note) => note.pitch.displayName(notation)).join(' – ');

  /// Spells [midiNote] using the chord's own tertian spelling when its pitch
  /// class belongs to the chord, falling back to the active key signature.
  Pitch? spellMidiNote(int midiNote) {
    if (midiNote < 0 || midiNote > 127) return null;
    final pc = midiPitchClass(midiNote);
    for (final chordNote in notes) {
      final target = chordNote.pitch;
      if (target.pitchClass == pc) {
        final octave =
            (midiNote - target.letter.baseSemitone - target.accidental) ~/ 12 -
            1;
        return Pitch(
          letter: target.letter,
          octave: octave,
          accidental: target.accidental,
        );
      }
    }
    return pitchFromMidiNumberInKey(midiNote, keySignature);
  }
}

QuizChord? buildChordVoicing({
  required Pitch root,
  required ChordQuality quality,
  required ChordInversion inversion,
  required ClefType clef,
  required int keySignature,
}) {
  final rawPitches = <Pitch>[];
  for (final (diatonicOffset, semitones) in quality.structure) {
    final targetMidi = root.midiNumber + semitones;
    var targetDiatonic = root.diatonicIndex + diatonicOffset;
    var natural = pitchFromDiatonicIndex(targetDiatonic);
    var neededAccidental = targetMidi - natural.naturalMidiNumber;
    // Enharmonic practical spelling for dim7 when diminished 7th would be bb.
    if (neededAccidental == -2 &&
        quality == ChordQuality.diminished7 &&
        diatonicOffset == 6) {
      targetDiatonic = root.diatonicIndex + 5;
      natural = pitchFromDiatonicIndex(targetDiatonic);
      neededAccidental = targetMidi - natural.naturalMidiNumber;
    }
    if (neededAccidental < -1 || neededAccidental > 1) {
      return null;
    }
    rawPitches.add(
      Pitch(
        letter: natural.letter,
        octave: natural.octave,
        accidental: neededAccidental,
      ),
    );
  }

  final shiftCount = switch (inversion) {
    ChordInversion.root => 0,
    ChordInversion.first => 1,
    ChordInversion.second => 2,
    ChordInversion.third => 3,
  };
  if (shiftCount >= rawPitches.length) {
    return null;
  }

  final bass = rawPitches[shiftCount];
  final voicedPitches = <Pitch>[];
  for (var i = 0; i < rawPitches.length; i++) {
    if (i == shiftCount) {
      voicedPitches.add(bass);
      continue;
    }
    var p = rawPitches[i];
    while (p.midiNumber <= bass.midiNumber) {
      p = Pitch(
        letter: p.letter,
        octave: p.octave + 1,
        accidental: p.accidental,
      );
    }
    voicedPitches.add(p);
  }
  voicedPitches.sort((a, b) => a.midiNumber.compareTo(b.midiNumber));

  final (clefMin, clefMax) = staffPositionBoundsForClef(clef);
  final quizNotes = <QuizNote>[];
  for (final pitch in voicedPitches) {
    if (pitch.midiNumber < 21 || pitch.midiNumber > 108) {
      return null;
    }
    final staffPos = staffPositionForPitch(pitch, clef);
    if (staffPos < clefMin || staffPos > clefMax) {
      return null;
    }
    quizNotes.add(
      QuizNote(
        pitch: pitch,
        staffPosition: staffPos,
        clef: clef,
        keySignature: keySignature,
      ),
    );
  }

  return QuizChord(
    root: root,
    quality: quality,
    inversion: inversion,
    notes: List<QuizNote>.unmodifiable(quizNotes),
    clef: clef,
    keySignature: keySignature,
  );
}
