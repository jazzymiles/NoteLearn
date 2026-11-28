import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/staff_painter.dart';

void main() {
  testWidgets('startup loads saved choices before enabling edits or audio', (
    tester,
  ) async {
    SharedPreferences.resetStatic();
    final loading = Completer<Map<String, Object>>();
    final audioCalls = <MethodCall>[];
    final writes = <MethodCall>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    const preferences = MethodChannel('plugins.flutter.io/shared_preferences');
    const midi = MethodChannel('notelearn/midi/methods');
    const events = MethodChannel('notelearn/midi/events');
    const audio = MethodChannel('notelearn/audio/methods');
    messenger.setMockMethodCallHandler(preferences, (call) async {
      if (call.method == 'getAll') return loading.future;
      writes.add(call);
      return true;
    });
    messenger.setMockMethodCallHandler(
      midi,
      (call) async => call.method == 'getSources' ? [] : null,
    );
    messenger.setMockMethodCallHandler(events, (_) async => null);
    messenger.setMockMethodCallHandler(audio, (call) async {
      audioCalls.add(call);
      return null;
    });
    tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      for (final channel in [preferences, midi, events, audio]) {
        messenger.setMockMethodCallHandler(channel, null);
      }
      SharedPreferences.resetStatic();
      tester.binding.platformDispatcher.clearLocalesTestValue();
      await tester.binding.setSurfaceSize(null);
      appThemeVariant.value = AppThemeVariant.coral;
    });
    await tester.pumpWidget(const NoteLearnApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('preferences-loading')), findsOneWidget);
    expect(find.byKey(const ValueKey('studio-sound')), findsNothing);
    expect(find.byKey(const ValueKey('nav-exercise')), findsNothing);
    expect(audioCalls, isEmpty);

    loading.complete({
      'flutter.app_preferences.soundEnabled': false,
      'flutter.app_preferences.theme': 'navy',
      'flutter.quiz_settings.clef': 'bass',
      'flutter.quiz_settings.notation': 'german',
    });
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('preferences-loading')), findsNothing);
    expect(find.byTooltip('Enable sound'), findsOneWidget);
    expect(appThemeVariant.value, AppThemeVariant.navy);
    final staff =
        tester
                .widget<CustomPaint>(
                  find.byKey(const ValueKey('practice-staff')),
                )
                .painter!
            as StaffPainter;
    expect(staff.clef, ClefType.bass);
    final initialization = audioCalls.singleWhere(
      (call) => call.method == 'initialize',
    );
    expect(initialization.arguments, containsPair('muted', true));
    expect(writes, isEmpty);
  });
}
