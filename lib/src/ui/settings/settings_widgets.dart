import 'dart:math';

import 'package:flutter/material.dart';

import '../../app_preferences.dart';
import '../../music_glyphs.dart';
import '../../music_theory.dart';
import '../../staff_painter.dart';
import '../app_theme.dart';
import '../theme_presets.dart';

class StudioClefPainter extends CustomPainter {
  const StudioClefPainter({required this.clef, required this.color});

  final ClefType clef;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final (left, bottom, right, top) = MusicGlyphs.clefBounds(clef);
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
  bool shouldRepaint(covariant StudioClefPainter oldDelegate) =>
      oldDelegate.clef != clef || oldDelegate.color != color;
}

class StudioSettingsSection extends StatelessWidget {
  const StudioSettingsSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.divider = true,
    this.bottomPadding = 24,
  });

  final String title;
  final String? trailing;
  final Widget child;
  final bool divider;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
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

class StudioChoice extends StatelessWidget {
  const StudioChoice({
    super.key,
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
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: double.infinity,
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: selected ? AppPalette.accentStrong : AppPalette.border,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class StudioDropdownFrame extends StatelessWidget {
  const StudioDropdownFrame({super.key, required this.child});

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

class MiniOctaveKeyboard extends StatelessWidget {
  const MiniOctaveKeyboard({
    super.key,
    required this.highlightedPitchClasses,
    this.width,
  });

  final Set<int> highlightedPitchClasses;
  final double? width;

  static const _whitePitchClasses = [0, 2, 4, 5, 7, 9, 11];
  static const _blackKeys = [
    (pitchClass: 1, afterWhiteIndex: 0),
    (pitchClass: 3, afterWhiteIndex: 1),
    (pitchClass: 6, afterWhiteIndex: 3),
    (pitchClass: 8, afterWhiteIndex: 4),
    (pitchClass: 10, afterWhiteIndex: 5),
  ];

  Widget _buildForWidth(double totalWidth, double? totalHeight) {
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
    final whiteWidth = totalWidth / 7;
    final blackWidth = whiteWidth * 0.59;
    final blackHeight = (totalHeight ?? 64) * 0.62;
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
                left: (key.afterWhiteIndex + 1) * whiteWidth - blackWidth / 2,
                top: 0,
                width: blackWidth,
                height: blackHeight,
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
  }

  @override
  Widget build(BuildContext context) {
    if (width != null) {
      return _buildForWidth(width!, 64);
    }
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildForWidth(constraints.maxWidth, constraints.maxHeight),
    );
  }
}

class StudioThemeChoice extends StatelessWidget {
  const StudioThemeChoice({
    super.key,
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
    return StudioChoice(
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
              height: 102,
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
          const SizedBox(height: 11),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: selected ? AppPalette.accentStrong : AppPalette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
