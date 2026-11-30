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
const _source = {'id': 101, 'name': 'Test keyboard'};

Future<void> _boot(
  WidgetTester tester, {
  bool midi = false,
  Size size = const Size(1280, 720),
  Map<String, Object> preferences = const {},
}) async {
  SharedPreferences.setMockInitialValues({
    'app_preferences.soundEnabled': false,
    'quiz_settings.notation': 'english',
    ...preferences,
  });
  tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
  await tester.binding.setSurfaceSize(size);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    _methods,
    (call) async =>
        call.method == 'getSources' ? (midi ? [_source] : []) : null,
  );
  messenger.setMockMethodCallHandler(_events, (_) async => null);
  messenger.setMockMethodCallHandler(_audio, (_) async => null);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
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

Set<int> _visibleKeys(WidgetTester tester) {
  return tester
      .widgetList(
        find.byWidgetPredicate(
          (widget) =>
              widget.key is ValueKey<String> &&
              (widget.key! as ValueKey<String>).value.startsWith('piano-key-'),
        ),
      )
      .map(
        (widget) =>
            int.parse((widget.key! as ValueKey<String>).value.substring(10)),
      )
      .toSet();
}

StaffPainter _staff(WidgetTester tester) {
  return tester
          .widget<CustomPaint>(
            find
                .byWidgetPredicate(
                  (widget) =>
                      widget is CustomPaint && widget.painter is StaffPainter,
                )
                .first,
          )
          .painter!
      as StaffPainter;
}

Semantics _keySemantics(WidgetTester tester, int midi) =>
    tester.widget<Semantics>(
      find
          .descendant(
            of: find.byKey(ValueKey('piano-key-$midi')),
            matching: find.byType(Semantics),
          )
          .first,
    );

Future<void> _emit(WidgetTester tester, int midi) async {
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
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> _toggleOctave(WidgetTester tester, int octave) async {
  await tester.tap(find.byKey(ValueKey('octave-$octave')));
  await tester.pumpAndSettle();
}

final _octave4Keys = {for (var midi = 60; midi <= 71; midi++) midi};
final _octave4And5Keys = {for (var midi = 60; midi <= 83; midi++) midi};
final _fullKeys = {for (var midi = 21; midi <= 108; midi++) midi};

Semantics _control(WidgetTester tester, String key) =>
    tester.widget<Semantics>(find.byKey(ValueKey(key)));

Future<void> _tapKey(WidgetTester tester, int midi) async {
  final key = tester.getRect(find.byKey(ValueKey('piano-key-$midi')));
  await tester.tapAt(Offset(key.center.dx, key.bottom - 8));
  await tester.pump();
}

Future<void> _fit(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
  await tester.pumpAndSettle();
}

Future<void> _relaunch(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
  await tester.pumpWidget(const NoteLearnApp());
  await tester.pumpAndSettle();
}

void main() {
  for (final size in const [Size(1280, 720), Size(390, 844)]) {
    testWidgets(
      'Fit 88 and reachable exercise octaves work cleanly at ${size.width}',
      (tester) async {
        // Treble clef: octaves 3..7 are reachable (including C7!), 0..2 disabled.
        await _boot(
          tester,
          size: size,
          preferences: {'app_preferences.selectedOctaveMask': 1 << 4},
        );
        expect(_visibleKeys(tester), _octave4Keys);
        expect(_control(tester, 'keyboard-fit').properties.toggled, isFalse);
        expect(_control(tester, 'octave-0').properties.enabled, isFalse);
        expect(_control(tester, 'octave-7').properties.enabled, isTrue);
        expect(_control(tester, 'octave-4').properties.enabled, isFalse);
        expect(_control(tester, 'octave-5').properties.enabled, isTrue);
        expect(find.byKey(const ValueKey('middle-c-dot')), findsOneWidget);

        await _toggleOctave(tester, 5);
        expect(_control(tester, 'octave-5').properties.toggled, isTrue);
        expect(_visibleKeys(tester), _octave4And5Keys);

        await _toggleOctave(tester, 7);
        expect(_control(tester, 'octave-7').properties.toggled, isTrue);
        await _toggleOctave(tester, 7);
        expect(_control(tester, 'octave-7').properties.toggled, isFalse);

        final current = _staff(tester).note;
        await _fit(tester);
        expect(_visibleKeys(tester), _fullKeys);
        expect(_control(tester, 'keyboard-fit').properties.toggled, isTrue);
        expect(_staff(tester).note, same(current));
        expect(_keySemantics(tester, 108).properties.label, 'C8');

        await _relaunch(tester);
        expect(_visibleKeys(tester), _fullKeys);
        for (var octave = 0; octave < 8; octave++) {
          expect(
            _control(tester, 'octave-$octave').properties.toggled,
            {4, 5}.contains(octave),
          );
        }
        await _fit(tester);
        expect(_visibleKeys(tester), _octave4And5Keys);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final useMidi in [false, true]) {
    testWidgets(
      'selected octaves constrain ${useMidi ? 'MIDI' : 'screen'} practice',
      (tester) async {
        await _boot(
          tester,
          midi: useMidi,
          preferences: {
            'app_preferences.selectedOctaveMask': (1 << 3) | (1 << 5),
            'quiz_settings.advanceDelayMs': 500,
          },
        );
        for (var question = 0; question < 8; question++) {
          final target = _staff(tester).note!;
          final midi = target.pitch.midiNumber;
          expect(
            midi,
            anyOf(inInclusiveRange(48, 59), inInclusiveRange(72, 83)),
          );
          if (useMidi) {
            await _emit(tester, midi);
          } else {
            await _tapKey(tester, midi);
          }
          expect(_keySemantics(tester, midi).properties.selected, isTrue);
          final answered = _staff(tester);
          expect(answered.note, same(target));
          expect(answered.secondaryPitch, target.pitch);
          expect(answered.secondaryIsError, isFalse);
          expect(answered.secondaryNoteColor, AppPalette.success);
          await tester.pump(const Duration(seconds: 1));
          expect(_staff(tester).note, isNot(same(target)));
          expect(_staff(tester).secondaryPitch, isNull);
        }
      },
    );
  }
}
