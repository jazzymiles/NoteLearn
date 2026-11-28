import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'music_glyphs.dart';
import 'music_theory.dart';

class StaffPainter extends CustomPainter {
  const StaffPainter({
    required this.clef,
    required this.keySignature,
    required this.note,
    this.secondaryPitch,
    this.secondaryNoteColor,
    this.secondaryIsError = false,
    required this.lineColor,
    required this.noteColor,
    required this.accentColor,
  });

  final ClefType clef;
  final int keySignature;
  final QuizNote? note;
  final Pitch? secondaryPitch;
  final Color? secondaryNoteColor;
  final bool secondaryIsError;
  final Color lineColor;
  final Color noteColor;
  final Color accentColor;

  // Bravura's SMuFL metadata measures these values in staff spaces. The notehead
  // is 1.18 spaces wide, with stem anchors at (0, -.168) and (1.18, .168).
  static const _headWidth = 1.18;
  static const _stemLength = 3.35;
  static const _stemAnchor = 0.168;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final horizontalPadding = size.width * 0.055;
    final staffWidth = size.width - horizontalPadding * 2;
    final halfHeightInGaps = _halfHeightInGaps();
    final verticalPadding = math.min(8.0, size.height * 0.04);
    final lineGap = math.min(
      24.0,
      math.min(
        (size.height - verticalPadding * 2) / (halfHeightInGaps * 2),
        staffWidth / 22,
      ),
    );
    if (lineGap <= 0) return;

    final bottomLineY = size.height / 2 + lineGap * 2;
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
    // barline at right. Alpha stays subtle so clefs and notes dominate.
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
    // of a font's text box. All three glyphs use the same four-space em size.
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

    // Reserve seven accidentals even in C major, so changing key never moves
    // the note. The width limit above also reserves a written accidental.
    final baseNoteX = horizontalPadding + staffWidth * 0.58;
    final currentNote = note;
    if (currentNote != null) {
      _drawNote(
        canvas,
        noteX: baseNoteX,
        bottomLineY: bottomLineY,
        lineGap: lineGap,
        pitch: currentNote.pitch,
        staffPosition: currentNote.staffPosition,
        color: noteColor,
        drawStem: true,
        drawGhostRing: false,
      );
    }

    final playedPitch = secondaryPitch;
    if (playedPitch != null) {
      final secondaryX = currentNote == null
          ? baseNoteX
          : baseNoteX + math.min(lineGap * 3.8, staffWidth * 0.19);
      final playedPosition = staffPositionForPitch(playedPitch, clef);
      final playedColor = secondaryNoteColor ?? accentColor;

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

  double _halfHeightInGaps() {
    // Includes every clef and the highest possible sharp in every key. Keeping
    // this minimum constant also keeps the scale stable across key signatures.
    var halfHeight = 4.65;

    void includeNote(Pitch pitch, int position, {required bool hasStem}) {
      final y = (4 - position) / 2;
      var top = y - 0.65;
      var bottom = y + 0.65;
      if (hasStem) {
        if (position < 4) {
          top = math.min(top, y - _stemLength);
        } else {
          bottom = math.max(bottom, y + _stemLength);
        }
      }

      // Written accidentals have asymmetric bounds around their baseline,
      // particularly flats. These are Bravura's published SMuFL bounds.
      final accidental = writtenAccidental(pitch, keySignature);
      if (accidental != null) {
        final ascent = accidental == '♭' ? 1.756 : 1.4;
        final descent = accidental == '♭' ? 0.7 : 1.392;
        top = math.min(top, y - ascent);
        bottom = math.max(bottom, y + descent);
      }
      halfHeight = math.max(halfHeight, math.max(top.abs(), bottom.abs()));
    }

    final currentNote = note;
    if (currentNote != null) {
      includeNote(
        currentNote.pitch,
        currentNote.staffPosition,
        hasStem: true,
      );
    }
    final playedPitch = secondaryPitch;
    if (playedPitch != null) {
      includeNote(
        playedPitch,
        staffPositionForPitch(playedPitch, clef),
        hasStem: !secondaryIsError,
      );
    }
    return halfHeight;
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
        secondaryPitch != oldDelegate.secondaryPitch ||
        secondaryNoteColor != oldDelegate.secondaryNoteColor ||
        secondaryIsError != oldDelegate.secondaryIsError ||
        lineColor != oldDelegate.lineColor ||
        noteColor != oldDelegate.noteColor ||
        accentColor != oldDelegate.accentColor;
  }
}
