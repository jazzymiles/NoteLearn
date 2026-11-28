import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';
import 'package:notelearn/src/staff_painter.dart';

Future<void> _boot(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'app_preferences.soundEnabled': false,
    'quiz_settings.notation': 'english',
  });
  appThemeVariant.value = AppThemeVariant.coral;
  tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
  await tester.binding.setSurfaceSize(const Size(1280, 900));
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
      await _tap(tester, 'range-lower-0');
      await _tap(tester, 'range-upper-0');
      var saved = await QuizSettingsStore().load();
      expect(saved.lowerStaffRange, 0);
      expect(saved.upperStaffRange, 0);
      await _tap(tester, 'range-lower--3');
      await _tap(tester, 'range-upper-3');
      saved = await QuizSettingsStore().load();
      expect(saved.lowerStaffRange, -3);
      expect(saved.upperStaffRange, 3);
      expect(saved.clefs, ClefType.values);
      expect(saved.keySignatures.toSet(), {
        for (var key = -7; key <= 7; key++) key,
      });
      await _tap(tester, 'nav-practice');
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
      // Remove options independently; the last checked option cannot be removed.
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
      expect(find.byKey(const ValueKey('staff-range-label')), findsOneWidget);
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
    final sound = find.byKey(const ValueKey('sound-toggle'));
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
    await _tap(tester, 'nav-appearance');
    expect(tester.widget<SwitchListTile>(sound).value, isFalse);
    expect(tester.takeException(), isNull);
  });
}
