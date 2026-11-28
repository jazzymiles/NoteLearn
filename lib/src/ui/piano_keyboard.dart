part of '../../main.dart';

class _StudioKeyboardPanel extends StatefulWidget {
  const _StudioKeyboardPanel({
    required this.lastMidiNote,
    required this.keyboardProfile,
    required this.keyLabelMode,
    required this.onKeyLabelModeChanged,
    required this.highlightColor,
    required this.height,
    required this.onKeyTap,
    required this.currentNote,
    required this.settings,
    required this.strings,
    required this.selectedSource,
  });

  final MidiNoteEvent? lastMidiNote;
  final KeyboardProfile keyboardProfile;
  final PianoKeyLabelMode keyLabelMode;
  final ValueChanged<PianoKeyLabelMode> onKeyLabelModeChanged;
  final Color highlightColor;
  final double height;
  final ValueChanged<int>? onKeyTap;
  final QuizNote? currentNote;
  final QuizSettings settings;
  final AppStrings strings;
  final MidiSourceInfo? selectedSource;

  @override
  State<_StudioKeyboardPanel> createState() => _StudioKeyboardPanelState();
}

class _StudioKeyboardPanelState extends State<_StudioKeyboardPanel> {
  static const _blackPitchClasses = {1, 3, 6, 8, 10};
  int _startOctave = 4;
  int _octaveCount = 2;
  int? _focusMidi;
  bool _fitAll = false;

  int get _firstMidi =>
      _fitAll || _startOctave == 0 ? 21 : (_startOctave + 1) * 12;
  int get _lastMidi => _fitAll
      ? 108
      : min(
          108,
          _startOctave == 0
              ? (_octaveCount + 1) * 12
              : _firstMidi + _octaveCount * 12,
        );

  @override
  void initState() {
    super.initState();
    _focusMidi = widget.selectedSource == null
        ? widget.currentNote?.pitch.midiNumber
        : widget.lastMidiNote?.midiNote ?? widget.currentNote?.pitch.midiNumber;
    final midi = _focusMidi;
    if (midi != null) {
      _startOctave = ((midi ~/ 12) - 1).clamp(0, 7);
    }
  }

  @override
  void didUpdateWidget(covariant _StudioKeyboardPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentNote != widget.currentNote) {
      _focusMidi = widget.currentNote?.pitch.midiNumber;
      _revealFocusedNote();
    }
    // The monitor follows the actual played octave, even in any-octave mode.
    if (widget.selectedSource != null &&
        oldWidget.lastMidiNote != widget.lastMidiNote &&
        widget.lastMidiNote != null) {
      _focusMidi = widget.lastMidiNote!.midiNote;
      _revealFocusedNote();
    }
  }

  void _revealFocusedNote() {
    // Keep the previous zoomed viewport while the whole instrument is fitted.
    if (_fitAll) return;
    final midi = _focusMidi;
    if (midi != null && (midi < _firstMidi || midi > _lastMidi)) {
      _startOctave = ((midi ~/ 12) - 1).clamp(0, 7);
    }
  }

  void _selectOctave(int octave) {
    setState(() {
      _fitAll = false;
      _startOctave = octave.clamp(0, 7);
      _focusMidi = null;
    });
  }

  bool _isAvailable(int midi) {
    final profile = widget.keyboardProfile;
    return !profile.hasCalibratedRange ||
        (midi >= profile.minMidiNote! && midi <= profile.maxMidiNote!);
  }

  bool _shouldShowKeyLabel({
    required int midi,
    required bool isBlack,
    required double whiteWidth,
    required double blackWidth,
  }) {
    final allowedByMode = switch (widget.keyLabelMode) {
      PianoKeyLabelMode.all => true,
      PianoKeyLabelMode.cOnly => !isBlack && midi % 12 == 0,
      PianoKeyLabelMode.none => false,
    };
    if (!allowedByMode) return false;
    if (!_fitAll) return true;
    return isBlack
        ? blackWidth >= 24
        : (whiteWidth >= 16 && (midi % 12 == 0 || midi == 21));
  }

  static int _octaveKeyCount(int octave) =>
      octave == 0 ? 3 : (octave == 7 ? 13 : 12);

  Pitch _pitchForKey(int midi) =>
      pitchFromMidiNumberInKey(midi, widget.settings.keySignature)!;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = ((widget.height - 192) / 60).clamp(0.0, 1.0);
        final horizontalPadding = constraints.maxWidth < 550 ? 16.0 : 28.0;
        final keyboardWidth = max(
          0.0,
          constraints.maxWidth - horizontalPadding * 2,
        );
        final octaveCount = keyboardWidth < 410
            ? 1
            : keyboardWidth < 920
            ? 2
            : 3;
        if (octaveCount != _octaveCount) {
          _octaveCount = octaveCount;
          _revealFocusedNote();
        }
        final firstMidi = _firstMidi;
        final lastMidi = _lastMidi;
        final keys = [
          for (var midi = firstMidi; midi <= lastMidi; midi++) midi,
        ];
        final whiteKeys = keys
            .where((midi) => !_blackPitchClasses.contains(midi % 12))
            .toList();
        final blackKeys = keys.where(
          (midi) => _blackPitchClasses.contains(midi % 12),
        );
        final canPlay =
            widget.selectedSource == null && widget.onKeyTap != null;
        final strings = widget.strings;
        final rangeLabel =
            '${pitchFromMidiNumber(firstMidi)!.displayName(NotationSystem.english)}'
            '–${pitchFromMidiNumber(lastMidi)!.displayName(NotationSystem.english)}';

        return Container(
          key: const ValueKey('studio-keyboard'),
          height: widget.height,
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            6 + spacing * 4,
            horizontalPadding,
            6 + spacing * 2,
          ),
          decoration: BoxDecoration(
            color: AppPalette.surface,
            border: Border(top: BorderSide(color: AppPalette.border)),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 30 + spacing * 4,
                child: Row(
                  children: [
                    Icon(Icons.piano_outlined, size: 18, color: AppPalette.ink),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.selectedSource?.name ?? strings.onScreenKeyboard,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppPalette.ink,
                        ),
                      ),
                    ),
                    if (keyboardWidth >= 660) ...[
                      const SizedBox(width: 8),
                      _StudioKeyLabelSelector(
                        mode: widget.keyLabelMode,
                        strings: strings,
                        onChanged: widget.onKeyLabelModeChanged,
                      ),
                    ],
                    const SizedBox(width: 8),
                    Tooltip(
                      message: _fitAll
                          ? strings.restoreKeyboardZoom
                          : strings.fitAllKeys,
                      child: Semantics(
                        button: true,
                        toggled: _fitAll,
                        label: strings.allKeys,
                        child: TextButton(
                          key: const ValueKey('keyboard-fit'),
                          onPressed: () => setState(() => _fitAll = !_fitAll),
                          style: TextButton.styleFrom(
                            backgroundColor: _fitAll
                                ? AppPalette.accentSoft
                                : null,
                            foregroundColor: _fitAll
                                ? AppPalette.accentStrong
                                : AppPalette.muted,
                            minimumSize: const Size(32, 28),
                            padding: EdgeInsets.symmetric(
                              horizontal: keyboardWidth < 400 ? 7 : 10,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _fitAll
                                    ? Icons.zoom_in_rounded
                                    : Icons.fit_screen_rounded,
                                size: 16,
                              ),
                              if (keyboardWidth >= 400) ...[
                                const SizedBox(width: 5),
                                Text(
                                  strings.fit88,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      key: const ValueKey('octave-previous'),
                      tooltip: strings.previousOctave,
                      onPressed: _fitAll || _startOctave == 0
                          ? null
                          : () => _selectOctave(_startOctave - 1),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 30,
                        height: 32,
                      ),
                      icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    ),
                    SizedBox(
                      width: 63,
                      child: Text(
                        rangeLabel,
                        key: const ValueKey('keyboard-visible-range'),
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11, color: AppPalette.muted),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('octave-next'),
                      tooltip: strings.nextOctave,
                      onPressed: _fitAll || _startOctave == 7
                          ? null
                          : () => _selectOctave(_startOctave + 1),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 30,
                        height: 32,
                      ),
                      icon: const Icon(Icons.chevron_right_rounded, size: 20),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 4 + spacing * 3),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, keyboardConstraints) {
                    final whiteWidth =
                        keyboardConstraints.maxWidth / whiteKeys.length;
                    final blackWidth = whiteWidth * 0.61;
                    return ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(7),
                      ),
                      child: ColoredBox(
                        color: AppPalette.keybed,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final midi in whiteKeys)
                                  Expanded(
                                    child: _StudioPianoKey(
                                      key: ValueKey('piano-key-$midi'),
                                      pitch: _pitchForKey(midi),
                                      notation: widget.settings.notation,
                                      isBlack: false,
                                      isMiddleC: midi == 60,
                                      showLabel: _shouldShowKeyLabel(
                                        midi: midi,
                                        isBlack: false,
                                        whiteWidth: whiteWidth,
                                        blackWidth: blackWidth,
                                      ),
                                      highlighted:
                                          widget.lastMidiNote?.midiNote == midi,
                                      available: _isAvailable(midi),
                                      highlightColor: widget.highlightColor,
                                      onTap: canPlay
                                          ? () => widget.onKeyTap!(midi)
                                          : null,
                                    ),
                                  ),
                              ],
                            ),
                            for (final midi in blackKeys)
                              Positioned(
                                left:
                                    whiteKeys
                                            .where((white) => white < midi)
                                            .length *
                                        whiteWidth -
                                    blackWidth / 2,
                                top: 0,
                                width: blackWidth,
                                height: keyboardConstraints.maxHeight * 0.62,
                                child: _StudioPianoKey(
                                  key: ValueKey('piano-key-$midi'),
                                  pitch: _pitchForKey(midi),
                                  notation: widget.settings.notation,
                                  isBlack: true,
                                  isMiddleC: false,
                                  showLabel: _shouldShowKeyLabel(
                                    midi: midi,
                                    isBlack: true,
                                    whiteWidth: whiteWidth,
                                    blackWidth: blackWidth,
                                  ),
                                  highlighted:
                                      widget.lastMidiNote?.midiNote == midi,
                                  available: _isAvailable(midi),
                                  highlightColor: widget.highlightColor,
                                  onTap: canPlay
                                      ? () => widget.onKeyTap!(midi)
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 5 + spacing * 2),
              SizedBox(
                height: 24 + spacing * 4,
                child: Row(
                  children: [
                    for (var octave = 0; octave <= 7; octave++) ...[
                      if (octave > 0) const SizedBox(width: 2),
                      Expanded(
                        flex: _octaveKeyCount(octave),
                        child: _StudioOctaveMinimapTab(
                          key: ValueKey('octave-$octave'),
                          octave: octave,
                          label: octave == 0 ? 'A0' : 'C$octave',
                          tooltip: strings.showOctave(octave),
                          selected: !_fitAll && octave == _startOctave,
                          visible:
                              _fitAll ||
                              (octave >= _startOctave &&
                                  octave < _startOctave + _octaveCount),
                          keyboardProfile: widget.keyboardProfile,
                          playedMidiNote: widget.lastMidiNote?.midiNote,
                          onTap: () => _selectOctave(octave),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 2 + spacing * 2),
              Row(
                children: [
                  Text(
                    strings.fullKeyboardRange,
                    style: TextStyle(fontSize: 10, color: AppPalette.muted),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.selectedSource == null
                          ? strings.mouseOrTouch
                          : widget.lastMidiNote?.pitch == null
                          ? strings.midiInputFallback
                          : 'MIDI · ${_pitchForKey(widget.lastMidiNote!.midiNote).displayName(widget.settings.notation)}',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: AppPalette.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StudioKeyLabelSelector extends StatelessWidget {
  const _StudioKeyLabelSelector({
    required this.mode,
    required this.strings,
    required this.onChanged,
  });

  final PianoKeyLabelMode mode;
  final AppStrings strings;
  final ValueChanged<PianoKeyLabelMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppPalette.background,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: AppPalette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in PianoKeyLabelMode.values)
            Semantics(
              button: true,
              selected: mode == item,
              child: Material(
                color: mode == item ? AppPalette.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
                child: InkWell(
                  key: ValueKey('key-labels-${item.name}'),
                  borderRadius: BorderRadius.circular(5),
                  onTap: () => onChanged(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      strings.keyLabelModeLabel(item),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: mode == item
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: mode == item
                            ? AppPalette.accentStrong
                            : AppPalette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StudioOctaveMinimapTab extends StatelessWidget {
  const _StudioOctaveMinimapTab({
    super.key,
    required this.octave,
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.visible,
    required this.keyboardProfile,
    required this.playedMidiNote,
    required this.onTap,
  });

  final int octave;
  final String label;
  final String tooltip;
  final bool selected;
  final bool visible;
  final KeyboardProfile keyboardProfile;
  final int? playedMidiNote;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final firstMidi = octave == 0 ? 21 : (octave + 1) * 12;
    final lastMidi = octave == 0 ? 23 : (octave == 7 ? 108 : firstMidi + 11);
    return Semantics(
      button: true,
      selected: selected,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: visible ? AppPalette.accentSoft : AppPalette.background,
          borderRadius: BorderRadius.circular(4),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: visible ? AppPalette.accentStrong : AppPalette.border,
                  width: selected ? 1.5 : 1.0,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _MinimapOctavePainter(
                      firstMidi: firstMidi,
                      lastMidi: lastMidi,
                      visible: visible,
                      keyboardProfile: keyboardProfile,
                      playedMidiNote: playedMidiNote,
                      whiteColor: AppPalette.whiteKey,
                      blackColor: AppPalette.blackKey,
                      accentColor: AppPalette.accentStrong,
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 3, bottom: 1),
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: visible
                              ? AppPalette.whiteKeyInk
                              : AppPalette.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MinimapOctavePainter extends CustomPainter {
  const _MinimapOctavePainter({
    required this.firstMidi,
    required this.lastMidi,
    required this.visible,
    required this.keyboardProfile,
    required this.playedMidiNote,
    required this.whiteColor,
    required this.blackColor,
    required this.accentColor,
  });

  final int firstMidi;
  final int lastMidi;
  final bool visible;
  final KeyboardProfile keyboardProfile;
  final int? playedMidiNote;
  final Color whiteColor;
  final Color blackColor;
  final Color accentColor;

  static const _blackClasses = {1, 3, 6, 8, 10};

  bool _inRange(int midi) =>
      !keyboardProfile.hasCalibratedRange ||
      (midi >= keyboardProfile.minMidiNote! &&
          midi <= keyboardProfile.maxMidiNote!);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final whites = [
      for (var m = firstMidi; m <= lastMidi; m++)
        if (!_blackClasses.contains(m % 12)) m,
    ];
    if (whites.isEmpty) return;
    final whiteWidth = size.width / whites.length;

    for (var i = 0; i < whites.length; i++) {
      final midi = whites[i];
      final active = playedMidiNote == midi;
      final available = _inRange(midi);
      final alpha = active ? 0.95 : (visible ? 0.85 : 0.42) * (available ? 1 : 0.35);
      canvas.drawRect(
        Rect.fromLTWH(
          i * whiteWidth + 0.4,
          0,
          max(0.5, whiteWidth - 0.8),
          size.height,
        ),
        Paint()
          ..color = (active ? accentColor : whiteColor).withValues(
            alpha: alpha,
          ),
      );
    }

    final blackWidth = whiteWidth * 0.62;
    final blackHeight = size.height * 0.56;
    for (var m = firstMidi; m <= lastMidi; m++) {
      if (!_blackClasses.contains(m % 12)) continue;
      final before = whites.where((w) => w < m).length;
      final active = playedMidiNote == m;
      final available = _inRange(m);
      final alpha = active ? 0.95 : (visible ? 0.9 : 0.55) * (available ? 1 : 0.35);
      canvas.drawRect(
        Rect.fromLTWH(
          before * whiteWidth - blackWidth / 2,
          0,
          blackWidth,
          blackHeight,
        ),
        Paint()
          ..color = (active ? accentColor : blackColor).withValues(
            alpha: alpha,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MinimapOctavePainter oldDelegate) {
    return firstMidi != oldDelegate.firstMidi ||
        lastMidi != oldDelegate.lastMidi ||
        visible != oldDelegate.visible ||
        keyboardProfile != oldDelegate.keyboardProfile ||
        playedMidiNote != oldDelegate.playedMidiNote ||
        whiteColor != oldDelegate.whiteColor ||
        blackColor != oldDelegate.blackColor ||
        accentColor != oldDelegate.accentColor;
  }
}

class _StudioPianoKey extends StatefulWidget {
  const _StudioPianoKey({
    super.key,
    required this.pitch,
    required this.notation,
    required this.isBlack,
    required this.isMiddleC,
    required this.highlighted,
    required this.available,
    required this.highlightColor,
    required this.onTap,
    this.showLabel = true,
  });

  final Pitch pitch;
  final NotationSystem notation;
  final bool isBlack;
  final bool isMiddleC;
  final bool highlighted;
  final bool available;
  final Color highlightColor;
  final VoidCallback? onTap;
  final bool showLabel;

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
    final label = widget.notation.labelForLetter(
      widget.pitch.letter,
      accidental: widget.pitch.accidental,
    );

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
          onTap: widget.onTap,
          onTapDown: widget.onTap == null
              ? null
              : (_) => setState(() => _pressed = true),
          onTapUp: widget.onTap == null
              ? null
              : (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 100),
            opacity: widget.available || widget.highlighted ? 1 : 0.3,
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
              child: !widget.showLabel && !widget.isMiddleC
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
                            if (widget.showLabel) const SizedBox(height: 3),
                          ],
                          if (widget.showLabel) ...[
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: isBlack ? 10 : 11,
                                  color: ink,
                                ),
                              ),
                            ),
                            if (!isBlack) ...[
                              const SizedBox(height: 1.5),
                              Text(
                                '${widget.pitch.octave}',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: ink.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ],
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
