import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals, setEquals;
import 'package:flutter/material.dart';

import 'music_glyphs.dart';
import 'music_theory.dart';

class StaffPainter extends CustomPainter {
  const StaffPainter({
    required this.clef,
    required this.keySignature,
    required this.note,
    this.chord,
    this.hideTargetChord = false,
    this.targetChordIsHint = false,
    this.matchedTargetMidis = const {},
    this.playedPitches = const [],
    this.errorPitches = const [],
    this.secondaryPitch,
    this.secondaryNoteColor,
    this.secondaryIsError = false,
    this.lowExtreme = false,
    this.highExtreme = false,
    required this.lineColor,
    required this.noteColor,
    required this.accentColor,
    this.confirmedColor,
    this.errorColor,
  });

  final ClefType clef;
  final int keySignature;
  final QuizNote? note;
  final QuizChord? chord;
  final bool hideTargetChord;
  final bool targetChordIsHint;
  final Set<int> matchedTargetMidis;
  final List<Pitch> playedPitches;
  final List<Pitch> errorPitches;
  final Pitch? secondaryPitch;
  final Color? secondaryNoteColor;
  final bool secondaryIsError;
  final bool lowExtreme;
  final bool highExtreme;
  final Color lineColor;
  final Color noteColor;
  final Color accentColor;
  final Color? confirmedColor;
  final Color? errorColor;

  // Bravura's SMuFL metadata measures these values in staff spaces. The notehead
  // is 1.18 spaces wide, with stem anchors at (0, -.168) and (1.18, .168).
  static const _headWidth = 1.18;
  static const _stemLength = 3.35;
  static const _stemAnchor = 0.168;

  // Stationary vertical clearances (in staff spaces from the middle line):
  // - Standard octaves (C1..C6): 8.6 spaces above and below center.
  // - Extended extremes (A0 / C7): 10.0 spaces below (down to A0) and/or 12.5
  //   spaces above (up to C8). On tall/normal desktop windows lineGap stays at
  //   full 24px; on compact windows it scales down once without jumping across
  //   individual notes.
  static const double standardHalfHeightSpaces = 8.6;
  static const double lowExtremeBottomSpaces = 10.0;
  static const double highExtremeTopSpaces = 12.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final topSpaces = highExtreme
        ? highExtremeTopSpaces
        : standardHalfHeightSpaces;
    final bottomSpaces = lowExtreme
        ? lowExtremeBottomSpaces
        : standardHalfHeightSpaces;
    final minSecondaryPos = lowExtreme ? -13 : -11;
    final maxSecondaryPos = highExtreme ? 26 : 18;

    final horizontalPadding = size.width * 0.055;
    final staffWidth = size.width - horizontalPadding * 2;
    final verticalPadding = math.min(8.0, size.height * 0.04);
    final usableHeight = size.height - verticalPadding * 2;
    final lineGap = math.min(
      24.0,
      math.min(usableHeight / (topSpaces + bottomSpaces), staffWidth / 18.5),
    );
    if (lineGap <= 0) return;

    final minCenterY = verticalPadding + topSpaces * lineGap;
    final maxCenterY = math.max(
      minCenterY,
      size.height - verticalPadding - bottomSpaces * lineGap,
    );
    final centerLineY = (size.height / 2).clamp(minCenterY, maxCenterY);
    final bottomLineY = centerLineY + lineGap * 2;
    final topLineY = _yForPosition(8, bottomLineY, lineGap);
    final leftX = horizontalPadding;
    final rightX = size.width - horizontalPadding;
    final staffPaint = Paint()
      ..color = lineColor.withValues(alpha: lineColor.a * 0.50)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.butt;

    for (var position = 0; position <= 8; position += 2) {
      final y = _yForPosition(position, bottomLineY, lineGap);
      canvas.drawLine(Offset(leftX, y), Offset(rightX, y), staffPaint);
    }

    // Classic score barlines: single system barline at left, thin-thick final
    // barline at right.
    final thinBarPaint = Paint()
      ..color = lineColor.withValues(alpha: lineColor.a * 0.56)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.butt;
    final thickBarPaint = Paint()
      ..color = lineColor.withValues(alpha: lineColor.a * 0.62)
      ..strokeWidth = math.max(1.8, lineGap * 0.11)
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(leftX, topLineY),
      Offset(leftX, bottomLineY),
      thinBarPaint,
    );
    final doubleBarGap = math.max(3.0, lineGap * 0.22);
    canvas.drawLine(
      Offset(rightX - doubleBarGap, topLineY),
      Offset(rightX - doubleBarGap, bottomLineY),
      thinBarPaint,
    );
    canvas.drawLine(
      Offset(rightX, topLineY),
      Offset(rightX, bottomLineY),
      thickBarPaint,
    );

    // SMuFL clefs are registered to their named staff line, not to the centre
    // of a font's text box.
    _drawGlyph(
      canvas,
      glyph: MusicGlyphs.clef(clef),
      lineGap: lineGap,
      origin: Offset(
        horizontalPadding + lineGap * 0.35,
        _yForPosition(clef.glyphAnchorPosition, bottomLineY, lineGap),
      ),
      color: lineColor,
    );

    _drawKeySignature(
      canvas,
      originX: horizontalPadding + lineGap * 3.9,
      bottomLineY: bottomLineY,
      lineGap: lineGap,
    );

    final baseNoteX = math.max(
      size.width / 2,
      horizontalPadding + lineGap * 11.6,
    );
    if (chord != null) {
      _paintChordScene(
        canvas,
        size: size,
        baseNoteX: baseNoteX,
        leftX: leftX,
        rightX: rightX,
        staffWidth: staffWidth,
        bottomLineY: bottomLineY,
        lineGap: lineGap,
        minSecondaryPos: minSecondaryPos,
        maxSecondaryPos: maxSecondaryPos,
      );
      return;
    }

    final currentNote = note;
    final playedPitch = secondaryPitch;
    final playedColor = secondaryNoteColor ?? accentColor;
    final confirmTint = confirmedColor ?? playedColor;
    final confirmedTarget =
        currentNote != null &&
        !secondaryIsError &&
        playedPitch == currentNote.pitch;

    if (currentNote != null) {
      _drawNote(
        canvas,
        noteX: baseNoteX,
        bottomLineY: bottomLineY,
        lineGap: lineGap,
        pitch: currentNote.pitch,
        staffPosition: currentNote.staffPosition,
        color: confirmedTarget ? confirmTint : noteColor,
        drawStem: true,
        drawGhostRing: false,
        drawConfirmedHalo: confirmedTarget,
      );
    }

    if (playedPitch != null && !confirmedTarget) {
      final playedPosition = staffPositionForPitch(playedPitch, clef);
      if (playedPosition >= minSecondaryPos &&
          playedPosition <= maxSecondaryPos) {
        final secondaryX = currentNote == null
            ? baseNoteX
            : baseNoteX + math.min(lineGap * 3.8, staffWidth * 0.19);

        if (secondaryIsError && currentNote != null) {
          _drawDashedConnector(
            canvas,
            from: Offset(
              baseNoteX + lineGap * (_headWidth * 0.65),
              _yForPosition(currentNote.staffPosition, bottomLineY, lineGap),
            ),
            to: Offset(
              secondaryX - lineGap * (_headWidth * 0.72),
              _yForPosition(playedPosition, bottomLineY, lineGap),
            ),
            color: playedColor.withValues(alpha: playedColor.a * 0.34),
          );
        }

        _drawNote(
          canvas,
          noteX: secondaryX,
          bottomLineY: bottomLineY,
          lineGap: lineGap,
          pitch: playedPitch,
          staffPosition: playedPosition,
          color: playedColor,
          drawStem: !secondaryIsError,
          drawGhostRing: secondaryIsError,
        );
      }
    }
  }

  void _paintChordScene(
    Canvas canvas, {
    required Size size,
    required double baseNoteX,
    required double leftX,
    required double rightX,
    required double staffWidth,
    required double bottomLineY,
    required double lineGap,
    required int minSecondaryPos,
    required int maxSecondaryPos,
  }) {
    final activeChord = chord!;
    final confirmTint = confirmedColor ?? secondaryNoteColor ?? accentColor;
    final errTint = errorColor ?? secondaryNoteColor ?? accentColor;
    final minAccidentalX = leftX + lineGap * 3.9;

    final visiblePlayed = <(Pitch, int)>[
      for (final pitch in playedPitches)
        if (staffPositionForPitch(pitch, clef) case final int pos
            when pos >= minSecondaryPos && pos <= maxSecondaryPos)
          (pitch, pos),
    ];

    if (!hideTargetChord) {
      if (targetChordIsHint) {
        final hintAlpha = visiblePlayed.isEmpty ? 0.38 : 0.24;
        final hintColor = noteColor.withValues(alpha: noteColor.a * hintAlpha);
        _drawChordGroup(
          canvas,
          size: size,
          baseNoteX: baseNoteX,
          minAccidentalX: minAccidentalX,
          bottomLineY: bottomLineY,
          lineGap: lineGap,
          items: [
            for (final n in activeChord.notes)
              (n.pitch, n.staffPosition, hintColor, false),
          ],
          stemColor: hintColor,
          drawStem: true,
        );
      } else {
        final allMatched =
            matchedTargetMidis.length == activeChord.notes.length &&
            errorPitches.isEmpty;
        _drawChordGroup(
          canvas,
          size: size,
          baseNoteX: baseNoteX,
          minAccidentalX: minAccidentalX,
          bottomLineY: bottomLineY,
          lineGap: lineGap,
          items: [
            for (final n in activeChord.notes)
              (
                n.pitch,
                n.staffPosition,
                matchedTargetMidis.contains(n.pitch.midiNumber)
                    ? confirmTint
                    : noteColor,
                matchedTargetMidis.contains(n.pitch.midiNumber),
              ),
          ],
          stemColor: allMatched ? confirmTint : noteColor,
          drawStem: true,
        );
      }
    }

    if ((hideTargetChord || targetChordIsHint) && visiblePlayed.isNotEmpty) {
      _drawChordGroup(
        canvas,
        size: size,
        baseNoteX: baseNoteX,
        minAccidentalX: minAccidentalX,
        bottomLineY: bottomLineY,
        lineGap: lineGap,
        items: [
          for (final (pitch, pos) in visiblePlayed)
            (pitch, pos, confirmTint, true),
        ],
        stemColor: confirmTint,
        drawStem: true,
      );
    }

    final visibleErrors = <(Pitch, int)>[];
    final seenErrorKeys = <int>{};
    for (final pitch in errorPitches) {
      final pos = staffPositionForPitch(pitch, clef);
      if (pos < minSecondaryPos || pos > maxSecondaryPos) continue;
      final key = pos * 16 + (pitch.accidental + 4);
      if (seenErrorKeys.add(key)) {
        visibleErrors.add((pitch, pos));
      }
    }

    if (visibleErrors.isNotEmpty) {
      final maxAllowedX = rightX - lineGap * (_headWidth + 0.5);
      final secondaryX = math.min(
        maxAllowedX,
        baseNoteX + math.min(lineGap * 4.2, staffWidth * 0.21),
      );
      final anchorPositions = !hideTargetChord
          ? [for (final n in activeChord.notes) n.staffPosition]
          : visiblePlayed.isNotEmpty
          ? [for (final (_, pos) in visiblePlayed) pos]
          : const [4];

      for (final (errPitch, errPos) in visibleErrors) {
        var nearestPos = anchorPositions.first;
        for (final candidate in anchorPositions.skip(1)) {
          if ((candidate - errPos).abs() < (nearestPos - errPos).abs()) {
            nearestPos = candidate;
          }
        }
        _drawDashedConnector(
          canvas,
          from: Offset(
            baseNoteX + lineGap * (_headWidth * 0.65),
            _yForPosition(nearestPos, bottomLineY, lineGap),
          ),
          to: Offset(
            secondaryX - lineGap * (_headWidth * 0.72),
            _yForPosition(errPos, bottomLineY, lineGap),
          ),
          color: errTint.withValues(alpha: errTint.a * 0.34),
        );
        _drawNote(
          canvas,
          noteX: secondaryX,
          bottomLineY: bottomLineY,
          lineGap: lineGap,
          pitch: errPitch,
          staffPosition: errPos,
          color: errTint,
          drawStem: false,
          drawGhostRing: true,
        );
      }
    }
  }

  void _drawChordGroup(
    Canvas canvas, {
    required Size size,
    required double baseNoteX,
    required double minAccidentalX,
    required double bottomLineY,
    required double lineGap,
    required List<(Pitch, int, Color, bool)> items,
    required Color stemColor,
    required bool drawStem,
  }) {
    if (items.isEmpty) return;
    final sorted = [...items]
      ..sort((a, b) {
        final byPos = a.$2.compareTo(b.$2);
        return byPos != 0 ? byPos : a.$1.midiNumber.compareTo(b.$1.midiNumber);
      });

    final lowestPos = sorted.first.$2;
    final highestPos = sorted.last.$2;
    final stemUp = (4 - lowestPos) > (highestPos - 4);
    final displaced = List<bool>.filled(sorted.length, false);

    if (stemUp) {
      for (var i = 1; i < sorted.length; i++) {
        if (sorted[i].$2 - sorted[i - 1].$2 <= 1 && !displaced[i - 1]) {
          displaced[i] = true;
        }
      }
    } else {
      for (var i = sorted.length - 2; i >= 0; i--) {
        if (sorted[i + 1].$2 - sorted[i].$2 <= 1 && !displaced[i + 1]) {
          displaced[i] = true;
        }
      }
    }

    final halfHeadWidth = lineGap * _headWidth / 2;
    final stemWidth = math.min(1.35, lineGap * 0.09);
    final shiftDistance = lineGap * _headWidth - stemWidth;

    double xForIndex(int i) {
      if (!displaced[i]) return baseNoteX;
      return stemUp ? baseNoteX + shiftDistance : baseNoteX - shiftDistance;
    }

    // Draw ledger lines at primary column and any displaced ledger noteheads.
    if (lowestPos <= -2) {
      _drawLedgerLines(
        canvas,
        noteX: baseNoteX,
        bottomLineY: bottomLineY,
        lineGap: lineGap,
        staffPosition: lowestPos,
      );
    }
    if (highestPos >= 10) {
      _drawLedgerLines(
        canvas,
        noteX: baseNoteX,
        bottomLineY: bottomLineY,
        lineGap: lineGap,
        staffPosition: highestPos,
      );
    }
    for (var i = 0; i < sorted.length; i++) {
      if (displaced[i] && (sorted[i].$2 <= -2 || sorted[i].$2 >= 10)) {
        _drawLedgerLines(
          canvas,
          noteX: xForIndex(i),
          bottomLineY: bottomLineY,
          lineGap: lineGap,
          staffPosition: sorted[i].$2,
        );
      }
    }

    // Stagger written accidentals into non-colliding columns from top to bottom.
    final leftShift = !stemUp && displaced.any((d) => d) ? shiftDistance : 0.0;
    final placedAccidentals = <(int pos, int col)>[];
    for (var i = sorted.length - 1; i >= 0; i--) {
      final (pitch, pos, color, _) = sorted[i];
      final acc = writtenAccidental(pitch, keySignature);
      if (acc == null) continue;
      var col = 0;
      while (placedAccidentals.any(
        (placed) => placed.$2 == col && (placed.$1 - pos).abs() < 5,
      )) {
        col++;
      }
      placedAccidentals.add((pos, col));
      final accX = math.max(
        minAccidentalX,
        baseNoteX - leftShift - lineGap * 2.0 - col * lineGap * 1.12,
      );
      _drawGlyph(
        canvas,
        glyph: MusicGlyphs.accidental(acc),
        lineGap: lineGap,
        origin: Offset(accX, _yForPosition(pos, bottomLineY, lineGap)),
        color: color,
      );
    }

    // Draw confirmed halos beneath all notehead glyphs so stacked seconds stay crisp.
    for (var i = 0; i < sorted.length; i++) {
      final (_, pos, color, confirmed) = sorted[i];
      if (!confirmed) continue;
      final y = _yForPosition(pos, bottomLineY, lineGap);
      _drawConfirmedHalo(
        canvas,
        center: Offset(xForIndex(i), y),
        lineGap: lineGap,
        color: color,
      );
    }

    for (var i = 0; i < sorted.length; i++) {
      final (_, pos, color, _) = sorted[i];
      final y = _yForPosition(pos, bottomLineY, lineGap);
      _drawGlyph(
        canvas,
        glyph: MusicGlyphs.noteheadBlack,
        lineGap: lineGap,
        origin: Offset(xForIndex(i) - halfHeadWidth, y),
        color: color,
      );
    }

    if (!drawStem) return;
    final stemX = stemUp
        ? baseNoteX + halfHeadWidth - stemWidth / 2
        : baseNoteX - halfHeadWidth + stemWidth / 2;
    final startPos = stemUp ? lowestPos : highestPos;
    final endPos = stemUp ? highestPos : lowestPos;
    final startY =
        _yForPosition(startPos, bottomLineY, lineGap) +
        (stemUp ? -1 : 1) * lineGap * _stemAnchor;
    final rawEndY =
        _yForPosition(endPos, bottomLineY, lineGap) +
        (stemUp ? -1 : 1) * lineGap * _stemLength;
    final endY = rawEndY.clamp(2.0, math.max(2.0, size.height - 2.0)).toDouble();
    canvas.drawLine(
      Offset(stemX, startY),
      Offset(stemX, endY),
      Paint()
        ..color = stemColor
        ..strokeWidth = stemWidth
        ..strokeCap = StrokeCap.butt,
    );
  }

  void _drawDashedConnector(
    Canvas canvas, {
    required Offset from,
    required Offset to,
    required Color color,
  }) {
    final delta = to - from;
    final distance = delta.distance;
    if (distance <= 6) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    const dash = 3.0;
    const gap = 3.0;
    final direction = delta / distance;
    var progress = 0.0;
    while (progress < distance) {
      final end = math.min(progress + dash, distance);
      canvas.drawLine(
        from + direction * progress,
        from + direction * end,
        paint,
      );
      progress += dash + gap;
    }
  }

  void _drawKeySignature(
    Canvas canvas, {
    required double originX,
    required double bottomLineY,
    required double lineGap,
  }) {
    final positions = keySignature > 0
        ? clef.sharpPositions
        : clef.flatPositions;
    for (var index = 0; index < keySignature.abs(); index++) {
      _drawGlyph(
        canvas,
        glyph: keySignature > 0 ? MusicGlyphs.sharp : MusicGlyphs.flat,
        lineGap: lineGap,
        origin: Offset(
          originX + index * lineGap * 0.85,
          _yForPosition(positions[index], bottomLineY, lineGap),
        ),
        color: lineColor,
      );
    }
  }

  void _drawConfirmedHalo(
    Canvas canvas, {
    required Offset center,
    required double lineGap,
    required Color color,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.30);
    final oval = Rect.fromCenter(
      center: Offset.zero,
      width: lineGap * (_headWidth + 0.44),
      height: lineGap * 1.30,
    );
    canvas.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: color.a * 0.18),
    );
    canvas.drawOval(
      oval,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.2, lineGap * 0.065)
        ..color = color.withValues(alpha: color.a * 0.58),
    );
    canvas.restore();
  }

  void _drawNote(
    Canvas canvas, {
    required double noteX,
    required double bottomLineY,
    required double lineGap,
    required Pitch pitch,
    required int staffPosition,
    required Color color,
    required bool drawStem,
    required bool drawGhostRing,
    bool drawConfirmedHalo = false,
  }) {
    final y = _yForPosition(staffPosition, bottomLineY, lineGap);
    _drawLedgerLines(
      canvas,
      noteX: noteX,
      bottomLineY: bottomLineY,
      lineGap: lineGap,
      staffPosition: staffPosition,
    );

    final accidental = writtenAccidental(pitch, keySignature);
    if (accidental != null) {
      _drawGlyph(
        canvas,
        glyph: MusicGlyphs.accidental(accidental),
        lineGap: lineGap,
        origin: Offset(noteX - lineGap * 2, y),
        color: color,
      );
    }

    final halfHeadWidth = lineGap * _headWidth / 2;
    if (drawConfirmedHalo) {
      _drawConfirmedHalo(
        canvas,
        center: Offset(noteX, y),
        lineGap: lineGap,
        color: color,
      );
    }
    if (drawGhostRing) {
      canvas.save();
      canvas.translate(noteX, y);
      canvas.rotate(-0.30);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: lineGap * (_headWidth + 0.42),
          height: lineGap * 1.28,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.15
          ..color = color.withValues(alpha: color.a * 0.42),
      );
      canvas.restore();
    }

    _drawGlyph(
      canvas,
      glyph: MusicGlyphs.noteheadBlack,
      lineGap: lineGap,
      origin: Offset(noteX - halfHeadWidth, y),
      color: color,
    );

    if (!drawStem) return;

    final stemUp = staffPosition < 4;
    final stemWidth = math.min(1.35, lineGap * 0.09);
    final stemX = stemUp
        ? noteX + halfHeadWidth - stemWidth / 2
        : noteX - halfHeadWidth + stemWidth / 2;
    canvas.drawLine(
      Offset(stemX, y + (stemUp ? -1 : 1) * lineGap * _stemAnchor),
      Offset(stemX, y + (stemUp ? -1 : 1) * lineGap * _stemLength),
      Paint()
        ..color = color
        ..strokeWidth = stemWidth
        ..strokeCap = StrokeCap.butt,
    );
  }

  void _drawLedgerLines(
    Canvas canvas, {
    required double noteX,
    required double bottomLineY,
    required double lineGap,
    required int staffPosition,
  }) {
    final ledgerPaint = Paint()
      ..color = lineColor.withValues(alpha: lineColor.a * 0.68)
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.butt;

    void drawLedger(int position) {
      final y = _yForPosition(position, bottomLineY, lineGap);
      canvas.drawLine(
        Offset(noteX - lineGap * 0.99, y),
        Offset(noteX + lineGap * 0.99, y),
        ledgerPaint,
      );
    }

    for (var position = -2; position >= staffPosition; position -= 2) {
      drawLedger(position);
    }
    for (var position = 10; position <= staffPosition; position += 2) {
      drawLedger(position);
    }
  }

  void _drawGlyph(
    Canvas canvas, {
    required String glyph,
    required double lineGap,
    required Offset origin,
    required Color color,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          color: color,
          fontSize: lineGap * 4,
          fontFamily: MusicGlyphs.fontFamily,
          fontWeight: FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = textPainter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    textPainter.paint(canvas, Offset(origin.dx, origin.dy - baseline));
    textPainter.dispose();
  }

  double _yForPosition(int position, double bottomLineY, double lineGap) =>
      bottomLineY - position * lineGap / 2;

  @override
  bool shouldRepaint(covariant StaffPainter oldDelegate) {
    return clef != oldDelegate.clef ||
        keySignature != oldDelegate.keySignature ||
        note != oldDelegate.note ||
        chord != oldDelegate.chord ||
        hideTargetChord != oldDelegate.hideTargetChord ||
        targetChordIsHint != oldDelegate.targetChordIsHint ||
        !setEquals(matchedTargetMidis, oldDelegate.matchedTargetMidis) ||
        !listEquals(playedPitches, oldDelegate.playedPitches) ||
        !listEquals(errorPitches, oldDelegate.errorPitches) ||
        secondaryPitch != oldDelegate.secondaryPitch ||
        secondaryNoteColor != oldDelegate.secondaryNoteColor ||
        secondaryIsError != oldDelegate.secondaryIsError ||
        lowExtreme != oldDelegate.lowExtreme ||
        highExtreme != oldDelegate.highExtreme ||
        lineColor != oldDelegate.lineColor ||
        noteColor != oldDelegate.noteColor ||
        accentColor != oldDelegate.accentColor ||
        confirmedColor != oldDelegate.confirmedColor ||
        errorColor != oldDelegate.errorColor;
  }
}
