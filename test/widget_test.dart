import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/staff_painter.dart';

Future<void> bootStudio(
  WidgetTester tester,
  Size size,
  String locale, {
  Map<String, Object> preferences = const {
    'app_preferences.soundEnabled': false,
  },
}) async {
  SharedPreferences.setMockInitialValues(preferences);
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
  testWidgets('first launch and relaunch open directly into Practice', (
    tester,
  ) async {
    await bootStudio(tester, const Size(1280, 720), 'en', preferences: {});
    final revealNote = find.byKey(const ValueKey('reveal-note'));
    expect(revealNote.hitTestable(), findsOneWidget);
    expect(ModalRoute.isCurrentOf(tester.element(revealNote)), isTrue);

    await tester.tap(find.byKey(const ValueKey('studio-sound')));
    await tester.tap(find.byKey(const ValueKey('nav-appearance')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-appearance')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const NoteLearnApp());
    await tester.pumpAndSettle();

    expect(revealNote.hitTestable(), findsOneWidget);
    expect(ModalRoute.isCurrentOf(tester.element(revealNote)), isTrue);
    expect(find.byTooltip('Enable sound'), findsOneWidget);
  });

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
    expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav-exercise')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nav-practice')));
    await tester.pumpAndSettle();
    expect(painter().note, same(original));
    expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);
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
    'horizontal shell and inline controls navigate to Instrument and Dark Rose appearance',
    (tester) async {
      await bootStudio(tester, const Size(1280, 720), 'en');
      expect(find.byKey(const ValueKey('studio-topbar')), findsOneWidget);
      expect(find.byKey(const ValueKey('studio-statusbar')), findsOneWidget);
      expect(find.byKey(const ValueKey('studio-sidebar')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('practice-clef')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-clef-bass')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
      expect(find.text('+1'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('source-status')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('settings-instrument')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('nav-appearance')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('theme-darkRose')));
      await tester.pumpAndSettle();
      expect(appThemeVariant.value, AppThemeVariant.darkRose);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Appearance controls visible piano key names', (tester) async {
    await bootStudio(
      tester,
      const Size(1280, 720),
      'en',
      preferences: {
        'app_preferences.keyLabelMode': 'none',
        'app_preferences.selectedOctaveMask': 1 << 4,
        'app_preferences.soundEnabled': false,
        'quiz_settings.notation': 'english',
      },
    );

    List<String?> visibleLabels(int midi) {
      final key = find.byKey(ValueKey('piano-key-$midi'));
      expect(key, findsOneWidget);
      return tester
          .widgetList<Text>(
            find.descendant(of: key, matching: find.byType(Text)),
          )
          .map((text) => text.data)
          .toList();
    }

    expect(visibleLabels(60), isEmpty);
    for (final mode in [
      PianoKeyLabelMode.all,
      PianoKeyLabelMode.cOnly,
      PianoKeyLabelMode.none,
    ]) {
      await tester.tap(find.byKey(const ValueKey('nav-appearance')));
      await tester.pumpAndSettle();
      final option = find.byKey(ValueKey('key-labels-${mode.name}'));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(option).selected, isTrue);
      expect((await AppPreferencesStore().load()).keyLabelMode, mode);
      await tester.tap(find.byKey(const ValueKey('nav-practice')));
      await tester.pumpAndSettle();

      expect(
        visibleLabels(60),
        mode == PianoKeyLabelMode.none ? isEmpty : ['C4'],
      );
      expect(
        visibleLabels(61),
        mode == PianoKeyLabelMode.all ? ['C♯'] : isEmpty,
      );
      expect(
        visibleLabels(62),
        mode == PianoKeyLabelMode.all ? ['D'] : isEmpty,
      );
      final c = find.byKey(const ValueKey('piano-key-60'));
      expect(tester.getSemantics(c).label, 'C4');
    }
  });

  testWidgets(
    'non-spoiling error diagnostics distinguish octave and key signature misses',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'app_preferences.soundEnabled': false,
        'quiz_settings.notation': 'english',
        'quiz_settings.keySignature': 1,
        'quiz_settings.keySignatures': ['1'],
        'quiz_settings.autoAdvance': false,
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

      final painter =
          tester
                  .widget<CustomPaint>(
                    find.byKey(const ValueKey('practice-staff')),
                  )
                  .painter!
              as StaffPainter;
      final target = painter.note!.pitch;

      // Play the target pitch one octave lower -> octave hint.
      await emitMidi(target.midiNumber - 12);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('practice-feedback')))
            .data,
        contains('Right note, play higher'),
      );

      // Force an F#4 target in G major by stepping until F# appears, or test
      // playing F4 natural when target is F# in G major.
      for (var i = 0; i < 40; i++) {
        final current =
            (tester
                        .widget<CustomPaint>(
                          find.byKey(const ValueKey('practice-staff')),
                        )
                        .painter!
                    as StaffPainter)
                .note!
                .pitch;
        if (current.pitchClass == 6) {
          await emitMidi(current.midiNumber - 1);
          expect(
            tester
                .widget<Text>(find.byKey(const ValueKey('practice-feedback')))
                .data,
            contains('Check the key signature'),
          );
          break;
        }
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
      }

      // Enable chromatic accidentals and verify missing a written accidental
      // points to the note accidental rather than the key signature.
      await tester.tap(find.byKey(const ValueKey('nav-exercise')));
      await tester.pumpAndSettle();
      final chromaticOption = find.byKey(
        const ValueKey('accidentals-chromatic'),
      );
      await tester.ensureVisible(chromaticOption);
      await tester.tap(chromaticOption);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nav-practice')));
      await tester.pumpAndSettle();

      var checkedWrittenAccidental = false;
      for (var i = 0; i < 60; i++) {
        final painter =
            tester
                    .widget<CustomPaint>(
                      find.byKey(const ValueKey('practice-staff')),
                    )
                    .painter!
                as StaffPainter;
        final note = painter.note!;
        final sign = writtenAccidental(note.pitch, note.keySignature);
        if (sign == '♮') {
          // In G major (F♯ in key signature), F♮ has written '♮'; playing F♯
          // has pressedPitch F♯ (same letter F, wrong accidental).
          await emitMidi(note.pitch.midiNumber + 1);
          expect(
            tester
                .widget<Text>(find.byKey(const ValueKey('practice-feedback')))
                .data,
            contains('Check the accidental'),
          );
          checkedWrittenAccidental = true;
          break;
        }
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
      }
      expect(checkedWrittenAccidental, isTrue);
    },
  );
}
