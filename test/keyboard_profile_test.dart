import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/src/keyboard_profile.dart';
import 'package:notelearn/src/music_theory.dart';

void main() {
  group('keyboard validation', () {
    test('clearing calibration leaves a usable validation mode', () {
      for (final mode in NoteValidationMode.values) {
        final cleared = KeyboardProfile(
          validationMode: mode,
          minMidiNote: 36,
          maxMidiNote: 84,
        ).withoutRange();
        expect(cleared.hasCalibratedRange, isFalse);
        expect(cleared.minMidiNote, isNull);
        expect(cleared.maxMidiNote, isNull);
        expect(
          cleared.validationMode,
          mode == NoteValidationMode.anyOctave
              ? NoteValidationMode.anyOctave
              : NoteValidationMode.exact,
        );
      }
    });

    test('calibrated ranges must contain valid MIDI notes', () {
      expect(
        const KeyboardProfile(
          minMidiNote: -1,
          maxMidiNote: 60,
        ).hasCalibratedRange,
        isFalse,
      );
      expect(
        const KeyboardProfile(
          minMidiNote: 60,
          maxMidiNote: 128,
        ).hasCalibratedRange,
        isFalse,
      );
      expect(
        const KeyboardProfile(
          minMidiNote: 72,
          maxMidiNote: 60,
        ).hasCalibratedRange,
        isFalse,
      );
      expect(
        const KeyboardProfile(
          minMidiNote: 0,
          maxMidiNote: 127,
        ).hasCalibratedRange,
        isTrue,
      );
    });

    test('any octave accepts the same physical key', () {
      const profile = KeyboardProfile(
        validationMode: NoteValidationMode.anyOctave,
      );

      expect(profile.accepts(targetMidiNote: 60, playedMidiNote: 72), isTrue);
      expect(profile.accepts(targetMidiNote: 60, playedMidiNote: 48), isTrue);
      expect(profile.accepts(targetMidiNote: 60, playedMidiNote: 61), isFalse);
    });

    test('exact and calibrated modes require the written octave', () {
      const exact = KeyboardProfile(validationMode: NoteValidationMode.exact);
      const calibrated = KeyboardProfile(
        validationMode: NoteValidationMode.calibratedRange,
        minMidiNote: 48,
        maxMidiNote: 72,
      );

      expect(exact.accepts(targetMidiNote: 60, playedMidiNote: 60), isTrue);
      expect(exact.accepts(targetMidiNote: 60, playedMidiNote: 72), isFalse);
      expect(
        calibrated.accepts(targetMidiNote: 60, playedMidiNote: 60),
        isTrue,
      );
      expect(
        calibrated.accepts(targetMidiNote: 60, playedMidiNote: 72),
        isFalse,
      );
    });

    test('range-aware generation stays inside calibrated MIDI limits', () {
      final random = Random(42);
      final settings = QuizSettings.initial();

      for (var index = 0; index < 100; index++) {
        final note = generateRandomQuizNote(
          settings,
          random,
          minMidiNote: 60,
          maxMidiNote: 72,
        )!;
        expect(note.pitch.midiNumber, inInclusiveRange(60, 72));
      }
    });

    test('display pitch stays near the written target in any octave mode', () {
      const target = Pitch(letter: NoteLetter.c, octave: 5);

      expect(pitchForMidiNoteNearTarget(36, target), target);
      expect(pitchForMidiNoteNearTarget(73, target)?.midiNumber, 73);
    });
  });

  test('profile store keeps settings separate for each MIDI source', () async {
    SharedPreferences.setMockInitialValues({});
    final store = KeyboardProfileStore();

    await store.save(
      101,
      const KeyboardProfile(
        validationMode: NoteValidationMode.calibratedRange,
        minMidiNote: 36,
        maxMidiNote: 84,
      ),
    );
    await store.save(
      202,
      const KeyboardProfile(validationMode: NoteValidationMode.exact),
    );

    final first = await store.load(101);
    final second = await store.load(202);

    expect(first.validationMode, NoteValidationMode.calibratedRange);
    expect(first.minMidiNote, 36);
    expect(first.maxMidiNote, 84);
    expect(second.validationMode, NoteValidationMode.exact);
    expect(second.hasCalibratedRange, isFalse);
  });

  test('persisted range mode requires both valid MIDI limits', () async {
    for (final bounds in <(int?, int?)>[
      (null, null),
      (36, null),
      (null, 84),
      (-1, 84),
      (36, 128),
      (84, 36),
    ]) {
      SharedPreferences.setMockInitialValues({
        'midi_keyboard_profile.42.mode': 'calibratedRange',
        if (bounds.$1 != null) 'midi_keyboard_profile.42.min': bounds.$1!,
        if (bounds.$2 != null) 'midi_keyboard_profile.42.max': bounds.$2!,
      });
      final loaded = await KeyboardProfileStore().load(42);
      expect(loaded.validationMode, NoteValidationMode.exact);
      expect(loaded.minMidiNote, isNull);
      expect(loaded.maxMidiNote, isNull);
    }
  });
}
