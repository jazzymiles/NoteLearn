import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_strings.dart';
import '../../midi_bridge.dart';
import '../../music_theory.dart';
import '../app_theme.dart';
import 'settings_widgets.dart';

class InstrumentSettingsPage extends StatelessWidget {
  const InstrumentSettingsPage({
    super.key,
    required this.settings,
    required this.strings,
    required this.soundEnabled,
    required this.playPromptSound,
    required this.playAnswerSound,
    required this.onSoundEnabledChanged,
    required this.onPlayPromptChanged,
    required this.onPlayAnswerChanged,
    required this.midiConnected,
    required this.selectedSource,
    required this.sources,
    required this.lastMidiNote,
    this.heldMidiNotes = const {},
    required this.loadingSources,
    required this.onRefreshSources,
    required this.onSelectMidiInput,
    this.onOpenBluetoothMidi,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final bool soundEnabled;
  final bool playPromptSound;
  final bool playAnswerSound;
  final ValueChanged<bool> onSoundEnabledChanged;
  final ValueChanged<bool> onPlayPromptChanged;
  final ValueChanged<bool> onPlayAnswerChanged;
  final bool midiConnected;
  final MidiSourceInfo? selectedSource;
  final List<MidiSourceInfo> sources;
  final MidiNoteEvent? lastMidiNote;
  final Set<int> heldMidiNotes;
  final bool loadingSources;
  final VoidCallback onRefreshSources;
  final ValueChanged<String> onSelectMidiInput;
  final VoidCallback? onOpenBluetoothMidi;

  @override
  Widget build(BuildContext context) {
    final hasActivity = heldMidiNotes.isNotEmpty || lastMidiNote != null;
    final showBluetoothPicker =
        onOpenBluetoothMidi != null &&
        defaultTargetPlatform == TargetPlatform.iOS;
    final monitorText = strings.formatMidiMonitor(
      heldMidiNotes: heldMidiNotes,
      lastMidiNote: lastMidiNote,
      keySignature: settings.keySignature,
      notation: settings.notation,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          key: const ValueKey('sound-toggle'),
          contentPadding: const EdgeInsets.only(bottom: 6),
          title: Text(
            strings.sound,
            style: TextStyle(
              color: AppPalette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              strings.soundHint,
              style: TextStyle(
                color: AppPalette.muted,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
          value: soundEnabled,
          activeTrackColor: AppPalette.accentStrong,
          onChanged: onSoundEnabledChanged,
        ),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: soundEnabled ? 1.0 : 0.42,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile.adaptive(
                key: const ValueKey('play-prompt-toggle'),
                contentPadding: const EdgeInsets.symmetric(vertical: 4),
                title: Text(
                  strings.playPrompt,
                  style: TextStyle(
                    color: AppPalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    strings.playPromptHint,
                    style: TextStyle(
                      color: AppPalette.muted,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
                value: soundEnabled && playPromptSound,
                activeTrackColor: AppPalette.accentStrong,
                onChanged: soundEnabled ? onPlayPromptChanged : null,
              ),
              SwitchListTile.adaptive(
                key: const ValueKey('play-answer-toggle'),
                contentPadding: const EdgeInsets.only(top: 4, bottom: 14),
                title: Text(
                  strings.playAnswer,
                  style: TextStyle(
                    color: AppPalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    strings.playAnswerHint,
                    style: TextStyle(
                      color: AppPalette.muted,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
                value: soundEnabled && playAnswerSound,
                activeTrackColor: AppPalette.accentStrong,
                onChanged: soundEnabled ? onPlayAnswerChanged : null,
              ),
            ],
          ),
        ),
        Divider(color: AppPalette.border, height: 1),
        const SizedBox(height: 22),
        StudioSettingsSection(
          title: strings.inputSource,
          divider: false,
          child: _sourceSelector(context),
        ),
        if (showBluetoothPicker)
          StudioSettingsSection(
            title: strings.bluetoothMidi,
            divider: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.bluetoothMidiHint,
                  style: TextStyle(
                    color: AppPalette.muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const ValueKey('midi-bluetooth'),
                  onPressed: onOpenBluetoothMidi,
                  icon: const Icon(Icons.bluetooth_audio_rounded, size: 17),
                  label: Text(strings.bluetoothMidi),
                ),
              ],
            ),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppPalette.sidebar,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppPalette.border),
          ),
          child: Row(
            children: [
              Icon(
                Icons.graphic_eq_rounded,
                size: 18,
                color: hasActivity ? AppPalette.accentStrong : AppPalette.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  monitorText,
                  style: TextStyle(
                    fontSize: 12,
                    color: hasActivity ? AppPalette.ink : AppPalette.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sourceSelector(BuildContext context) {
    final availableSources = {
      for (final source in sources) source.id: source,
    };
    final selectedValue = !midiConnected || sources.isEmpty
        ? 'screen'
        : availableSources.containsKey(selectedSource?.id)
        ? 'midi:${selectedSource!.id}'
        : 'all';
    final selector = StudioDropdownFrame(
      child: DropdownButton<String>(
        key: const ValueKey('midi-source'),
        value: selectedValue,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        dropdownColor: AppPalette.surface,
        borderRadius: BorderRadius.circular(8),
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppPalette.ink),
        items: [
          DropdownMenuItem<String>(
            value: 'screen',
            child: Text(
              strings.onScreenKeyboard,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (availableSources.isNotEmpty)
            DropdownMenuItem<String>(
              value: 'all',
              child: Text(
                strings.allMidiDevices,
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
          onSelectMidiInput(value);
        },
      ),
    );
    final refresh = Tooltip(
      message: strings.refresh,
      child: OutlinedButton.icon(
        key: const ValueKey('midi-refresh'),
        onPressed: onRefreshSources,
        icon: loadingSources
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
          loadingSources ? strings.searching : strings.refresh,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  color: loadingSources ? AppPalette.muted : AppPalette.success,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                midiConnected
                    ? (selectedSource != null
                          ? strings.playOnDevice(selectedSource!.name)
                          : sources.length == 1
                          ? strings.playOnDevice(sources.first.name)
                          : strings.playOnMidi)
                    : sources.isEmpty
                    ? strings.noMidiDevicesReady
                    : strings.selectMidiDeviceReady,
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
}
