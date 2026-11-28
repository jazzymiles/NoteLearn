import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/staff_painter.dart';

const _methods = MethodChannel('notelearn/midi/methods');
const _events = MethodChannel('notelearn/midi/events');
const _audio = MethodChannel('notelearn/audio/methods');
const _profilePrefix = 'midi_keyboard_profile.101';

void main() {
  testWidgets('range mode starts calibration before changing the profile', (
    tester,
  ) async {
    await _boot(tester, hasRange: false);
    await _navigate(tester, 'instrument');
    await _tap(tester, 'validation-mode-calibratedRange');
    expect(find.byKey(const ValueKey('calibration-cancel')), findsOneWidget);
    _expectModeSelected('anyOctave');
    await _emitNote(tester, 60);
    await _emitNote(tester, 72);
    await tester.pumpAndSettle();
    _expectModeSelected('calibratedRange');
    await _expectStoredProfile('calibratedRange', 60, 72);
    await _tap(tester, 'calibration-clear');
    _expectModeSelected('exact');
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('$_profilePrefix.mode'), 'exact');
    expect(preferences.getInt('$_profilePrefix.min'), isNull);
    expect(preferences.getInt('$_profilePrefix.max'), isNull);
  });

  testWidgets('screen input cannot select a range it cannot calibrate', (
    tester,
  ) async {
    await _boot(tester, hasRange: false);
    await _navigate(tester, 'instrument');
    tester
        .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
        .onChanged!('screen');
    await tester.pumpAndSettle();
    final rangeChoice = tester.widget<InkWell>(
      find.byKey(const ValueKey('validation-mode-calibratedRange')),
    );
    expect(rangeChoice.onTap, isNull);
    _expectModeSelected('anyOctave');
  });

  for (final cancelByNavigation in [false, true]) {
    testWidgets(
      '${cancelByNavigation ? 'leaving Instrument' : 'Cancel'} discards only temporary calibration input',
      (tester) async {
        await _boot(tester);
        final originalTarget = _staff(tester).note;
        // The old calibration is deliberately outside the exercise. Starting
        // and cancelling must not activate it and leave an impossible target.
        expect(originalTarget!.pitch.midiNumber, greaterThan(30));
        await _navigate(tester, 'instrument');
        _expectModeSelected('anyOctave');
        await _tap(tester, 'calibration-start');
        await _emitNote(tester, 60);
        expect(
          find.byKey(const ValueKey('calibration-cancel')),
          findsOneWidget,
        );
        _expectModeSelected('anyOctave');
        await _expectStoredProfile('anyOctave', 21, 30);

        if (cancelByNavigation) {
          await _navigate(tester, 'practice');
        } else {
          await _tap(tester, 'calibration-cancel');
          expect(
            find.byKey(const ValueKey('calibration-start')),
            findsOneWidget,
          );
          _expectModeSelected('anyOctave');
          await _navigate(tester, 'practice');
        }
        _expectCleanPractice(tester);
        expect(_staff(tester).note, same(originalTarget));
        await tester.pump(const Duration(seconds: 2));
        expect(_staff(tester).note, same(originalTarget));
        await _expectStoredProfile('anyOctave', 21, 30);

        // Returning to the instrument must not resume the abandoned second step.
        await _navigate(tester, 'instrument');
        expect(find.byKey(const ValueKey('calibration-start')), findsOneWidget);
        expect(find.byKey(const ValueKey('calibration-cancel')), findsNothing);
        _expectModeSelected('anyOctave');
      },
    );
  }

  testWidgets('two calibration notes commit and persist the new device range', (
    tester,
  ) async {
    await _boot(tester, mode: 'exact');
    await _navigate(tester, 'instrument');
    await _tap(tester, 'calibration-start');
    await _emitNote(tester, 60);
    // A repeated or bounced first key must not finish calibration as [60, 60].
    await _emitNote(tester, 60);
    expect(find.byKey(const ValueKey('calibration-cancel')), findsOneWidget);
    _expectModeSelected('exact');
    await _expectStoredProfile('exact', 21, 30);

    await _emitNote(tester, 72);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('calibration-start')), findsOneWidget);
    expect(find.byKey(const ValueKey('calibration-cancel')), findsNothing);
    _expectModeSelected('calibratedRange');
    await _expectStoredProfile('calibratedRange', 60, 72);
    await _navigate(tester, 'practice');
    _expectCleanPractice(tester);
    final calibratedTarget = _staff(tester).note;
    expect(calibratedTarget, isNotNull);
    expect(calibratedTarget!.pitch.midiNumber, inInclusiveRange(60, 72));
    await tester.pump(const Duration(seconds: 2));
    expect(_staff(tester).note, same(calibratedTarget));
  });

  testWidgets('MIDI on settings pages sounds without grading or advancing', (
    tester,
  ) async {
    final calls = <MethodCall>[];
    await _boot(tester, soundEnabled: true, audioCalls: calls);
    final originalTarget = _staff(tester).note!;
    for (final page in ['exercise', 'instrument', 'appearance']) {
      await _navigate(tester, page);
      calls.clear();
      await _emitNote(tester, originalTarget.pitch.midiNumber);
      await tester.pump(const Duration(seconds: 2));
      final noteOns = calls.where((call) => call.method == 'noteOn').toList();
      expect(noteOns, hasLength(1), reason: 'MIDI should sound on $page');
      expect(
        noteOns.single.arguments,
        containsPair('note', originalTarget.pitch.midiNumber),
      );
      await _navigate(tester, 'practice');
      expect(_staff(tester).note, same(originalTarget));
      _expectCleanPractice(tester);
      // A hidden correct-answer timer must not resume after returning.
      await tester.pump(const Duration(seconds: 2));
      expect(_staff(tester).note, same(originalTarget));
    }
  });
}

Future<void> _boot(
  WidgetTester tester, {
  String mode = 'anyOctave',
  bool hasRange = true,
  bool soundEnabled = false,
  List<MethodCall>? audioCalls,
}) async {
  SharedPreferences.setMockInitialValues({
    'app_preferences.soundEnabled': soundEnabled,
    '$_profilePrefix.mode': mode,
    if (hasRange) '$_profilePrefix.min': 21,
    if (hasRange) '$_profilePrefix.max': 30,
  });
  appThemeVariant.value = AppThemeVariant.coral;
  tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
  await tester.binding.setSurfaceSize(const Size(1280, 900));
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_methods, (call) async {
    if (call.method == 'getSources') {
      return [
        {'id': 101, 'name': 'Test keyboard'},
      ];
    }
    return null;
  });
  messenger.setMockMethodCallHandler(_events, (_) async => null);
  messenger.setMockMethodCallHandler(_audio, (call) async {
    audioCalls?.add(call);
    return null;
  });
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    messenger.setMockMethodCallHandler(_methods, null);
    messenger.setMockMethodCallHandler(_events, null);
    messenger.setMockMethodCallHandler(_audio, null);
    tester.binding.platformDispatcher.clearLocalesTestValue();
    await tester.binding.setSurfaceSize(null);
    appThemeVariant.value = AppThemeVariant.coral;
  });
  await tester.pumpWidget(const NoteLearnApp());
  await tester.pumpAndSettle();
}

StaffPainter _staff(WidgetTester tester) =>
    tester
            .widget<CustomPaint>(find.byKey(const ValueKey('practice-staff')))
            .painter!
        as StaffPainter;

Future<void> _emitNote(WidgetTester tester, int midi) async {
  tester.binding.channelBuffers.push(
    _events.name,
    const StandardMethodCodec().encodeSuccessEnvelope({
      'type': 'noteOn',
      'note': midi,
      'velocity': 100,
      'channel': 0,
      'sourceId': 101,
    }),
    (_) {},
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final control = find.byKey(ValueKey(key));
  await tester.ensureVisible(control);
  await tester.tap(control);
  await tester.pumpAndSettle();
}

Future<void> _navigate(WidgetTester tester, String page) =>
    _tap(tester, 'nav-$page');

void _expectModeSelected(String mode) {
  expect(
    find.descendant(
      of: find.byKey(ValueKey('validation-mode-$mode')),
      matching: find.byIcon(Icons.radio_button_checked_rounded),
    ),
    findsOneWidget,
  );
}

Future<void> _expectStoredProfile(String mode, int min, int max) async {
  final preferences = await SharedPreferences.getInstance();
  expect(preferences.getString('$_profilePrefix.mode'), mode);
  expect(preferences.getInt('$_profilePrefix.min'), min);
  expect(preferences.getInt('$_profilePrefix.max'), max);
}

void _expectCleanPractice(WidgetTester tester) {
  expect(_staff(tester).secondaryPitch, isNull);
  expect(
    tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
    'Play the note on Test keyboard.',
  );
  expect(
    find.descendant(
      of: find.byKey(const ValueKey('studio-keyboard')),
      matching: find.text('MIDI input'),
    ),
    findsOneWidget,
  );
}
