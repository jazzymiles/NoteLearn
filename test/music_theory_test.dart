import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:notelearn/src/music_theory.dart';

void main() {
  test('German flats use standard names, including Es, As and B', () {
    final flats = [
      for (final letter in NoteLetter.values)
        Pitch(
          letter: letter,
          octave: 4,
          accidental: -1,
        ).displayName(NotationSystem.german),
    ];
    expect(flats, ['Ces4', 'Des4', 'Es4', 'Fes4', 'Ges4', 'As4', 'B4']);
    expect(
      const Pitch(
        letter: NoteLetter.b,
        octave: 4,
      ).displayName(NotationSystem.german),
      'H4',
    );
    expect(
      const Pitch(
        letter: NoteLetter.f,
        octave: 4,
        accidental: 1,
      ).displayName(NotationSystem.german),
      'Fis4',
    );
  });

  test(
    'mixed exercises sample every selected combination within readable staff bounds',
    () {
      final settings = QuizSettings.initial().copyWith(
        clefs: [ClefType.treble, ClefType.bass, ClefType.tenor],
        keySignatures: [-7, 0, 7],
      );
      final random = Random(42);
      final seen = <(ClefType, int)>{};
      for (var i = 0; i < 1000; i++) {
        final note = generateRandomQuizNote(settings, random)!;
        expect(settings.clefs, contains(note.clef));
        expect(settings.keySignatures, contains(note.keySignature));
        final (minPos, maxPos) = staffPositionBoundsForClef(note.clef);
        expect(note.staffPosition, inInclusiveRange(minPos, maxPos));
        expect(
          staffPositionForPitch(note.pitch, note.clef),
          note.staffPosition,
        );
        expect(
          note.pitch.accidental,
          accidentalForLetter(note.keySignature, note.pitch.letter),
        );
        seen.add((note.clef, note.keySignature));
      }
      expect(seen.length, 9);
    },
  );

  test('available and default octaves cover C7 in treble and A0 in bass', () {
    final treble = QuizSettings.initial();
    // Treble positions -6..26 span F3..C8 (octaves 3, 4, 5, 6, 7).
    expect(
      availableOctavesForSettings(treble),
      (1 << 3) | (1 << 4) | (1 << 5) | (1 << 6) | (1 << 7),
    );
    expect(defaultOctavesForSettings(treble), (1 << 4) | (1 << 5));

    final firstNotes = treble.withPreset(ExercisePreset.firstNotes);
    expect(defaultOctavesForSettings(firstNotes), 1 << 4);

    final bass = treble.withPreset(ExercisePreset.bass);
    // Bass positions -13..14 span A0..G4 (octaves 0, 1, 2, 3, 4).
    expect(
      availableOctavesForSettings(bass),
      (1 << 0) | (1 << 1) | (1 << 2) | (1 << 3) | (1 << 4),
    );
    expect(defaultOctavesForSettings(bass), (1 << 2) | (1 << 3));

    // Combined Treble + Bass covers all 8 octaves (A0..C8).
    final grand = treble.copyWith(clefs: [ClefType.treble, ClefType.bass]);
    expect(availableOctavesForSettings(grand), 0xff);

    // Disjoint octave mask falls back safely to the clef's default octaves.
    expect(resolveActiveOctaves(bass, 1 << 6), defaultOctavesForSettings(bass));
  });

  test('selected octaves constrain generated notes including C7 and A0', () {
    final treble = QuizSettings.initial();
    final random = Random(7);
    for (final octave in [3, 4, 5, 6, 7]) {
      for (var i = 0; i < 60; i++) {
        final note = generateRandomQuizNote(
          treble,
          random,
          selectedOctaveMask: 1 << octave,
        )!;
        expect(pianoOctaveForMidi(note.pitch.midiNumber), octave);
        expect(note.staffPosition, inInclusiveRange(-6, 26));
      }
    }
    final bass = treble.withPreset(ExercisePreset.bass);
    for (var i = 0; i < 30; i++) {
      final note = generateRandomQuizNote(
        bass,
        random,
        selectedOctaveMask: 1 << 0,
      )!;
      expect(note.pitch.midiNumber, inInclusiveRange(21, 23));
      expect(note.staffPosition, inInclusiveRange(-13, -11));
    }
  });

  test(
    'selection is nonempty, deduplicated and preserved by other settings',
    () {
      final settings = QuizSettings.initial().copyWith(
        clefs: [ClefType.bass, ClefType.treble, ClefType.bass],
        keySignatures: [-2, 2, -2],
      );
      final changed = settings.copyWith(
        notation: NotationSystem.german,
        advanceDelayMs: 0,
      );
      expect(changed.clefs, [ClefType.bass, ClefType.treble]);
      expect(changed.keySignatures, [-2, 2]);
      expect(() => settings.copyWith(clefs: []), throwsArgumentError);
      expect(() => settings.copyWith(keySignatures: []), throwsArgumentError);
      expect(() => settings.clefs.add(ClefType.alto), throwsUnsupportedError);
    },
  );

  test('cancelling a key-signature accidental displays a natural sign', () {
    const f = Pitch(letter: NoteLetter.f, octave: 4);
    const fSharp = Pitch(letter: NoteLetter.f, octave: 4, accidental: 1);
    const b = Pitch(letter: NoteLetter.b, octave: 4);
    expect(writtenAccidental(f, 1), '♮');
    expect(writtenAccidental(b, -1), '♮');
    expect(writtenAccidental(fSharp, 0), '♯');
    expect(writtenAccidental(fSharp, 1), isNull);
    expect(writtenAccidental(f, 0), isNull);
  });

  test('natural MIDI notes keep their natural spelling in every octave', () {
    for (var octave = -1; octave <= 9; octave++) {
      for (final letter in NoteLetter.values) {
        final pitch = Pitch(letter: letter, octave: octave);
        if (pitch.midiNumber <= 127) {
          expect(pitchFromMidiNumber(pitch.midiNumber), pitch);
        }
      }
    }
    expect(pitchFromMidiNumber(-1), isNull);
    expect(pitchFromMidiNumber(128), isNull);
  });

  test(
    'diatonic conversion preserves every MIDI octave, including minus one',
    () {
      for (var midi = 0; midi <= 127; midi++) {
        final pitch = pitchFromMidiNumber(midi)!;
        final restored = pitchFromDiatonicIndex(
          pitch.diatonicIndex,
          accidental: pitch.accidental,
        );
        expect(
          restored,
          pitch,
          reason: 'MIDI $midi changed its written octave',
        );
        expect(restored.midiNumber, midi);
      }
    },
  );

  group('MIDI spelling in the active key', () {
    test('preserves every diatonic spelling across all 15 key signatures', () {
      for (var key = -7; key <= 7; key++) {
        for (var octave = -2; octave <= 9; octave++) {
          for (final letter in NoteLetter.values) {
            final expected = Pitch(
              letter: letter,
              octave: octave,
              accidental: accidentalForLetter(key, letter),
            );
            if (expected.midiNumber < 0 || expected.midiNumber > 127) continue;
            expect(
              pitchFromMidiNumberInKey(expected.midiNumber, key),
              expected,
              reason:
                  'Key $key, ${expected.displayName(NotationSystem.english)}',
            );
          }
        }
      }
    });

    test('spells chromatic mistakes with flats in flat keys', () {
      expect(
        pitchFromMidiNumberInKey(63, -1),
        const Pitch(letter: NoteLetter.e, octave: 4, accidental: -1),
      );
      expect(
        pitchFromMidiNumberInKey(66, -1),
        const Pitch(letter: NoteLetter.g, octave: 4, accidental: -1),
      );
      expect(
        pitchFromMidiNumberInKey(63, 1),
        const Pitch(letter: NoteLetter.d, octave: 4, accidental: 1),
      );
    });

    test('preserves MIDI pitch and rejects notes outside the MIDI range', () {
      for (var key = -7; key <= 7; key++) {
        for (var midi = 0; midi <= 127; midi++) {
          expect(pitchFromMidiNumberInKey(midi, key)?.midiNumber, midi);
        }
        expect(pitchFromMidiNumberInKey(-1, key), isNull);
        expect(pitchFromMidiNumberInKey(128, key), isNull);
      }
    });
  });

  test('quiz advances after one second by default and supports zero delay', () {
    final settings = QuizSettings.initial();

    expect(settings.advanceDelayMs, 1000);
    expect(settings.copyWith(advanceDelayMs: 0).advanceDelayMs, 0);
    expect(settings.copyWith(advanceDelayMs: 2000).advanceDelayMs, 2000);
  });

  group('key signatures', () {
    test('tenor sharps place F and G within the staff in octave three', () {
      final pitches = [
        for (final position in ClefType.tenor.sharpPositions)
          pitchFromDiatonicIndex(
            ClefType.tenor.bottomLineDiatonic + position,
            accidental: 1,
          ).displayName(NotationSystem.english),
      ];
      expect(pitches, ['F♯3', 'C♯4', 'G♯3', 'D♯4', 'A♯3', 'E♯4', 'B♯3']);
    });

    test('applies sharps in the standard order', () {
      expect(accidentalForLetter(1, NoteLetter.f), 1);
      expect(accidentalForLetter(2, NoteLetter.c), 1);
      expect(accidentalForLetter(3, NoteLetter.g), 1);
      expect(accidentalForLetter(4, NoteLetter.d), 1);
      expect(accidentalForLetter(5, NoteLetter.a), 1);
      expect(accidentalForLetter(6, NoteLetter.e), 1);
      expect(accidentalForLetter(7, NoteLetter.b), 1);
      expect(accidentalForLetter(1, NoteLetter.c), 0);
    });

    test('applies flats in the standard order', () {
      expect(accidentalForLetter(-1, NoteLetter.b), -1);
      expect(accidentalForLetter(-2, NoteLetter.e), -1);
      expect(accidentalForLetter(-3, NoteLetter.a), -1);
      expect(accidentalForLetter(-4, NoteLetter.d), -1);
      expect(accidentalForLetter(-5, NoteLetter.g), -1);
      expect(accidentalForLetter(-6, NoteLetter.c), -1);
      expect(accidentalForLetter(-7, NoteLetter.f), -1);
      expect(accidentalForLetter(-1, NoteLetter.e), 0);
    });

    test('expected MIDI note follows the selected tonality', () {
      const bFlat4 = Pitch(letter: NoteLetter.b, octave: 4, accidental: -1);
      const fSharp4 = Pitch(letter: NoteLetter.f, octave: 4, accidental: 1);
      const eSharp4 = Pitch(letter: NoteLetter.e, octave: 4, accidental: 1);
      const cFlat4 = Pitch(letter: NoteLetter.c, octave: 4, accidental: -1);

      expect(bFlat4.midiNumber, 70);
      expect(fSharp4.midiNumber, 66);
      expect(eSharp4.midiNumber, 65);
      expect(cFlat4.midiNumber, 59);
    });

    test('scale preview contains the seven physical keys for a signature', () {
      expect(
        scalePitchClassesForKeySignature(0),
        equals({0, 2, 4, 5, 7, 9, 11}),
      );
      expect(
        scalePitchClassesForKeySignature(1),
        equals({0, 2, 4, 6, 7, 9, 11}),
      );
      expect(
        scalePitchClassesForKeySignature(-1),
        equals({0, 2, 4, 5, 7, 9, 10}),
      );
      expect(
        scalePitchClassesForKeySignature(7),
        equals({0, 1, 3, 5, 6, 8, 10}),
      );
      expect(
        scalePitchClassesForKeySignature(-7),
        equals({1, 3, 4, 6, 8, 10, 11}),
      );
    });
  });

  group('chromatic accidentals mode', () {
    test('generates sharps and flats in C major within active octaves', () {
      final settings = QuizSettings.initial().copyWith(
        keySignature: 0,
        includeAccidentals: true,
      );
      final random = Random(99);
      final signs = <String?>{};
      for (var i = 0; i < 400; i++) {
        final note = generateRandomQuizNote(
          settings,
          random,
          selectedOctaveMask: 1 << 4,
        )!;
        expect(note.pitch.midiNumber, inInclusiveRange(60, 71));
        expect(
          staffPositionForPitch(note.pitch, note.clef),
          note.staffPosition,
        );
        signs.add(writtenAccidental(note.pitch, note.keySignature));
      }
      expect(signs, containsAll([null, '♯', '♭']));
    });

    test(
      'generates naturals, sharps and flats in sharp and flat key signatures',
      () {
        for (final key in [1, -1, 4, -4]) {
          final settings = QuizSettings.initial().copyWith(
            keySignature: key,
            includeAccidentals: true,
          );
          final random = Random(17 + key);
          final signs = <String?>{};
          for (var i = 0; i < 500; i++) {
            final note = generateRandomQuizNote(settings, random)!;
            expect(note.pitch.midiNumber, inInclusiveRange(21, 108));
            signs.add(writtenAccidental(note.pitch, note.keySignature));
          }
          expect(signs, containsAll([null, '♮', '♯', '♭']), reason: 'key $key');
        }
      },
    );

    test('stays within 88 keys even at extreme A0 and C8 octaves', () {
      final random = Random(31);
      final bass = QuizSettings.initial().copyWith(
        clef: ClefType.bass,
        keySignatures: [-7, 0, 7],
        includeAccidentals: true,
      );
      for (var i = 0; i < 120; i++) {
        final note = generateRandomQuizNote(
          bass,
          random,
          selectedOctaveMask: 1 << 0,
        )!;
        expect(note.pitch.midiNumber, inInclusiveRange(21, 23));
      }

      final treble = QuizSettings.initial().copyWith(
        clef: ClefType.treble,
        keySignatures: [-7, 0, 7],
        includeAccidentals: true,
      );
      for (var i = 0; i < 120; i++) {
        final note = generateRandomQuizNote(
          treble,
          random,
          selectedOctaveMask: 1 << 7,
        )!;
        expect(note.pitch.midiNumber, inInclusiveRange(96, 108));
      }
    });
  });
}
