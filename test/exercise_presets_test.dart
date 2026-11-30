import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const exercises = {
    ExercisePreset.firstNotes: (
      clef: ClefType.treble,
      notes: [64, 65, 67, 69, 71],
    ),
    ExercisePreset.treble: (
      clef: ClefType.treble,
      notes: [64, 65, 67, 69, 71, 72, 74, 76, 77],
    ),
    ExercisePreset.bass: (
      clef: ClefType.bass,
      notes: [43, 45, 47, 48, 50, 52, 53, 55, 57],
    ),
  };

  for (final entry in exercises.entries) {
    final preset = entry.key;
    final exercise = entry.value;

    test('${preset.name} generates its complete natural-note set', () {
      final settings = QuizSettings.initial().withPreset(preset);
      final random = Random(12);
      final midiNotes = <int>{};
      final positions = <int>{};
      for (var index = 0; index < 600; index++) {
        final note = generateRandomQuizNote(settings, random)!;
        expect(note.clef, exercise.clef);
        expect(note.keySignature, 0);
        expect(note.pitch.accidental, 0);
        expect(
          note.staffPosition,
          inInclusiveRange(0, exercise.notes.length - 1),
        );
        expect(
          staffPositionForPitch(note.pitch, note.clef),
          note.staffPosition,
        );
        midiNotes.add(note.pitch.midiNumber);
        positions.add(note.staffPosition);
      }
      expect(midiNotes, unorderedEquals(exercise.notes));
      expect(
        positions,
        unorderedEquals(List.generate(exercise.notes.length, (i) => i)),
      );
    });

    test(
      '${preset.name} replaces exercise selections and keeps preferences',
      () {
        final settings = QuizSettings.initial()
            .copyWith(
              clefs: [ClefType.alto, ClefType.tenor],
              keySignatures: [-3, 4],
              notation: NotationSystem.german,
              advanceDelayMs: 1500,
              autoAdvance: false,
              includeAccidentals: true,
            )
            .withPreset(preset);
        expect(settings.preset, preset);
        expect(settings.clefs, [exercise.clef]);
        expect(settings.keySignatures, [0]);
        expect(settings.includeAccidentals, isFalse);
        expect(settings.notation, NotationSystem.german);
        expect(settings.advanceDelayMs, 1500);
        expect(settings.autoAdvance, isFalse);
      },
    );

    test(
      '${preset.name} and manual progression survive a save and load',
      () async {
        SharedPreferences.setMockInitialValues({});
        final store = QuizSettingsStore();
        final expected = QuizSettings.initial()
            .withPreset(preset)
            .copyWith(
              notation: NotationSystem.english,
              advanceDelayMs: 500,
              autoAdvance: false,
            );
        await store.save(expected);
        final actual = await QuizSettingsStore().load();
        expect(actual.preset, preset);
        expect(actual.clefs, [exercise.clef]);
        expect(actual.keySignatures, [0]);
        expect(actual.notation, NotationSystem.english);
        expect(actual.advanceDelayMs, 500);
        expect(actual.autoAdvance, isFalse);
      },
    );
  }

  test('notation, delay and progression edits preserve the exercise', () {
    final settings = QuizSettings.initial().withPreset(
      ExercisePreset.firstNotes,
    );
    final changed = settings
        .copyWith(notation: NotationSystem.solfege)
        .copyWith(advanceDelayMs: 0)
        .copyWith(autoAdvance: false)
        .copyWith();
    expect(changed.preset, ExercisePreset.firstNotes);
    expect(changed.notation, NotationSystem.solfege);
    expect(changed.advanceDelayMs, 0);
    expect(changed.autoAdvance, isFalse);
    expect(changed.copyWith(autoAdvance: true).autoAdvance, isTrue);
  });

  final customEdits = <String, QuizSettings Function(QuizSettings)>{
    'clef': (settings) => settings.copyWith(clef: ClefType.treble),
    'clefs': (settings) => settings.copyWith(clefs: [ClefType.treble]),
    'key': (settings) => settings.copyWith(keySignature: 0),
    'keys': (settings) => settings.copyWith(keySignatures: [0]),
    'accidentals': (settings) => settings.copyWith(includeAccidentals: true),
    'clearPreset': (settings) => settings.copyWith(clearPreset: true),
  };
  for (final entry in customEdits.entries) {
    test('setting ${entry.key} explicitly clears the preset', () {
      final settings = QuizSettings.initial().withPreset(
        ExercisePreset.firstNotes,
      );
      final custom = entry.value(settings);
      expect(custom.preset, isNull);
    });
  }

  test('saving a custom exercise removes the previous preset', () async {
    SharedPreferences.setMockInitialValues({});
    final store = QuizSettingsStore();
    final preset = QuizSettings.initial().withPreset(ExercisePreset.firstNotes);
    await store.save(preset);
    await store.save(preset.copyWith(clef: ClefType.tenor));
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.containsKey('quiz_settings.preset'), isFalse);
    final actual = await store.load();
    expect(actual.preset, isNull);
    expect(actual.clefs, [ClefType.tenor]);
  });

  test(
    'unknown preset names do not override existing custom settings',
    () async {
      SharedPreferences.setMockInitialValues({
        'quiz_settings.preset': 'futureExercise',
        'quiz_settings.clef': 'alto',
        'quiz_settings.keySignature': -4,
        'quiz_settings.autoAdvance': false,
      });
      final actual = await QuizSettingsStore().load();
      expect(actual.preset, isNull);
      expect(actual.clefs, [ClefType.alto]);
      expect(actual.keySignatures, [-4]);
      expect(actual.autoAdvance, isFalse);
    },
  );

  final stalePreferences = {
    'clef': {
      'quiz_settings.clefs': ['bass'],
    },
    'multiple clefs': {
      'quiz_settings.clefs': ['treble', 'alto'],
    },
    'key': {
      'quiz_settings.keySignatures': ['3'],
    },
    'multiple keys': {
      'quiz_settings.keySignatures': ['0', '1'],
    },
    'accidentals': {'quiz_settings.includeAccidentals': true},
  };
  for (final entry in stalePreferences.entries) {
    test(
      'a preset conflicting with the saved ${entry.key} is ignored',
      () async {
        final values = <String, Object>{
          'quiz_settings.preset': 'firstNotes',
          'quiz_settings.clefs': ['treble'],
          'quiz_settings.keySignatures': ['0'],
          ...entry.value,
        };
        SharedPreferences.setMockInitialValues(values);
        final actual = await QuizSettingsStore().load();
        values.remove('quiz_settings.preset');
        SharedPreferences.setMockInitialValues(values);
        final custom = await QuizSettingsStore().load();
        expect(actual.preset, isNull);
        expect(actual.clefs, custom.clefs);
        expect(actual.keySignatures, custom.keySignatures);
      },
    );
  }
}
