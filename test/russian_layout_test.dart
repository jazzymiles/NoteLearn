import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notelearn/main.dart';

void main() {
  testWidgets('desktop and settings fit the minimum macOS window in Russian', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'app_preferences.soundEnabled': false,
    });
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ru')];
    await tester.binding.setSurfaceSize(const Size(1050, 680));
    final messenger = tester.binding.defaultBinaryMessenger;
    for (final name in [
      'notelearn/midi/methods',
      'notelearn/midi/events',
      'notelearn/audio/methods',
    ]) {
      messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (call) async => call.method == 'getSources' ? [] : null,
      );
    }
    await tester.pumpWidget(const NoteLearnApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-exercise')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-exercise')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    tester.binding.platformDispatcher.clearLocalesTestValue();
    await tester.binding.setSurfaceSize(null);
  });
}
