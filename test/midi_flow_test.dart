import 'dart:async';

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

StaffPainter staff(WidgetTester tester) =>
    tester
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

Future<void> emit(WidgetTester tester, Map<String, Object> event) async {
  tester.binding.channelBuffers.push(
    _events.name,
    const StandardMethodCodec().encodeSuccessEnvelope(event),
    (_) {},
  );
  await tester.pump();
  await tester.pump();
}

Future<void> boot(
  WidgetTester tester, {
  Map<String, Object> preferences = const {},
  required Future<Object?> Function(MethodCall) handler,
}) async {
  SharedPreferences.setMockInitialValues({
    'app_preferences.soundEnabled': false,
    ...preferences,
  });
  tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
  await tester.binding.setSurfaceSize(const Size(1280, 720));
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_methods, handler);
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

Future<void> openInstrument(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('nav-instrument')));
  await tester.pumpAndSettle();
}

Future<void> openPractice(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('nav-practice')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('source discovery keeps the connected MIDI input playable', (
    tester,
  ) async {
    final refresh = Completer<Object?>();
    var fetches = 0;
    await boot(
      tester,
      preferences: {'quiz_settings.autoAdvance': false},
      handler: (call) async {
        if (call.method != 'getSources') return null;
        return ++fetches == 1 ? [_source] : refresh.future;
      },
    );
    final target = staff(tester).note!;
    await emit(tester, {'type': 'sourcesChanged'});
    await emit(tester, {
      'type': 'noteOn',
      'note': target.pitch.midiNumber,
      'velocity': 100,
      'channel': 0,
      'sourceId': 101,
    });
    final playedWhileRefreshing = staff(tester).secondaryPitch;
    refresh.complete([_source]);
    await tester.pumpAndSettle();
    expect(playedWhileRefreshing, target.pitch);
    expect(staff(tester).note, same(target));
    expect(staff(tester).secondaryPitch, target.pitch);
  });

  testWidgets('source discovery keeps the screen keyboard playable', (
    tester,
  ) async {
    final refresh = Completer<Object?>();
    var fetches = 0;
    await boot(
      tester,
      preferences: {'quiz_settings.autoAdvance': false},
      handler: (call) async {
        if (call.method != 'getSources') return null;
        return ++fetches == 1 ? [] : refresh.future;
      },
    );
    final target = staff(tester).note!;
    await emit(tester, {'type': 'sourcesChanged'});
    final keyRect = tester.getRect(
      find.byKey(ValueKey('piano-key-${target.pitch.midiNumber}')),
    );
    await tester.tapAt(Offset(keyRect.center.dx, keyRect.bottom - 8));
    await tester.pump();
    final playedWhileRefreshing = staff(tester).secondaryPitch;
    refresh.complete([]);
    await tester.pumpAndSettle();
    expect(playedWhileRefreshing, target.pitch);
    expect(staff(tester).note, same(target));
  });

  testWidgets('wrong flat note keeps its spelling', (tester) async {
    await boot(
      tester,
      preferences: {
        'quiz_settings.keySignature': -2,
        'app_preferences.fit88': true,
        'quiz_settings.notation': 'english',
        'quiz_settings.autoAdvance': false,
      },
      handler: (call) async => call.method == 'getSources' ? [_source] : null,
    );
    final target = staff(tester).note!.pitch;
    final midi = target.midiNumber % 12 == 3 ? 58 : 63;
    final name = midi == 58 ? 'B♭3' : 'E♭4';
    await emit(tester, {
      'type': 'noteOn',
      'note': midi,
      'velocity': 100,
      'channel': 0,
      'sourceId': 101,
    });
    expect(staff(tester).secondaryPitch!.accidental, -1);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
      contains(name),
    );
    final keySemantics = tester.widget<Semantics>(
      find
          .descendant(
            of: find.byKey(ValueKey('piano-key-$midi')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(keySemantics.properties.label, name);
  });

  testWidgets('correct exact-octave answers retain the target spelling', (
    tester,
  ) async {
    await boot(
      tester,
      preferences: {
        'quiz_settings.keySignature': 7,
        'quiz_settings.autoAdvance': false,
      },
      handler: (call) async => call.method == 'getSources' ? [_source] : null,
    );
    final target = staff(tester).note!.pitch;
    await emit(tester, {
      'type': 'noteOn',
      'note': target.midiNumber,
      'velocity': 100,
      'channel': 0,
      'sourceId': 101,
    });
    expect(staff(tester).secondaryPitch, target);
  });

  testWidgets(
    'device notifications during a connection preserve the chosen source',
    (tester) async {
      final connecting = Completer<Object?>();
      await boot(
        tester,
        handler: (call) async {
          if (call.method == 'getSources') {
            return [
              _source,
              {'id': 202, 'name': 'Second keyboard'},
            ];
          }
          if (call.method == 'selectSource' && call.arguments['id'] == 202) {
            return connecting.future;
          }
          return null;
        },
      );
      await openInstrument(tester);
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .onChanged!('midi:202');
      await tester.pump();
      await emit(tester, {'type': 'sourcesChanged'});
      connecting.complete();
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'midi:202',
      );
    },
  );

  testWidgets('failed MIDI connection leaves the screen keyboard usable', (
    tester,
  ) async {
    await boot(
      tester,
      handler: (call) async {
        if (call.method == 'getSources') return [_source];
        if (call.method == 'selectAllSources' ||
            call.method == 'selectSource') {
          throw PlatformException(code: 'source_missing');
        }
        return null;
      },
    );
    expect(find.textContaining('Could not connect MIDI'), findsOneWidget);
    await openInstrument(tester);
    final dropdown = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(dropdown.value, 'screen');
  });

  testWidgets('switching input cancels the previous answer timer', (
    tester,
  ) async {
    await boot(
      tester,
      handler: (call) async => call.method == 'getSources' ? [_source] : null,
    );
    await emit(tester, {
      'type': 'noteOn',
      'note': staff(tester).note!.pitch.midiNumber,
      'velocity': 100,
      'channel': 0,
      'sourceId': 101,
    });
    expect(staff(tester).secondaryPitch, isNotNull);
    await openInstrument(tester);
    tester
        .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
        .onChanged!('screen');
    await tester.pumpAndSettle();
    await openPractice(tester);
    final next = staff(tester).note;
    await tester.pump(const Duration(seconds: 2));
    expect(staff(tester).note, same(next));
    expect(staff(tester).secondaryPitch, isNull);
  });

  testWidgets('source refresh preserves the current exercise and hint', (
    tester,
  ) async {
    var connections = 0;
    await boot(
      tester,
      handler: (call) async {
        if (call.method == 'getSources') return [_source];
        if (call.method == 'selectAllSources') connections++;
        return null;
      },
    );
    final target = staff(tester).note;
    await tester.tap(find.byTooltip('Show note'));
    await tester.pump();
    await emit(tester, {'type': 'sourcesChanged'});
    await tester.pumpAndSettle();
    expect(staff(tester).note, same(target));
    expect(find.byTooltip('Hide note'), findsOneWidget);
    expect(connections, 1);
  });

  testWidgets(
    'explicit screen selection survives device removal, return and relaunch',
    (tester) async {
      var sources = <Map<String, Object>>[_source];
      await boot(
        tester,
        handler: (call) async => call.method == 'getSources' ? sources : null,
      );
      await openInstrument(tester);
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .onChanged!('screen');
      await tester.pumpAndSettle();
      sources = [];
      await emit(tester, {'type': 'sourcesChanged'});
      await tester.pumpAndSettle();
      sources = [_source];
      await emit(tester, {'type': 'sourcesChanged'});
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'screen',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();
      await openInstrument(tester);
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'screen',
      );
    },
  );

  testWidgets('late source refresh cannot overwrite a newer result', (
    tester,
  ) async {
    final pending = Completer<Object?>();
    var fetches = 0;
    await boot(
      tester,
      handler: (call) async {
        if (call.method != 'getSources') return null;
        fetches++;
        if (fetches == 2) return pending.future;
        return fetches == 1
            ? [_source]
            : [
                {'id': 202, 'name': 'New keyboard'},
              ];
      },
    );
    await openInstrument(tester);
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pump();
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();
    pending.complete([_source]);
    await tester.pumpAndSettle();
    final dropdown = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(dropdown.value, 'all');
    expect(dropdown.items!.map((item) => item.value).toList(), [
      'screen',
      'all',
      'midi:202',
    ]);
  });

  testWidgets(
    'all MIDI devices mode receives notes from a keyboard sorted after an audio interface',
    (tester) async {
      var selectAllCalls = 0;
      await boot(
        tester,
        preferences: {'quiz_settings.autoAdvance': false},
        handler: (call) async {
          if (call.method == 'getSources') {
            return [
              {'id': 101, 'name': 'MiniFuse 2'},
              {'id': 202, 'name': 'Studiologic SL88'},
            ];
          }
          if (call.method == 'selectAllSources') selectAllCalls++;
          return null;
        },
      );
      expect(selectAllCalls, 1);
      final target = staff(tester).note!;
      await emit(tester, {
        'type': 'noteOn',
        'note': target.pitch.midiNumber,
        'velocity': 100,
        'channel': 0,
        'sourceId': 202,
        'sourceName': 'Studiologic SL88',
      });
      expect(staff(tester).secondaryPitch, target.pitch);

      await openInstrument(tester);
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'all',
      );
    },
  );

  testWidgets(
    'pinned MIDI source persists across relaunches and matches by name if id changes',
    (tester) async {
      var sources = <Map<String, Object>>[
        {'id': 101, 'name': 'MiniFuse 2'},
        {'id': 202, 'name': 'Studiologic SL88'},
      ];
      final selectedIds = <int>[];
      await boot(
        tester,
        preferences: {'quiz_settings.autoAdvance': false},
        handler: (call) async {
          if (call.method == 'getSources') return sources;
          if (call.method == 'selectSource') {
            selectedIds.add(call.arguments['id'] as int);
          }
          return null;
        },
      );
      await openInstrument(tester);
      tester
          .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
          .onChanged!('midi:202');
      await tester.pumpAndSettle();
      expect(selectedIds, [202]);

      await openPractice(tester);
      final target = staff(tester).note!;
      // Notes from the unselected audio interface are ignored.
      await emit(tester, {
        'type': 'noteOn',
        'note': target.pitch.midiNumber,
        'velocity': 100,
        'channel': 0,
        'sourceId': 101,
      });
      expect(staff(tester).secondaryPitch, isNull);

      // Simulate relaunch after plugging Studiologic into another USB port (new id).
      sources = [
        {'id': 101, 'name': 'MiniFuse 2'},
        {'id': 303, 'name': 'Studiologic SL88'},
      ];
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();
      expect(selectedIds.last, 303);
      await openInstrument(tester);
      expect(
        tester
            .widget<DropdownButton<String>>(find.byType(DropdownButton<String>))
            .value,
        'midi:303',
      );
    },
  );

  testWidgets(
    'hot-plugging a second MIDI device in all-devices mode keeps current note and connects it',
    (tester) async {
      var sources = <Map<String, Object>>[
        {'id': 101, 'name': 'MiniFuse 2'},
      ];
      var selectAllCalls = 0;
      await boot(
        tester,
        preferences: {'quiz_settings.autoAdvance': false},
        handler: (call) async {
          if (call.method == 'getSources') return sources;
          if (call.method == 'selectAllSources') selectAllCalls++;
          return null;
        },
      );
      final target = staff(tester).note!;
      sources = [
        {'id': 101, 'name': 'MiniFuse 2'},
        {'id': 202, 'name': 'Studiologic SL88'},
      ];
      await emit(tester, {'type': 'sourcesChanged'});
      await tester.pumpAndSettle();
      expect(selectAllCalls, 2);
      expect(staff(tester).note, same(target));

      await emit(tester, {
        'type': 'noteOn',
        'note': target.pitch.midiNumber,
        'velocity': 95,
        'channel': 0,
        'sourceId': 202,
      });
      expect(staff(tester).secondaryPitch, target.pitch);
    },
  );

  testWidgets('zero velocity and notes from another source are ignored', (
    tester,
  ) async {
    await boot(
      tester,
      handler: (call) async => call.method == 'getSources' ? [_source] : null,
    );
    for (final event in [
      {
        'type': 'noteOn',
        'note': 60,
        'velocity': 0,
        'channel': 0,
        'sourceId': 101,
      },
      {
        'type': 'noteOn',
        'note': 60,
        'velocity': 100,
        'channel': 0,
        'sourceId': 202,
      },
    ]) {
      await emit(tester, event);
      expect(staff(tester).secondaryPitch, isNull);
    }
  });
}
