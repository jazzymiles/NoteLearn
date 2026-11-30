import 'package:flutter/material.dart';

import '../music_theory.dart';
import 'app_theme.dart';

({Color bg, Color borderColor, double borderWidth, Color textColor})
_studioOptionVisuals({
  required bool isRightShown,
  required bool isWrongPicked,
  required Color idleBackground,
}) {
  if (isRightShown) {
    return (
      bg: Color.alphaBlend(
        AppPalette.success.withValues(alpha: 0.14),
        AppPalette.surface,
      ),
      borderColor: AppPalette.success,
      borderWidth: 1.6,
      textColor: AppPalette.success,
    );
  }
  if (isWrongPicked) {
    return (
      bg: Color.alphaBlend(
        AppPalette.warning.withValues(alpha: 0.14),
        AppPalette.surface,
      ),
      borderColor: AppPalette.warning,
      borderWidth: 1.6,
      textColor: AppPalette.warning,
    );
  }
  return (
    bg: idleBackground,
    borderColor: AppPalette.border,
    borderWidth: 1.0,
    textColor: AppPalette.ink,
  );
}

class StudioChordChoiceStrip extends StatelessWidget {
  const StudioChordChoiceStrip({
    super.key,
    required this.choices,
    required this.wrongIndices,
    required this.solved,
    required this.notation,
    required this.includeSlashBass,
    required this.onSelectChoice,
    this.disabled = false,
    this.compact = false,
  });

  final List<ChordQuizChoice> choices;
  final Set<int> wrongIndices;
  final bool solved;
  final NotationSystem notation;
  final bool includeSlashBass;
  final ValueChanged<int>? onSelectChoice;
  final bool disabled;
  final bool compact;

  Widget _buildOption(int index) {
    if (index >= choices.length) {
      return const Expanded(child: SizedBox.expand());
    }
    final choice = choices[index];
    final symbol = choice.symbol(notation, includeSlashBass: includeSlashBass);
    final isRightShown = solved && choice.isCorrect;
    final isWrongPicked = wrongIndices.contains(index);
    final visuals = _studioOptionVisuals(
      isRightShown: isRightShown,
      isWrongPicked: isWrongPicked,
      idleBackground: AppPalette.surface,
    );

    final enabled = !disabled && onSelectChoice != null && !solved;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: isRightShown,
        label: symbol,
        child: Material(
          color: visuals.bg,
          borderRadius: BorderRadius.circular(9),
          child: InkWell(
            key: ValueKey('chord-quiz-option-$index'),
            borderRadius: BorderRadius.circular(9),
            onTap: enabled ? () => onSelectChoice!(index) : null,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: visuals.borderColor,
                  width: visuals.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AppPalette.muted.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          symbol,
                          style: TextStyle(
                            fontSize: compact ? 14 : 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            height: 1.05,
                            color: visuals.textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      key: const ValueKey('studio-chord-quiz'),
      opacity: disabled ? 0.42 : 1.0,
      child: SizedBox(
        height: compact ? 34 : 40,
        child: Row(
          children: [
            _buildOption(0),
            const SizedBox(width: 8),
            _buildOption(1),
            const SizedBox(width: 8),
            _buildOption(2),
            const SizedBox(width: 8),
            _buildOption(3),
          ],
        ),
      ),
    );
  }
}

class StudioEarNotesStrip extends StatelessWidget {
  const StudioEarNotesStrip({
    super.key,
    required this.targetPitchClass,
    required this.wrongIndices,
    required this.solved,
    required this.notation,
    required this.onSelectNote,
    this.disabled = false,
    this.compact = false,
  });

  final int? targetPitchClass;
  final Set<int> wrongIndices;
  final bool solved;
  final NotationSystem notation;
  final ValueChanged<int>? onSelectNote;
  final bool disabled;
  final bool compact;

  Widget _buildNoteButton(int index) {
    final pitch = chromaticSharpNoteChoices[index];
    final isSharp = pitch.accidental != 0;
    final label = notation.labelForLetter(
      pitch.letter,
      accidental: pitch.accidental,
    );
    final isRightShown = solved && targetPitchClass == pitch.pitchClass;
    final isWrongPicked = wrongIndices.contains(index);
    final visuals = _studioOptionVisuals(
      isRightShown: isRightShown,
      isWrongPicked: isWrongPicked,
      idleBackground: isSharp ? AppPalette.sidebar : AppPalette.surface,
    );

    final enabled = !disabled && onSelectNote != null && !solved;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: isRightShown,
        label: label,
        child: Material(
          color: visuals.bg,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            key: ValueKey('ear-note-option-$index'),
            borderRadius: BorderRadius.circular(8),
            onTap: enabled ? () => onSelectNote!(index) : null,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: visuals.borderColor,
                  width: visuals.borderWidth,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: isSharp ? FontWeight.w500 : FontWeight.w600,
                    height: 1.05,
                    color: visuals.textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int start, int end) {
    return Row(
      children: [
        for (var i = start; i < end; i++) ...[
          if (i > start) const SizedBox(width: 5),
          _buildNoteButton(i),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      key: const ValueKey('studio-ear-notes'),
      opacity: disabled ? 0.42 : 1.0,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 560) {
            final rowHeight = compact ? 30.0 : 34.0;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: rowHeight, child: _buildRow(0, 6)),
                const SizedBox(height: 5),
                SizedBox(height: rowHeight, child: _buildRow(6, 12)),
              ],
            );
          }
          return SizedBox(
            height: compact ? 34 : 40,
            child: _buildRow(0, 12),
          );
        },
      ),
    );
  }
}

class MobileChordQuizDeck extends StatelessWidget {
  const MobileChordQuizDeck({
    super.key,
    required this.choices,
    required this.wrongIndices,
    required this.solved,
    required this.notation,
    required this.includeSlashBass,
    required this.height,
    required this.onSelectChoice,
    this.disabled = false,
  });

  final List<ChordQuizChoice> choices;
  final Set<int> wrongIndices;
  final bool solved;
  final NotationSystem notation;
  final bool includeSlashBass;
  final double height;
  final ValueChanged<int>? onSelectChoice;
  final bool disabled;

  Widget _buildOption(int index) {
    if (index >= choices.length) {
      return const Expanded(child: SizedBox.expand());
    }
    final choice = choices[index];
    final symbol = choice.symbol(notation, includeSlashBass: includeSlashBass);
    final isRightShown = solved && choice.isCorrect;
    final isWrongPicked = wrongIndices.contains(index);

    final Color bg;
    final Color borderColor;
    final double borderWidth;
    if (isRightShown) {
      bg = Color.alphaBlend(
        AppPalette.success.withValues(alpha: 0.16),
        AppPalette.card,
      );
      borderColor = AppPalette.success;
      borderWidth = 2;
    } else if (isWrongPicked) {
      bg = Color.alphaBlend(
        AppPalette.warning.withValues(alpha: 0.16),
        AppPalette.card,
      );
      borderColor = AppPalette.warning;
      borderWidth = 2;
    } else {
      bg = AppPalette.card;
      borderColor = AppPalette.paperControl;
      borderWidth = 1.5;
    }

    final enabled = !disabled && onSelectChoice != null && !solved;
    return Expanded(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: isRightShown,
        label: symbol,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            key: ValueKey('chord-quiz-option-$index'),
            borderRadius: BorderRadius.circular(22),
            onTap: enabled ? () => onSelectChoice!(index) : null,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: borderColor, width: borderWidth),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  symbol,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    height: 1.05,
                    color: AppPalette.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.42 : 1.0,
      child: Padding(
        key: const ValueKey('mobile-chord-quiz'),
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
        child: SizedBox(
          height: height,
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _buildOption(0),
                    const SizedBox(width: 10),
                    _buildOption(1),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Row(
                  children: [
                    _buildOption(2),
                    const SizedBox(width: 10),
                    _buildOption(3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
