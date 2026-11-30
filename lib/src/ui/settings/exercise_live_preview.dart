import 'dart:math';

import 'package:flutter/material.dart';

import '../../../l10n/generated/app_strings.dart';
import '../../app_strings.dart';
import '../../music_theory.dart';
import '../../staff_painter.dart';
import '../app_theme.dart';
import 'settings_widgets.dart';

class ExerciseLivePreviewCard extends StatelessWidget {
  const ExerciseLivePreviewCard({
    super.key,
    required this.settings,
    required this.strings,
    required this.previewClef,
    required this.previewKey,
    required this.previewQuality,
    required this.previewInversion,
    required this.availableWidth,
    required this.stretchHeight,
  });

  final QuizSettings settings;
  final AppStrings strings;
  final ClefType previewClef;
  final int previewKey;
  final ChordQuality previewQuality;
  final ChordInversion previewInversion;
  final double availableWidth;
  final bool stretchHeight;

  String _keySigns(int fifths) => fifths == 0
      ? strings.noAccidentals
      : '${fifths.abs()}${fifths > 0 ? '♯' : '♭'}';

  @override
  Widget build(BuildContext context) {
    final fifths = previewKey;
    final innerWidth = max(80.0, availableWidth - 36);

    final CustomPaint staffPaint;
    final Set<int> highlightedPitchClasses;
    final String notesLineText;
    final String primaryTitle;
    final String secondarySubtitle;

    if (settings.exerciseMode.isChordMode) {
      final chord = previewQuizChord(
        clef: previewClef,
        keySignature: fifths,
        settings: settings,
        preferredQuality: previewQuality,
        preferredInversion: previewInversion,
      );
      final includeSlash =
          settings.exerciseMode != ExerciseMode.chordsSymbol ||
          settings.chordVoicingMode == ChordVoicingMode.slashBass;
      staffPaint = CustomPaint(
        painter: StaffPainter(
          clef: previewClef,
          keySignature: fifths,
          note: null,
          chord: chord,
          lineColor: AppPalette.ink,
          noteColor: AppPalette.ink,
          accentColor: AppPalette.accentStrong,
        ),
      );
      highlightedPitchClasses =
          chord?.pitchClasses ?? scalePitchClassesForKeySignature(fifths);
      notesLineText = chord == null
          ? '${strings.relativeMinorName(fifths)} · ${_keySigns(fifths)}'
          : chord.notesSummary(settings.notation);
      primaryTitle = chord == null
          ? strings.keyName(fifths)
          : '${chord.symbol(settings.notation, includeSlashBass: includeSlash)} · '
                '${strings.chordDescription(chord, settings.notation, includeInversion: includeSlash)}';
      secondarySubtitle = '${strings.keyName(fifths)} · ${_keySigns(fifths)}';
    } else {
      final tonicIndex = tonicLetterForKeySignature(fifths).index;
      notesLineText = [
        for (var i = 0; i < 7; i++)
          settings.notation.labelForLetter(
            NoteLetter.values[(tonicIndex + i) % 7],
            accidental: accidentalForLetter(
              fifths,
              NoteLetter.values[(tonicIndex + i) % 7],
            ),
          ),
      ].join('  ');
      final previewDiatonic = previewClef.bottomLineDiatonic + 4;
      final previewLetter = diatonicLetterFromIndex(previewDiatonic);
      final keyAccidental = accidentalForLetter(fifths, previewLetter);
      final previewAccidental = settings.includeAccidentals
          ? (keyAccidental != 0
                ? 0
                : (previewLetter == NoteLetter.b ||
                          previewLetter == NoteLetter.e)
                ? -1
                : 1)
          : keyAccidental;
      final previewNote = QuizNote(
        pitch: pitchFromDiatonicIndex(
          previewDiatonic,
          accidental: previewAccidental,
        ),
        staffPosition: 4,
        clef: previewClef,
        keySignature: fifths,
      );
      staffPaint = CustomPaint(
        painter: StaffPainter(
          clef: previewClef,
          keySignature: fifths,
          note: previewNote,
          lineColor: AppPalette.ink,
          noteColor: AppPalette.ink,
          accentColor: AppPalette.accentStrong,
        ),
      );
      highlightedPitchClasses = scalePitchClassesForKeySignature(fifths);
      primaryTitle = strings.keyName(fifths);
      secondarySubtitle =
          '${strings.relativeMinorName(fifths)} · ${_keySigns(fifths)}';
    }

    return Container(
      key: const ValueKey('key-scale-preview'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppPalette.sidebar,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 14,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                strings.livePreview,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppPalette.muted,
                  fontSize: 10,
                  height: 1.2,
                  letterSpacing: 1.3,
                ),
              ),
            ),
          ),
          if (stretchHeight)
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 132),
                child: staffPaint,
              ),
            )
          else
            SizedBox(height: 156, child: staffPaint),
          SizedBox(
            height: 64,
            child: MiniOctaveKeyboard(
              width: innerWidth,
              highlightedPitchClasses: highlightedPitchClasses,
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            height: 18,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  notesLineText,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppPalette.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: AppPalette.border, height: 1),
          const SizedBox(height: 12),
          SizedBox(
            height: 19,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                primaryTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppPalette.ink,
                  fontSize: 13,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          SizedBox(
            height: 16,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                secondarySubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppPalette.muted,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
