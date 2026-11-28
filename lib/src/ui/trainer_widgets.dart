part of '../../main.dart';

class _StudioShell extends StatelessWidget {
  const _StudioShell({
    required this.page,
    required this.strings,
    required this.preferences,
    required this.settings,
    required this.keyboardProfile,
    required this.selectedSource,
    required this.lastMidiNote,
    required this.loadingSources,
    required this.onNavigate,
    required this.onSoundToggle,
    required this.child,
  });

  final StudioPage page;
  final AppStrings strings;
  final AppPreferences preferences;
  final QuizSettings settings;
  final KeyboardProfile keyboardProfile;
  final MidiSourceInfo? selectedSource;
  final MidiNoteEvent? lastMidiNote;
  final bool loadingSources;
  final ValueChanged<StudioPage> onNavigate;
  final VoidCallback onSoundToggle;
  final Widget child;

  String _label(StudioPage target) => switch (target) {
    StudioPage.practice => strings.practice,
    StudioPage.exercise => strings.exercise,
    StudioPage.instrument => strings.instrument,
    StudioPage.appearance => strings.appearance,
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isMacWindow =
            defaultTargetPlatform == TargetPlatform.macOS && width >= 720;
        final showBrandText = width >= 860;
        final showBrandIcon = width >= 580;
        final compactTabs = width < 640;
        final horizontalPad = width < 600 ? 12.0 : 20.0;

        const navItems = [
          (StudioPage.practice, Icons.music_note_outlined),
          (StudioPage.exercise, Icons.tune_rounded),
          (StudioPage.instrument, Icons.piano_outlined),
          (StudioPage.appearance, Icons.contrast_rounded),
        ];

        return Column(
          children: [
            Container(
              key: const ValueKey('studio-topbar'),
              height: 46,
              padding: EdgeInsets.only(
                left: isMacWindow ? 78 : horizontalPad,
                right: horizontalPad - 4,
              ),
              decoration: BoxDecoration(
                color: AppPalette.sidebar,
                border: Border(bottom: BorderSide(color: AppPalette.border)),
              ),
              child: Row(
                children: [
                  if (showBrandIcon) ...[
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppPalette.ink,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.piano_outlined,
                        size: 16,
                        color: AppPalette.background,
                      ),
                    ),
                    if (showBrandText) ...[
                      const SizedBox(width: 9),
                      Text(
                        'NoteLearn',
                        style: TextStyle(
                          color: AppPalette.ink,
                          fontSize: 14,
                          letterSpacing: -0.4,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            color: AppPalette.background,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: AppPalette.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (var i = 0; i < navItems.length; i++) ...[
                                if (i > 0) const SizedBox(width: 2),
                                _StudioNavTab(
                                  key: ValueKey('nav-${navItems[i].$1.name}'),
                                  label: _label(navItems[i].$1),
                                  icon: navItems[i].$2,
                                  selected: page == navItems[i].$1,
                                  compact: compactTabs,
                                  onTap: () => onNavigate(navItems[i].$1),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    key: const ValueKey('studio-sound'),
                    tooltip: preferences.soundEnabled
                        ? strings.muteSound
                        : strings.enableSound,
                    constraints: const BoxConstraints.tightFor(
                      width: 34,
                      height: 34,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: onSoundToggle,
                    icon: Icon(
                      preferences.soundEnabled
                          ? Icons.volume_up_outlined
                          : Icons.volume_off_outlined,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
            _StudioStatusBar(
              strings: strings,
              settings: settings,
              keyboardProfile: keyboardProfile,
              selectedSource: selectedSource,
              lastMidiNote: lastMidiNote,
              loadingSources: loadingSources,
              onTapInstrument: () => onNavigate(StudioPage.instrument),
            ),
          ],
        );
      },
    );
  }
}

class _StudioNavTab extends StatelessWidget {
  const _StudioNavTab({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: compact ? label : null,
        child: Material(
          color: selected ? AppPalette.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6.5),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6.5),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: 6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 15,
                    color: selected ? AppPalette.accentStrong : AppPalette.muted,
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 7),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected ? AppPalette.ink : AppPalette.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudioStatusBar extends StatelessWidget {
  const _StudioStatusBar({
    required this.strings,
    required this.settings,
    required this.keyboardProfile,
    required this.selectedSource,
    required this.lastMidiNote,
    required this.loadingSources,
    required this.onTapInstrument,
  });

  final AppStrings strings;
  final QuizSettings settings;
  final KeyboardProfile keyboardProfile;
  final MidiSourceInfo? selectedSource;
  final MidiNoteEvent? lastMidiNote;
  final bool loadingSources;
  final VoidCallback onTapInstrument;

  String _midiRangeSummary() {
    if (keyboardProfile.hasCalibratedRange) {
      final low = pitchFromMidiNumber(
        keyboardProfile.minMidiNote!,
      )?.displayName(NotationSystem.english);
      final high = pitchFromMidiNumber(
        keyboardProfile.maxMidiNote!,
      )?.displayName(NotationSystem.english);
      if (low != null && high != null) return '$low–$high';
    }
    return loadingSources
        ? strings.connecting
        : selectedSource == null
        ? strings.readyToPractice
        : strings.midiConnected;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPad = width < 600 ? 12.0 : 20.0;
        final sourceLabel = selectedSource?.name ?? strings.onScreenKeyboard;
        final playedPitch = lastMidiNote == null
            ? null
            : pitchFromMidiNumberInKey(
                lastMidiNote!.midiNote,
                settings.keySignature,
              );

        return Container(
          key: const ValueKey('studio-statusbar'),
          height: 28,
          padding: EdgeInsets.symmetric(horizontal: horizontalPad),
          decoration: BoxDecoration(
            color: AppPalette.statusBar,
            border: Border(top: BorderSide(color: AppPalette.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Tooltip(
                    message: sourceLabel,
                    child: InkWell(
                      key: const ValueKey('source-status'),
                      onTap: onTapInstrument,
                      borderRadius: BorderRadius.circular(5),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 3,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: loadingSources
                                    ? AppPalette.muted
                                    : AppPalette.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                width >= 500
                                    ? '$sourceLabel · ${_midiRangeSummary()}'
                                    : sourceLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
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
              if (width >= 760) ...[
                const SizedBox(width: 12),
                Container(
                  key: const ValueKey('status-midi-monitor'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.surface,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppPalette.border),
                  ),
                  child: Text(
                    playedPitch != null && lastMidiNote != null
                        ? 'MIDI · ${playedPitch.displayName(settings.notation)} · vel ${lastMidiNote!.velocity}'
                        : strings.midiMonitorIdle,
                    style: TextStyle(fontSize: 10, color: AppPalette.muted),
                  ),
                ),
              ],
              if (width >= 980) ...[
                const SizedBox(width: 16),
                Text(
                  '${strings.validationModeLabel(keyboardProfile.validationMode)} · ⌘1–4 · ⌘,',
                  style: TextStyle(fontSize: 10.5, color: AppPalette.muted),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StudioPractice extends StatelessWidget {
  const _StudioPractice({
    required this.settings,
    required this.keyboardProfile,
    required this.currentNote,
    required this.noteSequence,
    required this.lastAttemptCorrect,
    required this.lastMidiNote,
    required this.displayedPlayedPitch,
    required this.pressedNoteColor,
    required this.showTargetNote,
    required this.selectedSource,
    required this.strings,
    required this.onSettingsChanged,
    required this.onNextNote,
    required this.onToggleTargetNote,
    required this.onNavigate,
    required this.onRecoverRange,
  });

  final QuizSettings settings;
  final KeyboardProfile keyboardProfile;
  final QuizNote? currentNote;
  final int noteSequence;
  final bool? lastAttemptCorrect;
  final MidiNoteEvent? lastMidiNote;
  final Pitch? displayedPlayedPitch;
  final Color pressedNoteColor;
  final bool showTargetNote;
  final MidiSourceInfo? selectedSource;
  final AppStrings strings;
  final SettingsChanged onSettingsChanged;
  final VoidCallback onNextNote;
  final VoidCallback onToggleTargetNote;
  final ValueChanged<StudioPage> onNavigate;
  final VoidCallback onRecoverRange;

  void _toggleClef(ClefType clef) {
    final selected = settings.clefs.toSet();
    if (selected.contains(clef)) {
      if (selected.length == 1) return;
      selected.remove(clef);
    } else {
      selected.add(clef);
    }
    onSettingsChanged(settings.copyWith(clefs: selected));
  }

  void _toggleKey(int fifths) {
    final selected = settings.keySignatures.toSet();
    if (selected.contains(fifths)) {
      if (selected.length == 1) return;
      selected.remove(fifths);
    } else {
      selected.add(fifths);
    }
    onSettingsChanged(settings.copyWith(keySignatures: selected));
  }

  String _buildFeedback({
    required QuizNote? note,
    required Pitch? pressedPitch,
    required String? playedName,
  }) {
    if (lastAttemptCorrect == true) {
      return strings.correctAnswer(playedName ?? '');
    }
    if (lastAttemptCorrect == false) {
      final name = playedName ?? '';
      if (note != null &&
          lastMidiNote != null &&
          keyboardProfile.validationMode != NoteValidationMode.anyOctave) {
        final playedMidi = lastMidiNote!.midiNote;
        final targetMidi = note.pitch.midiNumber;
        if ((playedMidi % 12 + 12) % 12 == note.pitch.pitchClass &&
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
        return strings.tryAgainKeySignature(name);
      }
      return strings.tryAgain(name);
    }
    return selectedSource == null
        ? strings.pressPianoKey
        : strings.playOnDevice(selectedSource!.name);
  }

  Widget _clefPopoverButton(ClefType activeClef) {
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppPalette.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStatePropertyAll(BorderSide(color: AppPalette.border)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      menuChildren: [
        for (final clef in ClefType.values)
          MenuItemButton(
            key: ValueKey('quick-clef-${clef.name}'),
            closeOnActivate: false,
            onPressed: () => _toggleClef(clef),
            leadingIcon: Icon(
              settings.clefs.contains(clef)
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 16,
              color: settings.clefs.contains(clef)
                  ? AppPalette.accentStrong
                  : AppPalette.muted,
            ),
            child: Text(
              strings.clefLabel(clef),
              style: TextStyle(fontSize: 12, color: AppPalette.ink),
            ),
          ),
        Divider(color: AppPalette.border, height: 8),
        MenuItemButton(
          key: const ValueKey('quick-clef-all-settings'),
          onPressed: () => onNavigate(StudioPage.exercise),
          trailingIcon: Icon(
            Icons.north_east_rounded,
            size: 14,
            color: AppPalette.muted,
          ),
          child: Text(
            strings.openExerciseSettings,
            style: TextStyle(fontSize: 12, color: AppPalette.muted),
          ),
        ),
      ],
      builder: (context, controller, _) => _StudioQuickChoice(
        controlKey: const ValueKey('practice-clef'),
        label: strings.clefLabel(activeClef),
        extraCount: settings.clefs.length - 1,
        onTap: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  Widget _keyPopoverButton(int activeKey) {
    return MenuAnchor(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(AppPalette.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStatePropertyAll(BorderSide(color: AppPalette.border)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: SizedBox(
            width: 264,
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                for (final definition in keySignatureDefinitions)
                  SizedBox(
                    width: 48.8,
                    child: Material(
                      color: settings.keySignatures.contains(
                        definition.accidentals,
                      )
                          ? AppPalette.accentSoft
                          : AppPalette.background,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        key: ValueKey('quick-key-${definition.accidentals}'),
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => _toggleKey(definition.accidentals),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: settings.keySignatures.contains(
                                definition.accidentals,
                              )
                                  ? AppPalette.accentStrong
                                  : AppPalette.border,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                strings.majorTonic(definition.accidentals),
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: settings.keySignatures.contains(
                                    definition.accidentals,
                                  )
                                      ? AppPalette.accentStrong
                                      : AppPalette.ink,
                                ),
                              ),
                              Text(
                                definition.accidentals == 0
                                    ? '0'
                                    : '${definition.accidentals.abs()}${definition.accidentals > 0 ? '♯' : '♭'}',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: AppPalette.muted,
                                ),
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
        ),
        Divider(color: AppPalette.border, height: 8),
        MenuItemButton(
          key: const ValueKey('quick-key-all-settings'),
          onPressed: () => onNavigate(StudioPage.exercise),
          trailingIcon: Icon(
            Icons.north_east_rounded,
            size: 14,
            color: AppPalette.muted,
          ),
          child: Text(
            strings.openExerciseSettings,
            style: TextStyle(fontSize: 12, color: AppPalette.muted),
          ),
        ),
      ],
      builder: (context, controller, _) => _StudioQuickChoice(
        controlKey: const ValueKey('practice-key'),
        label: strings.keyName(activeKey),
        extraCount: settings.keySignatures.length - 1,
        onTap: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final short = constraints.maxHeight < 320;
        final horizontalPad = constraints.maxWidth < 700 ? 16.0 : 28.0;
        final note = currentNote;
        final activeClef = note?.clef ?? settings.clef;
        final activeKey = note?.keySignature ?? settings.keySignature;
        final reviewingAnswer =
            lastAttemptCorrect == true && !settings.autoAdvance;
        final pressedPitch = lastMidiNote == null
            ? null
            : pitchFromMidiNumberInKey(lastMidiNote!.midiNote, activeKey);
        final playedName = lastAttemptCorrect == true
            ? note?.pitch.displayName(settings.notation)
            : pressedPitch?.displayName(settings.notation);
        final feedback = _buildFeedback(
          note: note,
          pressedPitch: pressedPitch,
          playedName: playedName,
        );

        final validationButton = TextButton.icon(
          key: const ValueKey('practice-validation'),
          onPressed: () => onNavigate(StudioPage.instrument),
          style: TextButton.styleFrom(
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          ),
          icon: const Icon(Icons.crop_free_rounded, size: 14),
          label: Text(
            strings.validationModeLabel(keyboardProfile.validationMode),
            style: const TextStyle(fontSize: 12),
          ),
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
                      if (constraints.maxWidth < 560)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _clefPopoverButton(activeClef),
                            _keyPopoverButton(activeKey),
                            validationButton,
                            Text(
                              strings.sightReading,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppPalette.muted,
                              ),
                            ),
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
                                children: [
                                  _clefPopoverButton(activeClef),
                                  _keyPopoverButton(activeKey),
                                ],
                              ),
                            ),
                            Text(
                              strings.sightReading,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppPalette.muted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            validationButton,
                          ],
                        ),
                      Expanded(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey<int>(noteSequence),
                                tween: Tween(begin: 0.0, end: 1.0),
                                duration: const Duration(milliseconds: 165),
                                curve: Curves.easeOutCubic,
                                builder: (context, t, child) => Opacity(
                                  opacity: 0.35 + 0.65 * t,
                                  child: Transform.translate(
                                    offset: Offset(0, (1 - t) * 4),
                                    child: child,
                                  ),
                                ),
                                child: Semantics(
                                  label: strings.staffHint,
                                  image: true,
                                  child: CustomPaint(
                                    key: const ValueKey('practice-staff'),
                                    painter: StaffPainter(
                                      clef: activeClef,
                                      keySignature: activeKey,
                                      note: note,
                                      secondaryPitch: displayedPlayedPitch,
                                      secondaryNoteColor: pressedNoteColor,
                                      secondaryIsError:
                                          lastAttemptCorrect == false,
                                      lineColor: AppPalette.notationInk,
                                      noteColor: AppPalette.notationInk,
                                      accentColor: AppPalette.accentStrong,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (note == null)
                              Positioned.fill(
                                child: ColoredBox(
                                  color: AppPalette.staffSurface,
                                  child: Center(
                                    child: SingleChildScrollView(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            strings.noPlayableNotes,
                                            style: TextStyle(
                                              color: AppPalette.muted,
                                              fontSize: 13,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 10),
                                          OutlinedButton(
                                            key: const ValueKey(
                                              'recover-range',
                                            ),
                                            onPressed: onRecoverRange,
                                            child: Text(strings.useAnyOctave),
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
                    ],
                  ),
                ),
              ),
              SizedBox(height: short ? 6 : 10),
              if (note != null)
                Semantics(
                  liveRegion: true,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: short ? 24 : 28),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (lastAttemptCorrect != null) ...[
                          Icon(
                            lastAttemptCorrect!
                                ? Icons.check_rounded
                                : Icons.close_rounded,
                            size: 16,
                            color: pressedNoteColor,
                          ),
                          const SizedBox(width: 7),
                        ],
                        Flexible(
                          child: Text(
                            feedback,
                            key: const ValueKey('practice-feedback'),
                            textAlign: TextAlign.center,
                            maxLines: reviewingAnswer ? null : 3,
                            overflow: reviewingAnswer
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                            style: TextStyle(
                              color: lastAttemptCorrect == null
                                  ? AppPalette.muted
                                  : pressedNoteColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: short ? 4 : 8),
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 10,
                overflowSpacing: 8,
                children: [
                  Tooltip(
                    message: showTargetNote
                        ? strings.hideHint
                        : strings.revealHint,
                    child: TextButton.icon(
                      key: const ValueKey('reveal-note'),
                      onPressed: note == null ? null : onToggleTargetNote,
                      icon: Icon(
                        showTargetNote
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 17,
                      ),
                      label: Text(
                        showTargetNote && note != null
                            ? note.pitch.displayName(settings.notation)
                            : strings.revealHint,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  Tooltip(
                    message: reviewingAnswer
                        ? strings.manualAnswerReady
                        : strings.nextNoteAction,
                    child: FilledButton(
                      key: const ValueKey('next-note'),
                      onPressed: note == null ? null : onNextNote,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(strings.nextNoteAction),
                          const SizedBox(width: 10),
                          const Icon(Icons.arrow_forward_rounded, size: 17),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StudioQuickChoice extends StatelessWidget {
  const _StudioQuickChoice({
    required this.label,
    required this.onTap,
    required this.controlKey,
    this.extraCount = 0,
  });

  final String label;
  final VoidCallback onTap;
  final Key controlKey;
  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      key: controlKey,
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppPalette.surface,
        minimumSize: const Size(0, 31),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          if (extraCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppPalette.accentSoft,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '+$extraCount',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.accentStrong,
                ),
              ),
            ),
          ],
          const SizedBox(width: 6),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 15,
            color: AppPalette.muted,
          ),
        ],
      ),
    );
  }
}
