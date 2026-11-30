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
  late _DelayedPreferences storage;

  setUp(() {
    SharedPreferences.resetStatic();
    storage = _DelayedPreferences();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, storage.handle);
  });

  tearDown(() {
    storage.release();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    SharedPreferences.resetStatic();
  });

  test('rapid quiz edits persist the newest complete settings', () async {
    final store = QuizSettingsStore();
    final first = store.save(QuizSettings.initial());
    await storage.firstWriteStarted.future;
    final second = store.save(
      QuizSettings.initial().copyWith(
        clefs: [ClefType.bass, ClefType.tenor],
        keySignatures: [-3, 2],
        notation: NotationSystem.english,
        advanceDelayMs: 250,
      ),
    );
    final pendingRead = store.load();
    await storage.finishWrites(first, second);

    final readDuringSave = await pendingRead;
    expect(readDuringSave.advanceDelayMs, 250);
    SharedPreferences.resetStatic();
    final actual = await store.load();
    expect(actual.clefs, [ClefType.bass, ClefType.tenor]);
    expect(actual.keySignatures, [-3, 2]);
    expect(actual.notation, NotationSystem.english);
    expect(actual.advanceDelayMs, 250);
  });

  test(
    'rapid theme and sound edits keep the latest sound preference',
    () async {
      final store = AppPreferencesStore();
      final first = store.save(
        const AppPreferences(theme: AppThemeVariant.navy),
      );
      await storage.firstWriteStarted.future;
      final second = store.save(
        const AppPreferences(
          theme: AppThemeVariant.monochrome,
          soundEnabled: false,
          showNoteName: true,
        ),
      );
      final pendingRead = store.load();
      await storage.finishWrites(first, second);

      expect((await pendingRead).soundEnabled, isFalse);
      SharedPreferences.resetStatic();
      final actual = await store.load();
      expect(actual.theme, AppThemeVariant.monochrome);
      expect(actual.soundEnabled, isFalse);
      expect(actual.showNoteName, isTrue);
    },
  );
}

class _DelayedPreferences {
  final values = <String, Object>{};
  final firstWriteStarted = Completer<void>();
  final _firstWriteReleased = Completer<void>();
  var writeAttempts = 0;

  Future<Object> handle(MethodCall call) async {
    if (call.method == 'getAll' || call.method == 'getAllWithParameters') {
      return Map<String, Object>.of(values);
    }
    final arguments = call.arguments as Map;
    final key = arguments['key'] as String;
    writeAttempts++;
    if (writeAttempts == 1) {
      firstWriteStarted.complete();
      await _firstWriteReleased.future;
    }
    if (call.method == 'remove') {
      values.remove(key);
    } else {
      values[key] = arguments['value'] as Object;
    }
    return true;
  }

  void release() {
    if (!_firstWriteReleased.isCompleted) _firstWriteReleased.complete();
  }

  Future<void> finishWrites(Future<void> first, Future<void> second) async {
    await Future<void>.delayed(Duration.zero);
    final attemptsBeforeRelease = writeAttempts;
    release();
    await Future.wait([first, second]);
    expect(
      attemptsBeforeRelease,
      1,
      reason: 'Settings writes must not overlap',
    );
  }
}
