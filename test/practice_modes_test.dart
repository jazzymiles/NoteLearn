import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';

import 'midi_flow_test.dart' show boot, emit, staff;

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _play(WidgetTester tester, int note, {bool midi = true}) async {
  if (midi) {
    await emit(tester, {
      'type': 'noteOn',
      'note': note,
      'velocity': 100,
      'channel': 0,
      'sourceId': 101,
    });
  } else {
    await tester.tap(find.byKey(ValueKey('piano-key-$note')));
    await tester.pump();
  }
}

void main() {
  testWidgets(
    'manual success remains readable in all locales and narrow windows',
    (tester) async {
      await boot(
        tester,
        preferences: {'quiz_settings.autoAdvance': false},
        handler: (call) async => call.method == 'getSources'
            ? [
                {'id': 101, 'name': 'Test keyboard'},
              ]
            : null,
      );
      final target = staff(tester).note!;
      await _play(tester, target.pitch.midiNumber);
      for (final locale in ['en', 'ru', 'de', 'fr', 'es', 'it']) {
        tester.binding.platformDispatcher.localesTestValue = [Locale(locale)];
        for (final size in const [Size(800, 600), Size(390, 844)]) {
          await tester.binding.setSurfaceSize(size);
          await tester.pumpAndSettle();
          final paragraph = tester.renderObject<RenderParagraph>(
            find.byKey(const ValueKey('practice-feedback')),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$locale $size');
          expect(tester.takeException(), isNull, reason: '$locale $size');
          expect(staff(tester).note, same(target));
          expect(staff(tester).secondaryPitch, target.pitch);
        }
      }
    },
  );

  for (final midi in [false, true]) {
    testWidgets(
      'manual ${midi ? 'MIDI' : 'screen'} answer waits for Next note',
      (tester) async {
        await boot(
          tester,
          preferences: {
            'quiz_settings.autoAdvance': false,
            'quiz_settings.advanceDelayMs': 0,
            'quiz_settings.preset': 'firstNotes',
            'quiz_settings.lowerStaffRange': 0,
            'quiz_settings.upperStaffRange': 0,
          },
          handler: (call) async => call.method == 'getSources'
              ? (midi
                    ? [
                        {'id': 101, 'name': 'Test keyboard'},
                      ]
                    : [])
              : null,
        );
        final original = staff(tester).note!;
        await _play(tester, original.pitch.midiNumber, midi: midi);
        await tester.pump(const Duration(seconds: 30));
        expect(staff(tester).note, same(original));
        expect(staff(tester).secondaryPitch, original.pitch);
        expect(
          find.byTooltip(
            'Take your time. Press “Next note” when you are ready.',
          ),
          findsOneWidget,
        );

        // Additional playing must not erase the completed answer under review.
        await _play(tester, original.pitch.midiNumber + 1, midi: midi);
        expect(staff(tester).secondaryPitch, original.pitch);
        await _tap(tester, 'nav-appearance');
        await _tap(tester, 'nav-practice');
        await tester.pump(const Duration(seconds: 30));
        expect(staff(tester).note, same(original));

        await _tap(tester, 'next-note');
        expect(staff(tester).note, isNot(same(original)));
        expect(staff(tester).secondaryPitch, isNull);
      },
    );
  }

  testWidgets('progression changes preserve the answer and cancel old timers', (
    tester,
  ) async {
    await boot(
      tester,
      handler: (call) async => call.method == 'getSources'
          ? [
              {'id': 101, 'name': 'Test keyboard'},
            ]
          : null,
    );
    final original = staff(tester).note!;
    await _play(tester, original.pitch.midiNumber);
    await _tap(tester, 'nav-exercise');
    await _tap(tester, 'advance-mode-manual');
    expect(find.byKey(const ValueKey('advance-delay')), findsNothing);
    expect((await QuizSettingsStore().load()).autoAdvance, isFalse);
    await _tap(tester, 'nav-practice');
    await tester.pump(const Duration(seconds: 10));
    expect(staff(tester).note, same(original));

    await _tap(tester, 'nav-exercise');
    await _tap(tester, 'advance-mode-automatic');
    expect(find.byKey(const ValueKey('advance-delay')), findsOneWidget);
    expect((await QuizSettingsStore().load()).advanceDelayMs, 1000);
    await _tap(tester, 'nav-practice');
    await tester.pump(const Duration(seconds: 2));
    expect(staff(tester).note, isNot(same(original)));
    expect(staff(tester).secondaryPitch, isNull);
  });

  testWidgets('ready exercises start immediately and survive relaunch', (
    tester,
  ) async {
    await boot(
      tester,
      preferences: {
        'quiz_settings.notation': 'english',
        'quiz_settings.autoAdvance': false,
        'quiz_settings.advanceDelayMs': 1750,
        'midi_keyboard_profile.-1.mode': 'exact',
      },
      handler: (call) async => call.method == 'getSources' ? [] : null,
    );
    for (final preset in ExercisePreset.values) {
      await _tap(tester, 'nav-exercise');
      await _tap(tester, 'preset-${preset.name}');
      expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
      final target = staff(tester).note!;
      expect(
        target.clef,
        preset == ExercisePreset.bass ? ClefType.bass : ClefType.treble,
      );
      expect(target.keySignature, 0);
      expect(
        target.staffPosition,
        inInclusiveRange(0, preset == ExercisePreset.firstNotes ? 4 : 8),
      );
      final saved = await QuizSettingsStore().load();
      expect(saved.preset, preset);
      expect(saved.autoAdvance, isFalse);
      expect(saved.advanceDelayMs, 1750);
      expect(saved.notation, NotationSystem.english);
      expect(
        (await SharedPreferences.getInstance()).getString(
          'midi_keyboard_profile.-1.mode',
        ),
        'exact',
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();
      expect(staff(tester).note!.clef, target.clef);
      expect((await QuizSettingsStore().load()).preset, preset);
      await _play(tester, staff(tester).note!.pitch.midiNumber, midi: false);
      final answered = staff(tester).note;
      await tester.pump(const Duration(seconds: 10));
      expect(staff(tester).note, same(answered));
      expect(staff(tester).secondaryPitch, isNotNull);
    }
  });

  testWidgets(
    'first notes range is shown and custom changes leave the preset',
    (tester) async {
      await boot(
        tester,
        preferences: {'quiz_settings.notation': 'english'},
        handler: (call) async => call.method == 'getSources' ? [] : null,
      );
      await _tap(tester, 'nav-exercise');
      await _tap(tester, 'preset-firstNotes');
      await _tap(tester, 'nav-exercise');
      final range = find.byKey(const ValueKey('staff-range-label'));
      expect(tester.widget<Text>(range).data, 'Notes: E4 — B4');
      await _tap(tester, 'range-upper-1');
      expect((await QuizSettingsStore().load()).preset, isNull);
      expect(tester.widget<Text>(range).data, 'Notes: E4 — A5');
    },
  );
}
