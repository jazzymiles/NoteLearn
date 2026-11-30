import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_preferences.dart';
import '../../app_strings.dart';
import '../../music_theory.dart';
import '../app_theme.dart';
import '../studio_navigation.dart';
import 'settings_widgets.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({
    super.key,
    required this.settings,
    required this.appPreferences,
    required this.strings,
    required this.onChanged,
    required this.onThemeChanged,
    required this.onKeyLabelModeChanged,
  });

  final QuizSettings settings;
  final AppPreferences appPreferences;
  final AppStrings strings;
  final SettingsChanged onChanged;
  final ValueChanged<AppThemeVariant> onThemeChanged;
  final ValueChanged<PianoKeyLabelMode> onKeyLabelModeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 560
                  ? 4
                  : constraints.maxWidth >= 260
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
                      child: StudioThemeChoice(
                        theme: theme,
                        selected: appPreferences.theme == theme,
                        label: strings.themeLabel(theme),
                        onTap: () => onThemeChanged(theme),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        StudioSettingsSection(
          title: strings.noteNames,
          child: _notationControl(context),
        ),
        StudioSettingsSection(
          title: strings.pianoKeyLabels,
          divider: false,
          bottomPadding: 0,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in PianoKeyLabelMode.values)
                ChoiceChip(
                  key: ValueKey('key-labels-${mode.name}'),
                  showCheckmark: false,
                  label: Text(strings.keyLabelModeLabel(mode)),
                  selected: appPreferences.keyLabelMode == mode,
                  onSelected: (_) => onKeyLabelModeChanged(mode),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notationControl(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: StudioDropdownFrame(
          child: DropdownButton<NotationSystem>(
            key: const ValueKey('notation-selector'),
            value: settings.notation,
            isExpanded: true,
            underline: const SizedBox.shrink(),
            dropdownColor: AppPalette.surface,
            borderRadius: BorderRadius.circular(8),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppPalette.ink),
            items: [
              for (final notation in NotationSystem.values)
                DropdownMenuItem(
                  value: notation,
                  child: Text(strings.notationLabel(notation)),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                onChanged(
                  settings.copyWith(notation: value),
                  regenerate: false,
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
