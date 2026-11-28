import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';

const _preferences = MethodChannel('plugins.flutter.io/shared_preferences');
const _midi = MethodChannel('notelearn/midi/methods');
const _events = MethodChannel('notelearn/midi/events');
const _audio = MethodChannel('notelearn/audio/methods');

class _Storage {
  final values = <String, Object>{'flutter.app_preferences.soundEnabled': true};
  bool fail = true;
  int writes = 0;

  Future<Object> handle(MethodCall call) async {
    if (call.method == 'getAll' || call.method == 'getAllWithParameters') {
      return Map<String, Object>.of(values);
    }
    writes++;
    if (fail) return false;
    final arguments = call.arguments as Map;
    final key = arguments['key'] as String;
    if (call.method == 'remove') {
      values.remove(key);
    } else {
      values[key] = arguments['value'] as Object;
    }
    return true;
  }
}

Future<_Storage> _boot(WidgetTester tester) async {
  SharedPreferences.resetStatic();
  final storage = _Storage();
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_preferences, storage.handle);
  messenger.setMockMethodCallHandler(
    _midi,
    (call) async => call.method == 'getSources' ? [] : null,
  );
  messenger.setMockMethodCallHandler(_events, (_) async => null);
  messenger.setMockMethodCallHandler(_audio, (_) async => null);
  tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
  await tester.binding.setSurfaceSize(const Size(1280, 720));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    for (final channel in [_preferences, _midi, _events, _audio]) {
      messenger.setMockMethodCallHandler(channel, null);
    }
    SharedPreferences.resetStatic();
    tester.binding.platformDispatcher.clearLocalesTestValue();
    await tester.binding.setSurfaceSize(null);
    appThemeVariant.value = AppThemeVariant.coral;
  });
  await tester.pumpWidget(const NoteLearnApp());
  await tester.pumpAndSettle();
  return storage;
}

void main() {
  testWidgets(
    'Retry restores failed changes from more than one settings page',
    (tester) async {
      final storage = await _boot(tester);
      await tester.tap(find.byKey(const ValueKey('studio-sound')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-exercise')));
      await tester.pumpAndSettle();
      final manual = find.byKey(const ValueKey('advance-mode-manual'));
      await tester.ensureVisible(manual);
      await tester.tap(manual);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);

      storage.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(storage.values['flutter.app_preferences.soundEnabled'], isFalse);
      expect(storage.values['flutter.quiz_settings.autoAdvance'], isFalse);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('editing after a dismissed error still saves normally', (
    tester,
  ) async {
    final storage = await _boot(tester);
    await tester.tap(find.byKey(const ValueKey('studio-sound')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.byIcon(Icons.close),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);

    storage.fail = false;
    final previousWrites = storage.writes;
    await tester.tap(find.byKey(const ValueKey('studio-sound')));
    await tester.pumpAndSettle();
    expect(storage.writes, greaterThan(previousWrites));
    expect(storage.values['flutter.app_preferences.soundEnabled'], isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'failed saving is visible and Retry persists the current choice',
    (tester) async {
      final storage = await _boot(tester);
      await tester.tap(find.byKey(const ValueKey('studio-sound')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Enable sound'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(storage.values['flutter.app_preferences.soundEnabled'], isTrue);

      storage.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(storage.values['flutter.app_preferences.soundEnabled'], isFalse);
      expect(find.byType(SnackBar), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('an obsolete Retry cannot overwrite a newer successful edit', (
    tester,
  ) async {
    final storage = await _boot(tester);
    await tester.tap(find.byKey(const ValueKey('studio-sound')));
    await tester.pumpAndSettle();
    final staleRetry = tester.widget<SnackBarAction>(
      find.byType(SnackBarAction),
    );

    storage.fail = false;
    await tester.tap(find.byKey(const ValueKey('studio-sound')));
    await tester.pumpAndSettle();
    final writesAfterNewEdit = storage.writes;
    staleRetry.onPressed();
    await tester.pumpAndSettle();
    expect(storage.writes, writesAfterNewEdit);
    expect(storage.values['flutter.app_preferences.soundEnabled'], isTrue);
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
