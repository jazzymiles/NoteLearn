import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../app_preferences.dart';
import '../controllers/metronome_controller.dart';
import 'app_theme.dart';

String _metronomeAccentLabel(AppStrings strings, int beats) =>
    beats == 0 ? strings.metronomeAccentOff : '$beats/4';

void _handleMetronomeTap(
  MetronomeController metronome,
  ValueChanged<int> onBpmChanged,
) {
  final tapped = metronome.tapTempo();
  if (tapped != null) {
    onBpmChanged(tapped);
  }
}

Color _metronomePulseColor(MetronomeController metronome) {
  final isAccentBeat = metronome.beatsPerBar > 0 && metronome.currentBeat == 0;
  if (isAccentBeat) return AppPalette.accentStrong;
  return metronome.pulseTick.isEven ? AppPalette.ink : AppPalette.muted;
}

class StudioMetronomeButton extends StatelessWidget {
  const StudioMetronomeButton({
    super.key,
    required this.metronome,
    required this.strings,
    required this.onBpmChanged,
    required this.onBeatsPerBarChanged,
    this.compactMobile = false,
  });

  final MetronomeController metronome;
  final AppStrings strings;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<int> onBeatsPerBarChanged;
  final bool compactMobile;

  void _openMobileSheet(BuildContext context) {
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
          child: _MobileMetronomeSheet(
            metronome: metronome,
            strings: strings,
            onBpmChanged: onBpmChanged,
            onBeatsPerBarChanged: onBeatsPerBarChanged,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: metronome,
      builder: (context, _) {
        final running = metronome.isRunning;
        final tooltip = running
            ? '${strings.metronome} · ${strings.metronomeTempo(metronome.bpm)}'
            : strings.metronome;

        if (compactMobile) {
          return Tooltip(
            message: tooltip,
            child: Semantics(
              button: true,
              toggled: running,
              label: tooltip,
              child: Material(
                key: const ValueKey('studio-metronome'),
                color: running ? AppPalette.accentSoft : AppPalette.card,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _openMobileSheet(context),
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(18, 18),
                          painter: _MetronomeGlyphPainter(
                            color: running
                                ? AppPalette.accentStrong
                                : AppPalette.ink,
                            tiltRight: running && metronome.pulseTick.isOdd,
                          ),
                        ),
                        if (running)
                          Positioned(
                            top: 7,
                            right: 7,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 90),
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _metronomePulseColor(metronome),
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

        return MenuAnchor(
          alignmentOffset: const Offset(0, 6),
          style: MenuStyle(
            backgroundColor: WidgetStatePropertyAll(AppPalette.surface),
            surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
            side: WidgetStatePropertyAll(BorderSide(color: AppPalette.border)),
            padding: const WidgetStatePropertyAll(EdgeInsets.zero),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          menuChildren: [
            _MetronomePopoverContent(
              metronome: metronome,
              strings: strings,
              onBpmChanged: onBpmChanged,
              onBeatsPerBarChanged: onBeatsPerBarChanged,
            ),
          ],
          builder: (context, controller, _) {
            void toggleMenu() {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            }

            if (!running) {
              return IconButton(
                key: const ValueKey('studio-metronome'),
                tooltip: tooltip,
                constraints: const BoxConstraints.tightFor(
                  width: 34,
                  height: 34,
                ),
                padding: EdgeInsets.zero,
                onPressed: toggleMenu,
                icon: CustomPaint(
                  size: const Size(17, 17),
                  painter: _MetronomeGlyphPainter(
                    color: AppPalette.ink,
                    tiltRight: false,
                  ),
                ),
              );
            }

            return Tooltip(
              message: tooltip,
              child: Semantics(
                button: true,
                toggled: true,
                label: tooltip,
                child: Material(
                  key: const ValueKey('studio-metronome'),
                  color: AppPalette.accentSoft,
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    onTap: toggleMenu,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      height: 30,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppPalette.accentStrong),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 90),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _metronomePulseColor(metronome),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '♩ ${metronome.bpm}',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppPalette.accentStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _MetronomePopoverContent extends StatelessWidget {
  const _MetronomePopoverContent({
    required this.metronome,
    required this.strings,
    required this.onBpmChanged,
    required this.onBeatsPerBarChanged,
  });

  final MetronomeController metronome;
  final AppStrings strings;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<int> onBeatsPerBarChanged;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: metronome,
      builder: (context, _) {
        final running = metronome.isRunning;
        final bpm = metronome.bpm;
        final beatsPerBar = metronome.beatsPerBar;
        final dotCount = beatsPerBar > 0 ? beatsPerBar : 1;

        return SizedBox(
          key: const ValueKey('metronome-popover'),
          width: 256,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CustomPaint(
                      size: const Size(16, 16),
                      painter: _MetronomeGlyphPainter(
                        color: running
                            ? AppPalette.accentStrong
                            : AppPalette.muted,
                        tiltRight: running && metronome.pulseTick.isOdd,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        strings.metronome,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.ink,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < dotCount; i++) ...[
                          if (i > 0) const SizedBox(width: 4),
                          Container(
                            width: 6.5,
                            height: 6.5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: running && metronome.currentBeat == i
                                  ? (i == 0 && beatsPerBar > 0
                                        ? AppPalette.accentStrong
                                        : AppPalette.ink)
                                  : AppPalette.border,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      key: const ValueKey('metronome-toggle'),
                      tooltip: running
                          ? strings.stopMetronome
                          : strings.startMetronome,
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        backgroundColor: running
                            ? AppPalette.accentStrong
                            : AppPalette.background,
                        foregroundColor: running
                            ? AppPalette.surface
                            : AppPalette.ink,
                        side: BorderSide(
                          color: running
                              ? AppPalette.accentStrong
                              : AppPalette.border,
                        ),
                      ),
                      onPressed: metronome.toggle,
                      icon: Icon(
                        running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                        size: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StepButton(
                      buttonKey: const ValueKey('metronome-bpm-dec'),
                      icon: Icons.remove_rounded,
                      onPressed: bpm > AppPreferences.minMetronomeBpm
                          ? () => onBpmChanged(bpm - 1)
                          : null,
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          strings.metronomeTempo(bpm),
                          key: const ValueKey('metronome-bpm-label'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.4,
                            color: AppPalette.ink,
                          ),
                        ),
                      ),
                    ),
                    _StepButton(
                      buttonKey: const ValueKey('metronome-bpm-inc'),
                      icon: Icons.add_rounded,
                      onPressed: bpm < AppPreferences.maxMetronomeBpm
                          ? () => onBpmChanged(bpm + 1)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const ValueKey('metronome-tap'),
                      onPressed: () =>
                          _handleMetronomeTap(metronome, onBpmChanged),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        side: BorderSide(color: AppPalette.border),
                        foregroundColor: AppPalette.ink,
                        backgroundColor: AppPalette.background,
                      ),
                      child: Text(
                        strings.tapTempo,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                    activeTrackColor: AppPalette.accentStrong,
                    inactiveTrackColor: AppPalette.border,
                    thumbColor: AppPalette.accentStrong,
                  ),
                  child: Slider(
                    key: const ValueKey('metronome-slider'),
                    min: AppPreferences.minMetronomeBpm.toDouble(),
                    max: AppPreferences.maxMetronomeBpm.toDouble(),
                    value: bpm.toDouble(),
                    onChanged: (value) => onBpmChanged(value.round()),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.metronomeAccent,
                  style: TextStyle(fontSize: 11, color: AppPalette.muted),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (
                      var i = 0;
                      i < AppPreferences.supportedBeatsPerBar.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(width: 5),
                      Expanded(
                        child: _AccentChip(
                          chipKey: ValueKey(
                            'metronome-accent-${AppPreferences.supportedBeatsPerBar[i]}',
                          ),
                          label: _metronomeAccentLabel(
                            strings,
                            AppPreferences.supportedBeatsPerBar[i],
                          ),
                          selected:
                              beatsPerBar ==
                              AppPreferences.supportedBeatsPerBar[i],
                          onTap: () => onBeatsPerBarChanged(
                            AppPreferences.supportedBeatsPerBar[i],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.buttonKey,
    required this.icon,
    required this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 30,
      height: 30,
      child: OutlinedButton(
        key: buttonKey,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: AppPalette.border),
          backgroundColor: AppPalette.background,
          foregroundColor: AppPalette.ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
        child: Icon(icon, size: 15),
      ),
    );
  }
}

class _AccentChip extends StatelessWidget {
  const _AccentChip({
    required this.chipKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key chipKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppPalette.accentSoft : AppPalette.background,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        key: chipKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? AppPalette.accentStrong : AppPalette.border,
            ),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? AppPalette.accentStrong : AppPalette.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _MetronomeGlyphPainter extends CustomPainter {
  const _MetronomeGlyphPainter({required this.color, required this.tiltRight});

  final Color color;
  final bool tiltRight;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final body = Path()
      ..moveTo(w * 0.20, h * 0.88)
      ..lineTo(w * 0.37, h * 0.14)
      ..lineTo(w * 0.63, h * 0.14)
      ..lineTo(w * 0.80, h * 0.88)
      ..close();
    canvas.drawPath(body, stroke);

    canvas.drawLine(
      Offset(w * 0.26, h * 0.66),
      Offset(w * 0.74, h * 0.66),
      stroke,
    );

    final tipX = tiltRight ? w * 0.72 : w * 0.28;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.72),
      Offset(tipX, h * 0.24),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MetronomeGlyphPainter oldDelegate) =>
      color != oldDelegate.color || tiltRight != oldDelegate.tiltRight;
}

class _MobileMetronomeSheet extends StatelessWidget {
  const _MobileMetronomeSheet({
    required this.metronome,
    required this.strings,
    required this.onBpmChanged,
    required this.onBeatsPerBarChanged,
  });

  final MetronomeController metronome;
  final AppStrings strings;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<int> onBeatsPerBarChanged;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: metronome,
      builder: (context, _) {
        final running = metronome.isRunning;
        final bpm = metronome.bpm;
        final beatsPerBar = metronome.beatsPerBar;

        return Padding(
          key: const ValueKey('metronome-popover'),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppPalette.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.metronome,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppPalette.ink,
                      ),
                    ),
                  ),
                  Material(
                    color: AppPalette.paperControl,
                    shape: const CircleBorder(),
                    child: InkWell(
                      key: const ValueKey('metronome-tap'),
                      customBorder: const CircleBorder(),
                      onTap: () => _handleMetronomeTap(metronome, onBpmChanged),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Text(
                          strings.tapTempo,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppPalette.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    constraints: const BoxConstraints.tightFor(
                      width: 36,
                      height: 36,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: AppPalette.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MobileStepButton(
                    buttonKey: const ValueKey('metronome-bpm-dec'),
                    icon: Icons.remove_rounded,
                    onPressed: bpm > AppPreferences.minMetronomeBpm
                        ? () => onBpmChanged(bpm - 1)
                        : null,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$bpm',
                        key: const ValueKey('metronome-bpm-label'),
                        style: TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                          color: AppPalette.ink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'BPM',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppPalette.muted,
                        ),
                      ),
                    ],
                  ),
                  _MobileStepButton(
                    buttonKey: const ValueKey('metronome-bpm-inc'),
                    icon: Icons.add_rounded,
                    onPressed: bpm < AppPreferences.maxMetronomeBpm
                        ? () => onBpmChanged(bpm + 1)
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 8,
                  ),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                  activeTrackColor: AppPalette.accentStrong,
                  inactiveTrackColor: AppPalette.border,
                  thumbColor: AppPalette.accentStrong,
                ),
                child: Slider(
                  key: const ValueKey('metronome-slider'),
                  min: AppPreferences.minMetronomeBpm.toDouble(),
                  max: AppPreferences.maxMetronomeBpm.toDouble(),
                  value: bpm.toDouble(),
                  onChanged: (value) => onBpmChanged(value.round()),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (
                    var i = 0;
                    i < AppPreferences.supportedBeatsPerBar.length;
                    i++
                  ) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Material(
                        color:
                            beatsPerBar ==
                                AppPreferences.supportedBeatsPerBar[i]
                            ? AppPalette.ink
                            : AppPalette.paperControl,
                        borderRadius: BorderRadius.circular(13),
                        child: InkWell(
                          key: ValueKey(
                            'metronome-accent-${AppPreferences.supportedBeatsPerBar[i]}',
                          ),
                          borderRadius: BorderRadius.circular(13),
                          onTap: () => onBeatsPerBarChanged(
                            AppPreferences.supportedBeatsPerBar[i],
                          ),
                          child: Container(
                            height: 42,
                            alignment: Alignment.center,
                            child: Text(
                              _metronomeAccentLabel(
                                strings,
                                AppPreferences.supportedBeatsPerBar[i],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    beatsPerBar ==
                                        AppPreferences.supportedBeatsPerBar[i]
                                    ? AppPalette.background
                                    : AppPalette.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: FilledButton(
                  key: const ValueKey('metronome-toggle'),
                  onPressed: metronome.toggle,
                  style: FilledButton.styleFrom(
                    backgroundColor: running
                        ? AppPalette.warning
                        : AppPalette.ink,
                    foregroundColor: running
                        ? Colors.white
                        : AppPalette.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    running ? strings.stopMetronome : strings.startMetronome,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MobileStepButton extends StatelessWidget {
  const _MobileStepButton({
    required this.buttonKey,
    required this.icon,
    required this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.paperControl,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        key: buttonKey,
        borderRadius: BorderRadius.circular(15),
        onTap: onPressed,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(
            icon,
            size: 20,
            color: onPressed == null ? AppPalette.muted : AppPalette.ink,
          ),
        ),
      ),
    );
  }
}
