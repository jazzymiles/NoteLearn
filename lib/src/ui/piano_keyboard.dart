import 'dart:math';

import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../app_preferences.dart';
import '../midi_bridge.dart';
import '../music_theory.dart';
import 'app_theme.dart';

export 'practice_choice_decks.dart';

const _blackPitchClasses = {1, 3, 6, 8, 10};

(List<int> whites, List<(int midi, int whitesBefore)> blacks)
_partitionPianoKeys(int firstMidi, int lastMidi) {
  final whites = <int>[];
  final blacks = <(int, int)>[];
  for (var midi = firstMidi; midi <= lastMidi; midi++) {
    if (_blackPitchClasses.contains(midi % 12)) {
      blacks.add((midi, whites.length));
    } else {
      whites.add(midi);
    }
  }
  return (whites, blacks);
}

class StudioKeyboardPanel extends StatelessWidget {
  const StudioKeyboardPanel({
    super.key,
    required this.lastMidiNote,
    this.highlightedMidiColors = const {},
    required this.keyLabelMode,
    required this.activeOctaveMask,
    required this.availableOctaveMask,
    required this.onSelectedOctaveMaskChanged,
    required this.highlightColor,
    required this.height,
    required this.onKeyTap,
    required this.fit88,
    required this.onFit88Changed,
    required this.settings,
    required this.strings,
  });

  final MidiNoteEvent? lastMidiNote;
  final Map<int, Color> highlightedMidiColors;
  final PianoKeyLabelMode keyLabelMode;
  final int activeOctaveMask;
  final int availableOctaveMask;
  final ValueChanged<int> onSelectedOctaveMaskChanged;
  final Color highlightColor;
  final double height;
  final ValueChanged<int>? onKeyTap;
  final bool fit88;
  final ValueChanged<bool> onFit88Changed;
  final QuizSettings settings;
  final AppStrings strings;

  (int, int) get _visibleOctaveBounds {
    var minOctave = 4;
    var maxOctave = 4;
    var found = false;
    for (var octave = 0; octave < 8; octave++) {
      if ((activeOctaveMask & (1 << octave)) != 0) {
        if (!found) {
          minOctave = octave;
          found = true;
        }
        maxOctave = octave;
      }
    }
    return (minOctave, maxOctave);
  }

  String? _labelForKey({
    required int midi,
    required Pitch pitch,
    required bool isBlack,
    required double whiteWidth,
    required double blackWidth,
  }) {
    if (keyLabelMode == PianoKeyLabelMode.none) return null;
    final isAnchor = !isBlack && (midi % 12 == 0 || (fit88 && midi == 21));
    if (keyLabelMode == PianoKeyLabelMode.cOnly) {
      if (!isAnchor || whiteWidth < 14) return null;
      return pitch.displayName(settings.notation);
    }
    if (isBlack) {
      if (blackWidth < 22) return null;
      return settings.notation.labelForLetter(
        pitch.letter,
        accidental: pitch.accidental,
      );
    }
    if (isAnchor) {
      return whiteWidth >= 14 ? pitch.displayName(settings.notation) : null;
    }
    if (whiteWidth < 22) return null;
    return settings.notation.labelForLetter(
      pitch.letter,
      accidental: pitch.accidental,
    );
  }

  Widget _piano(double width, double height) {
    final (minOctave, maxOctave) = _visibleOctaveBounds;
    final first = fit88 ? 21 : firstMidiOfPianoOctave(minOctave);
    final last = fit88 ? 108 : lastMidiOfPianoOctave(maxOctave);
    final (whites, blacks) = _partitionPianoKeys(first, last);
    final whiteWidth = width / whites.length;
    final blackWidth = whiteWidth * 0.61;
    final playedMidi = lastMidiNote?.midiNote;

    Widget buildKey(int midi, {required bool black}) {
      final pitch = pitchFromMidiNumberInKey(midi, settings.keySignature)!;
      final label = _labelForKey(
        midi: midi,
        pitch: pitch,
        isBlack: black,
        whiteWidth: whiteWidth,
        blackWidth: blackWidth,
      );
      final inActiveOctave = pianoOctavesContain(activeOctaveMask, midi);
      final perKeyColor = highlightedMidiColors[midi];
      final isHighlighted = settings.exerciseMode.isChordMode
          ? perKeyColor != null
          : playedMidi == midi;
      return _StudioPianoKey(
        key: ValueKey('piano-key-$midi'),
        pitch: pitch,
        notation: settings.notation,
        labelText: label,
        isBlack: black,
        isMiddleC: midi == 60,
        highlighted: isHighlighted,
        available: inActiveOctave,
        highlightColor: perKeyColor ?? highlightColor,
        onTap: onKeyTap != null ? () => onKeyTap!(midi) : null,
      );
    }

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(7)),
        child: ColoredBox(
          color: AppPalette.keybed,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final midi in whites)
                    Expanded(child: buildKey(midi, black: false)),
                ],
              ),
              for (final (midi, whitesBefore) in blacks)
                Positioned(
                  left: whitesBefore * whiteWidth - blackWidth / 2,
                  top: 0,
                  width: blackWidth,
                  height: height * 0.62,
                  child: buildKey(midi, black: true),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (minOctave, maxOctave) = _visibleOctaveBounds;
    final spanOctaves = (maxOctave - minOctave + 1).clamp(1, 8);
    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = constraints.maxWidth < 550 ? 16.0 : 28.0;
        return Container(
          key: const ValueKey('studio-keyboard'),
          height: height,
          padding: EdgeInsets.fromLTRB(padding, 8, padding, 6),
          decoration: BoxDecoration(
            color: AppPalette.surface,
            border: Border(top: BorderSide(color: AppPalette.border)),
          ),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, keys) {
                    final width = fit88
                        ? keys.maxWidth
                        : min(
                            keys.maxWidth,
                            keys.maxHeight * (1.85 + spanOctaves * 1.15),
                          );
                    return Center(child: _piano(width, keys.maxHeight));
                  },
                ),
              ),
              const SizedBox(height: 7),
              SizedBox(
                height: 32,
                child: Row(
                  children: [
                    for (var octave = 0; octave < 8; octave++) ...[
                      if (octave > 0) const SizedBox(width: 2),
                      Expanded(child: _octaveToggle(octave)),
                    ],
                    const SizedBox(width: 8),
                    _toggle(
                      key: const ValueKey('keyboard-fit'),
                      caption: strings.fit88,
                      label: strings.allKeys,
                      tooltip: fit88
                          ? strings.restoreKeyboardZoom
                          : strings.fitAllKeys,
                      selected: fit88,
                      dimmed: false,
                      onTap: () => onFit88Changed(!fit88),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _octaveToggle(int octave) {
    final bit = 1 << octave;
    final reachable = (availableOctaveMask & bit) != 0;
    final selected = (activeOctaveMask & bit) != 0;
    final nextMask = (activeOctaveMask ^ bit) & availableOctaveMask;
    final start = octave == 0 ? 'A0' : 'C$octave';
    final end = octave == 7 ? 'C8' : 'B$octave';
    final range = '$start–$end';
    return _toggle(
      key: ValueKey('octave-$octave'),
      caption: start,
      label: '${strings.exerciseOctaves}, $range',
      tooltip: range,
      selected: selected,
      dimmed: !reachable,
      onTap: !reachable || nextMask == 0
          ? null
          : () => onSelectedOctaveMaskChanged(nextMask),
    );
  }

  Widget _toggle({
    required Key key,
    required String caption,
    required String label,
    required String tooltip,
    required bool selected,
    required bool dimmed,
    required VoidCallback? onTap,
  }) {
    return Semantics(
      key: key,
      button: true,
      toggled: selected,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Opacity(
        opacity: dimmed ? 0.34 : 1.0,
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: selected
                ? AppPalette.accentSoft.withValues(alpha: 0.55)
                : Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: selected
                          ? AppPalette.accentStrong
                          : AppPalette.border,
                      width: selected ? 2 : 1,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Center(
                    child: Text(
                      caption,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: selected ? AppPalette.ink : AppPalette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MobileKeyboardPanel extends StatelessWidget {
  const MobileKeyboardPanel({
    super.key,
    required this.collapsed,
    required this.midiConnected,
    required this.lastMidiNote,
    this.highlightedMidiColors = const {},
    required this.keyLabelMode,
    required this.highlightColor,
    required this.height,
    required this.onKeyTap,
    required this.settings,
    this.disabled = false,
  });

  final bool collapsed;
  final bool midiConnected;
  final MidiNoteEvent? lastMidiNote;
  final Map<int, Color> highlightedMidiColors;
  final PianoKeyLabelMode keyLabelMode;
  final Color highlightColor;
  final double height;
  final ValueChanged<int>? onKeyTap;
  final QuizSettings settings;
  final bool disabled;

  (int, int) get _midiRange => (60, 71);

  Map<int, Color> _resolvedChordHighlights(int first, int last) {
    if (!midiConnected || highlightedMidiColors.isEmpty) {
      return highlightedMidiColors;
    }
    final lowestHeld = highlightedMidiColors.keys.reduce(min);
    final shift = first + midiPitchClass(lowestHeld) - lowestHeld;
    final mapped = <int, Color>{};
    for (final entry in highlightedMidiColors.entries) {
      var target = entry.key + shift;
      while (target > last && target - 12 >= first) {
        target -= 12;
      }
      while (target < first && target + 12 <= last) {
        target += 12;
      }
      if (target >= first && target <= last) {
        mapped[target] = entry.value;
      }
    }
    return mapped;
  }

  String? _labelForKey({
    required int midi,
    required Pitch pitch,
    required bool isBlack,
    required double whiteWidth,
    required double blackWidth,
  }) {
    if (keyLabelMode == PianoKeyLabelMode.none) return null;
    final isC = !isBlack && midi % 12 == 0;
    if (keyLabelMode == PianoKeyLabelMode.cOnly) {
      if (!isC || whiteWidth < 16) return null;
      return settings.notation.labelForLetter(
        pitch.letter,
        accidental: pitch.accidental,
      );
    }
    if (isBlack) {
      if (blackWidth < 20) return null;
      return settings.notation.labelForLetter(
        pitch.letter,
        accidental: pitch.accidental,
      );
    }
    if (whiteWidth < 18) return null;
    return settings.notation.labelForLetter(
      pitch.letter,
      accidental: pitch.accidental,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: collapsed
          ? const SizedBox.shrink()
          : Opacity(
              opacity: disabled ? 0.42 : 1.0,
              child: Padding(
                key: const ValueKey('mobile-keyboard'),
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Container(
                  height: height,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppPalette.keybed,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final (first, last) = _midiRange;
                      final (whites, blacks) = _partitionPianoKeys(first, last);
                      final width = constraints.maxWidth;
                      final keysHeight = constraints.maxHeight;
                      final whiteWidth = width / whites.length;
                      final blackWidth = whiteWidth * 0.61;
                      final playedMidi = lastMidiNote?.midiNote;
                      final isChordMode = settings.exerciseMode.isChordMode;
                      final chordColors = isChordMode
                          ? _resolvedChordHighlights(first, last)
                          : const <int, Color>{};

                      Widget buildKey(int midi, {required bool black}) {
                        final pitch = pitchFromMidiNumberInKey(
                          midi,
                          settings.keySignature,
                        )!;
                        final label = _labelForKey(
                          midi: midi,
                          pitch: pitch,
                          isBlack: black,
                          whiteWidth: whiteWidth,
                          blackWidth: blackWidth,
                        );
                        final perKeyColor = chordColors[midi];
                        final isHighlighted =
                            !disabled &&
                            (isChordMode
                                ? perKeyColor != null
                                : (playedMidi != null &&
                                      midiPitchClass(playedMidi) == midi % 12));
                        return _StudioPianoKey(
                          key: ValueKey('piano-key-$midi'),
                          pitch: pitch,
                          notation: settings.notation,
                          labelText: label,
                          isBlack: black,
                          isMiddleC: isChordMode && midi == 60,
                          highlighted: isHighlighted,
                          available: true,
                          highlightColor: perKeyColor ?? highlightColor,
                          triggerOnTouchDown: true,
                          largeLabels: true,
                          onTap: !disabled && onKeyTap != null
                              ? () => onKeyTap!(midi)
                              : null,
                        );
                      }

                      return ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: ColoredBox(
                          color: AppPalette.keybed,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final midi in whites)
                                    Expanded(
                                      child: buildKey(midi, black: false),
                                    ),
                                ],
                              ),
                              for (final (midi, whitesBefore) in blacks)
                                Positioned(
                                  left:
                                      whitesBefore * whiteWidth -
                                      blackWidth / 2,
                                  top: 0,
                                  width: blackWidth,
                                  height: keysHeight * 0.59,
                                  child: buildKey(midi, black: true),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}

class _StudioPianoKey extends StatefulWidget {
  const _StudioPianoKey({
    super.key,
    required this.pitch,
    required this.notation,
    required this.labelText,
    required this.isBlack,
    required this.isMiddleC,
    required this.highlighted,
    required this.available,
    required this.highlightColor,
    required this.onTap,
    this.triggerOnTouchDown = false,
    this.largeLabels = false,
  });

  final Pitch pitch;
  final NotationSystem notation;
  final String? labelText;
  final bool isBlack;
  final bool isMiddleC;
  final bool highlighted;
  final bool available;
  final Color highlightColor;
  final VoidCallback? onTap;
  final bool triggerOnTouchDown;
  final bool largeLabels;

  @override
  State<_StudioPianoKey> createState() => _StudioPianoKeyState();
}

class _StudioPianoKeyState extends State<_StudioPianoKey> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isBlack = widget.isBlack;
    final active = widget.highlighted || _pressed;
    final fill = active
        ? widget.highlightColor
        : _hovered && widget.onTap != null
        ? (isBlack ? AppPalette.blackKeyHover : AppPalette.whiteKeyHover)
        : (isBlack ? AppPalette.blackKey : AppPalette.whiteKey);
    final ink = active
        ? (ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
              ? Colors.white
              : const Color(0xFF18231B))
        : (isBlack ? AppPalette.blackKeyInk : AppPalette.whiteKeyInk);
    final label = widget.labelText;

    return Semantics(
      label: widget.pitch.displayName(widget.notation),
      button: true,
      enabled: widget.onTap != null,
      selected: widget.highlighted,
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: widget.onTap == null
            ? SystemMouseCursors.basic
            : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.triggerOnTouchDown ? null : widget.onTap,
          onTapDown: widget.onTap == null
              ? null
              : (_) {
                  setState(() => _pressed = true);
                  if (widget.triggerOnTouchDown) {
                    widget.onTap?.call();
                  }
                },
          onTapUp: widget.onTap == null
              ? null
              : (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 100),
            opacity: widget.available || widget.highlighted ? 1 : 0.35,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              margin: isBlack
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(1, 0, 1, 3),
              padding: EdgeInsets.fromLTRB(2, 0, 2, isBlack ? 7 : 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    fill,
                    fill,
                    active
                        ? Color.alphaBlend(const Color(0x18000000), fill)
                        : isBlack
                        ? AppPalette.blackKeyBottom
                        : AppPalette.whiteKeyBottom,
                  ],
                  stops: [0, isBlack ? 0.94 : 0.97, isBlack ? 0.94 : 0.97],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(5),
                ),
                border: Border.all(
                  color: isBlack ? const Color(0xFF151716) : Colors.transparent,
                ),
              ),
              child: label == null && !widget.isMiddleC
                  ? null
                  : ExcludeSemantics(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (widget.isMiddleC && !active) ...[
                            Container(
                              key: const ValueKey('middle-c-dot'),
                              width: 5,
                              height: 5,
                              decoration: BoxDecoration(
                                color: AppPalette.accentStrong,
                                shape: BoxShape.circle,
                              ),
                            ),
                            if (label != null) const SizedBox(height: 3),
                          ],
                          if (label != null)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: widget.largeLabels
                                      ? (isBlack ? 11.5 : 13.5)
                                      : (isBlack ? 10 : 11),
                                  fontWeight: widget.largeLabels
                                      ? FontWeight.w500
                                      : FontWeight.w400,
                                  color: ink,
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
    );
  }
}
