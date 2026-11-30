import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';

void main() {
  test(
    'multiple clefs and keys persist without losing their selection',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = QuizSettingsStore();
      await store.save(
        QuizSettings.initial().copyWith(
          clefs: [ClefType.alto, ClefType.bass],
          keySignatures: [-3, 0, 4],
        ),
      );
      final actual = await store.load();
      expect(actual.clefs, [ClefType.alto, ClefType.bass]);
      expect(actual.keySignatures, [-3, 0, 4]);
      await store.save(actual.copyWith(advanceDelayMs: 500));
      expect((await store.load()).keySignatures, [-3, 0, 4]);
    },
  );

  test('existing single selections load as singleton groups', () async {
    SharedPreferences.setMockInitialValues({
      'quiz_settings.clef': 'tenor',
      'quiz_settings.keySignature': -5,
    });
    final actual = await QuizSettingsStore().load();
    expect(actual.clefs, [ClefType.tenor]);
    expect(actual.keySignatures, [-5]);
  });

  test(
    'invalid saved entries are ignored and empty groups fall back safely',
    () async {
      SharedPreferences.setMockInitialValues({
        'quiz_settings.clef': 'bass',
        'quiz_settings.keySignature': 2,
        'quiz_settings.clefs': ['unknown', 'alto', 'alto'],
        'quiz_settings.keySignatures': ['-9', 'invalid', '7', '7', '0'],
      });
      final store = QuizSettingsStore();
      final actual = await store.load();
      expect(actual.clefs, [ClefType.alto]);
      expect(actual.keySignatures, [7, 0]);
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList('quiz_settings.clefs', []);
      await preferences.setStringList('quiz_settings.keySignatures', ['99']);
      final fallback = await store.load();
      expect(fallback.clefs, [ClefType.bass]);
      expect(fallback.keySignatures, [2]);
    },
  );

  test(
    'quiz settings and auto-advance delay persist between launches',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = QuizSettingsStore();
      final expected = QuizSettings.initial().copyWith(
        clef: ClefType.bass,
        keySignature: -3,
        notation: NotationSystem.english,
        advanceDelayMs: 1750,
        includeAccidentals: true,
      );

      await store.save(expected);
      final actual = await store.load();

      expect(actual.clef, expected.clef);
      expect(actual.keySignature, expected.keySignature);
      expect(actual.notation, expected.notation);
      expect(actual.advanceDelayMs, expected.advanceDelayMs);
      expect(actual.includeAccidentals, isTrue);
    },
  );
}
