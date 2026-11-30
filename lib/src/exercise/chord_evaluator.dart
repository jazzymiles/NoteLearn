import 'dart:math';

import '../theory/chords.dart';
import '../theory/pitch.dart';
import 'quiz_settings.dart';

class ChordAttemptEvaluation {
  const ChordAttemptEvaluation({
    required this.isComplete,
    required this.matchedTargetMidis,
    required this.matchedInputMidis,
    required this.wrongInputMidis,
    this.wrongOctaveOrVoicing = false,
    this.wrongVoicingOnly = false,
    this.wrongBass = false,
  });

  final bool isComplete;
  final Set<int> matchedTargetMidis;
  final Set<int> matchedInputMidis;
  final Set<int> wrongInputMidis;
  final bool wrongOctaveOrVoicing;
  final bool wrongVoicingOnly;
  final bool wrongBass;

  bool get hasError =>
      wrongInputMidis.isNotEmpty ||
      wrongOctaveOrVoicing ||
      wrongVoicingOnly ||
      wrongBass;
}

ChordAttemptEvaluation evaluateChordAttempt({
  required QuizChord chord,
  required ExerciseMode mode,
  required ChordVoicingMode voicingMode,
  required Set<int> activeMidiNotes,
  bool octaveAgnosticStaffVoicing = false,
}) {
  if (activeMidiNotes.isEmpty) {
    return const ChordAttemptEvaluation(
      isComplete: false,
      matchedTargetMidis: {},
      matchedInputMidis: {},
      wrongInputMidis: {},
    );
  }

  if (octaveAgnosticStaffVoicing) {
    final targetPitchClasses = chord.pitchClasses;
    final matchedTarget = <int>{};
    final matchedInput = <int>{};
    final wrongInput = <int>{};
    final matchedPitchClasses = <int>{};

    for (final midi in activeMidiNotes) {
      final pc = midiPitchClass(midi);
      if (targetPitchClasses.contains(pc)) {
        matchedInput.add(midi);
        matchedPitchClasses.add(pc);
        for (final targetNote in chord.notes) {
          if (targetNote.pitch.pitchClass == pc) {
            matchedTarget.add(targetNote.pitch.midiNumber);
          }
        }
      } else {
        wrongInput.add(midi);
      }
    }

    final complete =
        wrongInput.isEmpty &&
        matchedPitchClasses.length == targetPitchClasses.length;
    return ChordAttemptEvaluation(
      isComplete: complete,
      matchedTargetMidis: matchedTarget,
      matchedInputMidis: matchedInput,
      wrongInputMidis: wrongInput,
    );
  }

  if (mode == ExerciseMode.chordsStaff ||
      mode == ExerciseMode.chordQuiz ||
      mode == ExerciseMode.earChords) {
    final targetMidis = chord.midiNumbers;
    final matchedTarget = <int>{};
    final matchedInput = <int>{};
    final wrongInput = <int>{};
    for (final midi in activeMidiNotes) {
      if (targetMidis.contains(midi)) {
        matchedTarget.add(midi);
        matchedInput.add(midi);
      } else {
        wrongInput.add(midi);
      }
    }
    if (matchedTarget.length == chord.notes.length && wrongInput.isEmpty) {
      return ChordAttemptEvaluation(
        isComplete: true,
        matchedTargetMidis: matchedTarget,
        matchedInputMidis: matchedInput,
        wrongInputMidis: const {},
      );
    }
    final playedPitchClasses = {
      for (final midi in activeMidiNotes) midiPitchClass(midi),
    };
    final wrongOctaveOrVoicing =
        wrongInput.isNotEmpty &&
        playedPitchClasses.length == chord.pitchClasses.length &&
        playedPitchClasses.containsAll(chord.pitchClasses);
    return ChordAttemptEvaluation(
      isComplete: false,
      matchedTargetMidis: matchedTarget,
      matchedInputMidis: matchedInput,
      wrongInputMidis: wrongInput,
      wrongOctaveOrVoicing: wrongOctaveOrVoicing,
    );
  }

  // Symbol mode: match chord pitch classes in any octave (1- or 2-handed).
  final targetPitchClasses = chord.pitchClasses;
  final matchedTarget = <int>{};
  final matchedInput = <int>{};
  final wrongInput = <int>{};
  final matchedPitchClasses = <int>{};

  for (final midi in activeMidiNotes) {
    final pc = midiPitchClass(midi);
    if (targetPitchClasses.contains(pc)) {
      matchedInput.add(midi);
      matchedPitchClasses.add(pc);
      for (final targetNote in chord.notes) {
        if (targetNote.pitch.pitchClass == pc) {
          matchedTarget.add(targetNote.pitch.midiNumber);
        }
      }
    } else {
      wrongInput.add(midi);
    }
  }

  if (wrongInput.isNotEmpty ||
      matchedPitchClasses.length < targetPitchClasses.length) {
    return ChordAttemptEvaluation(
      isComplete: false,
      matchedTargetMidis: matchedTarget,
      matchedInputMidis: matchedInput,
      wrongInputMidis: wrongInput,
    );
  }

  if (voicingMode == ChordVoicingMode.slashBass) {
    final lowestMidi = activeMidiNotes.reduce(min);
    final lowestPc = midiPitchClass(lowestMidi);
    if (lowestPc != chord.bassPitch.pitchClass) {
      return ChordAttemptEvaluation(
        isComplete: false,
        matchedTargetMidis: matchedTarget,
        matchedInputMidis: matchedInput,
        wrongInputMidis: const {},
        wrongBass: true,
      );
    }
  }

  return ChordAttemptEvaluation(
    isComplete: true,
    matchedTargetMidis: matchedTarget,
    matchedInputMidis: matchedInput,
    wrongInputMidis: const {},
  );
}
