import 'dart:math';

import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_strings.dart';
import '../../music_theory.dart';
import '../app_theme.dart';
import '../studio_navigation.dart';
import 'exercise_live_preview.dart';
import 'settings_widgets.dart';

class ExerciseSettingsPage extends StatefulWidget {
  const ExerciseSettingsPage({
    super.key,
    required this.settings,
    required this.strings,
    required this.onChanged,
    required this.onPresetSelected,
    required this.onChordPresetSelected,
    this.activeOctaveMask,
    this.availableOctaveMask,
    this.onSelectedOctaveMaskChanged,
    this.compactMobile = false,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final SettingsChanged onChanged;
  final ValueChanged<ExercisePreset> onPresetSelected;
  final ValueChanged<ChordExercisePreset> onChordPresetSelected;
  final int? activeOctaveMask;
  final int? availableOctaveMask;
  final ValueChanged<int>? onSelectedOctaveMaskChanged;
  final bool compactMobile;

  @override
  State<ExerciseSettingsPage> createState() => _ExerciseSettingsPageState();
}

class _ExerciseSettingsPageState extends State<ExerciseSettingsPage> {
  int? _hoveredKey;
  ClefType? _previewClef;
  int? _previewKey;
  ChordQuality? _previewQuality;
  ChordInversion? _previewInversion;

  AppStrings get strings => widget.strings;
  QuizSettings get settings => widget.settings;

  ClefType get previewClef =>
      settings.clefs.contains(_previewClef) ? _previewClef! : settings.clef;

  int get previewKey =>
      _hoveredKey ??
      (settings.keySignatures.contains(_previewKey)
          ? _previewKey!
          : settings.keySignature);

  ChordQuality get previewQuality =>
      settings.chordQualities.contains(_previewQuality)
      ? _previewQuality!
      : settings.chordQualities.first;

  ChordInversion get previewInversion =>
      settings.chordInversions.contains(_previewInversion)
      ? _previewInversion!
      : settings.chordInversions.first;

  Set<T>? _toggleNonEmptySet<T>(Iterable<T> values, T item) {
    final selected = values.toSet();
    if (selected.contains(item)) {
      if (selected.length == 1) return null;
      selected.remove(item);
    } else {
      selected.add(item);
    }
    return selected;
  }

  void _toggleChordQuality(ChordQuality quality) {
    final selected = _toggleNonEmptySet(settings.chordQualities, quality);
    if (selected == null) return;
    setState(
      () => _previewQuality = selected.contains(quality)
          ? quality
          : selected.first,
    );
    widget.onChanged(settings.copyWith(chordQualities: selected));
  }

  void _toggleChordInversion(ChordInversion inversion) {
    final selected = _toggleNonEmptySet(settings.chordInversions, inversion);
    if (selected == null) return;
    setState(
      () => _previewInversion = selected.contains(inversion)
          ? inversion
          : selected.first,
    );
    widget.onChanged(settings.copyWith(chordInversions: selected));
  }

  void _toggleClef(ClefType clef) {
    final selected = _toggleNonEmptySet(settings.clefs, clef);
    if (selected == null) return;
    setState(
      () => _previewClef = selected.contains(clef) ? clef : selected.first,
    );
    widget.onChanged(settings.copyWith(clefs: selected));
  }

  void _toggleKey(int key) {
    final selected = _toggleNonEmptySet(settings.keySignatures, key);
    if (selected == null) return;
    setState(() => _previewKey = selected.contains(key) ? key : selected.first);
    widget.onChanged(settings.copyWith(keySignatures: selected));
  }

  String _selectedCount(int count, int total) =>
      strings.selectedCount(count, total);

  Widget _buildPreview({
    required double availableWidth,
    required bool stretchHeight,
  }) {
    return ExerciseLivePreviewCard(
      settings: settings,
      strings: strings,
      previewClef: previewClef,
      previewKey: previewKey,
      previewQuality: previewQuality,
      previewInversion: previewInversion,
      availableWidth: availableWidth,
      stretchHeight: stretchHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 650;
        const columnGap = 28.0;
        final leftWidth = twoColumns
            ? (constraints.maxWidth - columnGap) * 7 / 12
            : constraints.maxWidth;
        final rightWidth = twoColumns
            ? (constraints.maxWidth - columnGap) * 5 / 12
            : constraints.maxWidth;

        final keyTrailing =
            '${_selectedCount(settings.keySignatures.length, keySignatureDefinitions.length)} · '
            '${strings.combinationCount(settings.clefs.length * settings.keySignatures.length)}';

        final controls = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudioSettingsSection(
              title: strings.clef,
              trailing: _selectedCount(
                settings.clefs.length,
                ClefType.values.length,
              ),
              divider: false,
              child: _clefChoices(leftWidth),
            ),
            StudioSettingsSection(
              title: strings.key,
              trailing: keyTrailing,
              bottomPadding: 0,
              child: _keyChoices(
                leftWidth,
                showMiniKeyboardTooltip: !twoColumns,
              ),
            ),
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StudioSettingsSection(
              title: strings.exerciseFormat,
              child: _exerciseModeControls(),
            ),
            StudioSettingsSection(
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
                  settings.exerciseMode.isChordMode
                      ? _chordExercisePresets()
                      : _exercisePresets(),
                ],
              ),
            ),
            Divider(color: AppPalette.border, height: 1),
            const SizedBox(height: 24),
            if (twoColumns)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 7, child: controls),
                    const SizedBox(width: columnGap),
                    Expanded(
                      flex: 5,
                      child: _buildPreview(
                        availableWidth: rightWidth,
                        stretchHeight: true,
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              controls,
              const SizedBox(height: 20),
              _buildPreview(availableWidth: rightWidth, stretchHeight: false),
            ],
            const SizedBox(height: 24),
            if (widget.activeOctaveMask != null &&
                widget.availableOctaveMask != null &&
                widget.onSelectedOctaveMaskChanged != null)
              StudioSettingsSection(
                title: strings.exerciseOctaves,
                trailing: _octaveRangeSummary(widget.activeOctaveMask!),
                child: _octaveControls(
                  activeMask: widget.activeOctaveMask!,
                  availableMask: widget.availableOctaveMask!,
                  onChanged: widget.onSelectedOctaveMaskChanged!,
                ),
              ),
            StudioSettingsSection(
              title: strings.accidentals,
              child: _accidentalControls(),
            ),
            if (settings.exerciseMode.isChordMode) ...[
              StudioSettingsSection(
                title: strings.chordTypes,
                trailing: _selectedCount(
                  settings.chordQualities.length,
                  ChordQuality.values.length,
                ),
                child: _chordQualityChoices(),
              ),
              StudioSettingsSection(
                title: strings.chordInversions,
                child: _chordInversionControls(),
              ),
            ],
            StudioSettingsSection(
              title: strings.noteProgression,
              bottomPadding: 0,
              child: _advanceControls(constraints.maxWidth),
            ),
          ],
        );
      },
    );
  }

  Widget _exerciseModeControls() {
    final modes = widget.compactMobile
        ? ExerciseModeX.mobileValues
        : ExerciseModeX.desktopValues;
    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final mode in modes)
            IntrinsicWidth(
              child: StudioChoice(
                controlKey: ValueKey('exercise-mode-${mode.name}'),
                label: widget.compactMobile
                    ? strings.mobileExerciseModeLabel(mode)
                    : strings.exerciseModeLabel(mode),
                selected: settings.exerciseMode == mode,
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compactMobile ? 16 : 13,
                  vertical: widget.compactMobile ? 11 : 9,
                ),
                onTap: () {
                  if (settings.exerciseMode == mode) return;
                  widget.onChanged(settings.copyWith(exerciseMode: mode));
                },
                child: Text(
                  widget.compactMobile
                      ? strings.mobileExerciseModeLabel(mode)
                      : strings.exerciseModeLabel(mode),
                  style: TextStyle(
                    fontSize: widget.compactMobile ? 13.5 : 12,
                    fontWeight: settings.exerciseMode == mode
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: settings.exerciseMode == mode
                        ? AppPalette.accentStrong
                        : AppPalette.ink,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _presetGrid(List<Widget> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 3 : 1;
        final width = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  Widget _presetCard({
    required Key controlKey,
    required String title,
    required String hint,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return StudioChoice(
      controlKey: controlKey,
      label: '$title. $hint. ${strings.startExercise}',
      selected: selected,
      onTap: onTap,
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

  Widget _chordExercisePresets() {
    return _presetGrid([
      for (final preset in ChordExercisePreset.values)
        _buildChordPresetCard(preset),
    ]);
  }

  Widget _buildChordPresetCard(ChordExercisePreset preset) {
    final (title, hint) = switch (preset) {
      ChordExercisePreset.diatonicTriads => (
        strings.presetDiatonicTriads,
        strings.presetDiatonicTriadsHint,
      ),
      ChordExercisePreset.triadInversions => (
        strings.presetTriadInversions,
        strings.presetTriadInversionsHint,
      ),
      ChordExercisePreset.seventhChords => (
        strings.presetSeventhChords,
        strings.presetSeventhChordsHint,
      ),
    };
    return _presetCard(
      controlKey: ValueKey('chord-preset-${preset.name}'),
      title: title,
      hint: hint,
      selected: settings.chordPreset == preset,
      onTap: () {
        _hoveredKey = null;
        _previewKey = null;
        _previewClef = null;
        _previewQuality = null;
        _previewInversion = null;
        widget.onChordPresetSelected(preset);
      },
    );
  }

  Widget _exercisePresets() {
    return _presetGrid([
      for (final preset in ExercisePreset.values) _buildNotePresetCard(preset),
    ]);
  }

  Widget _buildNotePresetCard(ExercisePreset preset) {
    final (title, hint) = switch (preset) {
      ExercisePreset.firstNotes => (
        strings.presetFirstNotes,
        strings.presetFirstNotesHint,
      ),
      ExercisePreset.treble => (strings.presetTreble, strings.presetTrebleHint),
      ExercisePreset.bass => (strings.presetBass, strings.presetBassHint),
    };
    return _presetCard(
      controlKey: ValueKey('preset-${preset.name}'),
      title: title,
      hint: hint,
      selected: settings.preset == preset,
      onTap: () {
        _hoveredKey = null;
        _previewKey = null;
        _previewClef = null;
        widget.onPresetSelected(preset);
      },
    );
  }

  Widget _chordQualityChoices() {
    Widget qualityChip(ChordQuality quality) {
      final selected = settings.chordQualities.contains(quality);
      return IntrinsicWidth(
        child: StudioChoice(
          controlKey: ValueKey('chord-quality-${quality.name}'),
          label: strings.chordQualityLabel(quality),
          selected: selected,
          multiSelect: true,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          onTap: () => _toggleChordQuality(quality),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.chordQualityLabel(quality),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppPalette.accentStrong : AppPalette.ink,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'C${quality.symbolSuffix}',
                style: TextStyle(fontSize: 11, color: AppPalette.muted),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var cIdx = 0; cIdx < ChordCategory.values.length; cIdx++) ...[
          if (cIdx > 0) const SizedBox(height: 14),
          Text(
            strings.chordCategoryLabel(ChordCategory.values[cIdx]),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppPalette.muted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final quality in ChordQuality.values)
                if (quality.category == ChordCategory.values[cIdx])
                  qualityChip(quality),
            ],
          ),
        ],
      ],
    );
  }

  Widget _chordInversionControls() {
    final isSymbol = settings.exerciseMode == ExerciseMode.chordsSymbol;
    final showInversionChips =
        !isSymbol || settings.chordVoicingMode == ChordVoicingMode.slashBass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSymbol) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final voicing in ChordVoicingMode.values)
                IntrinsicWidth(
                  child: StudioChoice(
                    controlKey: ValueKey('voicing-${voicing.name}'),
                    label: strings.chordVoicingModeLabel(voicing),
                    selected: settings.chordVoicingMode == voicing,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    onTap: () {
                      if (settings.chordVoicingMode == voicing) return;
                      widget.onChanged(
                        settings.copyWith(chordVoicingMode: voicing),
                      );
                    },
                    child: Text(
                      strings.chordVoicingModeLabel(voicing),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: settings.chordVoicingMode == voicing
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: settings.chordVoicingMode == voicing
                            ? AppPalette.accentStrong
                            : AppPalette.ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (showInversionChips) const SizedBox(height: 12),
        ],
        if (showInversionChips)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final inversion in ChordInversion.values)
                IntrinsicWidth(
                  child: StudioChoice(
                    controlKey: ValueKey('chord-inversion-${inversion.name}'),
                    label: strings.chordInversionLabel(inversion),
                    selected: settings.chordInversions.contains(inversion),
                    multiSelect: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    onTap: () => _toggleChordInversion(inversion),
                    child: Text(
                      strings.chordInversionLabel(inversion),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            settings.chordInversions.contains(inversion)
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: settings.chordInversions.contains(inversion)
                            ? AppPalette.accentStrong
                            : AppPalette.ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _clefChoices(double availableWidth) {
    final columns = availableWidth >= 330 ? 4 : 2;
    final width = (availableWidth - (columns - 1) * 7) / columns;
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: [
        for (final clef in ClefType.values)
          SizedBox(
            width: width,
            child: Tooltip(
              message: strings.clefDescription(clef),
              child: StudioChoice(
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
                        painter: StudioClefPainter(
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
  }

  Widget _keyChoices(
    double availableWidth, {
    required bool showMiniKeyboardTooltip,
  }) {
    final isMobile = widget.activeOctaveMask != null;
    final columns = availableWidth >= 340 ? 5 : 3;
    final width = (availableWidth - (columns - 1) * 6) / columns;

    Widget buildKeyCard(KeySignatureDefinition definition) {
      final choice = StudioChoice(
        controlKey: ValueKey('key-signature-${definition.accidentals}'),
        label:
            '${strings.keyName(definition.accidentals)}, ${strings.relativeMinorName(definition.accidentals)}',
        selected: settings.keySignatures.contains(definition.accidentals),
        multiSelect: true,
        onTap: () => _toggleKey(definition.accidentals),
        padding: EdgeInsets.symmetric(
          horizontal: 4,
          vertical: isMobile ? 6 : 9,
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                strings.majorTonic(definition.accidentals),
                style: TextStyle(
                  color: settings.keySignatures.contains(definition.accidentals)
                      ? AppPalette.accentStrong
                      : AppPalette.ink,
                  fontSize: isMobile ? 16.5 : 14,
                  height: isMobile ? 1.12 : null,
                  fontWeight: isMobile ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: isMobile ? 1.5 : 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${strings.minorTonic(definition.accidentals)}m',
                style: TextStyle(
                  color: AppPalette.muted,
                  fontSize: isMobile ? 12 : 10,
                  height: isMobile ? 1.15 : null,
                ),
              ),
            ),
          ],
        ),
      );

      if (!showMiniKeyboardTooltip || isMobile) {
        return choice;
      }

      return Tooltip(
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
                  child: MiniOctaveKeyboard(
                    width: 200,
                    highlightedPitchClasses: scalePitchClassesForKeySignature(
                      definition.accidentals,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        child: choice,
      );
    }

    return MouseRegion(
      onExit: (_) {
        if (_hoveredKey != null) {
          setState(() => _hoveredKey = null);
        }
      },
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final definition in keySignatureDefinitions)
            SizedBox(
              width: width,
              child: MouseRegion(
                onEnter: (_) {
                  if (_hoveredKey != definition.accidentals) {
                    setState(() => _hoveredKey = definition.accidentals);
                  }
                },
                child: buildKeyCard(definition),
              ),
            ),
        ],
      ),
    );
  }

  String _octaveRangeSummary(int activeMask) {
    Pitch? lowest;
    Pitch? highest;
    for (final clef in settings.clefs) {
      final (minPos, maxPos) = staffPositionBoundsForClef(clef);
      for (final key in settings.keySignatures) {
        for (var pos = minPos; pos <= maxPos; pos++) {
          final pitch = pitchForStaffPosition(clef, key, pos);
          if (!pianoOctavesContain(activeMask, pitch.midiNumber)) continue;
          if (lowest == null || pitch.midiNumber < lowest.midiNumber) {
            lowest = pitch;
          }
          if (highest == null || pitch.midiNumber > highest.midiNumber) {
            highest = pitch;
          }
        }
      }
    }
    if (lowest == null || highest == null) return '';
    return strings.notesRange(
      lowest.displayName(settings.notation),
      highest.displayName(settings.notation),
    );
  }

  Widget _octaveControls({
    required int activeMask,
    required int availableMask,
    required ValueChanged<int> onChanged,
  }) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var octave = 0; octave < 8; octave++)
          _buildOctaveChip(
            octave: octave,
            activeMask: activeMask,
            availableMask: availableMask,
            onChanged: onChanged,
          ),
      ],
    );
  }

  Widget _buildOctaveChip({
    required int octave,
    required int activeMask,
    required int availableMask,
    required ValueChanged<int> onChanged,
  }) {
    final bit = 1 << octave;
    final reachable = (availableMask & bit) != 0;
    final selected = (activeMask & bit) != 0;
    final nextMask = (activeMask ^ bit) & availableMask;
    final start = octave == 0 ? 'A0' : 'C$octave';
    final end = octave == 7 ? 'C8' : 'B$octave';
    final enabled = reachable && nextMask != 0;

    return Semantics(
      key: ValueKey('octave-$octave'),
      button: true,
      toggled: selected,
      enabled: enabled,
      label: '${strings.exerciseOctaves}, $start–$end',
      onTap: enabled ? () => onChanged(nextMask) : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: reachable ? 1.0 : 0.36,
        child: Material(
          color: selected ? AppPalette.accentSoft : AppPalette.background,
          borderRadius: BorderRadius.circular(7),
          child: InkWell(
            onTap: enabled ? () => onChanged(nextMask) : null,
            borderRadius: BorderRadius.circular(7),
            child: Container(
              width: widget.compactMobile ? 52 : 44,
              height: widget.compactMobile ? 42 : 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  widget.compactMobile ? 11 : 7,
                ),
                border: Border.all(
                  color: selected ? AppPalette.accentStrong : AppPalette.border,
                ),
              ),
              child: Text(
                start,
                style: TextStyle(
                  fontSize: widget.compactMobile ? 13 : 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: selected ? AppPalette.accentStrong : AppPalette.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _accidentalControls() {
    Widget modeOption({
      required bool includeAccidentals,
      required String keyName,
      required String label,
    }) {
      final selected = settings.includeAccidentals == includeAccidentals;
      return IntrinsicWidth(
        child: StudioChoice(
          controlKey: ValueKey(keyName),
          label: label,
          selected: selected,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          onTap: () {
            if (selected) return;
            widget.onChanged(
              settings.copyWith(includeAccidentals: includeAccidentals),
            );
          },
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppPalette.accentStrong : AppPalette.ink,
            ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          modeOption(
            includeAccidentals: false,
            keyName: 'accidentals-key-only',
            label: strings.accidentalsKeyOnly,
          ),
          modeOption(
            includeAccidentals: true,
            keyName: 'accidentals-chromatic',
            label: strings.accidentalsChromatic,
          ),
        ],
      ),
    );
  }

  Widget _advanceControls(double availableWidth) {
    if (widget.compactMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile.adaptive(
            key: const ValueKey('auto-advance-toggle'),
            contentPadding: EdgeInsets.zero,
            title: Text(
              strings.autoAdvance,
              style: TextStyle(
                color: AppPalette.ink,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            value: settings.autoAdvance,
            activeTrackColor: AppPalette.accentStrong,
            onChanged: (automatic) => widget.onChanged(
              settings.copyWith(autoAdvance: automatic),
              regenerate: false,
            ),
          ),
          if (settings.autoAdvance) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    strings.advanceDelayHint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: AppPalette.muted),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  strings.advanceDelayLabel(settings.advanceDelayMs),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.ink,
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: AppPalette.accentStrong,
                inactiveTrackColor: AppPalette.border,
                thumbColor: AppPalette.accentStrong,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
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
          ],
        ],
      );
    }

    Widget modeOption(bool automatic) {
      final selected = settings.autoAdvance == automatic;
      final label = automatic
          ? strings.automaticAdvance
          : strings.manualAdvance;
      return IntrinsicWidth(
        child: StudioChoice(
          controlKey: ValueKey(
            'advance-mode-${automatic ? 'automatic' : 'manual'}',
          ),
          label: label,
          selected: selected,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          onTap: () => widget.onChanged(
            settings.copyWith(autoAdvance: automatic),
            regenerate: false,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppPalette.accentStrong : AppPalette.ink,
            ),
          ),
        ),
      );
    }

    final slider = SizedBox(
      width: min(220.0, max(140.0, availableWidth - 40)),
      child: SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: 3,
          activeTrackColor: AppPalette.accentStrong,
          inactiveTrackColor: AppPalette.border,
          thumbColor: AppPalette.accentStrong,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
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
    );

    return Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          modeOption(true),
          modeOption(false),
          if (settings.autoAdvance) ...[
            const SizedBox(width: 6),
            slider,
            Text(
              strings.advanceDelayLabel(settings.advanceDelayMs),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppPalette.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
