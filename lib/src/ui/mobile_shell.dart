import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../app_preferences.dart';
import '../app_strings.dart';
import '../controllers/metronome_controller.dart';
import '../midi_bridge.dart';
import 'app_theme.dart';
import 'metronome_popover.dart';
import 'studio_navigation.dart';

class MobilePracticeShell extends StatelessWidget {
  const MobilePracticeShell({
    super.key,
    required this.page,
    required this.strings,
    required this.preferences,
    required this.metronome,
    required this.midiConnected,
    this.canToggleKeyboardWithMidi = true,
    required this.sources,
    required this.selectedSource,
    required this.loadingSources,
    required this.showKeyboardWithMidi,
    required this.onToggleKeyboardWithMidi,
    required this.onNavigate,
    required this.onSoundToggle,
    required this.onMetronomeBpmChanged,
    required this.onMetronomeBeatsChanged,
    required this.practiceChild,
    required this.settingsChild,
  });

  final StudioPage page;
  final AppStrings strings;
  final AppPreferences preferences;
  final MetronomeController metronome;
  final bool midiConnected;
  final bool canToggleKeyboardWithMidi;
  final List<MidiSourceInfo> sources;
  final MidiSourceInfo? selectedSource;
  final bool loadingSources;
  final bool showKeyboardWithMidi;
  final VoidCallback onToggleKeyboardWithMidi;
  final ValueChanged<StudioPage> onNavigate;
  final VoidCallback onSoundToggle;
  final ValueChanged<int> onMetronomeBpmChanged;
  final ValueChanged<int> onMetronomeBeatsChanged;
  final Widget practiceChild;
  final Widget settingsChild;

  String get _sourceLabel => strings.activeMidiSourceLabel(
    midiConnected: midiConnected,
    selectedSource: selectedSource,
    sources: sources,
  );

  @override
  Widget build(BuildContext context) {
    if (page != StudioPage.practice) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            onNavigate(StudioPage.practice);
          }
        },
        child: _MobileSettingsShell(
          page: page,
          strings: strings,
          onSelectTab: onNavigate,
          onClose: () => onNavigate(StudioPage.practice),
          child: settingsChild,
        ),
      );
    }

    final dotColor = loadingSources
        ? AppPalette.muted
        : (midiConnected ? AppPalette.success : AppPalette.accentStrong);

    return Column(
      children: [
        Container(
          key: const ValueKey('mobile-topbar'),
          height: 52,
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
          color: AppPalette.background,
          child: Row(
            children: [
              Tooltip(
                message: _sourceLabel,
                child: Semantics(
                  button: true,
                  label: _sourceLabel,
                  child: Material(
                    color: AppPalette.card,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const ValueKey('source-status'),
                      customBorder: const CircleBorder(),
                      onTap: () => onNavigate(StudioPage.instrument),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(
                              Icons.piano_rounded,
                              size: 19,
                              color: AppPalette.ink,
                            ),
                            Positioned(
                              top: 7,
                              right: 7,
                              child: Container(
                                width: 7.5,
                                height: 7.5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: dotColor,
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
              const Spacer(),
              if (midiConnected && canToggleKeyboardWithMidi) ...[
                _MobileTopCircleButton(
                  buttonKey: const ValueKey('mobile-keyboard-toggle'),
                  tooltip: showKeyboardWithMidi
                      ? strings.hideKeyboard
                      : strings.showKeyboard,
                  active: showKeyboardWithMidi,
                  icon: showKeyboardWithMidi
                      ? Icons.keyboard_hide_rounded
                      : Icons.keyboard_alt_outlined,
                  onTap: onToggleKeyboardWithMidi,
                ),
                const SizedBox(width: 8),
              ],
              StudioMetronomeButton(
                metronome: metronome,
                strings: strings,
                onBpmChanged: onMetronomeBpmChanged,
                onBeatsPerBarChanged: onMetronomeBeatsChanged,
                compactMobile: true,
              ),
              const SizedBox(width: 8),
              _MobileTopCircleButton(
                buttonKey: const ValueKey('studio-sound'),
                tooltip: preferences.soundEnabled
                    ? strings.muteSound
                    : strings.enableSound,
                icon: preferences.soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                onTap: onSoundToggle,
              ),
              const SizedBox(width: 8),
              _MobileTopCircleButton(
                buttonKey: const ValueKey('mobile-settings-button'),
                tooltip: strings.settingsTitle,
                icon: Icons.tune_rounded,
                onTap: () => onNavigate(StudioPage.exercise),
              ),
            ],
          ),
        ),
        Expanded(child: practiceChild),
      ],
    );
  }
}

class _MobileTopCircleButton extends StatelessWidget {
  const _MobileTopCircleButton({
    required this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.onTap,
    this.active = false,
  });

  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: active ? AppPalette.accentSoft : AppPalette.card,
          shape: const CircleBorder(),
          child: InkWell(
            key: buttonKey,
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 42,
              height: 42,
              child: Icon(
                icon,
                size: 19,
                color: active ? AppPalette.accentStrong : AppPalette.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileSettingsShell extends StatelessWidget {
  const _MobileSettingsShell({
    required this.page,
    required this.strings,
    required this.onSelectTab,
    required this.onClose,
    required this.child,
  });

  final StudioPage page;
  final AppStrings strings;
  final ValueChanged<StudioPage> onSelectTab;
  final VoidCallback onClose;
  final Widget child;

  String _tabLabel(StudioPage target) => switch (target) {
    StudioPage.exercise => strings.exercise,
    StudioPage.instrument => strings.instrument,
    _ => strings.appearance,
  };

  @override
  Widget build(BuildContext context) {
    const tabs = [
      StudioPage.exercise,
      StudioPage.instrument,
      StudioPage.appearance,
    ];

    return Column(
      key: const ValueKey('mobile-settings-shell'),
      children: [
        Container(
          height: 54,
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          color: AppPalette.background,
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(3.5),
                  decoration: BoxDecoration(
                    color: AppPalette.paperControl,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < tabs.length; i++) ...[
                        if (i > 0) const SizedBox(width: 3),
                        Expanded(
                          child: _MobileSettingsTab(
                            tabKey: ValueKey('nav-${tabs[i].name}'),
                            label: _tabLabel(tabs[i]),
                            selected: page == tabs[i],
                            onTap: () => onSelectTab(tabs[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: strings.toPractice,
                child: Material(
                  color: AppPalette.card,
                  shape: const CircleBorder(),
                  child: InkWell(
                    key: const ValueKey('mobile-settings-close'),
                    customBorder: const CircleBorder(),
                    onTap: onClose,
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppPalette.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _MobileSettingsTab extends StatelessWidget {
  const _MobileSettingsTab({
    required this.tabKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key tabKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? AppPalette.card : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          key: tabKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? AppPalette.ink : AppPalette.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
