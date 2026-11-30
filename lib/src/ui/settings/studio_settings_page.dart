import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_preferences.dart';
import '../../midi_bridge.dart';
import '../../music_theory.dart';
import '../app_theme.dart';
import '../studio_navigation.dart';
import 'appearance_settings_page.dart';
import 'exercise_settings_page.dart';
import 'instrument_settings_page.dart';

/// Dedicated, immediately applied settings pages in the studio workspace.
class StudioSettingsPage extends StatelessWidget {
  const StudioSettingsPage({
    super.key,
    required this.page,
    required this.settings,
    required this.appPreferences,
    required this.midiConnected,
    required this.selectedSource,
    required this.sources,
    required this.lastMidiNote,
    this.heldMidiNotes = const {},
    required this.loadingSources,
    required this.onChanged,
    required this.onPresetSelected,
    required this.onChordPresetSelected,
    required this.onThemeChanged,
    required this.onKeyLabelModeChanged,
    required this.onSoundEnabledChanged,
    required this.onPlayPromptChanged,
    required this.onPlayAnswerChanged,
    required this.onRefreshSources,
    required this.onSelectMidiInput,
    this.onOpenBluetoothMidi,
    this.activeOctaveMask,
    this.availableOctaveMask,
    this.onSelectedOctaveMaskChanged,
    this.compactMobile = false,
    required this.strings,
  });

  final StudioPage page;
  final QuizSettings settings;
  final AppPreferences appPreferences;
  final bool midiConnected;
  final MidiSourceInfo? selectedSource;
  final List<MidiSourceInfo> sources;
  final MidiNoteEvent? lastMidiNote;
  final Set<int> heldMidiNotes;
  final bool loadingSources;
  final SettingsChanged onChanged;
  final ValueChanged<ExercisePreset> onPresetSelected;
  final ValueChanged<ChordExercisePreset> onChordPresetSelected;
  final ValueChanged<AppThemeVariant> onThemeChanged;
  final ValueChanged<PianoKeyLabelMode> onKeyLabelModeChanged;
  final ValueChanged<bool> onSoundEnabledChanged;
  final ValueChanged<bool> onPlayPromptChanged;
  final ValueChanged<bool> onPlayAnswerChanged;
  final VoidCallback onRefreshSources;
  final ValueChanged<String> onSelectMidiInput;
  final VoidCallback? onOpenBluetoothMidi;
  final int? activeOctaveMask;
  final int? availableOctaveMask;
  final ValueChanged<int>? onSelectedOctaveMaskChanged;
  final bool compactMobile;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final (String title, String? subtitle) = switch (page) {
      StudioPage.exercise => (strings.exercise, strings.exerciseHint),
      StudioPage.instrument => (strings.instrument, strings.inputSourceHint),
      _ => (strings.appearance, null),
    };
    final maxWidth = page == StudioPage.exercise ? 1000.0 : 680.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth >= 700
            ? 32.0
            : constraints.maxWidth >= 500
            ? 24.0
            : 20.0;
        return SingleChildScrollView(
          key: ValueKey('settings-${page.name}'),
          padding: EdgeInsets.fromLTRB(padding, 28, padding, 32),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _pageHeader(title, subtitle),
                  const SizedBox(height: 26),
                  switch (page) {
                    StudioPage.exercise => ExerciseSettingsPage(
                      settings: settings,
                      strings: strings,
                      onChanged: onChanged,
                      onPresetSelected: onPresetSelected,
                      onChordPresetSelected: onChordPresetSelected,
                      activeOctaveMask: activeOctaveMask,
                      availableOctaveMask: availableOctaveMask,
                      onSelectedOctaveMaskChanged: onSelectedOctaveMaskChanged,
                      compactMobile: compactMobile,
                    ),
                    StudioPage.instrument => InstrumentSettingsPage(
                      settings: settings,
                      strings: strings,
                      soundEnabled: appPreferences.soundEnabled,
                      playPromptSound: appPreferences.playPromptSound,
                      playAnswerSound: appPreferences.playAnswerSound,
                      onSoundEnabledChanged: onSoundEnabledChanged,
                      onPlayPromptChanged: onPlayPromptChanged,
                      onPlayAnswerChanged: onPlayAnswerChanged,
                      midiConnected: midiConnected,
                      selectedSource: selectedSource,
                      sources: sources,
                      lastMidiNote: lastMidiNote,
                      heldMidiNotes: heldMidiNotes,
                      loadingSources: loadingSources,
                      onRefreshSources: onRefreshSources,
                      onSelectMidiInput: onSelectMidiInput,
                      onOpenBluetoothMidi: onOpenBluetoothMidi,
                    ),
                    _ => AppearanceSettingsPage(
                      settings: settings,
                      appPreferences: appPreferences,
                      strings: strings,
                      onChanged: onChanged,
                      onThemeChanged: onThemeChanged,
                      onKeyLabelModeChanged: onKeyLabelModeChanged,
                    ),
                  },
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _pageHeader(String title, String? subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: AppPalette.ink,
            fontSize: 28,
            fontWeight: FontWeight.w500,
            letterSpacing: -0.8,
            height: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: AppPalette.muted,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ],
    );
  }
}
