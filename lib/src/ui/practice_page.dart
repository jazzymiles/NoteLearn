import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../app_strings.dart';
import '../midi_bridge.dart';
import '../music_theory.dart';
import 'app_theme.dart';
import 'piano_keyboard.dart';
import 'practice/practice_feedback.dart';
import 'practice/practice_menus_and_sheets.dart';
import 'practice/practice_staff_header.dart';
import 'studio_navigation.dart';

class StudioPracticePage extends StatelessWidget {
  const StudioPracticePage({
    super.key,
    required this.settings,
    required this.activeOctaveMask,
    required this.currentNote,
    this.currentChord,
    this.chordEvaluation,
    this.chordInputSnapshot = const {},
    this.latchedScreenCount = 0,
    this.chordQuizChoices = const [],
    this.wrongChoiceIndices = const {},
    this.lastWrongQuizSymbol,
    this.lastWrongEarNoteLabel,
    required this.lastAttemptCorrect,
    required this.lastMidiNote,
    required this.displayedPlayedPitch,
    required this.pressedNoteColor,
    required this.showTargetNote,
    this.soundEnabled = true,
    this.onEnableSound,
    required this.midiConnected,
    required this.sources,
    required this.selectedSource,
    required this.strings,
    required this.onSettingsChanged,
    required this.onNextNote,
    this.onClearChord,
    this.onListenChord,
    this.onListenNote,
    this.onSelectChordChoice,
    this.onSelectEarNoteChoice,
    required this.onToggleTargetNote,
    required this.onNavigate,
    this.compactMobile = false,
    this.liveSettingsListenable,
    this.liveSettingsGetter,
  });

  final QuizSettings settings;
  final int activeOctaveMask;
  final QuizNote? currentNote;
  final QuizChord? currentChord;
  final ChordAttemptEvaluation? chordEvaluation;
  final Set<int> chordInputSnapshot;
  final int latchedScreenCount;
  final List<ChordQuizChoice> chordQuizChoices;
  final Set<int> wrongChoiceIndices;
  final String? lastWrongQuizSymbol;
  final String? lastWrongEarNoteLabel;
  final bool? lastAttemptCorrect;
  final MidiNoteEvent? lastMidiNote;
  final Pitch? displayedPlayedPitch;
  final Color pressedNoteColor;
  final bool showTargetNote;
  final bool soundEnabled;
  final VoidCallback? onEnableSound;
  final bool midiConnected;
  final List<MidiSourceInfo> sources;
  final MidiSourceInfo? selectedSource;
  final AppStrings strings;
  final SettingsChanged onSettingsChanged;
  final VoidCallback onNextNote;
  final VoidCallback? onClearChord;
  final VoidCallback? onListenChord;
  final VoidCallback? onListenNote;
  final ValueChanged<int>? onSelectChordChoice;
  final ValueChanged<int>? onSelectEarNoteChoice;
  final VoidCallback onToggleTargetNote;
  final ValueChanged<StudioPage> onNavigate;
  final bool compactMobile;
  final Listenable? liveSettingsListenable;
  final QuizSettings Function()? liveSettingsGetter;

  QuizSettings get _liveSettings => liveSettingsGetter?.call() ?? settings;
  bool get _isChordMode => settings.exerciseMode.isChordMode;
  bool get _earMuted => settings.exerciseMode.isEarMode && !soundEnabled;
  bool get _effectiveShowHint =>
      showTargetNote && !settings.exerciseMode.hidesRevealHint;
  bool get _isSymbolMode => settings.exerciseMode == ExerciseMode.chordsSymbol;
  bool get _includeSlashBass => switch (settings.exerciseMode) {
    ExerciseMode.earChords => false,
    ExerciseMode.chordQuiz =>
      settings.chordInversions.length > 1 ||
          (currentChord != null &&
              currentChord!.inversion != ChordInversion.root),
    _ =>
      !_isSymbolMode || settings.chordVoicingMode == ChordVoicingMode.slashBass,
  };

  void _toggleClef(ClefType clef) {
    final current = _liveSettings;
    final selected = current.clefs.toSet();
    if (selected.contains(clef)) {
      if (selected.length == 1) return;
      selected.remove(clef);
    } else {
      selected.add(clef);
    }
    onSettingsChanged(current.copyWith(clefs: selected));
  }

  void _toggleKey(int fifths) {
    final current = _liveSettings;
    final selected = current.keySignatures.toSet();
    if (selected.contains(fifths)) {
      if (selected.length == 1) return;
      selected.remove(fifths);
    } else {
      selected.add(fifths);
    }
    onSettingsChanged(current.copyWith(keySignatures: selected));
  }

  Widget _listenButton({
    required Key buttonKey,
    required String label,
    required VoidCallback? onPressed,
  }) {
    return Tooltip(
      message: label,
      child: OutlinedButton.icon(
        key: buttonKey,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppPalette.surface,
          foregroundColor: AppPalette.muted,
          side: BorderSide(color: AppPalette.border),
          minimumSize: const Size(0, 31),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        ),
        icon: const Icon(Icons.music_note_rounded, size: 15),
        label: Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _noteNameToggleButton() {
    final revealLabel = _isSymbolMode ? strings.revealNotes : strings.revealHint;
    final hideLabel = _isSymbolMode ? strings.hideNotes : strings.hideHint;
    return Semantics(
      button: true,
      toggled: _effectiveShowHint,
      child: Tooltip(
        message: _effectiveShowHint ? hideLabel : revealLabel,
        child: OutlinedButton.icon(
          key: const ValueKey('reveal-note'),
          onPressed: onToggleTargetNote,
          style: OutlinedButton.styleFrom(
            backgroundColor: _effectiveShowHint
                ? AppPalette.accentSoft
                : AppPalette.surface,
            foregroundColor: _effectiveShowHint
                ? AppPalette.accentStrong
                : AppPalette.muted,
            side: BorderSide(
              color: _effectiveShowHint
                  ? AppPalette.accentStrong
                  : AppPalette.border,
            ),
            minimumSize: const Size(0, 31),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          icon: Icon(
            _effectiveShowHint
                ? Icons.visibility_rounded
                : Icons.visibility_outlined,
            size: 15,
          ),
          label: Text(
            revealLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: _effectiveShowHint
                  ? FontWeight.w600
                  : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileCircleAction({
    required Key buttonKey,
    required String tooltip,
    required IconData icon,
    required VoidCallback? onTap,
    required double size,
    required Color backgroundColor,
    required Color foregroundColor,
    bool? toggled,
  }) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      toggled: toggled,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          child: InkWell(
            key: buttonKey,
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: size,
              height: size,
              child: Icon(
                icon,
                size: size * 0.46,
                color: onTap == null ? AppPalette.muted : foregroundColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _nextNoteButton(bool hasTarget, bool reviewingAnswer) {
    final actionLabel = _isChordMode
        ? strings.nextChordAction
        : strings.nextNoteAction;
    return Tooltip(
      message: reviewingAnswer ? strings.manualAnswerReady : actionLabel,
      child: FilledButton(
        key: const ValueKey('next-note'),
        onPressed: hasTarget ? onNextNote : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(actionLabel),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward_rounded, size: 17),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (compactMobile) {
          return _buildMobilePractice(context, constraints);
        }
        return _buildDesktopPractice(constraints);
      },
    );
  }

  Widget _buildDesktopPractice(BoxConstraints constraints) {
    final short = constraints.maxHeight < 340;
    final horizontalPad = constraints.maxWidth < 700 ? 16.0 : 28.0;
    final note = currentNote;
    final chord = currentChord;
    final hasTarget = _isChordMode ? chord != null : note != null;
    final activeClef = chord?.clef ?? note?.clef ?? settings.clef;
    final activeKey =
        chord?.keySignature ?? note?.keySignature ?? settings.keySignature;
    final reviewingAnswer = lastAttemptCorrect == true && !settings.autoAdvance;
    final pressedPitch = lastMidiNote == null
        ? null
        : pitchFromMidiNumberInKey(lastMidiNote!.midiNote, activeKey);
    final playedName = lastAttemptCorrect == true
        ? note?.pitch.displayName(settings.notation)
        : pressedPitch?.displayName(settings.notation);
    final feedback = buildPracticeFeedback(
      settings: settings,
      earMuted: _earMuted,
      midiConnected: midiConnected,
      sources: sources,
      selectedSource: selectedSource,
      note: note,
      chord: chord,
      chordEvaluation: chordEvaluation,
      chordInputSnapshot: chordInputSnapshot,
      includeSlashBass: _includeSlashBass,
      lastAttemptCorrect: lastAttemptCorrect,
      lastMidiNote: lastMidiNote,
      pressedPitch: pressedPitch,
      playedName: playedName,
      lastWrongQuizSymbol: lastWrongQuizSymbol,
      lastWrongEarNoteLabel: lastWrongEarNoteLabel,
      strings: strings,
    );
    final (chordPlayedPitches, chordErrorPitches) = computeChordStaffPitches(
      chord: chord,
      chordEvaluation: chordEvaluation,
      chordInputSnapshot: chordInputSnapshot,
      compactMobile: false,
      midiConnected: midiConnected,
    );
    final showChordChoiceStrip =
        settings.exerciseMode == ExerciseMode.chordQuiz ||
        settings.exerciseMode == ExerciseMode.earChords;
    final showEarNotesStrip = settings.exerciseMode == ExerciseMode.earNotes;
    final showRevealButton = !settings.exerciseMode.hidesRevealHint;

    final modeButton = PracticeModePopoverButton(
      settings: settings,
      strings: strings,
      onSettingsChanged: onSettingsChanged,
      onNavigate: onNavigate,
    );
    final clefButton = PracticeClefPopoverButton(
      settings: settings,
      activeClef: activeClef,
      strings: strings,
      onToggleClef: _toggleClef,
      onNavigate: onNavigate,
    );
    final keyButton = PracticeKeyPopoverButton(
      settings: settings,
      activeKey: activeKey,
      strings: strings,
      onToggleKey: _toggleKey,
      onNavigate: onNavigate,
    );
    final listenChordBtn = _listenButton(
      buttonKey: const ValueKey('listen-chord'),
      label: strings.listenChord,
      onPressed: chord == null ? null : onListenChord,
    );
    final listenNoteBtn = _listenButton(
      buttonKey: const ValueKey('listen-note'),
      label: strings.listenNote,
      onPressed: note == null ? null : onListenNote,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        short ? 8 : 14,
        horizontalPad,
        short ? 8 : 12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                short ? 10 : 14,
                short ? 8 : 10,
                short ? 10 : 14,
                short ? 4 : 8,
              ),
              decoration: BoxDecoration(
                color: AppPalette.staffSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppPalette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (constraints.maxWidth < 520)
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        modeButton,
                        clefButton,
                        keyButton,
                        if (_isChordMode) listenChordBtn,
                        if (showEarNotesStrip) listenNoteBtn,
                        if (showRevealButton) _noteNameToggleButton(),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 7,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [modeButton, clefButton, keyButton],
                          ),
                        ),
                        if (_isChordMode) ...[
                          const SizedBox(width: 8),
                          listenChordBtn,
                        ],
                        if (showEarNotesStrip) ...[
                          const SizedBox(width: 8),
                          listenNoteBtn,
                        ],
                        if (showRevealButton) ...[
                          const SizedBox(width: 8),
                          _noteNameToggleButton(),
                        ],
                      ],
                    ),
                  SizedBox(
                    height: short ? 28 : 40,
                    child: Center(
                      child: DesktopPracticeTargetHeader(
                        settings: settings,
                        strings: strings,
                        note: note,
                        chord: chord,
                        effectiveShowHint: _effectiveShowHint,
                        includeSlashBass: _includeSlashBass,
                        earMuted: _earMuted,
                        lastAttemptCorrect: lastAttemptCorrect,
                        short: short,
                      ),
                    ),
                  ),
                  Expanded(
                    child: PracticeStaffViewport(
                      settings: settings,
                      strings: strings,
                      activeClef: activeClef,
                      activeKey: activeKey,
                      activeOctaveMask: activeOctaveMask,
                      note: note,
                      chord: chord,
                      chordEvaluation: chordEvaluation,
                      chordPlayedPitches: chordPlayedPitches,
                      chordErrorPitches: chordErrorPitches,
                      displayedPlayedPitch: displayedPlayedPitch,
                      pressedNoteColor: pressedNoteColor,
                      lastAttemptCorrect: lastAttemptCorrect,
                      effectiveShowHint: _effectiveShowHint,
                      earMuted: _earMuted,
                      onEnableSound: onEnableSound,
                      mobileStaffHintRules: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showChordChoiceStrip) ...[
            SizedBox(height: short ? 6 : 8),
            StudioChordChoiceStrip(
              choices: chordQuizChoices,
              wrongIndices: wrongChoiceIndices,
              solved: lastAttemptCorrect == true,
              notation: settings.notation,
              includeSlashBass: _includeSlashBass,
              onSelectChoice: onSelectChordChoice,
              disabled: _earMuted,
              compact: short,
            ),
          ] else if (showEarNotesStrip) ...[
            SizedBox(height: short ? 6 : 8),
            StudioEarNotesStrip(
              targetPitchClass: note?.pitch.pitchClass,
              wrongIndices: wrongChoiceIndices,
              solved: lastAttemptCorrect == true,
              notation: settings.notation,
              onSelectNote: onSelectEarNoteChoice,
              disabled: _earMuted,
              compact: short,
            ),
          ],
          SizedBox(height: short ? 6 : 8),
          if (constraints.maxWidth < 460)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasTarget)
                  Center(
                    child: PracticeFeedbackBar(
                      feedback: feedback,
                      settings: settings,
                      currentChord: chord,
                      chordEvaluation: chordEvaluation,
                      lastAttemptCorrect: lastAttemptCorrect,
                      pressedNoteColor: pressedNoteColor,
                      earMuted: _earMuted,
                      midiConnected: midiConnected,
                      latchedScreenCount: latchedScreenCount,
                      onClearChord: onClearChord,
                      strings: strings,
                      short: short,
                      narrow: true,
                    ),
                  ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: _nextNoteButton(
                    hasTarget && !_earMuted,
                    reviewingAnswer,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: hasTarget
                      ? PracticeFeedbackBar(
                          feedback: feedback,
                          settings: settings,
                          currentChord: chord,
                          chordEvaluation: chordEvaluation,
                          lastAttemptCorrect: lastAttemptCorrect,
                          pressedNoteColor: pressedNoteColor,
                          earMuted: _earMuted,
                          midiConnected: midiConnected,
                          latchedScreenCount: latchedScreenCount,
                          onClearChord: onClearChord,
                          strings: strings,
                          short: short,
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: 12),
                _nextNoteButton(hasTarget && !_earMuted, reviewingAnswer),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMobilePractice(
    BuildContext context,
    BoxConstraints constraints,
  ) {
    final short = constraints.maxHeight < 280;
    final note = currentNote;
    final chord = currentChord;
    final hasTarget = _isChordMode ? chord != null : note != null;
    final activeClef = chord?.clef ?? note?.clef ?? settings.clef;
    final activeKey =
        chord?.keySignature ?? note?.keySignature ?? settings.keySignature;
    final reviewingAnswer = lastAttemptCorrect == true && !settings.autoAdvance;
    final (chordPlayedPitches, chordErrorPitches) = computeChordStaffPitches(
      chord: chord,
      chordEvaluation: chordEvaluation,
      chordInputSnapshot: chordInputSnapshot,
      compactMobile: true,
      midiConnected: midiConnected,
    );

    final matchedMidis =
        (settings.exerciseMode == ExerciseMode.chordQuiz ||
            settings.exerciseMode == ExerciseMode.earChords)
        ? (lastAttemptCorrect == true
              ? (chord?.midiNumbers ?? const <int>{})
              : const <int>{})
        : (chordEvaluation?.matchedTargetMidis ?? const <int>{});

    final showChordDots =
        !_earMuted &&
        (settings.exerciseMode == ExerciseMode.chordsStaff ||
            settings.exerciseMode == ExerciseMode.chordsSymbol) &&
        chord != null;
    final showClear =
        showChordDots &&
        !midiConnected &&
        latchedScreenCount > 0 &&
        lastAttemptCorrect != true &&
        onClearChord != null;
    final showRevealButton = !settings.exerciseMode.hidesRevealHint;
    final showListenNoteButton =
        settings.exerciseMode == ExerciseMode.earNotes;

    final revealLabel = _isSymbolMode ? strings.revealNotes : strings.revealHint;
    final hideLabel = _isSymbolMode ? strings.hideNotes : strings.hideHint;
    final nextLabel = _isChordMode
        ? strings.nextChordAction
        : strings.nextNoteAction;
    final circleSize = short ? 34.0 : 42.0;
    final pillHeight = short ? 32.0 : 38.0;

    final clefExtra = settings.clefs.length > 1
        ? '+${settings.clefs.length - 1}'
        : '';
    final keyExtra = settings.keySignatures.length > 1
        ? ' +${settings.keySignatures.length - 1}'
        : '';
    final keyPart = '${compactKeySignatureLabel(strings, activeKey)}$keyExtra';

    return Padding(
      padding: EdgeInsets.fromLTRB(14, short ? 2 : 4, 14, short ? 6 : 10),
      child: Container(
        decoration: BoxDecoration(
          color: AppPalette.staffSurface,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppPalette.shadow,
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, cardBox) {
            final edgeInset = cardBox.maxWidth * 0.055;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    edgeInset,
                    short ? 8 : 14,
                    edgeInset,
                    0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Material(
                          color: AppPalette.paperControl,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            key: const ValueKey('practice-mode'),
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => showMobileModeSheet(
                              context: context,
                              settings: settings,
                              strings: strings,
                              onSettingsChanged: onSettingsChanged,
                              onNavigate: onNavigate,
                            ),
                            child: Container(
                              height: pillHeight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              alignment: Alignment.center,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      strings.mobileExerciseModeLabel(
                                        settings.exerciseMode,
                                      ),
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: short ? 12.5 : 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: AppPalette.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Material(
                          color: AppPalette.paperControl,
                          borderRadius: BorderRadius.circular(999),
                          child: InkWell(
                            key: const ValueKey('practice-clef-key'),
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => showMobileClefKeySheet(
                              context: context,
                              liveSettingsListenable: liveSettingsListenable,
                              liveSettingsGetter: () => _liveSettings,
                              strings: strings,
                              onToggleClef: _toggleClef,
                              onToggleKey: _toggleKey,
                              onNavigate: onNavigate,
                            ),
                            child: Container(
                              height: pillHeight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InlineClefGlyph(
                                    clef: activeClef,
                                    color: AppPalette.ink,
                                    height: short ? 16 : 19,
                                  ),
                                  if (clefExtra.isNotEmpty) ...[
                                    const SizedBox(width: 3),
                                    Text(
                                      clefExtra,
                                      style: TextStyle(
                                        fontSize: short ? 11.5 : 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppPalette.accentStrong,
                                      ),
                                    ),
                                  ],
                                  Flexible(
                                    child: Text(
                                      ' · $keyPart',
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: short ? 12 : 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppPalette.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 16,
                                    color: AppPalette.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: short ? 3 : 18),
                SizedBox(
                  height: short ? 22 : 44,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: edgeInset,
                      right: cardBox.maxWidth * 0.36,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: MobilePracticeTargetHeader(
                        settings: settings,
                        strings: strings,
                        note: note,
                        chord: chord,
                        effectiveShowHint: _effectiveShowHint,
                        includeSlashBass: _includeSlashBass,
                        earMuted: _earMuted,
                        lastAttemptCorrect: lastAttemptCorrect,
                        short: short,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: PracticeStaffViewport(
                    settings: settings,
                    strings: strings,
                    activeClef: activeClef,
                    activeKey: activeKey,
                    activeOctaveMask: activeOctaveMask,
                    note: note,
                    chord: chord,
                    chordEvaluation: chordEvaluation,
                    chordPlayedPitches: chordPlayedPitches,
                    chordErrorPitches: chordErrorPitches,
                    displayedPlayedPitch: displayedPlayedPitch,
                    pressedNoteColor: pressedNoteColor,
                    lastAttemptCorrect: lastAttemptCorrect,
                    effectiveShowHint: _effectiveShowHint,
                    earMuted: _earMuted,
                    onEnableSound: onEnableSound,
                    mobileStaffHintRules: true,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    edgeInset,
                    2,
                    edgeInset,
                    short ? 8 : 14,
                  ),
                  child: Row(
                    children: [
                      if (showRevealButton)
                        _mobileCircleAction(
                          buttonKey: const ValueKey('reveal-note'),
                          tooltip: _effectiveShowHint ? hideLabel : revealLabel,
                          icon: _effectiveShowHint
                              ? Icons.visibility_rounded
                              : Icons.visibility_outlined,
                          onTap: onToggleTargetNote,
                          size: circleSize,
                          backgroundColor: _effectiveShowHint
                              ? AppPalette.accentSoft
                              : AppPalette.paperControl,
                          foregroundColor: _effectiveShowHint
                              ? AppPalette.accentStrong
                              : AppPalette.ink,
                          toggled: _effectiveShowHint,
                        ),
                      Expanded(
                        child: Center(
                          child: showChordDots
                              ? Row(
                                  key: const ValueKey('chord-progress-dots'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < chord.notes.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const SizedBox(width: 6),
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: matchedMidis.contains(
                                                chord.notes[i].pitch.midiNumber,
                                              )
                                              ? AppPalette.success
                                              : AppPalette.paperControl,
                                        ),
                                      ),
                                    ],
                                    if (showClear) ...[
                                      const SizedBox(width: 10),
                                      Semantics(
                                        button: true,
                                        label: strings.clearSelection,
                                        child: Tooltip(
                                          message: strings.clearSelection,
                                          child: Material(
                                            color: AppPalette.paperControl,
                                            shape: const CircleBorder(),
                                            child: InkWell(
                                              key: const ValueKey(
                                                'clear-chord',
                                              ),
                                              customBorder:
                                                  const CircleBorder(),
                                              onTap: onClearChord,
                                              child: const SizedBox(
                                                width: 28,
                                                height: 28,
                                                child: Icon(
                                                  Icons.refresh_rounded,
                                                  size: 15,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                      if (_isChordMode) ...[
                        _mobileCircleAction(
                          buttonKey: const ValueKey('listen-chord'),
                          tooltip: strings.listenChord,
                          icon: Icons.play_arrow_rounded,
                          onTap: chord == null ? null : onListenChord,
                          size: circleSize,
                          backgroundColor: AppPalette.accentSoft,
                          foregroundColor: AppPalette.accentStrong,
                        ),
                        const SizedBox(width: 8),
                      ] else if (showListenNoteButton) ...[
                        _mobileCircleAction(
                          buttonKey: const ValueKey('listen-note'),
                          tooltip: strings.listenNote,
                          icon: Icons.play_arrow_rounded,
                          onTap: note == null ? null : onListenNote,
                          size: circleSize,
                          backgroundColor: AppPalette.accentSoft,
                          foregroundColor: AppPalette.accentStrong,
                        ),
                        const SizedBox(width: 8),
                      ],
                      _mobileCircleAction(
                        buttonKey: const ValueKey('next-note'),
                        tooltip: reviewingAnswer
                            ? strings.manualAnswerReady
                            : nextLabel,
                        icon: Icons.arrow_forward_rounded,
                        onTap: hasTarget && !_earMuted ? onNextNote : null,
                        size: circleSize,
                        backgroundColor: reviewingAnswer
                            ? AppPalette.ink
                            : AppPalette.paperControl,
                        foregroundColor: reviewingAnswer
                            ? AppPalette.background
                            : AppPalette.ink,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
