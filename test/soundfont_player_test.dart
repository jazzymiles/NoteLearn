import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notelearn/src/soundfont_player.dart';

void main() {
  for (final disposeWhileLoading in [false, true]) {
    test(
      'pending playback is cancelled on ${disposeWhileLoading ? "dispose" : "mute"}',
      () async {
        const channel = MethodChannel('notelearn/audio/methods');
        final initialized = Completer<void>();
        final started = Completer<void>();
        final calls = <MethodCall>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
              calls.add(call);
              if (call.method == 'initialize') {
                started.complete();
                await initialized.future;
              }
              return null;
            });
        final player = SoundFontPlayer();
        addTearDown(() {
          player.dispose();
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
        });
        final playing = player.playNote(60);
        await started.future;
        final muting = disposeWhileLoading ? null : player.setEnabled(false);
        if (disposeWhileLoading) player.dispose();
        initialized.complete();
        await playing;
        await muting;
        expect(calls.where((call) => call.method == 'noteOn'), isEmpty);
      },
    );
  }

  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'rapid mute and unmute stops voices whose timers were cancelled',
    (tester) async {
      const channel = MethodChannel('notelearn/audio/methods');
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        return null;
      });
      final player = SoundFontPlayer();
      addTearDown(() {
        player.dispose();
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
      });

      await player.playNote(60);
      calls.clear();
      final muting = player.setEnabled(false);
      final unmuting = player.setEnabled(true);
      await Future.wait([muting, unmuting]);

      expect(calls.where((call) => call.method == 'allNotesOff'), hasLength(1));
      expect(
        calls.lastWhere((call) => call.method == 'setMuted').arguments,
        containsPair('muted', false),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(calls.where((call) => call.method == 'noteOff'), isEmpty);
      await player.playNote(64);
      expect(calls.last.method, 'noteOn');
      expect(calls.last.arguments, containsPair('note', 64));
      player.dispose();
    },
  );

  test('soundfont initializes, plays notes and supports mute', () async {
    const channel = MethodChannel('notelearn/audio/methods');
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final player = SoundFontPlayer();
    await player.initialize(enabled: true);
    await player.playNote(60, velocity: 95);
    await player.setEnabled(false);
    player.dispose();

    expect(calls.map((call) => call.method), contains('initialize'));
    expect(calls.map((call) => call.method), contains('noteOn'));
    expect(calls.map((call) => call.method), contains('setMuted'));
    expect(calls.map((call) => call.method), contains('allNotesOff'));
    expect(
      calls.firstWhere((call) => call.method == 'initialize').arguments,
      containsPair('asset', 'assets/soundfonts/UprightPianoKW.sf2'),
    );
  });

  test(
    'bundled piano soundfont and CC0 license are packaged cleanly',
    () async {
      final sf2 = await rootBundle.load('assets/soundfonts/UprightPianoKW.sf2');
      expect(sf2.lengthInBytes, greaterThan(1024 * 1024));
      final header = String.fromCharCodes(sf2.buffer.asUint8List(0, 12));
      expect(header.substring(0, 4), 'RIFF');
      expect(header.substring(8, 12), 'sfbk');

      final license = await rootBundle.loadString(
        'assets/soundfonts/UprightPianoKW-LICENSE.txt',
      );
      expect(license, contains('Creative Commons CC0'));
      expect(
        () => rootBundle.load('assets/soundfonts/TimGM.sf2'),
        throwsFlutterError,
      );
    },
  );

  test('soundfont retries initialization after a channel failure', () async {
    const channel = MethodChannel('notelearn/audio/methods');
    final calls = <MethodCall>[];
    var initializationAttempts = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'initialize') {
            initializationAttempts += 1;
            if (initializationAttempts == 1) {
              throw PlatformException(code: 'audio_unavailable');
            }
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final player = SoundFontPlayer();
    await player.initialize(enabled: true);
    await player.playNote(64);
    player.dispose();

    expect(initializationAttempts, 2);
    expect(calls.map((call) => call.method), contains('noteOn'));
  });

  testWidgets('a failed repeated note still releases the previous voice', (
    tester,
  ) async {
    const channel = MethodChannel('notelearn/audio/methods');
    final calls = <MethodCall>[];
    var noteOnCount = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      if (call.method == 'noteOn' && ++noteOnCount == 2) {
        throw PlatformException(code: 'soundfont_error');
      }
      return null;
    });
    final player = SoundFontPlayer();
    addTearDown(() {
      player.dispose();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });

    await player.playNote(60);
    await tester.pump(const Duration(milliseconds: 100));
    await player.playNote(60);
    await tester.pump(const Duration(seconds: 1));

    final noteOffs = calls.where((call) => call.method == 'noteOff');
    expect(noteOffs, hasLength(1));
    expect(noteOffs.single.arguments, containsPair('note', 60));
  });

  testWidgets('note duration does not depend on a delayed native reply', (
    tester,
  ) async {
    const channel = MethodChannel('notelearn/audio/methods');
    final calls = <MethodCall>[];
    final noteOnReply = Completer<void>();
    final noteOnReceived = Completer<void>();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      if (call.method == 'noteOn') {
        noteOnReceived.complete();
        await noteOnReply.future;
      }
      return null;
    });
    final player = SoundFontPlayer();
    addTearDown(() {
      player.dispose();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    });

    final playing = player.playNote(64);
    await noteOnReceived.future;
    await tester.pump(const Duration(milliseconds: 900));
    final noteOffsBeforeReply = calls
        .where((call) => call.method == 'noteOff')
        .toList();
    noteOnReply.complete();
    await playing;

    expect(noteOffsBeforeReply, hasLength(1));
    expect(noteOffsBeforeReply.single.arguments, containsPair('note', 64));
    await tester.pump(const Duration(seconds: 1));
    expect(calls.where((call) => call.method == 'noteOff'), hasLength(1));
  });

  for (final disposeWhilePlaying in [false, true]) {
    testWidgets('a late note-on reply does not rearm playback after '
        '${disposeWhilePlaying ? "dispose" : "mute"}', (tester) async {
      const channel = MethodChannel('notelearn/audio/methods');
      final calls = <MethodCall>[];
      final noteOnReply = Completer<void>();
      final noteOnReceived = Completer<void>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        if (call.method == 'noteOn') {
          noteOnReceived.complete();
          await noteOnReply.future;
        }
        return null;
      });
      final player = SoundFontPlayer();
      addTearDown(() {
        player.dispose();
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        );
      });

      final playing = player.playNote(60);
      await noteOnReceived.future;
      if (disposeWhilePlaying) {
        player.dispose();
      } else {
        await player.setEnabled(false);
      }
      noteOnReply.complete();
      await playing;
      await tester.pump(const Duration(seconds: 1));

      expect(calls.where((call) => call.method == 'allNotesOff'), hasLength(1));
      expect(calls.where((call) => call.method == 'noteOff'), isEmpty);
    });
  }
}
