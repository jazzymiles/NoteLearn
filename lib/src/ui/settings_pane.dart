part of '../../main.dart';

/// Dedicated, immediately applied settings pages in the studio workspace.
class _StudioSettingsPage extends StatefulWidget {
  const _StudioSettingsPage({
    required this.page,
    required this.settings,
    required this.appPreferences,
    required this.keyboardProfile,
    required this.selectedSource,
    required this.sources,
    required this.loadingSources,
    required this.calibrationStep,
    required this.onChanged,
    required this.onThemeChanged,
    required this.onSoundEnabledChanged,
    required this.onValidationModeChanged,
    required this.onStartCalibration,
    required this.onClearCalibration,
    required this.onCancelCalibration,
    required this.onPractice,
    required this.onRefreshSources,
    required this.onSelectSource,
    required this.strings,
  });

  final StudioPage page;
  final QuizSettings settings;
  final AppPreferences appPreferences;
  final KeyboardProfile keyboardProfile;
  final MidiSourceInfo? selectedSource;
  final List<MidiSourceInfo> sources;
  final bool loadingSources;
  final KeyboardCalibrationStep calibrationStep;
  final SettingsChanged onChanged;
  final ValueChanged<AppThemeVariant> onThemeChanged;
  final ValueChanged<bool> onSoundEnabledChanged;
  final ValueChanged<NoteValidationMode> onValidationModeChanged;
  final VoidCallback onStartCalibration;
  final VoidCallback onClearCalibration;
  final VoidCallback onCancelCalibration;
  final VoidCallback onPractice;
  final VoidCallback onRefreshSources;
  final ValueChanged<MidiSourceInfo?> onSelectSource;
  final AppStrings strings;

  @override
  State<_StudioSettingsPage> createState() => _StudioSettingsPageState();
}

class _StudioSettingsPageState extends State<_StudioSettingsPage> {
  int? _hoveredKey;
  ClefType? _previewClef;
  int? _previewKey;

  AppStrings get strings => widget.strings;
  QuizSettings get settings => widget.settings;
  ClefType get previewClef =>
      settings.clefs.contains(_previewClef) ? _previewClef! : settings.clef;
  int get previewKey =>
      _hoveredKey ??
      (settings.keySignatures.contains(_previewKey)
          ? _previewKey!
          : settings.keySignature);

  void _toggleClef(ClefType clef) {
    final selected = settings.clefs.toSet();
    if (selected.contains(clef)) {
      if (selected.length == 1) return;
      selected.remove(clef);
    } else {
      selected.add(clef);
    }
    setState(
      () => _previewClef = selected.contains(clef) ? clef : selected.first,
    );
    widget.onChanged(settings.copyWith(clefs: selected));
  }

  void _toggleKey(int key) {
    final selected = settings.keySignatures.toSet();
    if (selected.contains(key)) {
      if (selected.length == 1) return;
      selected.remove(key);
    } else {
      selected.add(key);
    }
    setState(() => _previewKey = selected.contains(key) ? key : selected.first);
    widget.onChanged(settings.copyWith(keySignatures: selected));
  }

  String _selectedCount(int count, int total) =>
      strings.selectedCount(count, total);

  @override
  void didUpdateWidget(covariant _StudioSettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) _hoveredKey = null;
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = switch (widget.page) {
      StudioPage.exercise => (strings.yourExercise, strings.exerciseHint),
      StudioPage.instrument => (strings.yourInstrument, strings.instrumentHint),
      _ => (strings.yourAtmosphere, strings.atmosphereHint),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth >= 700
            ? 32.0
            : constraints.maxWidth >= 500
            ? 24.0
            : 20.0;
        return SingleChildScrollView(
          key: ValueKey('settings-${widget.page.name}'),
          padding: EdgeInsets.fromLTRB(padding, 30, padding, 28),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1060),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _pageHeader(title, subtitle),
                  const SizedBox(height: 30),
                  switch (widget.page) {
                    StudioPage.exercise => _exercisePage(),
                    StudioPage.instrument => _instrumentPage(),
                    _ => _appearancePage(),
                  },
                  const SizedBox(height: 26),
                  Divider(color: AppPalette.border, height: 1),
                  const SizedBox(height: 14),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 20,
                    runSpacing: 8,
                    children: [
                      Text(
                        strings.changesSaved,
                        style: TextStyle(fontSize: 11, color: AppPalette.muted),
                      ),
                      TextButton.icon(
                        onPressed: widget.onPractice,
                        icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                        iconAlignment: IconAlignment.end,
                        label: Text(strings.continuePractice),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _pageHeader(String title, String subtitle) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final heading = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppPalette.ink,
                fontSize: constraints.maxWidth < 440 ? 26 : 30,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.9,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                color: AppPalette.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        );
        final action = FilledButton.icon(
          key: ValueKey('practice-from-${widget.page.name}'),
          onPressed: widget.onPractice,
          icon: const Icon(Icons.north_east_rounded, size: 16),
          iconAlignment: IconAlignment.end,
          label: Text(strings.toPractice),
        );
        if (constraints.maxWidth < 520) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 16), action],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: heading),
            const SizedBox(width: 22),
            action,
          ],
        );
      },
    );
  }

  Widget _exercisePage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final controls = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StudioSettingsSection(
              title: strings.clef,
              trailing: _selectedCount(
                settings.clefs.length,
                ClefType.values.length,
              ),
              divider: false,
              child: _clefChoices(),
            ),
            _StudioSettingsSection(
              title: strings.key,
              trailing: _selectedCount(
                settings.keySignatures.length,
                keySignatureDefinitions.length,
              ),
              child: _keyChoices(),
            ),
            _StudioSettingsSection(
              title: strings.staffRange,
              child: _rangeControls(),
            ),
            _StudioSettingsSection(
              title: strings.noteNames,
              child: _notationControl(),
            ),
          ],
        );
        final preview = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _scalePreview(),
            const SizedBox(height: 24),
            _StudioSettingsSection(
              title: strings.noteProgression,
              trailing: settings.autoAdvance
                  ? strings.advanceDelayLabel(settings.advanceDelayMs)
                  : strings.manualAdvance,
              child: _advanceControls(),
            ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _StudioSettingsSection(
              title: strings.readyExercises,
              divider: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.readyExercisesHint,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: AppPalette.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _exercisePresets(),
                ],
              ),
            ),
            Divider(color: AppPalette.border, height: 1),
            const SizedBox(height: 24),
            if (constraints.maxWidth >= 650)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: controls),
                  const SizedBox(width: 28),
                  Expanded(flex: 4, child: preview),
                ],
              )
            else ...[
              controls,
              const SizedBox(height: 8),
              preview,
            ],
          ],
        );
      },
    );
  }

  Widget _exercisePresets() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 3 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final preset in ExercisePreset.values)
              SizedBox(width: width, child: _exercisePreset(preset)),
          ],
        );
      },
    );
  }

  Widget _exercisePreset(ExercisePreset preset) {
    final (title, hint) = switch (preset) {
      ExercisePreset.firstNotes => (
        strings.presetFirstNotes,
        strings.presetFirstNotesHint,
      ),
      ExercisePreset.treble => (strings.presetTreble, strings.presetTrebleHint),
      ExercisePreset.bass => (strings.presetBass, strings.presetBassHint),
    };
    final selected = settings.preset == preset;
    return _StudioChoice(
      controlKey: ValueKey('preset-${preset.name}'),
      label: '$title. $hint. ${strings.startExercise}',
      selected: selected,
      onTap: () {
        _hoveredKey = null;
        _previewKey = null;
        _previewClef = null;
        widget.onChanged(settings.withPreset(preset));
        widget.onPractice();
      },
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: selected ? AppPalette.accentStrong : AppPalette.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            hint,
            style: TextStyle(
              fontSize: 11,
              height: 1.5,
              color: AppPalette.muted,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.startExercise,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppPalette.accentStrong,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                size: 15,
                color: AppPalette.accentStrong,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _clefChoices() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 330 ? 4 : 2;
        final width = (constraints.maxWidth - (columns - 1) * 7) / columns;
        return Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final clef in ClefType.values)
              SizedBox(
                width: width,
                child: Tooltip(
                  message: strings.clefDescription(clef),
                  child: _StudioChoice(
                    controlKey: ValueKey('clef-${clef.name}'),
                    label: strings.clefLabel(clef),
                    selected: settings.clefs.contains(clef),
                    multiSelect: true,
                    onTap: () => _toggleClef(clef),
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 60,
                          width: double.infinity,
                          child: CustomPaint(
                            key: ValueKey('clef-thumbnail-${clef.name}'),
                            painter: _StudioClefPainter(
                              clef: clef,
                              color: settings.clefs.contains(clef)
                                  ? AppPalette.accentStrong
                                  : AppPalette.ink,
                            ),
                          ),
                        ),
                        Text(
                          strings.clefLabel(clef),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: settings.clefs.contains(clef)
                                ? AppPalette.accentStrong
                                : AppPalette.ink,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _keyChoices() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 340 ? 5 : 3;
        final width = (constraints.maxWidth - (columns - 1) * 6) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final definition in keySignatureDefinitions)
                  SizedBox(
                    width: width,
                    child: MouseRegion(
                      onEnter: (_) =>
                          setState(() => _hoveredKey = definition.accidentals),
                      onExit: (_) {
                        if (_hoveredKey == definition.accidentals) {
                          setState(() => _hoveredKey = null);
                        }
                      },
                      child: Tooltip(
                        waitDuration: const Duration(milliseconds: 350),
                        richMessage: WidgetSpan(
                          child: SizedBox(
                            width: 200,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${strings.keyName(definition.accidentals)} · ${strings.relativeMinorName(definition.accidentals)}',
                                  style: TextStyle(
                                    color: AppPalette.background,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 62,
                                  child: _MiniOctaveKeyboard(
                                    highlightedPitchClasses:
                                        scalePitchClassesForKeySignature(
                                          definition.accidentals,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        child: _StudioChoice(
                          controlKey: ValueKey(
                            'key-signature-${definition.accidentals}',
                          ),
                          label:
                              '${strings.keyName(definition.accidentals)}, ${strings.relativeMinorName(definition.accidentals)}',
                          selected: settings.keySignatures.contains(
                            definition.accidentals,
                          ),
                          multiSelect: true,
                          onTap: () => _toggleKey(definition.accidentals),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 3,
                            vertical: 9,
                          ),
                          child: Column(
                            children: [
                              Text(
                                strings.majorTonic(definition.accidentals),
                                style: TextStyle(
                                  color:
                                      settings.keySignatures.contains(
                                        definition.accidentals,
                                      )
                                      ? AppPalette.accentStrong
                                      : AppPalette.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${strings.minorTonic(definition.accidentals)}m',
                                style: TextStyle(
                                  color: AppPalette.muted,
                                  fontSize: 10,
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
            const SizedBox(height: 10),
            Text(
              strings.combinationCount(
                settings.clefs.length * settings.keySignatures.length,
              ),
              style: TextStyle(
                fontSize: 11,
                color: AppPalette.muted,
                height: 1.5,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _rangeControls() {
    Widget rangeField(String label, bool lower) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: AppPalette.muted)),
        const SizedBox(height: 8),
        _StudioRangeSegments(
          lower: lower,
          value: !lower && settings.preset == ExercisePreset.firstNotes
              ? null
              : (lower ? settings.lowerStaffRange : settings.upperStaffRange),
          onChanged: (value) => widget.onChanged(
            lower
                ? settings.copyWith(lowerStaffRange: value)
                : settings.copyWith(upperStaffRange: value),
          ),
        ),
      ],
    );
    String rangeName(int position, {required bool lower}) {
      final pitches = [
        for (final clef in settings.clefs)
          for (final key in settings.keySignatures)
            pitchFromDiatonicIndex(
              clef.bottomLineDiatonic + position,
              accidental: accidentalForLetter(
                key,
                diatonicLetterFromIndex(clef.bottomLineDiatonic + position),
              ),
            ),
      ]..sort((a, b) => a.midiNumber.compareTo(b.midiNumber));
      return (lower ? pitches.first : pitches.last).displayName(
        settings.notation,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: rangeField(strings.ledgerLinesBelow, true)),
            const SizedBox(width: 14),
            Expanded(child: rangeField(strings.ledgerLinesAbove, false)),
          ],
        ),
        const SizedBox(height: 11),
        Text(
          strings.notesRange(
            rangeName(settings.minStaffPosition, lower: true),
            rangeName(settings.maxStaffPosition, lower: false),
          ),
          key: const ValueKey('staff-range-label'),
          style: TextStyle(fontSize: 12, color: AppPalette.muted),
        ),
      ],
    );
  }

  Widget _notationControl() {
    return _StudioDropdownFrame(
      child: DropdownButton<NotationSystem>(
        key: const ValueKey('notation-selector'),
        value: settings.notation,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        dropdownColor: AppPalette.surface,
        borderRadius: BorderRadius.circular(8),
        style: TextStyle(color: AppPalette.ink, fontSize: 12),
        items: [
          for (final notation in NotationSystem.values)
            DropdownMenuItem(
              value: notation,
              child: Text(strings.notationLabel(notation)),
            ),
        ],
        onChanged: (value) {
          if (value != null) {
            widget.onChanged(
              settings.copyWith(notation: value),
              regenerate: false,
            );
          }
        },
      ),
    );
  }

  Widget _scalePreview() {
    final fifths = previewKey;
    final definition = keySignatureDefinition(fifths);
    final tonic = definition.label.substring(0, 1).toLowerCase();
    final tonicIndex = NoteLetter.values.indexWhere(
      (letter) => letter.name == tonic,
    );
    final scaleNames = [
      for (var i = 0; i < 7; i++)
        settings.notation.labelForLetter(
          NoteLetter.values[(tonicIndex + i) % 7],
          accidental: accidentalForLetter(
            fifths,
            NoteLetter.values[(tonicIndex + i) % 7],
          ),
        ),
    ].join('  ');
    final previewDiatonic = previewClef.bottomLineDiatonic + 4;
    final previewNote = QuizNote(
      pitch: pitchFromDiatonicIndex(
        previewDiatonic,
        accidental: accidentalForLetter(
          fifths,
          diatonicLetterFromIndex(previewDiatonic),
        ),
      ),
      staffPosition: 4,
      clef: previewClef,
      keySignature: fifths,
    );
    return Container(
      key: const ValueKey('key-scale-preview'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppPalette.sidebar,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.livePreview,
            style: TextStyle(
              color: AppPalette.muted,
              fontSize: 10,
              letterSpacing: 1.3,
            ),
          ),
          SizedBox(
            height: 162,
            child: CustomPaint(
              painter: StaffPainter(
                clef: previewClef,
                keySignature: fifths,
                note: previewNote,
                lineColor: AppPalette.ink,
                noteColor: AppPalette.ink,
                accentColor: AppPalette.accentStrong,
              ),
            ),
          ),
          SizedBox(
            height: 68,
            child: _MiniOctaveKeyboard(
              highlightedPitchClasses: scalePitchClassesForKeySignature(fifths),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            scaleNames,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppPalette.muted,
              fontSize: 11,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 20),
          Divider(color: AppPalette.border, height: 1),
          const SizedBox(height: 14),
          Text(
            strings.keyName(fifths),
            style: TextStyle(
              color: AppPalette.ink,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${strings.relativeMinorName(fifths)} · ${_keySigns(fifths)}',
            style: TextStyle(
              color: AppPalette.muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _advanceControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 300 ? 2 : 1;
            final width = (constraints.maxWidth - (columns - 1) * 7) / columns;
            return Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                for (final automatic in [true, false])
                  SizedBox(
                    width: width,
                    child: _StudioChoice(
                      controlKey: ValueKey(
                        'advance-mode-${automatic ? 'automatic' : 'manual'}',
                      ),
                      label: automatic
                          ? strings.automaticAdvance
                          : strings.manualAdvance,
                      selected: settings.autoAdvance == automatic,
                      onTap: () => widget.onChanged(
                        settings.copyWith(autoAdvance: automatic),
                        regenerate: false,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            settings.autoAdvance == automatic
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 15,
                            color: settings.autoAdvance == automatic
                                ? AppPalette.accentStrong
                                : AppPalette.muted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              automatic
                                  ? strings.automaticAdvance
                                  : strings.manualAdvance,
                              style: TextStyle(
                                fontSize: 12,
                                color: settings.autoAdvance == automatic
                                    ? AppPalette.accentStrong
                                    : AppPalette.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        if (settings.autoAdvance)
          _advanceDelay()
        else
          Text(
            strings.manualAdvanceHint,
            style: TextStyle(
              fontSize: 11,
              color: AppPalette.muted,
              height: 1.6,
            ),
          ),
      ],
    );
  }

  Widget _advanceDelay() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: AppPalette.accentStrong,
            inactiveTrackColor: AppPalette.border,
            thumbColor: AppPalette.accentStrong,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
          ),
          child: Slider(
            key: const ValueKey('advance-delay'),
            value: settings.advanceDelayMs.toDouble(),
            min: 0,
            max: 2000,
            divisions: 8,
            label: strings.advanceDelayLabel(settings.advanceDelayMs),
            onChanged: (value) => widget.onChanged(
              settings.copyWith(advanceDelayMs: value.round()),
              regenerate: false,
            ),
          ),
        ),
        Text(
          strings.advanceDelayHint,
          style: TextStyle(fontSize: 11, color: AppPalette.muted, height: 1.6),
        ),
      ],
    );
  }

  Widget _instrumentPage() {
    final profile = widget.keyboardProfile;
    final isCalibrating =
        widget.calibrationStep != KeyboardCalibrationStep.idle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StudioSettingsSection(
          title: strings.inputSource,
          divider: false,
          child: _sourceSelector(),
        ),
        _StudioSettingsSection(
          title: strings.checkAnswer,
          trailing: strings.instrumentProfile,
          child: _validationModes(),
        ),
        Container(
          key: const ValueKey('calibration-panel'),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: AppPalette.sidebar,
            borderRadius: BorderRadius.circular(10),
            border: isCalibrating
                ? Border.all(color: AppPalette.accentStrong)
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    strings.keyboardRange,
                    style: TextStyle(
                      color: AppPalette.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    profile.hasCalibratedRange
                        ? '${_midiName(profile.minMidiNote!)} — ${_midiName(profile.maxMidiNote!)}'
                        : strings.rangeNotSet,
                    key: const ValueKey('calibration-range'),
                    style: TextStyle(fontSize: 12, color: AppPalette.muted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  _calibrationDescription(),
                  key: const ValueKey('calibration-instruction'),
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.6,
                    color: isCalibrating
                        ? AppPalette.accentStrong
                        : AppPalette.muted,
                  ),
                ),
              ),
              if (isCalibrating) ...[
                const SizedBox(height: 22),
                _calibrationSteps(),
              ],
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (isCalibrating)
                    OutlinedButton(
                      key: const ValueKey('calibration-cancel'),
                      onPressed: widget.onCancelCalibration,
                      child: Text(strings.cancel),
                    )
                  else ...[
                    FilledButton.icon(
                      key: const ValueKey('calibration-start'),
                      onPressed:
                          widget.selectedSource == null || widget.loadingSources
                          ? null
                          : widget.onStartCalibration,
                      icon: const Icon(Icons.straighten_rounded, size: 17),
                      label: Text(
                        profile.hasCalibratedRange
                            ? (strings.calibrateAgain)
                            : (strings.setKeyboardRange),
                      ),
                    ),
                    if (profile.hasCalibratedRange)
                      TextButton(
                        key: const ValueKey('calibration-clear'),
                        onPressed: widget.loadingSources
                            ? null
                            : widget.onClearCalibration,
                        child: Text(strings.clearRange),
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sourceSelector() {
    // A source can disappear between a MIDI event and the next discovery result.
    final availableSources = {
      for (final source in widget.sources) source.id: source,
    };
    final sourceId = availableSources.containsKey(widget.selectedSource?.id)
        ? widget.selectedSource?.id
        : null;
    final selector = _StudioDropdownFrame(
      child: DropdownButton<String>(
        key: const ValueKey('midi-source'),
        value: sourceId == null ? 'screen' : 'midi:$sourceId',
        isExpanded: true,
        underline: const SizedBox.shrink(),
        dropdownColor: AppPalette.surface,
        borderRadius: BorderRadius.circular(8),
        style: TextStyle(color: AppPalette.ink, fontSize: 13),
        items: [
          DropdownMenuItem<String>(
            value: 'screen',
            child: Text(
              strings.onScreenKeyboard,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          for (final source in availableSources.values)
            DropdownMenuItem(
              value: 'midi:${source.id}',
              child: Text(source.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (value) {
          if (value == null) return;
          widget.onSelectSource(
            value == 'screen'
                ? null
                : availableSources[int.tryParse(value.substring(5))],
          );
        },
      ),
    );
    final refresh = Tooltip(
      message: strings.refresh,
      child: OutlinedButton.icon(
        key: const ValueKey('midi-refresh'),
        onPressed: widget.onRefreshSources,
        icon: widget.loadingSources
            ? SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: AppPalette.muted,
                ),
              )
            : const Icon(Icons.refresh_rounded, size: 17),
        label: Text(
          widget.loadingSources ? (strings.searching) : strings.refresh,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          strings.inputSourceHint,
          style: TextStyle(fontSize: 11, color: AppPalette.muted),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 400) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [selector, const SizedBox(height: 10), refresh],
              );
            }
            return Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: AppPalette.surface,
                    border: Border.all(color: AppPalette.border),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.piano_outlined,
                    color: AppPalette.muted,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: selector),
                const SizedBox(width: 12),
                refresh,
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: widget.loadingSources
                      ? AppPalette.muted
                      : AppPalette.success,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.selectedSource != null
                    ? strings.playOnDevice(widget.selectedSource!.name)
                    : widget.sources.isEmpty
                    ? (strings.noMidiDevicesReady)
                    : (strings.selectMidiDeviceReady),
                style: TextStyle(
                  color: AppPalette.muted,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _validationModes() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 530 ? 3 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 9) / columns;
        return Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final mode in NoteValidationMode.values)
              SizedBox(
                width: width,
                child: _StudioChoice(
                  controlKey: ValueKey('validation-mode-${mode.name}'),
                  selected: widget.keyboardProfile.validationMode == mode,
                  label: strings.validationModeLabel(mode),
                  onTap:
                      widget.loadingSources ||
                          (mode == NoteValidationMode.calibratedRange &&
                              !widget.keyboardProfile.hasCalibratedRange &&
                              widget.selectedSource == null)
                      ? null
                      : () => widget.onValidationModeChanged(mode),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              strings.validationModeLabel(mode),
                              style: TextStyle(
                                color:
                                    widget.keyboardProfile.validationMode ==
                                        mode
                                    ? AppPalette.accentStrong
                                    : AppPalette.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(
                            widget.keyboardProfile.validationMode == mode
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: widget.keyboardProfile.validationMode == mode
                                ? AppPalette.accentStrong
                                : AppPalette.border,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        mode == NoteValidationMode.calibratedRange &&
                                !widget.keyboardProfile.hasCalibratedRange
                            ? widget.selectedSource == null
                                  ? strings.connectMidiToCalibrate
                                  : strings.calibrationHint
                            : strings.validationModeDescription(mode),
                        style: TextStyle(
                          color: AppPalette.muted,
                          fontSize: 11,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _calibrationSteps() {
    final second =
        widget.calibrationStep == KeyboardCalibrationStep.waitingForSecondKey;
    Widget step(int number, String label, bool active, bool complete) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppPalette.accentSoft : Colors.transparent,
            border: Border.all(
              color: active || complete
                  ? AppPalette.accentStrong
                  : AppPalette.border,
            ),
          ),
          child: complete
              ? Icon(
                  Icons.check_rounded,
                  size: 14,
                  color: AppPalette.accentStrong,
                )
              : Text(
                  '$number',
                  style: TextStyle(
                    fontSize: 12,
                    color: active ? AppPalette.accentStrong : AppPalette.muted,
                  ),
                ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: active ? AppPalette.accentStrong : AppPalette.muted,
          ),
        ),
      ],
    );
    return Wrap(
      spacing: 28,
      runSpacing: 12,
      children: [
        step(1, strings.lowestKey, !second, second),
        step(2, strings.highestKey, second, false),
      ],
    );
  }

  String _calibrationDescription() {
    if (widget.selectedSource == null) return strings.connectMidiToCalibrate;
    return switch (widget.calibrationStep) {
      KeyboardCalibrationStep.waitingForFirstKey => strings.pressLowestKey,
      KeyboardCalibrationStep.waitingForSecondKey => strings.pressHighestKey,
      KeyboardCalibrationStep.idle =>
        widget.keyboardProfile.hasCalibratedRange
            ? (strings.calibratedRangeHint)
            : (strings.calibrationHint),
    };
  }

  Widget _appearancePage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StudioSettingsSection(
          title: strings.appearance,
          divider: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 760
                  ? 4
                  : constraints.maxWidth >= 420
                  ? 2
                  : 1;
              final width =
                  (constraints.maxWidth - (columns - 1) * 12) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final theme in AppThemeVariant.values)
                    SizedBox(
                      width: width,
                      child: _StudioThemeChoice(
                        theme: theme,
                        selected: widget.appPreferences.theme == theme,
                        label: strings.themeLabel(theme),
                        onTap: () => widget.onThemeChanged(theme),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Divider(color: AppPalette.border, height: 1),
        SwitchListTile.adaptive(
          key: const ValueKey('sound-toggle'),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          title: Text(
            strings.sound,
            style: TextStyle(
              color: AppPalette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text(
              strings.soundHint,
              style: TextStyle(
                color: AppPalette.muted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
          value: widget.appPreferences.soundEnabled,
          activeTrackColor: AppPalette.accentStrong,
          onChanged: widget.onSoundEnabledChanged,
        ),
      ],
    );
  }

  String _midiName(int midiNote) =>
      pitchFromMidiNumber(midiNote)?.displayName(settings.notation) ??
      'MIDI $midiNote';

  String _keySigns(int fifths) => fifths == 0
      ? (strings.noAccidentals)
      : '${fifths.abs()}${fifths > 0 ? '♯' : '♭'}';
}

class _StudioClefPainter extends CustomPainter {
  const _StudioClefPainter({required this.clef, required this.color});

  final ClefType clef;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Bravura's SMuFL bounds in staff spaces, relative to the alphabetic
    // baseline. Centre the visible outline, rather than the font's line box.
    final (left, bottom, right, top) = switch (clef) {
      ClefType.treble => (0.0, -2.632, 2.684, 4.392),
      ClefType.bass => (-0.02, -2.54, 2.736, 1.048),
      ClefType.alto || ClefType.tenor => (0.0, -2.024, 2.796, 2.024),
    };
    final space = min(
      8.0,
      min(
        (size.width - 12) / (right - left),
        (size.height - 10) / (top - bottom),
      ),
    );
    if (space <= 0) return;
    final painter = TextPainter(
      text: TextSpan(
        text: MusicGlyphs.clef(clef),
        style: TextStyle(
          color: color,
          fontFamily: MusicGlyphs.fontFamily,
          fontSize: space * 4,
          fontWeight: FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter.paint(
      canvas,
      Offset(
        (size.width - (right + left) * space) / 2,
        (size.height + (top + bottom) * space) / 2 - baseline,
      ),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant _StudioClefPainter oldDelegate) =>
      oldDelegate.clef != clef || oldDelegate.color != color;
}

class _StudioSettingsSection extends StatelessWidget {
  const _StudioSettingsSection({
    required this.title,
    required this.child,
    this.trailing,
    this.divider = true,
  });

  final String title;
  final String? trailing;
  final Widget child;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (divider) ...[
            Divider(color: AppPalette.border, height: 1),
            const SizedBox(height: 22),
          ],
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 5,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppPalette.ink,
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: TextStyle(fontSize: 10, color: AppPalette.muted),
                ),
            ],
          ),
          const SizedBox(height: 13),
          child,
        ],
      ),
    );
  }
}

class _StudioChoice extends StatelessWidget {
  const _StudioChoice({
    required this.controlKey,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.multiSelect = false,
  });

  final Key controlKey;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool multiSelect;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: multiSelect ? null : selected,
      checked: multiSelect ? selected : null,
      label: label,
      child: Material(
        color: selected ? AppPalette.accentSoft : AppPalette.surface,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          key: controlKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: double.infinity,
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: selected
                        ? AppPalette.accentStrong
                        : AppPalette.border,
                  ),
                ),
                child: child,
              ),
              if (multiSelect)
                Positioned(
                  top: 7,
                  right: 7,
                  child: ExcludeSemantics(
                    child: Icon(
                      selected
                          ? Icons.check_box_rounded
                          : Icons.check_box_outline_blank_rounded,
                      size: 13,
                      color: selected
                          ? AppPalette.accentStrong
                          : AppPalette.border,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StudioDropdownFrame extends StatelessWidget {
  const _StudioDropdownFrame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppPalette.surface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppPalette.border),
    ),
    child: child,
  );
}

class _StudioRangeSegments extends StatelessWidget {
  const _StudioRangeSegments({
    required this.lower,
    required this.value,
    required this.onChanged,
  });
  final bool lower;
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: AppPalette.surface,
      border: Border.all(color: AppPalette.border),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        for (final option
            in lower
                ? QuizSettings.lowerStaffRangeOptions
                : QuizSettings.upperStaffRangeOptions)
          Expanded(
            child: Semantics(
              selected: option == value,
              button: true,
              child: Material(
                color: option == value
                    ? AppPalette.accentSoft
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                child: InkWell(
                  key: ValueKey('range-${lower ? 'lower' : 'upper'}-$option'),
                  borderRadius: BorderRadius.circular(5),
                  onTap: () => onChanged(option),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Text(
                      option > 0 ? '+$option' : '$option',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: option == value
                            ? AppPalette.accentStrong
                            : AppPalette.muted,
                        fontWeight: option == value
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _MiniOctaveKeyboard extends StatelessWidget {
  const _MiniOctaveKeyboard({required this.highlightedPitchClasses});
  final Set<int> highlightedPitchClasses;

  static const _whitePitchClasses = [0, 2, 4, 5, 7, 9, 11];
  static const _blackKeys = [
    (pitchClass: 1, afterWhiteIndex: 0),
    (pitchClass: 3, afterWhiteIndex: 1),
    (pitchClass: 6, afterWhiteIndex: 3),
    (pitchClass: 8, afterWhiteIndex: 4),
    (pitchClass: 10, afterWhiteIndex: 5),
  ];

  @override
  Widget build(BuildContext context) {
    Widget dot(bool black) => Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            color: black ? const Color(0xFFA4D2BA) : const Color(0xFF588C76),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final whiteWidth = constraints.maxWidth / 7;
        final blackWidth = whiteWidth * 0.59;
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
          child: ColoredBox(
            color: const Color(0xFFBBBDB6),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final pitchClass in _whitePitchClasses)
                      Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 0.6),
                          color: const Color(0xFFFFFEFA),
                          child: highlightedPitchClasses.contains(pitchClass)
                              ? dot(false)
                              : null,
                        ),
                      ),
                  ],
                ),
                for (final key in _blackKeys)
                  Positioned(
                    left:
                        (key.afterWhiteIndex + 1) * whiteWidth - blackWidth / 2,
                    top: 0,
                    width: blackWidth,
                    height: constraints.maxHeight * 0.62,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF303530),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(3),
                        ),
                      ),
                      child: highlightedPitchClasses.contains(key.pitchClass)
                          ? dot(true)
                          : null,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StudioThemeChoice extends StatelessWidget {
  const _StudioThemeChoice({
    required this.theme,
    required this.selected,
    required this.label,
    required this.onTap,
  });
  final AppThemeVariant theme;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = paletteForTheme(theme);
    return _StudioChoice(
      controlKey: ValueKey('theme-${theme.name}'),
      label: label,
      selected: selected,
      onTap: onTap,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 112,
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ColoredBox(
                      color: palette.settingsSurface,
                      child: Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: palette.accentStrong,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 7,
                    child: ColoredBox(
                      color: palette.background,
                      child: CustomPaint(
                        painter: StaffPainter(
                          clef: ClefType.treble,
                          keySignature: 0,
                          note: QuizNote(
                            pitch: pitchFromDiatonicIndex(34),
                            staffPosition: 4,
                            clef: ClefType.treble,
                            keySignature: 0,
                          ),
                          lineColor: palette.ink,
                          noteColor: palette.ink,
                          accentColor: palette.accentStrong,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 13),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 12, color: AppPalette.ink),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 15,
                  color: selected ? AppPalette.accentStrong : AppPalette.border,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
