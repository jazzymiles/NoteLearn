import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/staff_painter.dart';

Future<void> bootStudio(WidgetTester tester, Size size, String locale) async {
  SharedPreferences.setMockInitialValues({
    'app_preferences.soundEnabled': false,
  });
  appThemeVariant.value = AppThemeVariant.coral;
  tester.binding.platformDispatcher.localesTestValue = [Locale(locale)];
  await tester.binding.setSurfaceSize(size);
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
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    tester.binding.platformDispatcher.clearLocalesTestValue();
    await tester.binding.setSurfaceSize(null);
    for (final name in [
      'notelearn/midi/methods',
      'notelearn/midi/events',
      'notelearn/audio/methods',
    ]) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
    appThemeVariant.value = AppThemeVariant.coral;
  });
  await tester.pumpWidget(const NoteLearnApp());
  await tester.pumpAndSettle();
  expect(
    Localizations.localeOf(
      tester.element(find.byType(NoteLearnHomePage)),
    ).languageCode,
    locale,
  );
}

void main() {
  for (final locale in ['en', 'ru', 'es', 'de', 'fr', 'it']) {
    for (final size in const [
      Size(800, 600),
      Size(1050, 680),
      Size(1280, 720),
      Size(1440, 900),
    ]) {
      testWidgets(
        'Studio and all settings pages fit $locale ${size.width}×${size.height}',
        (tester) async {
          await bootStudio(tester, size, locale);
          expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
          expect(tester.takeException(), isNull);
          for (final page in ['exercise', 'instrument', 'appearance']) {
            await tester.tap(find.byKey(ValueKey('nav-$page')));
            await tester.pumpAndSettle();
            expect(find.byKey(ValueKey('settings-$page')), findsOneWidget);
            expect(tester.takeException(), isNull);
            final scroll = find.byType(SingleChildScrollView);
            if (scroll.evaluate().isNotEmpty) {
              await tester.drag(scroll.first, const Offset(0, -900));
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
            }
          }
          await tester.tap(find.byKey(const ValueKey('nav-practice')));
          await tester.pumpAndSettle();
          expect(find.byKey(const ValueKey('studio-keyboard')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('navigation preserves the active exercise and revealed answer', (
    tester,
  ) async {
    await bootStudio(tester, const Size(1280, 720), 'en');
    StaffPainter painter() =>
        tester
                .widget<CustomPaint>(
                  find.byKey(const ValueKey('practice-staff')),
                )
                .painter!
            as StaffPainter;
    final original = painter().note;
    await tester.tap(find.byKey(const ValueKey('reveal-note')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-exercise')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-practice')));
    await tester.pumpAndSettle();
    expect(painter().note, same(original));
    expect(find.byTooltip('Hide note'), findsOneWidget);
  });

  testWidgets('sound can be toggled from the studio header and persists', (
    tester,
  ) async {
    await bootStudio(tester, const Size(1280, 720), 'en');
    await tester.tap(find.byKey(const ValueKey('studio-sound')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Mute sound'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        'app_preferences.soundEnabled',
      ),
      isTrue,
    );
  });

  testWidgets('macOS menu openSettings and Cmd+1..4 shortcuts navigate pages', (
    tester,
  ) async {
    await bootStudio(tester, const Size(1280, 720), 'en');
    tester.binding.channelBuffers.push(
      'notelearn/app/methods',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('openSettings'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-exercise')), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-instrument')), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.meta);
    await tester.sendKeyEvent(LogicalKeyboardKey.comma);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.meta);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-exercise')), findsOneWidget);
  });

  testWidgets(
    'horizontal shell, inline popovers, key label modes and Dark Rose work',
    (tester) async {
      await bootStudio(tester, const Size(1280, 720), 'en');
      expect(find.byKey(const ValueKey('studio-topbar')), findsOneWidget);
      expect(find.byKey(const ValueKey('studio-statusbar')), findsOneWidget);
      expect(find.byKey(const ValueKey('studio-sidebar')), findsNothing);

      // Inline clef popover toggles bass clef without leaving Practice.
      await tester.tap(find.byKey(const ValueKey('practice-clef')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-clef-bass')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      // Close popover via status bar navigation to Instrument, then return.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('source-status')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('settings-instrument')), findsOneWidget);

      // Switch to Dark Rose theme on Appearance page.
      await tester.tap(find.byKey(const ValueKey('nav-appearance')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('theme-darkRose')));
      await tester.pumpAndSettle();
      expect(appThemeVariant.value, AppThemeVariant.darkRose);

      // Return to Practice and switch piano key labels to C-only and Hide.
      await tester.tap(find.byKey(const ValueKey('nav-practice')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('key-labels-cOnly')));
      await tester.pumpAndSettle();
      expect(
        (await SharedPreferences.getInstance()).getString(
          'app_preferences.keyLabelMode',
        ),
        'cOnly',
      );
      await tester.tap(find.byKey(const ValueKey('key-labels-none')));
      await tester.pumpAndSettle();
      expect(
        (await SharedPreferences.getInstance()).getString(
          'app_preferences.keyLabelMode',
        ),
        'none',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'non-spoiling error diagnostics distinguish octave and key signature misses',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'app_preferences.soundEnabled': false,
        'quiz_settings.notation': 'english',
        'quiz_settings.keySignature': 1,
        'quiz_settings.keySignatures': ['1'],
        'midi_keyboard_profile.101.mode': 'calibratedRange',
        'midi_keyboard_profile.101.min': 66,
        'midi_keyboard_profile.101.max': 66,
      });
      tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('notelearn/midi/methods'),
        (call) async => call.method == 'getSources'
            ? [
                {'id': 101, 'name': 'Studio MIDI'},
              ]
            : null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('notelearn/midi/events'),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('notelearn/audio/methods'),
        (_) async => null,
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        for (final ch in [
          'notelearn/midi/methods',
          'notelearn/midi/events',
          'notelearn/audio/methods',
        ]) {
          messenger.setMockMethodCallHandler(MethodChannel(ch), null);
        }
        tester.binding.platformDispatcher.clearLocalesTestValue();
        await tester.binding.setSurfaceSize(null);
        appThemeVariant.value = AppThemeVariant.coral;
      });

      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();

      Future<void> emitMidi(int note) async {
        tester.binding.channelBuffers.push(
          'notelearn/midi/events',
          const StandardMethodCodec().encodeSuccessEnvelope({
            'type': 'noteOn',
            'note': note,
            'velocity': 96,
            'channel': 0,
            'sourceId': 101,
          }),
          (_) {},
        );
        await tester.pumpAndSettle();
      }

      // Target is F#4 (MIDI 66) in G major. Playing F#3 (54) -> octave hint.
      await emitMidi(54);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
        contains('Right note, play higher'),
      );

      // Playing F4 natural (65) -> key-signature accidental hint.
      await emitMidi(65);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
        contains('Check the key signature'),
      );
    },
  );
}
