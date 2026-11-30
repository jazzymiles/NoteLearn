import 'pitch.dart';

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

Pitch pitchForStaffPosition(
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
  final pitchClass = midiPitchClass(midiNote);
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

/// Returns the major-tonic [NoteLetter] for [fifths] (`-7..7`).
NoteLetter tonicLetterForKeySignature(int fifths) {
  final tonicName = keySignatureDefinition(fifths).label[0].toLowerCase();
  return NoteLetter.values.firstWhere(
    (letter) => letter.name == tonicName,
    orElse: () => NoteLetter.c,
  );
}
