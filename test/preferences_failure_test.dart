import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/keyboard_profile.dart';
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
        'app_preferences.keyLabelMode',
      ],
      createSave: () {
        final store = AppPreferencesStore();
        return () => store.save(
          const AppPreferences(
            theme: AppThemeVariant.darkRose,
            soundEnabled: false,
            keyLabelMode: PianoKeyLabelMode.cOnly,
          ),
        );
      },
    ),
    for (final preset in [null, ExercisePreset.firstNotes])
      _SaveCase(
        name: preset == null ? 'custom exercise' : 'preset exercise',
        keys: [
          'quiz_settings.clef',
          'quiz_settings.keySignature',
          'quiz_settings.clefs',
          'quiz_settings.keySignatures',
          'quiz_settings.notation',
          'quiz_settings.lowerStaffRange',
          'quiz_settings.upperStaffRange',
          'quiz_settings.advanceDelayMs',
          'quiz_settings.autoAdvance',
          'quiz_settings.preset',
        ],
        createSave: () {
          final store = QuizSettingsStore();
          final settings = preset == null
              ? QuizSettings.initial()
              : QuizSettings.initial().withPreset(preset);
          return () => store.save(settings);
        },
      ),
    for (final calibrated in [true, false])
      _SaveCase(
        name: calibrated ? 'calibrated profile' : 'cleared profile',
        keys: [
          'midi_keyboard_profile.42.mode',
          'midi_keyboard_profile.42.min',
          'midi_keyboard_profile.42.max',
        ],
        createSave: () {
          final store = KeyboardProfileStore();
          final profile = calibrated
              ? const KeyboardProfile(
                  validationMode: NoteValidationMode.calibratedRange,
                  minMidiNote: 36,
                  maxMidiNote: 84,
                )
              : const KeyboardProfile(validationMode: NoteValidationMode.exact);
          return () => store.save(42, profile);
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
