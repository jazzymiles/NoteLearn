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

void main() {
  for (final size in const [Size(1280, 720), Size(390, 844)]) {
    testWidgets(
      'Fit shows all 88 keys and restores the viewport at ${size.width}',
      (tester) async {
        await _boot(tester, size: size);
        await tester.tap(find.byKey(const ValueKey('octave-2')));
        await tester.pumpAndSettle();
        final originalKeys = _visibleKeys(tester);
        final originalNote = _staff(tester).note;
        await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
        await tester.pumpAndSettle();
        expect(_visibleKeys(tester), {
          for (var midi = 21; midi <= 108; midi++) midi,
        });
        expect(_staff(tester).note, same(originalNote));
        expect(
          tester
              .widget<Text>(
                find.byKey(const ValueKey('keyboard-visible-range')),
              )
              .data,
          'A0–C8',
        );
        expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('octave-next')))
              .onPressed,
          isNull,
        );
        expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('octave-previous')))
              .onPressed,
          isNull,
        );
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        expect(_visibleKeys(tester).length, 88);
        await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
        await tester.pumpAndSettle();
        expect(_visibleKeys(tester), originalKeys);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('octave tabs zoom into an octave from Fit mode', (tester) async {
    await _boot(tester);
    await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('octave-3')));
    await tester.pumpAndSettle();
    expect(_visibleKeys(tester).length, lessThan(88));
    expect(_visibleKeys(tester).reduce((a, b) => a < b ? a : b), 48);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Fit preserves MIDI highlighting without changing the saved viewport',
    (tester) async {
      await _boot(
        tester,
        midi: true,
        preferences: {'midi_keyboard_profile.101.mode': 'exact'},
      );
      await tester.tap(find.byKey(const ValueKey('octave-3')));
      await tester.pumpAndSettle();
      final originalKeys = _visibleKeys(tester);
      await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
      await tester.pumpAndSettle();
      for (final midi in [21, 108]) {
        await _emit(tester, midi);
        expect(_visibleKeys(tester).length, 88);
        expect(_keySemantics(tester, midi).properties.selected, isTrue);
        expect(_keySemantics(tester, midi).properties.enabled, isFalse);
      }
      await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
      await tester.pumpAndSettle();
      expect(_visibleKeys(tester), originalKeys);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('both ends of the fitted piano remain playable', (tester) async {
    await _boot(tester);
    await tester.tap(find.byKey(const ValueKey('keyboard-fit')));
    await tester.pumpAndSettle();
    for (final midi in [21, 108]) {
      final rect = tester.getRect(find.byKey(ValueKey('piano-key-$midi')));
      await tester.tapAt(Offset(rect.center.dx, rect.bottom - 15));
      await tester.pump();
      expect(_keySemantics(tester, midi).properties.selected, isTrue);
    }
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(1280, 720), Size(390, 844)]) {
    testWidgets('all 88 keys remain reachable at width ${size.width}', (
      tester,
    ) async {
      await _boot(tester, size: size);
      final reachable = <int>{};
      for (var octave = 0; octave <= 7; octave++) {
        await tester.tap(find.byKey(ValueKey('octave-$octave')));
        await tester.pumpAndSettle();
        final visible = _visibleKeys(tester);
        reachable.addAll(visible);
        expect(visible.length, lessThanOrEqualTo(size.width < 500 ? 13 : 37));
        expect(tester.takeException(), isNull);
      }
      expect(reachable, {for (var midi = 21; midi <= 108; midi++) midi});
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('octave-next')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const ValueKey('octave-0')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('octave-previous')))
            .onPressed,
        isNull,
      );
    });
  }

  testWidgets(
    'next exercise reveals its actual MIDI key after manual navigation',
    (tester) async {
      await _boot(tester);
      expect(
        _visibleKeys(tester),
        contains(_staff(tester).note!.pitch.midiNumber),
      );
      await tester.tap(find.byKey(const ValueKey('octave-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('next-note')));
      await tester.pumpAndSettle();
      expect(
        _visibleKeys(tester),
        contains(_staff(tester).note!.pitch.midiNumber),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('screen key taps submit the actual MIDI note', (tester) async {
    await _boot(tester);
    final target = _staff(tester).note!.pitch.midiNumber;
    expect(_keySemantics(tester, target).properties.enabled, isTrue);
    await tester.tap(find.byKey(ValueKey('piano-key-$target')));
    await tester.pump();
    expect(_keySemantics(tester, target).properties.selected, isTrue);
    expect(_staff(tester).secondaryPitch, isNotNull);
    expect(tester.takeException(), isNull);
  });

  for (final spelling in [
    (midi: 59, signature: -7, name: 'C♭4'),
    (midi: 60, signature: 7, name: 'B♯3'),
  ]) {
    testWidgets('${spelling.name} reveals and names its physical piano key', (
      tester,
    ) async {
      await _boot(
        tester,
        midi: true,
        size: const Size(390, 844),
        preferences: {
          'quiz_settings.keySignature': spelling.signature,
          'midi_keyboard_profile.101.mode': 'calibratedRange',
          'midi_keyboard_profile.101.min': spelling.midi,
          'midi_keyboard_profile.101.max': spelling.midi,
        },
      );
      expect(_visibleKeys(tester), contains(spelling.midi));
      expect(
        _keySemantics(tester, spelling.midi).properties.label,
        spelling.name,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'MIDI monitoring reveals the played octave and disables screen taps',
    (tester) async {
      await _boot(tester, midi: true);
      final targetMidi = _staff(tester).note!.pitch.midiNumber;
      expect(_keySemantics(tester, targetMidi).properties.enabled, isFalse);
      await tester.tap(find.byKey(ValueKey('piano-key-$targetMidi')));
      await tester.pump();
      expect(_staff(tester).secondaryPitch, isNull);
      // Choose an incorrect note in the first octave so no advance timer runs.
      final playedMidi = targetMidi % 12 == 9 ? 22 : 21;
      await _emit(tester, playedMidi);
      expect(_visibleKeys(tester), contains(playedMidi));
      expect(_keySemantics(tester, playedMidi).properties.selected, isTrue);
      expect(_keySemantics(tester, playedMidi).properties.enabled, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('calibrated keys stay clear while unavailable keys are dimmed', (
    tester,
  ) async {
    await _boot(
      tester,
      midi: true,
      preferences: {
        'midi_keyboard_profile.101.mode': 'calibratedRange',
        'midi_keyboard_profile.101.min': 60,
        'midi_keyboard_profile.101.max': 72,
      },
    );
    await tester.tap(find.byKey(const ValueKey('octave-4')));
    await tester.pumpAndSettle();
    double opacity(int midi) => tester
        .widget<AnimatedOpacity>(
          find.descendant(
            of: find.byKey(ValueKey('piano-key-$midi')),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(opacity(60), 1);
    expect(opacity(73), 0.3);
    expect(tester.takeException(), isNull);
  });
}
