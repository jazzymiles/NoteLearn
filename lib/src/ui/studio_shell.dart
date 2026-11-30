import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../app_preferences.dart';
import '../app_strings.dart';
import '../controllers/metronome_controller.dart';
import '../midi_bridge.dart';
import '../music_theory.dart';
import 'app_theme.dart';
import 'metronome_popover.dart';
import 'studio_navigation.dart';

class StudioShell extends StatelessWidget {
  const StudioShell({
    super.key,
    required this.page,
    required this.strings,
    required this.preferences,
    required this.settings,
    required this.metronome,
    required this.midiConnected,
    required this.sources,
    required this.selectedSource,
    required this.lastMidiNote,
    this.heldMidiNotes = const {},
    this.currentChord,
    required this.loadingSources,
    required this.onNavigate,
    required this.onSoundToggle,
    required this.onMetronomeBpmChanged,
    required this.onMetronomeBeatsChanged,
    required this.child,
  });

  final StudioPage page;
  final AppStrings strings;
  final AppPreferences preferences;
  final QuizSettings settings;
  final MetronomeController metronome;
  final bool midiConnected;
  final List<MidiSourceInfo> sources;
  final MidiSourceInfo? selectedSource;
  final MidiNoteEvent? lastMidiNote;
  final Set<int> heldMidiNotes;
  final QuizChord? currentChord;
  final bool loadingSources;
  final ValueChanged<StudioPage> onNavigate;
  final VoidCallback onSoundToggle;
  final ValueChanged<int> onMetronomeBpmChanged;
  final ValueChanged<int> onMetronomeBeatsChanged;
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
        final compactTabs = width < 640;
        final horizontalPad = width < 700 ? 16.0 : 28.0;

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
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              decoration: BoxDecoration(
                color: AppPalette.sidebar,
                border: Border(bottom: BorderSide(color: AppPalette.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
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
                  const SizedBox(width: 12),
                  StudioMetronomeButton(
                    metronome: metronome,
                    strings: strings,
                    onBpmChanged: onMetronomeBpmChanged,
                    onBeatsPerBarChanged: onMetronomeBeatsChanged,
                  ),
                  const SizedBox(width: 6),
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
              midiConnected: midiConnected,
              sources: sources,
              selectedSource: selectedSource,
              lastMidiNote: lastMidiNote,
              heldMidiNotes: heldMidiNotes,
              currentChord: currentChord,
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
                    color: selected
                        ? AppPalette.accentStrong
                        : AppPalette.muted,
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 7),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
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
    required this.midiConnected,
    required this.sources,
    required this.selectedSource,
    required this.lastMidiNote,
    this.heldMidiNotes = const {},
    this.currentChord,
    required this.loadingSources,
    required this.onTapInstrument,
  });

  final AppStrings strings;
  final QuizSettings settings;
  final bool midiConnected;
  final List<MidiSourceInfo> sources;
  final MidiSourceInfo? selectedSource;
  final MidiNoteEvent? lastMidiNote;
  final Set<int> heldMidiNotes;
  final QuizChord? currentChord;
  final bool loadingSources;
  final VoidCallback onTapInstrument;

  String _statusSummary() {
    return loadingSources
        ? strings.connecting
        : !midiConnected
        ? strings.readyToPractice
        : strings.midiConnected;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final horizontalPad = width < 600 ? 12.0 : 20.0;
        final sourceLabel = strings.activeMidiSourceLabel(
          midiConnected: midiConnected,
          selectedSource: selectedSource,
          sources: sources,
        );
        final activeKey = currentChord?.keySignature ?? settings.keySignature;
        final monitorText = strings.formatMidiMonitor(
          heldMidiNotes: heldMidiNotes,
          lastMidiNote: lastMidiNote,
          keySignature: activeKey,
          notation: settings.notation,
          referenceChord: currentChord,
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
                                    ? '$sourceLabel · ${_statusSummary()}'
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
              if (width >= 720) ...[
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
                    monitorText,
                    style: TextStyle(fontSize: 10, color: AppPalette.muted),
                  ),
                ),
              ],
              if (width >= 940 &&
                  defaultTargetPlatform == TargetPlatform.macOS) ...[
                const SizedBox(width: 16),
                Text(
                  '⌘1–4 · ⌘,',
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
