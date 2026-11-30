import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/main.dart';
import 'package:notelearn/src/app_preferences.dart';
import 'package:notelearn/src/controllers/metronome_controller.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';
import 'package:notelearn/src/soundfont_player.dart';
import 'package:notelearn/src/staff_painter.dart';
import 'package:notelearn/src/ui/theme_presets.dart';

const _midiMethods = MethodChannel('notelearn/midi/methods');
const _midiEvents = MethodChannel('notelearn/midi/events');
const _audioMethods = MethodChannel('notelearn/audio/methods');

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

StaffPainter _practicePainter(WidgetTester tester) {
  return tester
          .widget<CustomPaint>(find.byKey(const ValueKey('practice-staff')))
          .painter!
      as StaffPainter;
}

void main() {
  group('Studio Metronome', () {
    test(
      'clicks accent on downbeat, stays independent of piano mute, and supports tap tempo',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        final audioCalls = <MethodCall>[];
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(_audioMethods, (call) async {
          audioCalls.add(call);
          return null;
        });
        addTearDown(
          () => messenger.setMockMethodCallHandler(_audioMethods, null),
        );

        final player = SoundFontPlayer();
        await player.setEnabled(false); // Piano muted!
        final metronome = MetronomeController(
          soundFontPlayer: player,
          initialBpm: 120,
          initialBeatsPerBar: 3,
        );
        addTearDown(() {
          metronome.dispose();
          player.dispose();
        });

        expect(metronome.isRunning, isFalse);
        expect(metronome.tapTempo(timestampMicros: 1_000_000), isNull);
        expect(metronome.tapTempo(timestampMicros: 1_600_000), 100);
        expect(metronome.bpm, 100);

        audioCalls.clear();
        metronome.start();
        await Future<void>.delayed(Duration.zero);
        expect(metronome.isRunning, isTrue);
        expect(metronome.currentBeat, 0);
        expect(audioCalls, hasLength(1));
        expect(audioCalls.single.method, 'startMetronome');
        expect((audioCalls.single.arguments as Map)['bpm'], 100);
        expect((audioCalls.single.arguments as Map)['beatsPerBar'], 3);

        metronome.stop();
        await Future<void>.delayed(Duration.zero);
        expect(metronome.isRunning, isFalse);
        expect(metronome.currentBeat, -1);
        expect(audioCalls.last.method, 'stopMetronome');

        await player.setEnabled(true);
        audioCalls.clear();
        await player.playChord(const [60, 64, 67]);
        final noteOns = audioCalls.where((c) => c.method == 'noteOn').toList();
        expect(noteOns, hasLength(3));
      },
    );

    testWidgets('metronome popover controls and persists tempo and accent', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'app_preferences.soundEnabled': false,
      });
      await tester.binding.setSurfaceSize(const Size(1280, 720));
      final audioCalls = <MethodCall>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        _midiMethods,
        (call) async => call.method == 'getSources' ? [] : null,
      );
      messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
      messenger.setMockMethodCallHandler(_audioMethods, (call) async {
        audioCalls.add(call);
        return null;
      });
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        messenger.setMockMethodCallHandler(_midiMethods, null);
        messenger.setMockMethodCallHandler(_midiEvents, null);
        messenger.setMockMethodCallHandler(_audioMethods, null);
        await tester.binding.setSurfaceSize(null);
        appThemeVariant.value = AppThemeVariant.coral;
      });

      await tester.pumpWidget(const NoteLearnApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('studio-metronome')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('metronome-popover')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('metronome-bpm-inc')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('metronome-accent-3')));
      await tester.pump();

      await tester.tap(find.byKey(const ValueKey('metronome-toggle')));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        audioCalls.where((c) => c.method == 'startMetronome'),
        isNotEmpty,
      );

      await tester.tap(find.byKey(const ValueKey('metronome-toggle')));
      await tester.pumpAndSettle();

      final saved = await AppPreferencesStore().load();
      expect(saved.metronomeBpm, 81);
      expect(saved.metronomeBeatsPerBar, 3);
    });
  });

  group('iOS Mobile v2 Layout, Alignment, 1-Octave Chords & 4-Button Quiz', () {
    test('white piano keys stay natural ivory across all dark themes', () {
      for (final variant in AppThemeVariant.values) {
        final palette = paletteForTheme(variant);
        expect(palette.whiteKey, const Color(0xFFFCFDF9));
      }
    });

    testWidgets(
      'defaults to Notes mode, aligns Mode/Title/Staff/Eye on one left axis, and has zero copywriting chatter',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': true,
          'quiz_settings.notation': 'english',
          'quiz_settings.clef': 'treble',
          'quiz_settings.keySignature': 0,
          'quiz_settings.autoAdvance': false,
        });
        await tester.binding.setSurfaceSize(const Size(390, 844));
        final playedMidis = <int>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          _midiMethods,
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
        messenger.setMockMethodCallHandler(_audioMethods, (call) async {
          if (call.method == 'noteOn') {
            playedMidis.add((call.arguments as Map)['note'] as int);
          }
          return null;
        });
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(_midiMethods, null);
          messenger.setMockMethodCallHandler(_midiEvents, null);
          messenger.setMockMethodCallHandler(_audioMethods, null);
          await tester.binding.setSurfaceSize(null);
          appThemeVariant.value = AppThemeVariant.coral;
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('mobile-topbar')), findsOneWidget);
        expect(find.byKey(const ValueKey('practice-feedback')), findsNothing);
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);
        expect(find.text('—'), findsNothing);

        // Exactly 1 octave (60..71) rendered.
        expect(_visibleKeys(tester), {for (var m = 60; m <= 71; m++) m});

        // Unified left-edge alignment check: Mode pill, Staff left barline, Eye button, and Revealed Title!
        final staffRect = tester.getRect(
          find.byKey(const ValueKey('practice-staff')),
        );
        final leftBarlineX = staffRect.left + staffRect.width * 0.055;
        final modeRect = tester.getRect(
          find.byKey(const ValueKey('practice-mode')),
        );
        final eyeRect = tester.getRect(
          find.byKey(const ValueKey('reveal-note')),
        );
        expect(modeRect.left, closeTo(leftBarlineX, 1.0));
        expect(eyeRect.left, closeTo(leftBarlineX, 1.0));

        await tester.tap(find.byKey(const ValueKey('reveal-note')));
        await tester.pumpAndSettle();
        final titleRect = tester.getRect(
          find.byKey(const ValueKey('target-note-name')),
        );
        expect(titleRect.left, closeTo(leftBarlineX, 1.0));
        expect(titleRect.top - modeRect.bottom, greaterThanOrEqualTo(14.0));
        await tester.tap(find.byKey(const ValueKey('reveal-note')));
        await tester.pumpAndSettle();

        // Step until we get a note >= C5 (72) to verify 1-octave pitch-class match + target-octave audio!
        for (var i = 0; i < 25; i++) {
          final current = _practicePainter(tester).note!;
          if (current.pitch.midiNumber >= 72) break;
          await tester.tap(find.byKey(const ValueKey('next-note')));
          await tester.pumpAndSettle();
        }
        final target = _practicePainter(tester).note!;
        final keyInSingleOctave = 60 + target.pitch.pitchClass;

        playedMidis.clear();
        final keyRect = tester.getRect(
          find.byKey(ValueKey('piano-key-$keyInSingleOctave')),
        );
        await tester.tapAt(Offset(keyRect.center.dx, keyRect.bottom - 6));
        await tester.pump(const Duration(milliseconds: 200));

        expect(playedMidis, [target.pitch.midiNumber]);
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);
      },
    );

    testWidgets(
      'keeps identical staff height across all 4 modes, supports 4-button Quiz, 1-octave Chords, and exact Symbol mode',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': true,
          'quiz_settings.notation': 'english',
          'quiz_settings.clef': 'treble',
          'quiz_settings.keySignature': 2,
          'quiz_settings.chordQualities': ['major7', 'minor7', 'dominant7'],
          'quiz_settings.chordInversions': ['root'],
          'quiz_settings.autoAdvance': false,
        });
        await tester.binding.setSurfaceSize(const Size(390, 844));
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          _midiMethods,
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
        messenger.setMockMethodCallHandler(_audioMethods, (_) async => null);
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(_midiMethods, null);
          messenger.setMockMethodCallHandler(_midiEvents, null);
          messenger.setMockMethodCallHandler(_audioMethods, null);
          await tester.binding.setSurfaceSize(null);
          appThemeVariant.value = AppThemeVariant.coral;
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();

        final notesStaffHeight = tester
            .getSize(find.byKey(const ValueKey('practice-staff')))
            .height;

        Future<void> selectMobileMode(ExerciseMode mode) async {
          await tester.tap(find.byKey(const ValueKey('practice-mode')));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(ValueKey('quick-mode-${mode.name}')));
          await tester.pumpAndSettle();
        }

        // 1) Switch to Quiz (4 buttons) -> staff height stays 100% identical!
        await selectMobileMode(ExerciseMode.chordQuiz);
        expect(
          tester.getSize(find.byKey(const ValueKey('practice-staff'))).height,
          closeTo(notesStaffHeight, 0.01),
        );
        expect(find.byKey(const ValueKey('mobile-chord-quiz')), findsOneWidget);
        expect(find.byKey(const ValueKey('mobile-keyboard')), findsNothing);
        for (var i = 0; i < 4; i++) {
          expect(
            find.byKey(ValueKey('chord-quiz-option-$i')),
            findsOneWidget,
          );
        }

        final quizChord = _practicePainter(tester).chord!;
        final targetSymbol = quizChord.symbol(
          NotationSystem.english,
          includeSlashBass: false,
        );
        var correctIdx = -1;
        var wrongIdx = -1;
        for (var i = 0; i < 4; i++) {
          final textWidget = tester.widget<Text>(
            find.descendant(
              of: find.byKey(ValueKey('chord-quiz-option-$i')),
              matching: find.byType(Text),
            ),
          );
          if (textWidget.data == targetSymbol) {
            correctIdx = i;
          } else {
            wrongIdx = i;
          }
        }
        expect(correctIdx, isNonNegative);
        expect(wrongIdx, isNonNegative);

        await tester.tap(find.byKey(ValueKey('chord-quiz-option-$wrongIdx')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);

        await tester.tap(find.byKey(ValueKey('chord-quiz-option-$correctIdx')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);
        expect(
          (await QuizSettingsStore().load()).exerciseMode,
          ExerciseMode.chordQuiz,
        );

        // 2) Switch to Chords (Staff) -> 1 single octave (60..71) & identical staff height!
        await selectMobileMode(ExerciseMode.chordsStaff);
        expect(
          tester.getSize(find.byKey(const ValueKey('practice-staff'))).height,
          closeTo(notesStaffHeight, 0.01),
        );
        expect(_visibleKeys(tester), {for (var m = 60; m <= 71; m++) m});

        final staffChord = _practicePainter(tester).chord!;
        final targetPcs = staffChord.pitchClasses;
        final wrongKey = [
          for (var m = 60; m <= 71; m++)
            if (!targetPcs.contains(m % 12)) m,
        ].first;
        // Tap 4 keys with wrong note -> shows clear icon, then auto-resets after 750ms!
        final fourAttempt = <int>{wrongKey};
        for (var m = 60; m <= 71 && fourAttempt.length < staffChord.notes.length; m++) {
          fourAttempt.add(m);
        }
        for (final key in fourAttempt) {
          final rect = tester.getRect(find.byKey(ValueKey('piano-key-$key')));
          await tester.tapAt(Offset(rect.center.dx, rect.bottom - 6));
          await tester.pump();
        }
        expect(find.byKey(const ValueKey('clear-chord')), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 800));
        expect(find.byKey(const ValueKey('clear-chord')), findsNothing);

        // Assemble all pitch classes of the 7th chord on the single C4..B4 octave!
        for (final pc in targetPcs) {
          final key = 60 + pc;
          final rect = tester.getRect(find.byKey(ValueKey('piano-key-$key')));
          await tester.tapAt(Offset(rect.center.dx, rect.bottom - 6));
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);

        // 3) Switch to Symbols -> keeps 5-line staff, shows chord symbol, Eye reveals notes on staff!
        await selectMobileMode(ExerciseMode.chordsSymbol);
        expect(
          tester.getSize(find.byKey(const ValueKey('practice-staff'))).height,
          closeTo(notesStaffHeight, 0.01),
        );
        expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('target-chord-symbol')),
          findsOneWidget,
        );
        expect(_practicePainter(tester).hideTargetChord, isTrue);

        await tester.tap(find.byKey(const ValueKey('reveal-note')));
        await tester.pumpAndSettle();
        expect(_practicePainter(tester).hideTargetChord, isFalse);
        expect(_practicePainter(tester).targetChordIsHint, isTrue);
      },
    );

    testWidgets(
      'multi-select Clef/Key sheet stays open, and mobile Settings preserves key-label hide, sound switch in Instrument, and auto-advance switch + delay',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': false,
        });
        var bluetoothPickerCalls = 0;
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(_midiMethods, (call) async {
          if (call.method == 'getSources') {
            return [
              {'id': 42, 'name': 'Roland FP-30X Bluetooth'},
            ];
          }
          if (call.method == 'openBluetoothMidi') {
            bluetoothPickerCalls++;
            return false;
          }
          return null;
        });
        messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
        messenger.setMockMethodCallHandler(_audioMethods, (_) async => null);
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(_midiMethods, null);
          messenger.setMockMethodCallHandler(_midiEvents, null);
          messenger.setMockMethodCallHandler(_audioMethods, null);
          tester.binding.platformDispatcher.clearLocalesTestValue();
          await tester.binding.setSurfaceSize(null);
          appThemeVariant.value = AppThemeVariant.coral;
        });

        await tester.binding.setSurfaceSize(const Size(390, 844));
        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();

        // Quick Clef & Key sheet stays open across multiple taps!
        await tester.tap(find.byKey(const ValueKey('practice-clef-key')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('quick-clef-bass')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('clef-key-done')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('quick-key-2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('quick-key--1')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('clef-key-done')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('clef-key-done')));
        await tester.pumpAndSettle();
        final loadedQuiz = await QuizSettingsStore().load();
        expect(loadedQuiz.clefs, containsAll([ClefType.treble, ClefType.bass]));
        expect(loadedQuiz.keySignatures, containsAll([0, 2, -1]));

        // Instrument settings: Sound switch lives here + Bluetooth MIDI + MIDI collapse!
        await tester.tap(find.byKey(const ValueKey('source-status')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('sound-toggle')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('sound-toggle')));
        await tester.pumpAndSettle();
        expect((await AppPreferencesStore().load()).soundEnabled, isTrue);

        await tester.tap(find.byKey(const ValueKey('midi-bluetooth')));
        await tester.pumpAndSettle();
        expect(bluetoothPickerCalls, 1);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();

        // Appearance settings: Piano key labels can be hidden (none), and sound-toggle is NOT duplicated here!
        await tester.tap(find.byKey(const ValueKey('nav-appearance')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('sound-toggle')), findsNothing);
        final hideLabelsChip = find.byKey(const ValueKey('key-labels-none'));
        await tester.ensureVisible(hideLabelsChip);
        await tester.tap(hideLabelsChip);
        await tester.pumpAndSettle();
        expect(
          (await AppPreferencesStore().load()).keyLabelMode,
          PianoKeyLabelMode.none,
        );

        // Exercise settings: Octave multi-select stays open + Auto-advance switch & delay slider!
        await tester.tap(find.byKey(const ValueKey('nav-exercise')));
        await tester.pumpAndSettle();
        final oct4 = find.byKey(const ValueKey('octave-4'));
        await tester.ensureVisible(oct4);
        expect(oct4, findsOneWidget);

        final autoSwitch = find.byKey(const ValueKey('auto-advance-toggle'));
        await tester.ensureVisible(autoSwitch);
        expect(find.byKey(const ValueKey('advance-delay')), findsOneWidget);
        await tester.tap(autoSwitch);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('advance-delay')), findsNothing);
        await tester.ensureVisible(autoSwitch);
        await tester.tap(autoSwitch);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('advance-delay')), findsOneWidget);

        // Connect MIDI source and verify keyboard auto-collapses in music-stand mode!
        await tester.tap(find.byKey(const ValueKey('nav-instrument')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('midi-source')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Roland FP-30X Bluetooth').last);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mobile-settings-close')));
        await tester.pumpAndSettle();

        expect(find.byKey(const ValueKey('mobile-keyboard')), findsNothing);
        expect(
          find.byKey(const ValueKey('mobile-keyboard-toggle')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('mobile-keyboard-toggle')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('mobile-keyboard')), findsOneWidget);

        // Verify iPhone landscape across all 6 locales has zero overflow!
        await tester.binding.setSurfaceSize(const Size(844, 390));
        for (final locale in ['en', 'ru', 'de', 'es', 'fr', 'it']) {
          tester.binding.platformDispatcher.localesTestValue = [Locale(locale)];
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'Landscape $locale');
        }

        // Verify iPad (1024x768) still uses full StudioShell!
        await tester.binding.setSurfaceSize(const Size(1024, 768));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('studio-topbar')), findsOneWidget);
        expect(find.byKey(const ValueKey('studio-keyboard')), findsOneWidget);
      },
    );

    testWidgets(
      'exhaustive click-through audit: presets, accidentals, chord types, inversions, notations, key-label modes, themes, and metronome sheet',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        await tester.binding.setSurfaceSize(const Size(390, 844));
        tester.binding.platformDispatcher.localesTestValue = const [
          Locale('ru'),
        ];
        final audioCalls = <MethodCall>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          _midiMethods,
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
        messenger.setMockMethodCallHandler(_audioMethods, (call) async {
          audioCalls.add(call);
          return null;
        });
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(_midiMethods, null);
          messenger.setMockMethodCallHandler(_midiEvents, null);
          messenger.setMockMethodCallHandler(_audioMethods, null);
          tester.binding.platformDispatcher.clearLocalesTestValue();
          await tester.binding.setSurfaceSize(null);
          appThemeVariant.value = AppThemeVariant.coral;
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();

        // 1) Default Russian startup: 'Ноты' pill & Russian key labels ('До'..'Си') visible.
        expect(find.text('Ноты'), findsOneWidget);
        expect(find.text('До'), findsOneWidget);
        expect(find.text('Соль'), findsOneWidget);

        // 2) Mobile Metronome bottom sheet: open, adjust BPM, accent, start & stop!
        await tester.tap(find.byKey(const ValueKey('studio-metronome')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('metronome-popover')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('metronome-bpm-inc')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('metronome-accent-2')));
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('metronome-toggle')));
        await tester.pump(const Duration(milliseconds: 50));
        expect(
          audioCalls.where((c) => c.method == 'startMetronome'),
          isNotEmpty,
        );
        await tester.tap(find.byKey(const ValueKey('metronome-toggle')));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        // 3) Appearance tab: test all 4 themes + keyLabelMode (all -> cOnly -> none) + notation!
        await tester.tap(find.byKey(const ValueKey('mobile-settings-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('nav-appearance')));
        await tester.pumpAndSettle();

        for (final theme in AppThemeVariant.values) {
          final tile = find.byKey(ValueKey('theme-${theme.name}'));
          await tester.ensureVisible(tile);
          await tester.tap(tile);
          await tester.pumpAndSettle();
          expect(appThemeVariant.value, theme);
        }

        // cOnly -> shows 'До' on C4, hides 'Соль' on G4!
        final cOnlyChip = find.byKey(const ValueKey('key-labels-cOnly'));
        await tester.ensureVisible(cOnlyChip);
        await tester.tap(cOnlyChip);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mobile-settings-close')));
        await tester.pumpAndSettle();
        expect(find.text('До'), findsOneWidget);
        expect(find.text('Соль'), findsNothing);

        // none -> hides ALL note labels including 'До'!
        await tester.tap(find.byKey(const ValueKey('mobile-settings-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('nav-appearance')));
        await tester.pumpAndSettle();
        final noneChip = find.byKey(const ValueKey('key-labels-none'));
        await tester.ensureVisible(noneChip);
        await tester.tap(noneChip);
        await tester.pumpAndSettle();

        // Switch notation to German and key labels back to 'all' -> shows 'C' and 'H'!
        final notationSelector = find.byKey(
          const ValueKey('notation-selector'),
        );
        await tester.ensureVisible(notationSelector);
        await tester.tap(notationSelector);
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('C D E F G A H').last);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('mobile-settings-close')));
        await tester.pumpAndSettle();
        expect(find.text('C'), findsNothing);
        expect(find.text('H'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('mobile-settings-button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('nav-appearance')));
        await tester.pumpAndSettle();
        final allChip = find.byKey(const ValueKey('key-labels-all'));
        await tester.ensureVisible(allChip);
        await tester.tap(allChip);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('mobile-settings-close')));
        await tester.pumpAndSettle();
        expect(find.text('H'), findsOneWidget);

        // 4) Exercise tab: test Note Preset, Accidentals, Chord Preset, separate Chord Types & Inversions!
        await tester.tap(find.byKey(const ValueKey('mobile-settings-button')));
        await tester.pumpAndSettle();
        final bassPreset = find.byKey(const ValueKey('preset-bass'));
        await tester.ensureVisible(bassPreset);
        await tester.tap(bassPreset);
        await tester.pumpAndSettle();
        // Preset navigates immediately back to Practice in Bass clef!
        expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
        expect(_practicePainter(tester).clef, ClefType.bass);

        // Open Exercise settings -> switch to 'Символы', check separate Виды аккордов & Обращения + voicing!
        await tester.tap(find.byKey(const ValueKey('mobile-settings-button')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('exercise-mode-chordsSymbol')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Виды аккордов'), findsOneWidget);
        expect(find.text('Обращения'), findsOneWidget);

        final maj7Chip = find.byKey(const ValueKey('chord-quality-major7'));
        await tester.ensureVisible(maj7Chip);
        await tester.tap(maj7Chip);
        await tester.pumpAndSettle();

        final slashVoicing = find.byKey(const ValueKey('voicing-slashBass'));
        await tester.ensureVisible(slashVoicing);
        await tester.tap(slashVoicing);
        await tester.pumpAndSettle();

        final firstInv = find.byKey(const ValueKey('chord-inversion-first'));
        await tester.ensureVisible(firstInv);
        await tester.tap(firstInv);
        await tester.pumpAndSettle();

        final chromaticAcc = find.byKey(
          const ValueKey('accidentals-chromatic'),
        );
        await tester.ensureVisible(chromaticAcc);
        await tester.tap(chromaticAcc);
        await tester.pumpAndSettle();

        // Test Chord Preset ('Септаккорды') -> jumps right to Practice with 7th chord!
        final seventhPreset = find.byKey(
          const ValueKey('chord-preset-seventhChords'),
        );
        await tester.ensureVisible(seventhPreset);
        await tester.tap(seventhPreset);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
        expect(_practicePainter(tester).chord!.notes.length, 4);
      },
    );

    testWidgets(
      '3 linked audio switches: Play note/chord on prompt, Play answer for both wrong and right chords, and master Piano sound disables sub-switches',
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': true,
          'app_preferences.playPromptSound': true,
          'app_preferences.playAnswerSound': true,
          'quiz_settings.notation': 'english',
          'quiz_settings.exerciseMode': 'chordQuiz',
          'quiz_settings.chordQualities': ['major', 'minor'],
          'quiz_settings.chordInversions': ['root'],
          'quiz_settings.autoAdvance': false,
        });
        await tester.binding.setSurfaceSize(const Size(390, 844));
        final playedMidis = <int>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          _midiMethods,
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
        messenger.setMockMethodCallHandler(_audioMethods, (call) async {
          if (call.method == 'noteOn') {
            playedMidis.add((call.arguments as Map)['note'] as int);
          }
          return null;
        });
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(_midiMethods, null);
          messenger.setMockMethodCallHandler(_midiEvents, null);
          messenger.setMockMethodCallHandler(_audioMethods, null);
          await tester.binding.setSurfaceSize(null);
          appThemeVariant.value = AppThemeVariant.coral;
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 200));

        // 1) Initial chord played automatically on appearance because playPromptSound == true!
        expect(playedMidis.length, 3);

        // 2) Next chord also plays automatically on appearance!
        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 200));
        expect(playedMidis.length, 3);

        // 3) In Quiz mode, BOTH wrong and right answer buttons play their chords when playAnswerSound == true!
        final quizChord = _practicePainter(tester).chord!;
        final targetSym = quizChord.symbol(
          NotationSystem.english,
          includeSlashBass: false,
        );
        var rightIdx = -1;
        var wrongIdx = -1;
        for (var i = 0; i < 4; i++) {
          final txt = tester.widget<Text>(
            find.descendant(
              of: find.byKey(ValueKey('chord-quiz-option-$i')),
              matching: find.byType(Text),
            ),
          );
          if (txt.data == targetSym) {
            rightIdx = i;
          } else {
            wrongIdx = i;
          }
        }
        playedMidis.clear();
        await tester.tap(find.byKey(ValueKey('chord-quiz-option-$wrongIdx')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(
          playedMidis.length,
          greaterThanOrEqualTo(3),
          reason: 'Wrong quiz answer must also sound',
        );

        playedMidis.clear();
        await tester.tap(find.byKey(ValueKey('chord-quiz-option-$rightIdx')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(playedMidis.length, 3, reason: 'Right quiz answer must sound');

        // 4) Turn OFF Play answer -> answering produces ZERO sound, while Play prompt still sounds!
        await tester.tap(find.byKey(const ValueKey('source-status')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('play-answer-toggle')));
        await tester.pumpAndSettle();
        expect((await AppPreferencesStore().load()).playAnswerSound, isFalse);

        await tester.tap(find.byKey(const ValueKey('mobile-settings-close')));
        await tester.pumpAndSettle();

        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 200));
        expect(playedMidis.length, 3, reason: 'Prompt still plays when Play answer is OFF');

        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('chord-quiz-option-0')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(playedMidis, isEmpty, reason: 'Answer must be silent when Play answer is OFF');

        // 5) Turn OFF master Piano sound -> sub-switches become disabled/inactive and ZERO sound plays anywhere!
        await tester.tap(find.byKey(const ValueKey('source-status')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('sound-toggle')));
        await tester.pumpAndSettle();

        final promptTile = tester.widget<SwitchListTile>(
          find.byKey(const ValueKey('play-prompt-toggle')),
        );
        final answerTile = tester.widget<SwitchListTile>(
          find.byKey(const ValueKey('play-answer-toggle')),
        );
        expect(promptTile.onChanged, isNull);
        expect(answerTile.onChanged, isNull);
        expect(promptTile.value, isFalse);
        expect(answerTile.value, isFalse);

        await tester.tap(find.byKey(const ValueKey('mobile-settings-close')));
        await tester.pumpAndSettle();

        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('chord-quiz-option-0')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(playedMidis, isEmpty, reason: 'Master Piano sound OFF silences everything');
      },
    );

    testWidgets(
      'mobile Ear training: 1-octave piano for notes, 4-button deck for chords, and sound-off banners',
      variant: const TargetPlatformVariant({TargetPlatform.iOS}),
      (tester) async {
        final playedMidis = <int>[];
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': true,
          'app_preferences.playPromptSound': false,
          'app_preferences.playAnswerSound': false,
          'app_preferences.showNoteName': true,
          'quiz_settings.notation': 'english',
          'quiz_settings.exerciseMode': 'earNotes',
          'quiz_settings.chordQualities': ['major', 'minor'],
          'quiz_settings.chordInversions': ['root', 'first'],
          'quiz_settings.autoAdvance': false,
        });
        await tester.binding.setSurfaceSize(const Size(390, 844));
        tester.binding.platformDispatcher.localesTestValue = const [
          Locale('ru'),
        ];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          _midiMethods,
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(_midiEvents, (_) async => null);
        messenger.setMockMethodCallHandler(_audioMethods, (call) async {
          if (call.method == 'noteOn') {
            playedMidis.add((call.arguments as Map)['note'] as int);
          }
          return null;
        });
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(_midiMethods, null);
          messenger.setMockMethodCallHandler(_midiEvents, null);
          messenger.setMockMethodCallHandler(_audioMethods, null);
          tester.binding.platformDispatcher.clearLocalesTestValue();
          await tester.binding.setSurfaceSize(null);
          appThemeVariant.value = AppThemeVariant.coral;
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 200));

        // 1) Mobile Ear Notes: plays prompt, hides note & reveal-note, shows 1-octave piano (60..71)
        expect(playedMidis.length, 1);
        final targetMidi = playedMidis.single;
        final targetPc = (targetMidi % 12 + 12) % 12;
        expect(_practicePainter(tester).note, isNull);
        expect(find.byKey(const ValueKey('mobile-keyboard')), findsOneWidget);
        expect(find.byKey(const ValueKey('piano-key-60')), findsOneWidget);
        expect(find.byKey(const ValueKey('piano-key-71')), findsOneWidget);
        expect(find.byKey(const ValueKey('piano-key-72')), findsNothing);
        expect(find.byKey(const ValueKey('mobile-chord-quiz')), findsNothing);
        expect(find.byKey(const ValueKey('reveal-note')), findsNothing);
        expect(find.byKey(const ValueKey('listen-note')), findsOneWidget);
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);

        Future<void> tapOneOctaveKey(int pc) async {
          final midi = 60 + pc;
          final isBlack = const {1, 3, 6, 8, 10}.contains(pc);
          final rect = tester.getRect(find.byKey(ValueKey('piano-key-$midi')));
          await tester.tapAt(
            isBlack ? rect.center : Offset(rect.center.dx, rect.bottom - 10),
          );
          await tester.pumpAndSettle();
        }

        // Wrong key on 1-octave keyboard keeps staff hidden (no octave spoiler)
        final wrongPc = (targetPc + 2) % 12;
        await tapOneOctaveKey(wrongPc);
        expect(_practicePainter(tester).note, isNull);
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);

        // Correct pitch class on 1-octave keyboard solves immediately & reveals note on staff
        await tapOneOctaveKey(targetPc);
        expect(_practicePainter(tester).note, isNotNull);
        expect(_practicePainter(tester).note!.pitch.midiNumber, targetMidi);
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);

        // 2) Switch to Mobile Ear Chords via mode sheet -> keeps 4 buttons without slash bass, no piano keyboard
        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('practice-mode')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('quick-mode-earChords')));
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 200));

        expect(playedMidis.length, greaterThanOrEqualTo(3));
        expect(_practicePainter(tester).hideTargetChord, isTrue);
        expect(find.byKey(const ValueKey('mobile-chord-quiz')), findsOneWidget);
        expect(find.byKey(const ValueKey('mobile-keyboard')), findsNothing);
        expect(find.byKey(const ValueKey('reveal-note')), findsNothing);

        final targetChord = _practicePainter(tester).chord!;
        final targetSym = targetChord.symbol(
          NotationSystem.english,
          includeSlashBass: false,
        );
        for (var i = 0; i < 4; i++) {
          final txt = tester.widget<Text>(
            find.descendant(
              of: find.byKey(ValueKey('chord-quiz-option-$i')),
              matching: find.byType(Text),
            ),
          );
          expect(txt.data!.contains('/'), isFalse);
          if (txt.data == targetSym) {
            await tester.tap(find.byKey(ValueKey('chord-quiz-option-$i')));
            break;
          }
        }
        await tester.pumpAndSettle();
        expect(_practicePainter(tester).hideTargetChord, isFalse);

        // 3) Mute sound on mobile -> shows Russian ear-chords sound-off message!
        await tester.tap(find.byKey(const ValueKey('studio-sound')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('ear-sound-off-banner')),
          findsOneWidget,
        );
        expect(
          find.text('Чтобы определить аккорд на слух, вам надо включить звук'),
          findsOneWidget,
        );
      },
    );
  });
}
