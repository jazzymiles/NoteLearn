import 'dart:math';

import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../midi_bridge.dart';
import '../../music_theory.dart';
import '../app_theme.dart';

String buildPracticeIdleFeedback({
  required QuizSettings settings,
  required bool earMuted,
  required bool midiConnected,
  required List<MidiSourceInfo> sources,
  required MidiSourceInfo? selectedSource,
  required AppStrings strings,
}) {
  if (earMuted) {
    return settings.exerciseMode == ExerciseMode.earChords
        ? strings.earChordsSoundOffMessage
        : strings.earNotesSoundOffMessage;
  }
  switch (settings.exerciseMode) {
    case ExerciseMode.chordQuiz:
      return strings.chordQuizPrompt;
    case ExerciseMode.earChords:
      return strings.earChordsPrompt;
    case ExerciseMode.earNotes:
      return strings.earNotesPrompt;
    case ExerciseMode.chordsStaff:
    case ExerciseMode.chordsSymbol:
      if (!midiConnected) return strings.pressChordKeys;
      if (selectedSource != null) {
        return strings.playChordOnDevice(selectedSource.name);
      }
      if (sources.length == 1) {
        return strings.playChordOnDevice(sources.first.name);
      }
      return strings.playChordOnMidi;
    case ExerciseMode.notes:
      if (!midiConnected) return strings.pressPianoKey;
      if (selectedSource != null) {
        return strings.playOnDevice(selectedSource.name);
      }
      if (sources.length == 1) {
        return strings.playOnDevice(sources.first.name);
      }
      return strings.playOnMidi;
  }
}

String buildPracticeFeedback({
  required QuizSettings settings,
  required bool earMuted,
  required bool midiConnected,
  required List<MidiSourceInfo> sources,
  required MidiSourceInfo? selectedSource,
  required QuizNote? note,
  required QuizChord? chord,
  required ChordAttemptEvaluation? chordEvaluation,
  required Set<int> chordInputSnapshot,
  required bool includeSlashBass,
  required bool? lastAttemptCorrect,
  required MidiNoteEvent? lastMidiNote,
  required Pitch? pressedPitch,
  required String? playedName,
  required String? lastWrongQuizSymbol,
  required String? lastWrongEarNoteLabel,
  required AppStrings strings,
}) {
  String idle() => buildPracticeIdleFeedback(
    settings: settings,
    earMuted: earMuted,
    midiConnected: midiConnected,
    sources: sources,
    selectedSource: selectedSource,
    strings: strings,
  );

  if (settings.exerciseMode.isChordMode) {
    if (earMuted || chord == null) return idle();
    final symbol = chord.symbol(
      settings.notation,
      includeSlashBass: includeSlashBass,
    );
    if (lastAttemptCorrect == true) {
      return strings.correctAnswer(
        '$symbol (${chord.notesSummary(settings.notation)})',
      );
    }
    if ((settings.exerciseMode == ExerciseMode.chordQuiz ||
            settings.exerciseMode == ExerciseMode.earChords) &&
        lastAttemptCorrect == false &&
        lastWrongQuizSymbol != null) {
      return strings.chordQuizWrongFeedback(lastWrongQuizSymbol);
    }
    final eval = chordEvaluation;
    if (eval == null) return idle();

    String formatMidis(Iterable<int> midis, {String separator = ', '}) {
      final sorted = midis.toList()..sort();
      return sorted
          .map((m) => chord.spellMidiNote(m)?.displayName(settings.notation))
          .whereType<String>()
          .join(separator);
    }

    final detected = detectPlayedChord(
      chordInputSnapshot,
      keySignature: chord.keySignature,
      referenceChord: chord,
    );
    final detectedSymbol = detected?.symbol(settings.notation);

    if (eval.wrongInputMidis.isNotEmpty) {
      if (detectedSymbol != null) {
        return strings.chordPlayedRecognizedFeedback(
          detectedSymbol,
          formatMidis(chordInputSnapshot, separator: ' – '),
        );
      }
      return strings.chordWrongNotesFeedback(formatMidis(eval.wrongInputMidis));
    }
    if (eval.wrongOctaveOrVoicing) {
      return detectedSymbol != null
          ? '$detectedSymbol · ${strings.chordWrongOctaveFeedback}'
          : strings.chordWrongOctaveFeedback;
    }
    if (eval.wrongVoicingOnly) {
      return detectedSymbol != null
          ? '$detectedSymbol · ${strings.chordWrongVoicingFeedback}'
          : strings.chordWrongVoicingFeedback;
    }
    if (eval.wrongBass) {
      final bassLabel = settings.notation.labelForLetter(
        chord.bassPitch.letter,
        accidental: chord.bassPitch.accidental,
      );
      final msg = strings.chordWrongBassFeedback(bassLabel);
      return detectedSymbol != null ? '$detectedSymbol · $msg' : msg;
    }
    if (eval.matchedInputMidis.isNotEmpty) {
      final matchedNotes = formatMidis(eval.matchedInputMidis);
      final heldSummary = detectedSymbol != null
          ? '$detectedSymbol ($matchedNotes)'
          : matchedNotes;
      return strings.chordProgressFeedback(
        heldSummary,
        eval.matchedTargetMidis.length,
        chord.notes.length,
      );
    }
    return idle();
  }

  if (earMuted) return idle();
  if (lastAttemptCorrect == true) {
    return strings.correctAnswer(playedName ?? '');
  }
  if (lastAttemptCorrect == false) {
    if (settings.exerciseMode == ExerciseMode.earNotes &&
        lastMidiNote == null &&
        lastWrongEarNoteLabel != null) {
      return strings.tryAgain(lastWrongEarNoteLabel);
    }
    final name = playedName ?? '';
    if (note != null && lastMidiNote != null) {
      final playedMidi = lastMidiNote.midiNote;
      final targetMidi = note.pitch.midiNumber;
      if (midiPitchClass(playedMidi) == note.pitch.pitchClass &&
          playedMidi != targetMidi) {
        return playedMidi < targetMidi
            ? strings.tryAgainOctaveHigher(name)
            : strings.tryAgainOctaveLower(name);
      }
    }
    if (note != null &&
        pressedPitch != null &&
        pressedPitch.letter == note.pitch.letter &&
        pressedPitch.accidental != note.pitch.accidental) {
      return writtenAccidental(note.pitch, note.keySignature) != null
          ? strings.tryAgainAccidental(name)
          : strings.tryAgainKeySignature(name);
    }
    return strings.tryAgain(name);
  }
  return idle();
}

(List<Pitch> played, List<Pitch> errors) computeChordStaffPitches({
  required QuizChord? chord,
  required ChordAttemptEvaluation? chordEvaluation,
  required Set<int> chordInputSnapshot,
  required bool compactMobile,
  required bool midiConnected,
}) {
  if (chord == null || chordEvaluation == null) return (const [], const []);

  if (compactMobile && !midiConnected) {
    final octaveShift = ((chord.bassPitch.midiNumber - 60) / 12).round() * 12;
    final played = [
      for (final n in chord.notes)
        if (chordEvaluation.matchedTargetMidis.contains(n.pitch.midiNumber))
          n.pitch,
    ]..sort((a, b) => a.midiNumber.compareTo(b.midiNumber));
    final wrongMidis = chordEvaluation.wrongInputMidis
        .map((m) => (m + octaveShift).clamp(21, 108))
        .toList()
      ..sort();
    final errors = [
      for (final m in wrongMidis)
        if (chord.spellMidiNote(m) case final Pitch p) p,
    ];
    return (played, errors);
  }

  List<Pitch> mapMidis(Iterable<int> midis) {
    final sorted = midis.map((m) => m.clamp(21, 108)).toList()..sort();
    return [
      for (final m in sorted)
        if (chord.spellMidiNote(m) case final Pitch p) p,
    ];
  }

  final played = mapMidis(chordEvaluation.matchedInputMidis);
  final errors = <int>{...chordEvaluation.wrongInputMidis};
  if (chordEvaluation.wrongOctaveOrVoicing) {
    errors.addAll(chordInputSnapshot.difference(chord.midiNumbers));
  } else if ((chordEvaluation.wrongVoicingOnly || chordEvaluation.wrongBass) &&
      chordInputSnapshot.isNotEmpty) {
    errors.add(chordInputSnapshot.reduce(min));
  }
  return (played, mapMidis(errors));
}

class PracticeFeedbackBar extends StatelessWidget {
  const PracticeFeedbackBar({
    super.key,
    required this.feedback,
    required this.settings,
    required this.currentChord,
    required this.chordEvaluation,
    required this.lastAttemptCorrect,
    required this.pressedNoteColor,
    required this.earMuted,
    required this.midiConnected,
    required this.latchedScreenCount,
    required this.onClearChord,
    required this.strings,
    required this.short,
    this.narrow = false,
  });

  final String feedback;
  final QuizSettings settings;
  final QuizChord? currentChord;
  final ChordAttemptEvaluation? chordEvaluation;
  final bool? lastAttemptCorrect;
  final Color pressedNoteColor;
  final bool earMuted;
  final bool midiConnected;
  final int latchedScreenCount;
  final VoidCallback? onClearChord;
  final AppStrings strings;
  final bool short;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final isChordMode = settings.exerciseMode.isChordMode;
    final reviewingAnswer = lastAttemptCorrect == true && !settings.autoAdvance;
    final chord = isChordMode ? currentChord : null;
    final matchedTarget = chordEvaluation?.matchedTargetMidis ?? const <int>{};
    final inProgress =
        isChordMode && lastAttemptCorrect == null && matchedTarget.isNotEmpty;
    final showProgressDots =
        chord != null &&
        !earMuted &&
        (settings.exerciseMode == ExerciseMode.chordsStaff ||
            settings.exerciseMode == ExerciseMode.chordsSymbol ||
            matchedTarget.isNotEmpty);
    final showClear =
        isChordMode &&
        !earMuted &&
        !midiConnected &&
        latchedScreenCount > 0 &&
        lastAttemptCorrect != true &&
        onClearChord != null;

    return Semantics(
      liveRegion: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: narrow ? (short ? 36 : 40) : (short ? 24 : 28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!earMuted && lastAttemptCorrect != null) ...[
              Icon(
                lastAttemptCorrect! ? Icons.check_rounded : Icons.close_rounded,
                size: 16,
                color: pressedNoteColor,
              ),
              const SizedBox(width: 7),
            ] else if (showProgressDots) ...[
              Row(
                key: const ValueKey('chord-progress-dots'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < chord.notes.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: matchedTarget.contains(
                              chord.notes[i].pitch.midiNumber,
                            )
                            ? AppPalette.success
                            : AppPalette.border,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                feedback,
                key: const ValueKey('practice-feedback'),
                maxLines: reviewingAnswer ? 3 : 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: lastAttemptCorrect != null
                      ? pressedNoteColor
                      : inProgress
                      ? AppPalette.ink
                      : AppPalette.muted,
                  fontSize: 12,
                ),
              ),
            ),
            if (showClear) ...[
              const SizedBox(width: 8),
              TextButton(
                key: const ValueKey('clear-chord'),
                onPressed: onClearChord,
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 26),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  strings.clearSelection,
                  style: TextStyle(fontSize: 11.5, color: AppPalette.muted),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
