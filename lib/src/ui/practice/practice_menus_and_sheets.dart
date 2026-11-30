import 'dart:math';

import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_strings.dart';
import '../../music_glyphs.dart';
import '../../music_theory.dart';
import '../app_theme.dart';
import '../settings/settings_widgets.dart';
import '../studio_navigation.dart';

class _NoopListenable implements Listenable {
  const _NoopListenable();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

String compactKeySignatureLabel(AppStrings strings, int fifths) {
  final tonic = strings.majorTonic(fifths);
  if (fifths == 0) return tonic;
  return '$tonic · ${fifths.abs()}${fifths > 0 ? '♯' : '♭'}';
}

MenuStyle _practicePopoverMenuStyle() => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(AppPalette.surface),
  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
  side: WidgetStatePropertyAll(BorderSide(color: AppPalette.border)),
  shape: WidgetStatePropertyAll(
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ),
);

Widget _openAllExerciseSettingsItem({
  required Key itemKey,
  required AppStrings strings,
  required ValueChanged<StudioPage> onNavigate,
}) {
  return MenuItemButton(
    key: itemKey,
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
  );
}

class PracticeModePopoverButton extends StatelessWidget {
  const PracticeModePopoverButton({
    super.key,
    required this.settings,
    required this.strings,
    required this.onSettingsChanged,
    required this.onNavigate,
    this.compact = false,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final SettingsChanged onSettingsChanged;
  final ValueChanged<StudioPage> onNavigate;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    const desktopModes = ExerciseModeX.desktopValues;
    final modeLabels = desktopModes
        .map(strings.exerciseModeLabel)
        .toList(growable: false);
    return MenuAnchor(
      style: _practicePopoverMenuStyle(),
      menuChildren: [
        for (final mode in desktopModes)
          MenuItemButton(
            key: ValueKey('quick-mode-${mode.name}'),
            onPressed: () {
              if (settings.exerciseMode == mode) return;
              onSettingsChanged(settings.copyWith(exerciseMode: mode));
            },
            leadingIcon: Icon(
              settings.exerciseMode == mode
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 16,
              color: settings.exerciseMode == mode
                  ? AppPalette.accentStrong
                  : AppPalette.muted,
            ),
            child: Text(
              strings.exerciseModeLabel(mode),
              style: TextStyle(fontSize: 12, color: AppPalette.ink),
            ),
          ),
        Divider(color: AppPalette.border, height: 8),
        _openAllExerciseSettingsItem(
          itemKey: const ValueKey('quick-mode-all-settings'),
          strings: strings,
          onNavigate: onNavigate,
        ),
      ],
      builder: (context, controller, _) => StudioQuickChoice(
        controlKey: const ValueKey('practice-mode'),
        labels: compact
            ? modeLabels
            : [strings.exerciseModeLabel(settings.exerciseMode)],
        selectedIndex: compact
            ? desktopModes
                  .indexOf(settings.exerciseMode)
                  .clamp(0, modeLabels.length - 1)
            : 0,
        showExtraCount: false,
        compact: compact,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class PracticeClefPopoverButton extends StatelessWidget {
  const PracticeClefPopoverButton({
    super.key,
    required this.settings,
    required this.activeClef,
    required this.strings,
    required this.onToggleClef,
    required this.onNavigate,
    this.compact = false,
  });

  final QuizSettings settings;
  final ClefType activeClef;
  final AppStrings strings;
  final ValueChanged<ClefType> onToggleClef;
  final ValueChanged<StudioPage> onNavigate;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      style: _practicePopoverMenuStyle(),
      menuChildren: [
        for (final clef in ClefType.values)
          MenuItemButton(
            key: ValueKey('quick-clef-${clef.name}'),
            closeOnActivate: false,
            onPressed: () => onToggleClef(clef),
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
        _openAllExerciseSettingsItem(
          itemKey: const ValueKey('quick-clef-all-settings'),
          strings: strings,
          onNavigate: onNavigate,
        ),
      ],
      builder: (context, controller, _) => StudioQuickChoice(
        controlKey: const ValueKey('practice-clef'),
        labels: settings.clefs.map(strings.clefLabel).toList(),
        selectedIndex: settings.clefs.indexOf(activeClef),
        compact: compact,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class PracticeKeyPopoverButton extends StatelessWidget {
  const PracticeKeyPopoverButton({
    super.key,
    required this.settings,
    required this.activeKey,
    required this.strings,
    required this.onToggleKey,
    required this.onNavigate,
    this.compact = false,
  });

  final QuizSettings settings;
  final int activeKey;
  final AppStrings strings;
  final ValueChanged<int> onToggleKey;
  final ValueChanged<StudioPage> onNavigate;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      style: _practicePopoverMenuStyle(),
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
                      color:
                          settings.keySignatures.contains(
                            definition.accidentals,
                          )
                          ? AppPalette.accentSoft
                          : AppPalette.background,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        key: ValueKey('quick-key-${definition.accidentals}'),
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => onToggleKey(definition.accidentals),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color:
                                  settings.keySignatures.contains(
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
                                  color:
                                      settings.keySignatures.contains(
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
        _openAllExerciseSettingsItem(
          itemKey: const ValueKey('quick-key-all-settings'),
          strings: strings,
          onNavigate: onNavigate,
        ),
      ],
      builder: (context, controller, _) => StudioQuickChoice(
        controlKey: const ValueKey('practice-key'),
        labels: settings.keySignatures
            .map(
              compact
                  ? (k) => compactKeySignatureLabel(strings, k)
                  : strings.keyName,
            )
            .toList(),
        selectedIndex: settings.keySignatures.indexOf(activeKey),
        compact: compact,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class StudioQuickChoice extends StatelessWidget {
  const StudioQuickChoice({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onTap,
    required this.controlKey,
    this.showExtraCount = true,
    this.compact = false,
  });

  final List<String> labels;
  final int selectedIndex;
  final VoidCallback onTap;
  final Key controlKey;
  final bool showExtraCount;
  final bool compact;
  int get extraCount => showExtraCount ? labels.length - 1 : 0;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      key: controlKey,
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppPalette.surface,
        minimumSize: const Size(0, 31),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 7 : 10,
          vertical: compact ? 5 : 7,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: IndexedStack(
              index: selectedIndex.clamp(0, labels.length - 1),
              alignment: AlignmentDirectional.centerStart,
              children: [
                for (final label in labels)
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: compact ? 11.5 : 12),
                  ),
              ],
            ),
          ),
          if (extraCount > 0) ...[
            const SizedBox(width: 5),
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
          const SizedBox(width: 4),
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

Widget _mobileSheetDragHandle() {
  return Center(
    child: Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: AppPalette.border,
        borderRadius: BorderRadius.circular(999),
      ),
    ),
  );
}

Widget _mobileSheetOpenSettingsFooter({
  required Key buttonKey,
  required AppStrings strings,
  required VoidCallback onTap,
}) {
  return Material(
    color: AppPalette.paperControl,
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      key: buttonKey,
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                strings.openExerciseSettings,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppPalette.ink,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: AppPalette.muted,
            ),
          ],
        ),
      ),
    ),
  );
}

void showMobileModeSheet({
  required BuildContext context,
  required QuizSettings settings,
  required AppStrings strings,
  required SettingsChanged onSettingsChanged,
  required ValueChanged<StudioPage> onNavigate,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppPalette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _mobileSheetDragHandle(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.exerciseFormat,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppPalette.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (
                var row = 0;
                row < ExerciseModeX.mobileValues.length;
                row += 2
              ) ...[
                if (row > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    for (var col = 0; col < 2; col++) ...[
                      if (col > 0) const SizedBox(width: 10),
                      Expanded(
                        child: Builder(
                          builder: (_) {
                            final mode = ExerciseModeX.mobileValues[row + col];
                            final active = settings.exerciseMode == mode;
                            return Material(
                              color: active
                                  ? AppPalette.ink
                                  : AppPalette.paperControl,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                key: ValueKey('quick-mode-${mode.name}'),
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  if (settings.exerciseMode != mode) {
                                    onSettingsChanged(
                                      settings.copyWith(exerciseMode: mode),
                                    );
                                  }
                                },
                                child: Container(
                                  height: 58,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    strings.mobileExerciseModeLabel(mode),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: active
                                          ? AppPalette.background
                                          : AppPalette.ink,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 12),
              _mobileSheetOpenSettingsFooter(
                buttonKey: const ValueKey('quick-mode-all-settings'),
                strings: strings,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  onNavigate(StudioPage.exercise);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showMobileClefKeySheet({
  required BuildContext context,
  required Listenable? liveSettingsListenable,
  required QuizSettings Function() liveSettingsGetter,
  required AppStrings strings,
  required ValueChanged<ClefType> onToggleClef,
  required ValueChanged<int> onToggleKey,
  required ValueChanged<StudioPage> onNavigate,
}) {
  final listenable = liveSettingsListenable ?? const _NoopListenable();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppPalette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: listenable,
          builder: (context, _) {
            final current = liveSettingsGetter();
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _mobileSheetDragHandle(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${strings.clef} · ${strings.key}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.ink,
                          ),
                        ),
                      ),
                      Material(
                        color: AppPalette.ink,
                        borderRadius: BorderRadius.circular(999),
                        child: InkWell(
                          key: const ValueKey('clef-key-done'),
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => Navigator.of(sheetContext).pop(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 7,
                            ),
                            child: Text(
                              strings.doneAction,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppPalette.background,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    strings.clef.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: AppPalette.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < ClefType.values.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: Builder(
                            builder: (_) {
                              final clef = ClefType.values[i];
                              final isSelected = current.clefs.contains(clef);
                              return Material(
                                color: isSelected
                                    ? AppPalette.accentSoft
                                    : AppPalette.paperControl,
                                borderRadius: BorderRadius.circular(16),
                                child: InkWell(
                                  key: ValueKey('quick-clef-${clef.name}'),
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => onToggleClef(clef),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      4,
                                      6,
                                      4,
                                      8,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        SizedBox(
                                          height: 44,
                                          width: double.infinity,
                                          child: CustomPaint(
                                            painter: StudioClefPainter(
                                              clef: clef,
                                              color: isSelected
                                                  ? AppPalette.accentStrong
                                                  : AppPalette.ink,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          strings.clefLabel(clef),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? AppPalette.accentStrong
                                                : AppPalette.ink,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.key.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: AppPalette.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, gridBox) {
                      const cols = 5;
                      const gap = 7.0;
                      final itemW =
                          (gridBox.maxWidth - gap * (cols - 1)) / cols;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final definition in keySignatureDefinitions)
                            SizedBox(
                              width: itemW,
                              child: Builder(
                                builder: (_) {
                                  final acc = definition.accidentals;
                                  final isSelected = current.keySignatures
                                      .contains(acc);
                                  return Material(
                                    color: isSelected
                                        ? AppPalette.accentSoft
                                        : AppPalette.paperControl,
                                    borderRadius: BorderRadius.circular(12),
                                    child: InkWell(
                                      key: ValueKey('quick-key-$acc'),
                                      borderRadius: BorderRadius.circular(12),
                                      onTap: () => onToggleKey(acc),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              strings.majorTonic(acc),
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: isSelected
                                                    ? AppPalette.accentStrong
                                                    : AppPalette.ink,
                                              ),
                                            ),
                                            Text(
                                              acc == 0
                                                  ? '0'
                                                  : '${acc.abs()}${acc > 0 ? '♯' : '♭'}',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                color: AppPalette.muted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _mobileSheetOpenSettingsFooter(
                    buttonKey: const ValueKey('quick-clef-all-settings'),
                    strings: strings,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      onNavigate(StudioPage.exercise);
                    },
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class InlineClefGlyph extends StatelessWidget {
  const InlineClefGlyph({
    super.key,
    required this.clef,
    required this.color,
    required this.height,
  });

  final ClefType clef;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: height * 0.68,
      height: height,
      child: CustomPaint(
        painter: _InlineClefGlyphPainter(clef: clef, color: color),
      ),
    );
  }
}

class _InlineClefGlyphPainter extends CustomPainter {
  const _InlineClefGlyphPainter({required this.clef, required this.color});

  final ClefType clef;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final (left, bottom, right, top) = MusicGlyphs.clefBounds(clef);
    final space = min(
      size.width / (right - left),
      size.height / (top - bottom),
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

    final originX = size.width / 2 - ((left + right) / 2) * space;
    final originY = size.height / 2 + ((top + bottom) / 2) * space;
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    painter.paint(canvas, Offset(originX, originY - baseline));
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant _InlineClefGlyphPainter oldDelegate) =>
      clef != oldDelegate.clef || color != oldDelegate.color;
}
