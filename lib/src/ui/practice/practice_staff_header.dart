import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_strings.dart';
import '../../music_theory.dart';
import '../../staff_painter.dart';
import '../app_theme.dart';

class DesktopPracticeTargetHeader extends StatelessWidget {
  const DesktopPracticeTargetHeader({
    super.key,
    required this.settings,
    required this.strings,
    required this.note,
    required this.chord,
    required this.effectiveShowHint,
    required this.includeSlashBass,
    required this.earMuted,
    required this.lastAttemptCorrect,
    required this.short,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final QuizNote? note;
  final QuizChord? chord;
  final bool effectiveShowHint;
  final bool includeSlashBass;
  final bool earMuted;
  final bool? lastAttemptCorrect;
  final bool short;

  @override
  Widget build(BuildContext context) {
    if (earMuted) return const SizedBox.shrink();
    if (!settings.exerciseMode.isChordMode) {
      final solvedEarNote =
          settings.exerciseMode == ExerciseMode.earNotes &&
          lastAttemptCorrect == true;
      if ((!effectiveShowHint && !solvedEarNote) || note == null) {
        return const SizedBox.shrink();
      }
      return Text(
        note!.pitch.displayName(settings.notation),
        key: const ValueKey('target-note-name'),
        style: TextStyle(
          fontSize: short ? 20 : 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          height: 1.05,
          color: solvedEarNote ? AppPalette.success : AppPalette.ink,
        ),
      );
    }

    final activeChord = chord;
    if (activeChord == null) return const SizedBox.shrink();
    final isSymbolMode = settings.exerciseMode == ExerciseMode.chordsSymbol;
    final solvedHiddenChord =
        (settings.exerciseMode == ExerciseMode.chordQuiz ||
            settings.exerciseMode == ExerciseMode.earChords) &&
        lastAttemptCorrect == true;
    final showSymbol = isSymbolMode || effectiveShowHint || solvedHiddenChord;
    if (!showSymbol) return const SizedBox.shrink();

    final symbol = activeChord.symbol(
      settings.notation,
      includeSlashBass: includeSlashBass,
    );
    final subtitle = (effectiveShowHint || solvedHiddenChord)
        ? activeChord.notesSummary(settings.notation)
        : strings.chordDescription(
            activeChord,
            settings.notation,
            includeInversion: includeSlashBass,
          );

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Row(
        key: const ValueKey('target-note-name'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            symbol,
            key: const ValueKey('target-chord-symbol'),
            style: TextStyle(
              fontSize: short ? 20 : 27,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              height: 1.05,
              color: AppPalette.ink,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: short ? 11.5 : 13,
              fontWeight: FontWeight.w400,
              color: AppPalette.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class MobilePracticeTargetHeader extends StatelessWidget {
  const MobilePracticeTargetHeader({
    super.key,
    required this.settings,
    required this.strings,
    required this.note,
    required this.chord,
    required this.effectiveShowHint,
    required this.includeSlashBass,
    required this.earMuted,
    required this.lastAttemptCorrect,
    required this.short,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final QuizNote? note;
  final QuizChord? chord;
  final bool effectiveShowHint;
  final bool includeSlashBass;
  final bool earMuted;
  final bool? lastAttemptCorrect;
  final bool short;

  @override
  Widget build(BuildContext context) {
    if (earMuted) return const SizedBox.shrink();
    final solved = lastAttemptCorrect == true;
    if (!settings.exerciseMode.isChordMode) {
      if ((!effectiveShowHint && !solved) || note == null) {
        return const SizedBox.shrink();
      }
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          note!.pitch.displayName(settings.notation),
          key: const ValueKey('target-note-name'),
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: short ? 20 : 28,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            height: 1.05,
            color: solved ? AppPalette.success : AppPalette.ink,
          ),
        ),
      );
    }

    final activeChord = chord;
    if (activeChord == null) return const SizedBox.shrink();
    final isSymbolMode = settings.exerciseMode == ExerciseMode.chordsSymbol;
    final showSymbol = isSymbolMode || effectiveShowHint || solved;
    if (!showSymbol) return const SizedBox.shrink();

    final symbol = activeChord.symbol(
      settings.notation,
      includeSlashBass: includeSlashBass,
    );
    final subtitle = (effectiveShowHint || solved)
        ? activeChord.notesSummary(settings.notation)
        : strings.chordDescription(
            activeChord,
            settings.notation,
            includeInversion: includeSlashBass,
          );

    if (short) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          key: const ValueKey('target-note-name'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              symbol,
              key: const ValueKey('target-chord-symbol'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.4,
                height: 1.05,
                color: solved ? AppPalette.success : AppPalette.ink,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              subtitle,
              style: TextStyle(fontSize: 11.5, color: AppPalette.muted),
            ),
          ],
        ),
      );
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        key: const ValueKey('target-note-name'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            symbol,
            key: const ValueKey('target-chord-symbol'),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.5,
              height: 1.05,
              color: solved ? AppPalette.success : AppPalette.ink,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: AppPalette.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class PracticeStaffViewport extends StatelessWidget {
  const PracticeStaffViewport({
    super.key,
    required this.settings,
    required this.strings,
    required this.activeClef,
    required this.activeKey,
    required this.activeOctaveMask,
    required this.note,
    required this.chord,
    required this.chordEvaluation,
    required this.chordPlayedPitches,
    required this.chordErrorPitches,
    required this.displayedPlayedPitch,
    required this.pressedNoteColor,
    required this.lastAttemptCorrect,
    required this.effectiveShowHint,
    required this.earMuted,
    required this.onEnableSound,
    required this.mobileStaffHintRules,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final ClefType activeClef;
  final int activeKey;
  final int activeOctaveMask;
  final QuizNote? note;
  final QuizChord? chord;
  final ChordAttemptEvaluation? chordEvaluation;
  final List<Pitch> chordPlayedPitches;
  final List<Pitch> chordErrorPitches;
  final Pitch? displayedPlayedPitch;
  final Color pressedNoteColor;
  final bool? lastAttemptCorrect;
  final bool effectiveShowHint;
  final bool earMuted;
  final VoidCallback? onEnableSound;
  final bool mobileStaffHintRules;

  @override
  Widget build(BuildContext context) {
    final isChordMode = settings.exerciseMode.isChordMode;
    final isSymbolMode = settings.exerciseMode == ExerciseMode.chordsSymbol;
    final isEarNotes = settings.exerciseMode == ExerciseMode.earNotes;
    final isEarChords = settings.exerciseMode == ExerciseMode.earChords;
    final solved = lastAttemptCorrect == true;

    final staffNote = isChordMode
        ? null
        : (isEarNotes ? (solved ? note : null) : note);
    final staffSecondaryPitch = isEarNotes
        ? (solved ? note?.pitch : null)
        : displayedPlayedPitch;

    final hideTargetChord = isEarChords
        ? !solved
        : (mobileStaffHintRules
              ? (isSymbolMode && !effectiveShowHint && !solved)
              : (isSymbolMode && !effectiveShowHint));
    final targetChordIsHint = mobileStaffHintRules
        ? (isSymbolMode && effectiveShowHint && !solved)
        : (isSymbolMode && effectiveShowHint);

    final Set<int> matchedMidis;
    if (isEarChords) {
      matchedMidis = solved ? (chord?.midiNumbers ?? const <int>{}) : const {};
    } else if (settings.exerciseMode == ExerciseMode.chordQuiz) {
      matchedMidis = solved
          ? (chord?.midiNumbers ?? const <int>{})
          : (chordEvaluation?.matchedTargetMidis ?? const <int>{});
    } else {
      matchedMidis = chordEvaluation?.matchedTargetMidis ?? const <int>{};
    }

    final staffWidget = Semantics(
      label: strings.staffHint,
      image: true,
      child: CustomPaint(
        key: const ValueKey('practice-staff'),
        painter: StaffPainter(
          clef: activeClef,
          keySignature: activeKey,
          note: staffNote,
          chord: isChordMode ? chord : null,
          hideTargetChord: hideTargetChord,
          targetChordIsHint: targetChordIsHint,
          matchedTargetMidis: matchedMidis,
          playedPitches: isEarChords ? const [] : chordPlayedPitches,
          errorPitches: isEarChords ? const [] : chordErrorPitches,
          secondaryPitch: staffSecondaryPitch,
          secondaryNoteColor: isEarNotes && solved
              ? AppPalette.success
              : pressedNoteColor,
          secondaryIsError: !isEarNotes && lastAttemptCorrect == false,
          lowExtreme: (activeOctaveMask & (1 << 0)) != 0,
          highExtreme: (activeOctaveMask & (1 << 7)) != 0,
          lineColor: AppPalette.notationInk,
          noteColor: AppPalette.notationInk,
          accentColor: AppPalette.accentStrong,
          confirmedColor: AppPalette.success,
          errorColor: AppPalette.warning,
        ),
      ),
    );

    if (!earMuted) return staffWidget;

    final muteText = settings.exerciseMode == ExerciseMode.earChords
        ? strings.earChordsSoundOffMessage
        : strings.earNotesSoundOffMessage;

    return Stack(
      fit: StackFit.expand,
      children: [
        Opacity(opacity: 0.22, child: staffWidget),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: GestureDetector(
                key: const ValueKey('ear-sound-off-banner'),
                behavior: HitTestBehavior.opaque,
                onTap: onEnableSound,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.volume_off_rounded,
                        size: 18,
                        color: AppPalette.muted,
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          muteText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                            color: AppPalette.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
