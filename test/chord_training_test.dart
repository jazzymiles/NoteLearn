import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notelearn/main.dart';
import 'package:notelearn/src/controllers/practice_controller.dart';
import 'package:notelearn/src/midi_bridge.dart';
import 'package:notelearn/src/music_glyphs.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/quiz_settings_store.dart';
import 'package:notelearn/src/staff_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'midi_flow_test.dart' show boot, emit, staff;

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader(MusicGlyphs.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
    await loader.load();
  });

  group('Chord music theory & evaluation', () {
    test('builds voicings across all 19 qualities and 4 inversions', () {
      const c4 = Pitch(letter: NoteLetter.c, octave: 4);
      for (final quality in ChordQuality.values) {
        for (final inversion in ChordInversion.values) {
          final chord = buildChordVoicing(
            root: c4,
            quality: quality,
            inversion: inversion,
            clef: ClefType.treble,
            keySignature: 0,
          );
          if (inversion.index >= quality.noteCount) {
            expect(chord, isNull, reason: '$quality should not have $inversion');
            continue;
          }
          expect(chord, isNotNull, reason: '$quality $inversion');
          expect(chord!.notes.length, quality.noteCount);
          for (var i = 1; i < chord.notes.length; i++) {
            expect(
              chord.notes[i].pitch.midiNumber,
              greaterThan(chord.notes[i - 1].pitch.midiNumber),
            );
            expect(
              chord.notes[i].staffPosition,
              greaterThanOrEqualTo(chord.notes[i - 1].staffPosition),
            );
          }
        }
      }
    });

    test('detectPlayedChord recognizes triads, inversions, sus, 6ths, 7ths and 9ths', () {
      String? recognize(List<int> midis, {int key = 0}) =>
          detectPlayedChord(midis, keySignature: key)?.symbol(NotationSystem.english);

      expect(recognize([60, 64, 67]), 'C');
      expect(recognize([64, 67, 72]), 'C/E');
      expect(recognize([60, 62, 67]), 'Csus2');
      expect(recognize([60, 65, 67]), 'Csus4');
      expect(recognize([60, 64, 67, 69]), 'C6');
      expect(recognize([57, 60, 64, 67]), 'Am7');
      expect(recognize([59, 62, 65, 69]), 'Bm7♭5');
      expect(recognize([59, 62, 65, 68], key: -3), 'Bdim7');
      expect(recognize([60, 64, 67, 70, 74], key: -1), 'C9');
      // 5th-omitted jazz 9th voicing (C - E - Bb - D)
      expect(recognize([48, 64, 70, 74], key: -1), 'C9');
      // Non-chord chromatic cluster returns null so UI shows raw note names
      expect(recognize([60, 61, 62]), isNull);
      expect(recognize([60, 67]), isNull);
    });

    test('diatonic chord generation stays inside key signature accidentals', () {
      final random = Random(42);
      for (final key in [-4, -1, 0, 2, 5]) {
        final settings = QuizSettings.initial().copyWith(
          exerciseMode: ExerciseMode.chordsStaff,
          clefs: [ClefType.treble, ClefType.bass],
          keySignatures: [key],
          chordQualities: [
            ChordQuality.major,
            ChordQuality.minor,
            ChordQuality.diminished,
            ChordQuality.dominant7,
            ChordQuality.major7,
            ChordQuality.minor7,
          ],
          chordInversions: ChordInversion.values,
          includeAccidentals: false,
        );
        for (var i = 0; i < 40; i++) {
          final chord = generateRandomQuizChord(settings, random);
          expect(chord, isNotNull);
          for (final note in chord!.notes) {
            expect(
              writtenAccidental(note.pitch, chord.keySignature),
              isNull,
              reason: 'Expected diatonic note in key $key, got ${note.pitch}',
            );
          }
        }
      }
    });

    test('chromatic chord generation produces written accidentals', () {
      final random = Random(7);
      final settings = QuizSettings.initial().copyWith(
        exerciseMode: ExerciseMode.chordsStaff,
        keySignatures: [0],
        chordQualities: [ChordQuality.minor, ChordQuality.dominant7],
        includeAccidentals: true,
      );
      var sawWrittenAccidental = false;
      for (var i = 0; i < 60; i++) {
        final chord = generateRandomQuizChord(settings, random)!;
        if (chord.notes.any((n) => writtenAccidental(n.pitch, 0) != null)) {
          sawWrittenAccidental = true;
          break;
        }
      }
      expect(sawWrittenAccidental, isTrue);
    });

    test('spellMidiNote preserves chord enharmonic spelling across octaves', () {
      final cMinor = buildChordVoicing(
        root: const Pitch(letter: NoteLetter.c, octave: 4),
        quality: ChordQuality.minor,
        inversion: ChordInversion.root,
        clef: ClefType.treble,
        keySignature: 0,
      )!;
      // In key 0, MIDI 63 defaults to D#4, but inside Cm it must spell as Eb4.
      final eb4 = cMinor.spellMidiNote(63)!;
      expect(eb4.letter, NoteLetter.e);
      expect(eb4.accidental, -1);
      expect(eb4.octave, 4);

      final eb2 = cMinor.spellMidiNote(39)!;
      expect(eb2.letter, NoteLetter.e);
      expect(eb2.accidental, -1);
      expect(eb2.octave, 2);
    });

    test('evaluateChordAttempt distinguishes staff exact vs symbol voicings', () {
      // Dm/F: F4 (65), A4 (69), D5 (74)
      final dmFirst = buildChordVoicing(
        root: const Pitch(letter: NoteLetter.d, octave: 4),
        quality: ChordQuality.minor,
        inversion: ChordInversion.first,
        clef: ClefType.treble,
        keySignature: 0,
      )!;
      expect(dmFirst.symbol(NotationSystem.russian), 'Dm/F');
      expect(
        dmFirst.symbol(NotationSystem.russian, includeSlashBass: false),
        'Dm',
      );

      // Staff mode requires exact MIDI notes {65, 69, 74}
      final partialStaff = evaluateChordAttempt(
        chord: dmFirst,
        mode: ExerciseMode.chordsStaff,
        voicingMode: ChordVoicingMode.slashBass,
        activeMidiNotes: {65, 69},
      );
      expect(partialStaff.isComplete, isFalse);
      expect(partialStaff.hasError, isFalse);
      expect(partialStaff.matchedTargetMidis, {65, 69});

      final wrongOctaveStaff = evaluateChordAttempt(
        chord: dmFirst,
        mode: ExerciseMode.chordsStaff,
        voicingMode: ChordVoicingMode.slashBass,
        activeMidiNotes: {53, 57, 62}, // F3-A3-D4
      );
      expect(wrongOctaveStaff.isComplete, isFalse);
      expect(wrongOctaveStaff.wrongOctaveOrVoicing, isTrue);

      final exactStaff = evaluateChordAttempt(
        chord: dmFirst,
        mode: ExerciseMode.chordsStaff,
        voicingMode: ChordVoicingMode.slashBass,
        activeMidiNotes: {65, 69, 74},
      );
      expect(exactStaff.isComplete, isTrue);

      // Symbol mode + anyInversion accepts two-hand D2 + A3 + F4 in any order
      final twoHandAny = evaluateChordAttempt(
        chord: dmFirst,
        mode: ExerciseMode.chordsSymbol,
        voicingMode: ChordVoicingMode.anyInversion,
        activeMidiNotes: {38, 57, 65},
      );
      expect(twoHandAny.isComplete, isTrue);

      // Symbol mode + slashBass checks lowest note is F (pitchClass 5)
      final wrongBass = evaluateChordAttempt(
        chord: dmFirst,
        mode: ExerciseMode.chordsSymbol,
        voicingMode: ChordVoicingMode.slashBass,
        activeMidiNotes: {38, 57, 65}, // D2 in bass instead of F
      );
      expect(wrongBass.isComplete, isFalse);
      expect(wrongBass.wrongBass, isTrue);

      // Adding F1 (29) below D2 satisfies Dm/F immediately!
      final fixedBass = evaluateChordAttempt(
        chord: dmFirst,
        mode: ExerciseMode.chordsSymbol,
        voicingMode: ChordVoicingMode.slashBass,
        activeMidiNotes: {29, 38, 57, 65},
      );
      expect(fixedBass.isComplete, isTrue);
    });
  });

  group('StaffPainter chord engraving', () {
    test('renders triads, displaced seconds and staggered accidentals inside canvas', () async {
      const size = Size(600, 260);
      // G7 first inversion: B4 - D5 - F5 - G5 (adjacent second F5-G5!)
      final g7First = buildChordVoicing(
        root: const Pitch(letter: NoteLetter.g, octave: 4),
        quality: ChordQuality.dominant7,
        inversion: ChordInversion.first,
        clef: ClefType.treble,
        keySignature: 0,
      )!;
      // F#m in C major: F#4 - A4 - C#5 (two sharps!)
      final fSharpMinor = buildChordVoicing(
        root: const Pitch(letter: NoteLetter.f, octave: 4, accidental: 1),
        quality: ChordQuality.minor,
        inversion: ChordInversion.root,
        clef: ClefType.treble,
        keySignature: 0,
      )!;

      for (final chord in [g7First, fSharpMinor]) {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        StaffPainter(
          clef: ClefType.treble,
          keySignature: 0,
          note: null,
          chord: chord,
          matchedTargetMidis: {chord.notes.first.pitch.midiNumber},
          errorPitches: const [Pitch(letter: NoteLetter.e, octave: 4, accidental: -1)],
          lineColor: Colors.black,
          noteColor: const Color(0xFFFF0000),
          accentColor: const Color(0xFF00AA00),
          confirmedColor: const Color(0xFF00AA00),
          errorColor: const Color(0xFF0000FF),
        ).paint(canvas, size);
        final picture = recorder.endRecording();
        final image = await picture.toImage(size.width.toInt(), size.height.toInt());
        final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        expect(bytes, isNotNull);
        image.dispose();
        picture.dispose();
      }
    });
  });

  group('Chord UI & live MIDI workflow', () {
    testWidgets(
      'live MIDI chord hold supports finger spread, releasing grazed wrong key, and keeping answer after release',
      (tester) async {
        await boot(
          tester,
          preferences: {
            'quiz_settings.exerciseMode': 'chordsStaff',
            'quiz_settings.chordQualities': ['major', 'minor'],
            'quiz_settings.chordInversions': ['root'],
            'quiz_settings.autoAdvance': false,
            'quiz_settings.notation': 'english',
          },
          handler: (call) async => call.method == 'getSources'
              ? [
                  {'id': 101, 'name': 'Studiologic SL88'},
                ]
              : null,
        );

        final targetChord = staff(tester).chord!;
        final notes = targetChord.notes.map((n) => n.pitch.midiNumber).toList();
        expect(notes.length, 3);
        expect(find.byKey(const ValueKey('chord-progress-dots')), findsOneWidget);

        // 1. Press first two chord notes asynchronously -> partial progress, no error!
        await emit(tester, {
          'type': 'noteOn',
          'note': notes[0],
          'velocity': 95,
          'channel': 0,
          'sourceId': 101,
        });
        await emit(tester, {
          'type': 'noteOn',
          'note': notes[1],
          'velocity': 92,
          'channel': 0,
          'sourceId': 101,
        });
        expect(staff(tester).matchedTargetMidis, {notes[0], notes[1]});
        expect(staff(tester).errorPitches, isEmpty);
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('(2/3)'),
        );

        // 2. Graze a wrong chromatic cluster key + the 3rd chord note
        final wrongNote = notes[0] + 1;
        await emit(tester, {
          'type': 'noteOn',
          'note': wrongNote,
          'velocity': 70,
          'channel': 0,
          'sourceId': 101,
        });
        await emit(tester, {
          'type': 'noteOn',
          'note': notes[2],
          'velocity': 98,
          'channel': 0,
          'sourceId': 101,
        });
        expect(staff(tester).errorPitches, isNotEmpty);
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Try again'),
        );

        // 3. Release ONLY the grazed wrong key -> chord immediately completes!
        await emit(tester, {
          'type': 'noteOff',
          'note': wrongNote,
          'channel': 0,
          'sourceId': 101,
        });
        expect(staff(tester).errorPitches, isEmpty);
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Correct'),
        );

        // 4. Lift fingers off the MIDI keyboard -> answer stays confirmed until Next chord!
        for (final m in notes) {
          await emit(tester, {
            'type': 'noteOff',
            'note': m,
            'channel': 0,
            'sourceId': 101,
          });
        }
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Correct'),
        );

        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        expect(staff(tester).matchedTargetMidis, isEmpty);

        // 5. Press multiple wrong chord notes and release them one-by-one ->
        // ZERO piano keys AND ZERO wrong notes stay on the staff!
        final nextNotes =
            staff(tester).chord!.notes.map((n) => n.pitch.midiNumber).toList();
        final wrongCandidates = [
          for (var m = 60; m <= 83; m++)
            if (!nextNotes.contains(m)) m,
        ];
        final nextWrong1 = wrongCandidates[0];
        final nextWrong2 = wrongCandidates[1];
        for (final m in [nextNotes.first, nextWrong1, nextWrong2]) {
          await emit(tester, {
            'type': 'noteOn',
            'note': m,
            'velocity': 90,
            'channel': 0,
            'sourceId': 101,
          });
        }
        bool isKeyHighlighted(int midi) =>
            tester
                .widget<Semantics>(
                  find
                      .descendant(
                        of: find.byKey(ValueKey('piano-key-$midi')),
                        matching: find.byType(Semantics),
                      )
                      .first,
                )
                .properties
                .selected ??
            false;

        expect(isKeyHighlighted(nextWrong1), isTrue);
        expect(isKeyHighlighted(nextWrong2), isTrue);
        expect(staff(tester).errorPitches.length, 2);

        for (final m in [nextNotes.first, nextWrong1, nextWrong2]) {
          await emit(tester, {
            'type': 'noteOff',
            'note': m,
            'channel': 0,
            'sourceId': 101,
          });
        }
        for (final m in [nextNotes.first, nextWrong1, nextWrong2]) {
          expect(
            isKeyHighlighted(m),
            isFalse,
            reason: 'Piano key $m must not stay highlighted after noteOff',
          );
        }
        expect(
          staff(tester).errorPitches,
          isEmpty,
          reason: 'No wrong note may remain on the staff after all keys are released',
        );
        expect(staff(tester).playedPitches, isEmpty);

        // 6. Play a recognizable wrong chord (F# major: 66, 70, 73) -> shows chord name!
        for (final m in [66, 70, 73]) {
          await emit(tester, {
            'type': 'noteOn',
            'note': m,
            'velocity': 95,
            'channel': 0,
            'sourceId': 101,
          });
        }
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Played F♯ ('),
        );
        expect(
          tester
              .widget<Text>(
                find.descendant(
                  of: find.byKey(const ValueKey('status-midi-monitor')),
                  matching: find.byType(Text),
                ),
              )
              .data,
          contains('MIDI · F♯ ('),
        );
      },
    );

    testWidgets(
      'symbol mode hides staff notes until revealed and validates slash bass in any octave',
      (tester) async {
        await boot(
          tester,
          preferences: {
            'quiz_settings.exerciseMode': 'chordsSymbol',
            'quiz_settings.chordQualities': ['minor'],
            'quiz_settings.chordInversions': ['first'],
            'quiz_settings.chordVoicingMode': 'slashBass',
            'quiz_settings.autoAdvance': false,
            'quiz_settings.notation': 'english',
          },
          handler: (call) async => call.method == 'getSources'
              ? [
                  {'id': 101, 'name': 'Studiologic SL88'},
                ]
              : null,
        );

        final targetChord = staff(tester).chord!;
        expect(staff(tester).hideTargetChord, isTrue);
        expect(find.byKey(const ValueKey('target-chord-symbol')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('target-chord-symbol'))).data,
          contains('/'),
        );

        // Toggle Show notes hint ON -> reveals hint on staff
        await tester.tap(find.byKey(const ValueKey('reveal-note')));
        await tester.pumpAndSettle();
        expect(staff(tester).hideTargetChord, isFalse);
        expect(staff(tester).targetChordIsHint, isTrue);

        // Play root in bass instead of 3rd (1st inversion bass) -> wrongBass hint!
        final rootMidi = targetChord.root.midiNumber - 12;
        final upperMidis = targetChord.notes.map((n) => n.pitch.midiNumber).toList();
        await emit(tester, {
          'type': 'noteOn',
          'note': rootMidi,
          'velocity': 90,
          'channel': 0,
          'sourceId': 101,
        });
        for (final m in upperMidis) {
          await emit(tester, {
            'type': 'noteOn',
            'note': m,
            'velocity': 90,
            'channel': 0,
            'sourceId': 101,
          });
        }
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('in the bass'),
        );

        // Drop the required bass note an octave lower -> immediately completes!
        final lowBassMidi = targetChord.bassPitch.midiNumber - 24;
        await emit(tester, {
          'type': 'noteOn',
          'note': lowBassMidi,
          'velocity': 100,
          'channel': 0,
          'sourceId': 101,
        });
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Correct'),
        );
      },
    );

    testWidgets(
      'on-screen keyboard latches chord keys, supports unlatch/clear, listen button, and Exercise presets',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': true,
          'app_preferences.fit88': true,
          'quiz_settings.autoAdvance': false,
          'quiz_settings.notation': 'russian',
        });
        tester.binding.platformDispatcher.localesTestValue = const [Locale('ru')];
        await tester.binding.setSurfaceSize(const Size(1280, 820));
        final audioCalls = <MethodCall>[];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          const MethodChannel('notelearn/midi/methods'),
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('notelearn/midi/events'),
          (_) async => null,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('notelearn/audio/methods'),
          (call) async {
            audioCalls.add(call);
            return null;
          },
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
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();

        // Navigate to Exercise tab, switch to Chords · Staff and start Triad Inversions preset
        await tester.tap(find.byKey(const ValueKey('nav-exercise')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('exercise-mode-chordsStaff')));
        await tester.pumpAndSettle();
        expect((await QuizSettingsStore().load()).exerciseMode, ExerciseMode.chordsStaff);

        await tester.tap(find.byKey(const ValueKey('chord-preset-triadInversions')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('practice-staff')), findsOneWidget);
        expect(
          (await QuizSettingsStore().load()).chordPreset,
          ChordExercisePreset.triadInversions,
        );

        // Listen button plays chord notes
        audioCalls.clear();
        await tester.tap(find.byKey(const ValueKey('listen-chord')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(audioCalls.where((c) => c.method == 'noteOn').length, 3);

        // Tap a wrong key on screen -> Clear button appears -> tap Clear
        final targetNotes = staff(tester).chord!.notes.map((n) => n.pitch.midiNumber).toList();
        var wrongMidi = 60;
        while (targetNotes.contains(wrongMidi)) {
          wrongMidi++;
        }
        Future<void> tapPianoKey(int midi) async {
          final rect = tester.getRect(find.byKey(ValueKey('piano-key-$midi')));
          await tester.tapAt(Offset(rect.center.dx, rect.bottom - 6));
          await tester.pump();
        }

        await tapPianoKey(wrongMidi);
        expect(find.byKey(const ValueKey('clear-chord')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('clear-chord')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('clear-chord')), findsNothing);

        // Tap all 3 target chord keys -> completes chord!
        for (final midi in targetNotes) {
          await tapPianoKey(midi);
        }
        await tester.pump(const Duration(seconds: 1));
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Верно'),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'desktop Quiz keeps piano keyboard stationary, never leaks answer from showNoteName, and accepts buttons, 1-4 shortcuts, and MIDI',
      (tester) async {
        await boot(
          tester,
          preferences: {
            'app_preferences.showNoteName': true,
            'quiz_settings.notation': 'english',
            'quiz_settings.chordQualities': ['major', 'minor', 'dominant7'],
            'quiz_settings.chordInversions': ['root'],
            'quiz_settings.autoAdvance': false,
          },
          handler: (call) async => call.method == 'getSources'
              ? [
                  {'id': 101, 'name': 'Studio Piano'},
                ]
              : null,
        );

        final baseKeyRect = tester.getRect(
          find.byKey(const ValueKey('piano-key-60')),
        );

        // Switch to Quiz via desktop practice-mode popover
        await tester.tap(find.byKey(const ValueKey('practice-mode')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('quick-mode-chordQuiz')));
        await tester.pumpAndSettle();

        // Keyboard never jumps; reveal-note and target-note-name are hidden before solving!
        expect(
          tester.getRect(find.byKey(const ValueKey('piano-key-60'))),
          baseKeyRect,
        );
        expect(find.byKey(const ValueKey('studio-chord-quiz')), findsOneWidget);
        expect(find.byKey(const ValueKey('reveal-note')), findsNothing);
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);

        final quizStaffHeight = tester
            .getSize(find.byKey(const ValueKey('practice-staff')))
            .height;

        final targetChord = staff(tester).chord!;
        final targetSymbol = targetChord.symbol(
          NotationSystem.english,
          includeSlashBass: false,
        );
        var correctIdx = -1;
        var wrongIdx = -1;
        for (var i = 0; i < 4; i++) {
          final option = find.byKey(ValueKey('chord-quiz-option-$i'));
          expect(option, findsOneWidget);
          final optionSemantics = tester
              .widget<Semantics>(
                find.ancestor(of: option, matching: find.byType(Semantics)).first,
              )
              .properties
              .selected;
          expect(
            optionSemantics ?? false,
            isFalse,
            reason: 'Option $i must not be pre-highlighted by showNoteName',
          );
          final texts = tester
              .widgetList<Text>(
                find.descendant(of: option, matching: find.byType(Text)),
              )
              .map((t) => t.data)
              .toList();
          if (texts.contains(targetSymbol)) {
            correctIdx = i;
          } else {
            wrongIdx = i;
          }
        }
        expect(correctIdx, isNonNegative);
        expect(wrongIdx, isNonNegative);

        // Click a wrong option -> shows wrong feedback and stays unsolved
        await tester.tap(find.byKey(ValueKey('chord-quiz-option-$wrongIdx')));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Try again'),
        );
        expect(staff(tester).matchedTargetMidis, isEmpty);

        // Press keyboard shortcut 1..4 for the correct option -> solves immediately!
        final keyForIndex = [
          LogicalKeyboardKey.digit1,
          LogicalKeyboardKey.digit2,
          LogicalKeyboardKey.digit3,
          LogicalKeyboardKey.digit4,
        ][correctIdx];
        await tester.sendKeyEvent(keyForIndex);
        await tester.pumpAndSettle();

        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Correct'),
        );
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);
        expect(staff(tester).matchedTargetMidis, targetChord.midiNumbers);
        expect(
          tester.getSize(find.byKey(const ValueKey('practice-staff'))).height,
          closeTo(quizStaffHeight, 0.01),
        );

        // Advance to next Quiz chord and solve directly via MIDI keyboard!
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);
        final nextChord = staff(tester).chord!;
        for (final n in nextChord.notes) {
          await emit(tester, {
            'type': 'noteOn',
            'note': n.pitch.midiNumber,
            'velocity': 96,
            'channel': 0,
            'sourceId': 101,
          });
        }
        expect(
          tester.widget<Text>(find.byKey(const ValueKey('practice-feedback'))).data,
          contains('Correct'),
        );
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);
      },
    );

    testWidgets(
      'desktop Ear training (notes & chords): empty staff, 12 sharp buttons vs exact keyboard octave, and sound-off banner',
      (tester) async {
        final playedMidis = <int>[];
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': true,
          'app_preferences.playPromptSound': false,
          'app_preferences.playAnswerSound': false,
          'app_preferences.showNoteName': true,
          'quiz_settings.notation': 'english',
          'quiz_settings.exerciseMode': 'earNotes',
          'quiz_settings.clefs': ['treble'],
          'quiz_settings.keySignatures': ['0'],
          'quiz_settings.autoAdvance': false,
        });
        await tester.binding.setSurfaceSize(const Size(1280, 820));
        tester.binding.platformDispatcher.localesTestValue = const [
          Locale('ru'),
        ];
        final messenger = tester.binding.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(
          const MethodChannel('notelearn/midi/methods'),
          (call) async => call.method == 'getSources' ? [] : null,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('notelearn/midi/events'),
          (_) async => null,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('notelearn/audio/methods'),
          (call) async {
            if (call.method == 'noteOn') {
              playedMidis.add((call.arguments as Map)['note'] as int);
            }
            return null;
          },
        );
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox());
          messenger.setMockMethodCallHandler(
            const MethodChannel('notelearn/midi/methods'),
            null,
          );
          messenger.setMockMethodCallHandler(
            const MethodChannel('notelearn/midi/events'),
            null,
          );
          messenger.setMockMethodCallHandler(
            const MethodChannel('notelearn/audio/methods'),
            null,
          );
          tester.binding.platformDispatcher.clearLocalesTestValue();
          await tester.binding.setSurfaceSize(null);
        });

        await tester.pumpWidget(const NoteLearnApp());
        await tester.pumpAndSettle();

        // 1) Ear Notes: empty staff before solving, plays prompt note automatically even with playPromptSound == false!
        expect(playedMidis.length, 1);
        final targetMidi = playedMidis.single;
        final targetPc = (targetMidi % 12 + 12) % 12;
        expect(staff(tester).note, isNull);
        expect(find.byKey(const ValueKey('studio-ear-notes')), findsOneWidget);
        expect(find.byKey(const ValueKey('piano-key-60')), findsOneWidget);
        expect(find.byKey(const ValueKey('reveal-note')), findsNothing);
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);

        // Verify all 12 sharp buttons exist (C, C♯, D, D♯, E, F, F♯, G, G♯, A, A♯, B)
        for (var i = 0; i < 12; i++) {
          expect(find.byKey(ValueKey('ear-note-option-$i')), findsOneWidget);
        }

        // 2) Full keyboard checks EXACT octave: tapping same pitch class in another octave does NOT solve!
        final wrongOctaveMidi = targetMidi < 72 ? targetMidi + 12 : targetMidi - 12;
        final wrongKeyRect = tester.getRect(
          find.byKey(ValueKey('piano-key-$wrongOctaveMidi')),
        );
        await tester.tapAt(
          Offset(wrongKeyRect.center.dx, wrongKeyRect.bottom - 6),
        );
        await tester.pumpAndSettle();
        expect(staff(tester).note, isNull);
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);

        // 3) Answer buttons check pitch class WITHOUT octave -> solves immediately and reveals green note on staff!
        await tester.tap(find.byKey(ValueKey('ear-note-option-$targetPc')));
        await tester.pumpAndSettle();
        expect(staff(tester).note, isNotNull);
        expect(staff(tester).note!.pitch.midiNumber, targetMidi);
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);

        // 4) Next note -> solve via EXACT key on full keyboard!
        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        expect(playedMidis.length, 1);
        final secondTargetMidi = playedMidis.single;
        expect(staff(tester).note, isNull);
        final exactKeyRect = tester.getRect(
          find.byKey(ValueKey('piano-key-$secondTargetMidi')),
        );
        await tester.tapAt(
          Offset(exactKeyRect.center.dx, exactKeyRect.bottom - 6),
        );
        await tester.pumpAndSettle();
        expect(staff(tester).note, isNotNull);
        expect(staff(tester).note!.pitch.midiNumber, secondTargetMidi);

        // 5) Mute sound -> faded staff + exact Russian message!
        await tester.tap(find.byKey(const ValueKey('studio-sound')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('ear-sound-off-banner')),
          findsOneWidget,
        );
        expect(
          find.text('Чтобы определить ноту на слух, вам надо включить звук'),
          findsWidgets,
        );

        // Unmute by tapping banner -> banner disappears and prompt plays!
        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('ear-sound-off-banner')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('ear-sound-off-banner')),
          findsNothing,
        );
        expect(playedMidis, isNotEmpty);

        // 6) Switch to Ear Chords -> empty staff + 4 chord buttons + full keyboard!
        playedMidis.clear();
        await tester.tap(find.byKey(const ValueKey('practice-mode')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('quick-mode-earChords')));
        await tester.pumpAndSettle();

        expect(playedMidis.length, greaterThanOrEqualTo(3));
        expect(staff(tester).hideTargetChord, isTrue);
        expect(find.byKey(const ValueKey('studio-chord-quiz')), findsOneWidget);
        expect(find.byKey(const ValueKey('piano-key-60')), findsOneWidget);

        final earChord = staff(tester).chord!;
        final earSymbol = earChord.symbol(
          NotationSystem.english,
          includeSlashBass: false,
        );
        for (var i = 0; i < 4; i++) {
          final option = find.byKey(ValueKey('chord-quiz-option-$i'));
          final texts = tester
              .widgetList<Text>(
                find.descendant(of: option, matching: find.byType(Text)),
              )
              .map((t) => t.data)
              .toList();
          if (texts.contains(earSymbol)) {
            await tester.tap(option);
            break;
          }
        }
        await tester.pumpAndSettle();
        expect(staff(tester).hideTargetChord, isFalse);
        expect(staff(tester).matchedTargetMidis, earChord.midiNumbers);
      },
    );

    test(
      'octave-agnostic zero-velocity MIDI noteOn preserves octave-agnostic chord evaluation',
      () {
        final controller = PracticeController(random: Random(5))
          ..setPlayAnswerSound(false)
          ..applyLoadedQuizSettings(
            QuizSettings(
              clef: ClefType.treble,
              keySignature: 0,
              notation: NotationSystem.english,
              advanceDelayMs: 1000,
              autoAdvance: false,
              exerciseMode: ExerciseMode.earChords,
              chordQualities: const [ChordQuality.major],
              chordInversions: const [ChordInversion.root],
            ),
          );
        addTearDown(controller.dispose);

        final target = controller.currentChord!;
        // Shift held chord an octave away from written staff register + graze a wrong note.
        final shiftedMidis = [
          for (final n in target.notes) n.pitch.midiNumber - 12,
        ];
        var wrongMidi = shiftedMidis.first + 1;
        while (target.pitchClasses.contains(midiPitchClass(wrongMidi))) {
          wrongMidi++;
        }

        for (final m in [wrongMidi, ...shiftedMidis]) {
          controller.handleMidiNote(
            MidiNoteEvent(midiNote: m, velocity: 90, channel: 0),
            canAcceptInput: true,
            octaveAgnostic: true,
          );
        }
        expect(controller.lastAttemptCorrect, isFalse);

        // Release the grazed wrong key via MIDI running-status NoteOn with velocity 0.
        controller.handleMidiNote(
          MidiNoteEvent(midiNote: wrongMidi, velocity: 0, channel: 0),
          canAcceptInput: true,
          octaveAgnostic: true,
        );
        expect(controller.lastAttemptCorrect, isTrue);
      },
    );
  });
}
