import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';
import 'package:notelearn/src/staff_painter.dart';

Future<void> _boot(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
}) async {
  SharedPreferences.setMockInitialValues({
    'app_preferences.soundEnabled': false,
    'quiz_settings.notation': 'english',
  });
  appThemeVariant.value = AppThemeVariant.coral;
  tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
  await tester.binding.setSurfaceSize(size);
  final messenger = tester.binding.defaultBinaryMessenger;
  const channels = [
    'notelearn/midi/methods',
    'notelearn/midi/events',
    'notelearn/audio/methods',
  ];
  for (final channel in channels) {
    messenger.setMockMethodCallHandler(
      MethodChannel(channel),
      (call) async => call.method == 'getSources' ? [] : null,
    );
  }
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    for (final channel in channels) {
      messenger.setMockMethodCallHandler(MethodChannel(channel), null);
    }
    tester.binding.platformDispatcher.clearLocalesTestValue();
    await tester.binding.setSurfaceSize(null);
    appThemeVariant.value = AppThemeVariant.coral;
  });
  await tester.pumpWidget(const NoteLearnApp());
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

StaffPainter _preview(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byKey(const ValueKey('key-scale-preview')),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is CustomPaint && widget.painter is StaffPainter,
                ),
              ),
            )
            .painter!
        as StaffPainter;

StaffPainter _practice(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(find.byKey(const ValueKey('practice-staff')))
            .painter!
        as StaffPainter;

void main() {
  testWidgets(
    'settings pages stay horizontally centered on wide windows and have no redundant practice buttons',
    (tester) async {
      await _boot(tester, size: const Size(1680, 960));
      for (final page in ['exercise', 'instrument', 'appearance']) {
        await _tap(tester, 'nav-$page');
        expect(find.byKey(ValueKey('practice-from-$page')), findsNothing);
        expect(find.text('Continue practice'), findsNothing);
        expect(find.text('To practice'), findsNothing);

        final content = find
            .descendant(
              of: find.byKey(ValueKey('settings-$page')),
              matching: find.byType(ConstrainedBox),
            )
            .first;
        final rect = tester.getRect(content);
        expect(rect.center.dx, closeTo(840, 2));
      }

      // Verify Exercise page aligns Live Preview bottom with Key grid bottom
      // and lays out Next note in a single left-aligned row.
      await _tap(tester, 'nav-exercise');
      final previewRect = tester.getRect(
        find.byKey(const ValueKey('key-scale-preview')),
      );
      final lastKeyRect = tester.getRect(
        find.byKey(const ValueKey('key-signature-7')),
      );
      expect(previewRect.bottom, closeTo(lastKeyRect.bottom, 1.5));

      final accidentalsKeyOnlyRect = tester.getRect(
        find.byKey(const ValueKey('accidentals-key-only')),
      );
      final accidentalsChromaticRect = tester.getRect(
        find.byKey(const ValueKey('accidentals-chromatic')),
      );
      final autoRect = tester.getRect(
        find.byKey(const ValueKey('advance-mode-automatic')),
      );
      final manualRect = tester.getRect(
        find.byKey(const ValueKey('advance-mode-manual')),
      );
      final sliderRect = tester.getRect(
        find.byKey(const ValueKey('advance-delay')),
      );
      final firstClefRect = tester.getRect(
        find.byKey(const ValueKey('clef-treble')),
      );
      expect(accidentalsKeyOnlyRect.left, closeTo(firstClefRect.left, 2.0));
      expect(
        accidentalsChromaticRect.center.dy,
        closeTo(accidentalsKeyOnlyRect.center.dy, 2.0),
      );
      expect(accidentalsKeyOnlyRect.top, greaterThan(lastKeyRect.bottom));
      expect(accidentalsKeyOnlyRect.bottom, lessThan(autoRect.top));
      expect(autoRect.left, closeTo(firstClefRect.left, 2.0));
      expect(manualRect.center.dy, closeTo(autoRect.center.dy, 2.0));
      expect(sliderRect.center.dy, closeTo(autoRect.center.dy, 4.0));
    },
  );

  testWidgets(
    'accidentals setting toggles live preview, persists and produces altered notes',
    (tester) async {
      await _boot(tester);
      await _tap(tester, 'nav-exercise');
      expect((await QuizSettingsStore().load()).includeAccidentals, isFalse);
      expect(
        writtenAccidental(
          _preview(tester).note!.pitch,
          _preview(tester).keySignature,
        ),
        isNull,
      );

      await _tap(tester, 'accidentals-chromatic');
      expect((await QuizSettingsStore().load()).includeAccidentals, isTrue);
      expect(
        writtenAccidental(
          _preview(tester).note!.pitch,
          _preview(tester).keySignature,
        ),
        isNotNull,
      );

      // Selecting F major (-1, B-flat in key signature) previews B-natural (♮)
      // on the treble middle line when accidentals are enabled.
      await _tap(tester, 'key-signature--1');
      await _tap(tester, 'key-signature-0');
      expect(
        writtenAccidental(
          _preview(tester).note!.pitch,
          _preview(tester).keySignature,
        ),
        '♮',
      );

      await _tap(tester, 'nav-practice');
      final signs = <String?>{};
      for (var i = 0; i < 40; i++) {
        final painter = _practice(tester);
        signs.add(writtenAccidental(painter.note!.pitch, painter.keySignature));
        await _tap(tester, 'next-note');
      }
      expect(signs.whereType<String>(), isNotEmpty);
    },
  );

  testWidgets(
    'clefs and keys toggle independently, persist and drive practice',
    (tester) async {
      await _boot(tester);
      await _tap(tester, 'nav-exercise');
      for (final clef in ClefType.values) {
        await _tap(tester, 'clef-${clef.name}');
        expect(_preview(tester).clef, clef);
        expect((await QuizSettingsStore().load()).clefs, contains(clef));
      }
      for (final definition in keySignatureDefinitions) {
        if (definition.accidentals == 0) continue;
        await _tap(tester, 'key-signature-${definition.accidentals}');
        expect(_preview(tester).keySignature, definition.accidentals);
        expect(
          (await QuizSettingsStore().load()).keySignatures,
          contains(definition.accidentals),
        );
      }
      var saved = await QuizSettingsStore().load();
      expect(saved.clefs, ClefType.values);
      expect(saved.keySignatures.toSet(), {
        for (var key = -7; key <= 7; key++) key,
      });
      await _tap(tester, 'nav-practice');
      await _tap(tester, 'keyboard-fit');
      for (var i = 0; i < 12; i++) {
        final painter = _practice(tester);
        expect(saved.clefs, contains(painter.clef));
        expect(saved.keySignatures, contains(painter.keySignature));
        expect(painter.clef, painter.note!.clef);
        expect(painter.keySignature, painter.note!.keySignature);
        expect(
          staffPositionForPitch(painter.note!.pitch, painter.clef),
          painter.note!.staffPosition,
        );
        final targetKey = find.byKey(
          ValueKey('piano-key-${painter.note!.pitch.midiNumber}'),
        );
        final semantics = tester.widget<Semantics>(
          find
              .descendant(of: targetKey, matching: find.byType(Semantics))
              .first,
        );
        expect(
          semantics.properties.label,
          painter.note!.pitch.displayName(NotationSystem.english),
        );
        final clefControl = find.byKey(const ValueKey('practice-clef'));
        expect(
          find.descendant(
            of: clefControl,
            matching: find.text(painter.clef.label),
          ),
          findsOneWidget,
        );
        await _tap(tester, 'next-note');
      }
      expect(_practice(tester).note!.staffPosition, inInclusiveRange(-6, 14));

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();
      saved = await QuizSettingsStore().load();
      expect(saved.clefs, ClefType.values);
      expect(saved.keySignatures.length, 15);
      await _tap(tester, 'nav-exercise');
      for (final clef in [ClefType.treble, ClefType.bass, ClefType.alto]) {
        await _tap(tester, 'clef-${clef.name}');
        expect((await QuizSettingsStore().load()).clefs, isNot(contains(clef)));
      }
      for (var key = -7; key < 7; key++) {
        await _tap(tester, 'key-signature-$key');
        expect(
          (await QuizSettingsStore().load()).keySignatures,
          isNot(contains(key)),
        );
      }
      await _tap(tester, 'clef-tenor');
      await _tap(tester, 'key-signature-7');
      saved = await QuizSettingsStore().load();
      expect(saved.clefs, [ClefType.tenor]);
      expect(saved.keySignatures, [7]);
      expect(_preview(tester).clef, ClefType.tenor);
      expect(_preview(tester).keySignature, 7);
      await _tap(tester, 'nav-practice');
      expect(_practice(tester).clef, ClefType.tenor);
      expect(_practice(tester).keySignature, 7);
    },
  );

  testWidgets(
    'every notation and delay endpoint are selectable and persisted',
    (tester) async {
      await _boot(tester);
      await _tap(tester, 'nav-exercise');
      expect(find.byKey(const ValueKey('notation-selector')), findsNothing);
      await _tap(tester, 'nav-appearance');
      for (final notation in NotationSystem.values) {
        final dropdown = tester.widget<DropdownButton<NotationSystem>>(
          find.byKey(const ValueKey('notation-selector')),
        );
        final label =
            (dropdown.items!.firstWhere((item) => item.value == notation).child
                    as Text)
                .data!;
        await _tap(tester, 'notation-selector');
        final option = find.text(label).last;
        await tester.ensureVisible(option);
        await tester.tap(option);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<DropdownButton<NotationSystem>>(
                find.byKey(const ValueKey('notation-selector')),
              )
              .value,
          notation,
        );
        expect((await QuizSettingsStore().load()).notation, notation);
      }
      await _tap(tester, 'nav-exercise');
      final delay = find.byKey(const ValueKey('advance-delay'));
      await tester.ensureVisible(delay);
      await tester.pumpAndSettle();
      for (final milliseconds in [0, 2000]) {
        final bounds = tester.getRect(delay);
        await tester.tapAt(
          Offset(
            milliseconds == 0 ? bounds.left + 1 : bounds.right - 1,
            bounds.center.dy,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Slider>(delay).value, milliseconds.toDouble());
        expect((await QuizSettingsStore().load()).advanceDelayMs, milliseconds);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();
      await _tap(tester, 'nav-exercise');
      expect(tester.widget<Slider>(delay).value, 2000);
      await _tap(tester, 'nav-appearance');
      expect(
        tester
            .widget<DropdownButton<NotationSystem>>(
              find.byKey(const ValueKey('notation-selector')),
            )
            .value,
        NotationSystem.numeric,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('appearance applies all themes and saves the sound preference', (
    tester,
  ) async {
    await _boot(tester);
    await _tap(tester, 'nav-appearance');
    for (final theme in AppThemeVariant.values) {
      await _tap(tester, 'theme-${theme.name}');
      expect(appThemeVariant.value, theme);
      expect((await AppPreferencesStore().load()).theme, theme);
      expect(find.byKey(const ValueKey('settings-appearance')), findsOneWidget);
    }
    await _tap(tester, 'nav-instrument');
    final sound = find.byKey(const ValueKey('sound-toggle'));
    final midiSource = find.byKey(const ValueKey('midi-source'));
    expect(
      tester.getRect(sound).top,
      lessThan(tester.getRect(midiSource).top),
      reason: 'Piano sound must be the first item in Instrument settings',
    );
    expect(tester.widget<SwitchListTile>(sound).value, isFalse);
    await _tap(tester, 'sound-toggle');
    expect(tester.widget<SwitchListTile>(sound).value, isTrue);
    expect((await AppPreferencesStore().load()).soundEnabled, isTrue);
    await _tap(tester, 'sound-toggle');
    expect(tester.widget<SwitchListTile>(sound).value, isFalse);
    expect((await AppPreferencesStore().load()).soundEnabled, isFalse);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    appThemeVariant.value = AppThemeVariant.coral;
    await tester.pumpWidget(const NoteLearnApp());
    await tester.pumpAndSettle();
    expect(appThemeVariant.value, AppThemeVariant.monochrome);
    await _tap(tester, 'nav-instrument');
    expect(tester.widget<SwitchListTile>(sound).value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'desktop settings pages have no extra checkbox/radio icons and Live Preview never jumps on hover',
    (tester) async {
      await _boot(tester, size: const Size(1280, 900));
      tester.binding.platformDispatcher.localesTestValue = const [Locale('ru')];
      await tester.pumpAndSettle();

      for (final page in ['exercise', 'instrument', 'appearance']) {
        await _tap(tester, 'nav-$page');
        final pageScope = find.byKey(ValueKey('settings-$page'));
        for (final icon in const [
          Icons.check_box_rounded,
          Icons.check_box_outline_blank_rounded,
          Icons.radio_button_checked_rounded,
          Icons.radio_button_unchecked_rounded,
        ]) {
          expect(
            find.descendant(of: pageScope, matching: find.byIcon(icon)),
            findsNothing,
            reason: 'Unexpected $icon inside settings-$page',
          );
        }
      }

      await _tap(tester, 'nav-exercise');
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(10, 10));
      await tester.pumpAndSettle();

      final previewStaffFinder = find.descendant(
        of: find.byKey(const ValueKey('key-scale-preview')),
        matching: find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.painter is StaffPainter,
        ),
      );

      Future<void> centerKeyGrid() async {
        await Scrollable.ensureVisible(
          tester.element(find.byKey(const ValueKey('key-signature-0'))),
          alignment: 0.5,
        );
        await tester.pumpAndSettle();
      }

      Future<void> verifyZeroHoverJump() async {
        await centerKeyGrid();
        final basePreviewRect = tester.getRect(
          find.byKey(const ValueKey('key-scale-preview')),
        );
        final basePreviewStaffRect = tester.getRect(previewStaffFinder);
        final baseAccidentalsRect = tester.getRect(
          find.byKey(const ValueKey('accidentals-key-only')),
        );

        for (final def in keySignatureDefinitions) {
          final keyRect = tester.getRect(
            find.byKey(ValueKey('key-signature-${def.accidentals}')),
          );
          await mouse.moveTo(keyRect.center);
          await tester.pump(const Duration(milliseconds: 50));
          expect(_preview(tester).keySignature, def.accidentals);
          expect(
            tester.getRect(find.byKey(const ValueKey('key-scale-preview'))),
            basePreviewRect,
            reason: 'Preview container jumped on key ${def.accidentals}',
          );
          expect(
            tester.getRect(previewStaffFinder),
            basePreviewStaffRect,
            reason: 'Preview staff jumped on key ${def.accidentals}',
          );
          expect(
            tester.getRect(find.byKey(const ValueKey('accidentals-key-only'))),
            baseAccidentalsRect,
            reason: 'Page shifted on key ${def.accidentals}',
          );
        }

        // Moving into the 6px gap between adjacent key cards must NOT snap back to 0!
        final keyMinus7 = tester.getRect(
          find.byKey(const ValueKey('key-signature--7')),
        );
        final keyMinus6 = tester.getRect(
          find.byKey(const ValueKey('key-signature--6')),
        );
        await mouse.moveTo(keyMinus7.center);
        await tester.pump();
        expect(_preview(tester).keySignature, -7);
        await mouse.moveTo(
          Offset((keyMinus7.right + keyMinus6.left) / 2, keyMinus7.center.dy),
        );
        await tester.pump();
        expect(_preview(tester).keySignature, -7);
      }

      // 1) Scale preview hover stability in Russian locale + Solfège notation
      await _tap(tester, 'nav-appearance');
      final dropdown = tester.widget<DropdownButton<NotationSystem>>(
        find.byKey(const ValueKey('notation-selector')),
      );
      final solfegeLabel =
          (dropdown.items!
                      .firstWhere((item) => item.value == NotationSystem.solfege)
                      .child
                  as Text)
              .data!;
      await _tap(tester, 'notation-selector');
      await tester.tap(find.text(solfegeLabel).last);
      await tester.pumpAndSettle();
      await _tap(tester, 'nav-exercise');
      await verifyZeroHoverJump();

      // 2) Chord preview hover stability (including 9th chords)
      await mouse.moveTo(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('exercise-mode-chordQuiz')), findsOneWidget);
      await _tap(tester, 'exercise-mode-chordsStaff');
      await _tap(tester, 'chord-quality-major9');
      await verifyZeroHoverJump();
    },
  );
}
