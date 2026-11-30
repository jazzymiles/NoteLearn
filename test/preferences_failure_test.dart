import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';

const _channel = MethodChannel('plugins.flutter.io/shared_preferences');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _FailingPreferences storage;

  setUp(() {
    SharedPreferences.resetStatic();
    storage = _FailingPreferences();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, storage.handle);
  });

  tearDown(() {
    storage.releaseFirstWrite();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    SharedPreferences.resetStatic();
  });

  final cases = [
    _SaveCase(
      name: 'app preferences',
      keys: [
        'app_preferences.theme',
        'app_preferences.soundEnabled',
        'app_preferences.playPromptSound',
        'app_preferences.playAnswerSound',
        'app_preferences.keyLabelMode',
        'app_preferences.showNoteName',
        'app_preferences.selectedOctaveMask',
        'app_preferences.fit88',
        'app_preferences.midiInput',
        'app_preferences.metronomeBpm',
        'app_preferences.metronomeBeatsPerBar',
      ],
      createSave: () {
        final store = AppPreferencesStore();
        return () => store.save(
          AppPreferences(
            theme: AppThemeVariant.darkRose,
            soundEnabled: false,
            keyLabelMode: PianoKeyLabelMode.cOnly,
            showNoteName: true,
            selectedOctaveMask: 0x30,
            fit88: true,
            midiInput: AppPreferences.encodeMidiSource(
              id: 202,
              name: 'Studiologic',
            ),
          ),
        );
      },
    ),
    for (final (name, settings) in [
      ('custom exercise', QuizSettings.initial()),
      (
        'preset exercise',
        QuizSettings.initial().withPreset(ExercisePreset.firstNotes),
      ),
      (
        'chord preset exercise',
        QuizSettings.initial().withChordPreset(
          ChordExercisePreset.triadInversions,
        ),
      ),
    ])
      _SaveCase(
        name: name,
        keys: [
          'quiz_settings.clef',
          'quiz_settings.keySignature',
          'quiz_settings.clefs',
          'quiz_settings.keySignatures',
          'quiz_settings.notation',
          'quiz_settings.advanceDelayMs',
          'quiz_settings.autoAdvance',
          'quiz_settings.includeAccidentals',
          'quiz_settings.exerciseMode',
          'quiz_settings.chordQualities',
          'quiz_settings.chordInversions',
          'quiz_settings.chordVoicingMode',
          'quiz_settings.preset',
          'quiz_settings.chordPreset',
        ],
        createSave: () {
          final store = QuizSettingsStore();
          return () => store.save(settings);
        },
      ),
  ];

  for (final scenario in cases) {
    for (final throwError in [false, true]) {
      for (final failedKey in [scenario.keys.first, scenario.keys.last]) {
        test('${scenario.name} reports ${throwError ? 'exception' : 'false'} '
            'for $failedKey and can retry', () async {
          final save = scenario.createSave();
          final platformKey = 'flutter.$failedKey';
          storage.values[platformKey] = 'unchanged';
          storage.failedKey = platformKey;
          storage.throwWriteError = throwError;

          expect(await save(), isFalse);
          expect(storage.values[platformKey], 'unchanged');
          expect(
            storage.writtenKeys,
            scenario.keys.map((key) => 'flutter.$key').toList(),
            reason: 'Other fields must still be attempted after a failure',
          );

          expect(await save(), isTrue);
          expect(storage.values[platformKey], isNot('unchanged'));
        });
      }
    }

    test(
      '${scenario.name} reports unavailable storage and can retry',
      () async {
        final save = scenario.createSave();
        storage.failNextRead = true;

        expect(await save(), isFalse);
        expect(storage.writtenKeys, isEmpty);
        expect(await save(), isTrue);
        expect(storage.writtenKeys.length, scenario.keys.length);
      },
    );
  }

  test(
    'a failed octave selection write preserves fit88 and the saved mask',
    () async {
      final store = AppPreferencesStore();
      const previous = AppPreferences(selectedOctaveMask: 0x10);
      expect(await store.save(previous), isTrue);
      storage.failedKey = 'flutter.app_preferences.selectedOctaveMask';
      expect(
        await store.save(
          previous.copyWith(selectedOctaveMask: 0x30, fit88: true),
        ),
        isFalse,
      );
      SharedPreferences.resetStatic();
      final persisted = await store.load();
      expect(persisted.selectedOctaveMask, 0x10);
      expect(persisted.fit88, isTrue);
    },
  );

  test(
    'failed save preserves write order and reads wait for newer edits',
    () async {
      final store = AppPreferencesStore();
      storage.blockFirstWrite = true;
      storage.failedKey = 'flutter.app_preferences.theme';
      storage.throwWriteError = true;
      final first = store.save(
        const AppPreferences(theme: AppThemeVariant.navy),
      );
      await storage.firstWriteStarted.future;
      final second = store.save(
        const AppPreferences(
          theme: AppThemeVariant.monochrome,
          soundEnabled: false,
        ),
      );
      var readCompleted = false;
      final pendingRead = store.load().then((value) {
        readCompleted = true;
        return value;
      });
      await Future<void>.delayed(Duration.zero);
      expect(storage.writtenKeys.length, 1);
      expect(readCompleted, isFalse);

      storage.releaseFirstWrite();
      expect(await first, isFalse);
      expect(await second, isTrue);
      final duringSave = await pendingRead;
      expect(duringSave.theme, AppThemeVariant.monochrome);
      expect(duringSave.soundEnabled, isFalse);

      SharedPreferences.resetStatic();
      final persisted = await store.load();
      expect(persisted.theme, AppThemeVariant.monochrome);
      expect(persisted.soundEnabled, isFalse);
    },
  );
}

class _SaveCase {
  const _SaveCase({
    required this.name,
    required this.keys,
    required this.createSave,
  });

  final String name;
  final List<String> keys;
  final Future<bool> Function() Function() createSave;
}

class _FailingPreferences {
  final values = <String, Object>{};
  final writtenKeys = <String>[];
  final firstWriteStarted = Completer<void>();
  final _firstWriteReleased = Completer<void>();
  String? failedKey;
  bool throwWriteError = false;
  bool failNextRead = false;
  bool blockFirstWrite = false;

  Future<Object> handle(MethodCall call) async {
    if (call.method == 'getAll' || call.method == 'getAllWithParameters') {
      if (failNextRead) {
        failNextRead = false;
        throw PlatformException(code: 'storage_unavailable');
      }
      return Map<String, Object>.of(values);
    }
    final arguments = call.arguments as Map;
    final key = arguments['key'] as String;
    writtenKeys.add(key);
    if (writtenKeys.length == 1 && blockFirstWrite) {
      firstWriteStarted.complete();
      await _firstWriteReleased.future;
    }
    if (key == failedKey) {
      failedKey = null;
      if (throwWriteError) throw PlatformException(code: 'write_failed');
      return false;
    }
    if (call.method == 'remove') {
      values.remove(key);
    } else {
      values[key] = arguments['value'] as Object;
    }
    return true;
  }

  void releaseFirstWrite() {
    if (!_firstWriteReleased.isCompleted) _firstWriteReleased.complete();
  }
}
