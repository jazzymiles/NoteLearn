import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notelearn/src/music_glyphs.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/staff_painter.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
const _rasterPadding = 24;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final loader = FontLoader(MusicGlyphs.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
    await loader.load();
  });

  for (final position in [-11, -6, 14, 18]) {
    test('standard-octave note at $position stays inside the canvas', () async {
      const size = Size(900, 260);
      final raster = await _rasterize(
        _painter(clef: ClefType.treble, position: position),
        size,
      );
      final bounds = raster.boundsOf(_isRed);
      _expectInside(bounds, size);
      expect(bounds!.center.dx, closeTo(size.width / 2, 1.5));
    });
  }

  for (final size in [const Size(900, 540), const Size(300, 180)]) {
    test('extreme A0 and C8 notes stay inside canvas at $size', () async {
      final a0Raster = await _rasterize(
        _painter(clef: ClefType.bass, position: -13, lowExtreme: true),
        size,
      );
      _expectInside(a0Raster.boundsOf(_isRed), size);

      final c8Raster = await _rasterize(
        _painter(clef: ClefType.treble, position: 26, highExtreme: true),
        size,
      );
      _expectInside(c8Raster.boundsOf(_isRed), size);
    });
  }

  for (final clef in ClefType.values) {
    test('${clef.name} glyph registers to its SMuFL anchor line', () async {
      // Height 440 yields the full 24px staff lineGap with halfHeightSpaces = 8.6.
      const size = Size(900, 440);
      final raster = await _rasterize(
        StaffPainter(
          clef: clef,
          keySignature: 0,
          note: null,
          lineColor: _red,
          noteColor: Colors.transparent,
          accentColor: Colors.transparent,
        ),
        size,
      );
      final (ascent, descent) = switch (clef) {
        ClefType.treble => (4.392, 2.632),
        ClefType.bass => (1.048, 2.54),
        ClefType.alto || ClefType.tenor => (2.024, 2.024),
      };
      final anchorY = size.height / 2 + 48 - clef.glyphAnchorPosition * 12;
      final bounds = raster.boundsOf(_isRed)!;
      expect(bounds.top, closeTo(anchorY - ascent * 24, 2));
      expect(bounds.bottom, closeTo(anchorY + descent * 24, 2));
    });

    for (final size in [const Size(900, 260), const Size(220, 150)]) {
      for (final key in [-7, 7]) {
        test(
          '${clef.name}, key $key, ${size.width}: extreme wrong input never overflows or draws ottava text',
          () async {
            for (final midi in [21, 108]) {
              final painter = _painter(
                clef: clef,
                keySignature: key,
                position: midi == 21 ? 14 : -6,
                secondary: pitchFromMidiNumber(midi),
              );
              final canvas = _GlyphCanvas(size.width);
              painter.paint(canvas, size);
              for (final glyph in canvas.glyphs) {
                glyph.picture.dispose();
              }
              // Only clef + key signature + optional accidental + target notehead
              // (plus optional nearby secondary notehead if within -8..16); never 8va/15ma.
              final raster = await _rasterize(painter, size);
              _expectInside(raster.boundsOf(_isRed), size);
              _expectInside(raster.boundsOf(_isVisible), size);
            }
          },
        );
      }
    }
  }

  test('all 15 key signatures preserve target position and scale', () async {
    const size = Size(450, 220);
    Rect? reference;
    for (var key = -7; key <= 7; key++) {
      final raster = await _rasterize(
        _painter(clef: ClefType.tenor, position: 4, keySignature: key),
        size,
      );
      final bounds = raster.boundsOf(_isRed);
      expect(bounds, isNotNull);
      reference ??= bounds;
      expect(bounds, reference, reason: 'Key signature $key moved the target');
    }
  });

  test('natural cancellation is drawn beside an incorrect note', () async {
    const size = Size(500, 260);
    final raster = await _rasterize(
      _painter(
        clef: ClefType.treble,
        keySignature: 1,
        position: 1,
        secondary: const Pitch(letter: NoteLetter.f, octave: 4),
      ),
      size,
    );
    final bounds = raster.boundsOf(_isBlue)!;
    expect(bounds.width, greaterThan(34));
    _expectInside(bounds, size);
  });

  test('error ghost note omits stem and stays inside canvas bounds', () async {
    const size = Size(500, 260);
    final diatonic = ClefType.treble.bottomLineDiatonic + 1;
    final ghostRaster = await _rasterize(
      StaffPainter(
        clef: ClefType.treble,
        keySignature: 1,
        note: QuizNote(
          pitch: pitchFromDiatonicIndex(diatonic, accidental: 1),
          staffPosition: 1,
          clef: ClefType.treble,
          keySignature: 1,
        ),
        secondaryPitch: const Pitch(letter: NoteLetter.f, octave: 4),
        secondaryNoteColor: _blue,
        secondaryIsError: true,
        lineColor: Colors.black,
        noteColor: _red,
        accentColor: Colors.black,
      ),
      size,
    );
    final stemmedRaster = await _rasterize(
      _painter(
        clef: ClefType.treble,
        keySignature: 1,
        position: 1,
        secondary: const Pitch(letter: NoteLetter.f, octave: 4),
      ),
      size,
    );
    final ghostBounds = ghostRaster.boundsOf(_isBlue)!;
    final stemmedBounds = stemmedRaster.boundsOf(_isBlue)!;
    _expectInside(ghostBounds, size);
    expect(ghostBounds.height, lessThan(stemmedBounds.height));
  });

  test('render a notation proof sheet when requested', () async {
    final outputPath = Platform.environment['NOTELEARN_NOTATION_PROOF'];
    if (outputPath == null) return;
    const cell = Size(400, 210);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawColor(const Color(0xFFFFFEFA), BlendMode.src);
    for (var row = 0; row < ClefType.values.length; row++) {
      for (var column = 0; column < 3; column++) {
        final clef = ClefType.values[row];
        final key = [-7, 0, 7][column];
        canvas.save();
        canvas.translate(column * cell.width, row * cell.height);
        _painter(
          clef: clef,
          keySignature: key,
          position: column == 0 ? -6 : 4,
        ).paint(canvas, cell);
        canvas.restore();
      }
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(1200, 840);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(outputPath).writeAsBytes(data!.buffer.asUint8List());
    image.dispose();
    picture.dispose();
  });
}

StaffPainter _painter({
  required ClefType clef,
  required int position,
  int keySignature = 0,
  Pitch? secondary,
  bool lowExtreme = false,
  bool highExtreme = false,
}) {
  final diatonic = clef.bottomLineDiatonic + position;
  return StaffPainter(
    clef: clef,
    keySignature: keySignature,
    note: QuizNote(
      pitch: pitchFromDiatonicIndex(
        diatonic,
        accidental: accidentalForLetter(
          keySignature,
          diatonicLetterFromIndex(diatonic),
        ),
      ),
      staffPosition: position,
      clef: clef,
      keySignature: keySignature,
    ),
    secondaryPitch: secondary,
    lowExtreme: lowExtreme,
    highExtreme: highExtreme,
    lineColor: Colors.black,
    noteColor: _red,
    secondaryNoteColor: _blue,
    accentColor: Colors.black,
  );
}

Future<_Raster> _rasterize(StaffPainter painter, Size size) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..translate(_rasterPadding.toDouble(), _rasterPadding.toDouble());
  painter.paint(canvas, size);
  final picture = recorder.endRecording();
  try {
    return await _rasterPicture(picture, size);
  } finally {
    picture.dispose();
  }
}

class _GlyphCanvas extends TestRecordingCanvas {
  _GlyphCanvas(this.width);
  final double width;
  final staffLines = <double>[];
  final ledgerLines = <double>[];
  final glyphs = <({ui.Picture picture, double baseline, int codeUnits})>[];

  @override
  void drawLine(Offset start, Offset end, Paint paint) {
    if (start.dy != end.dy) return;
    final lines = end.dx - start.dx > width / 2 ? staffLines : ledgerLines;
    lines.add(start.dy);
  }

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..translate(_rasterPadding.toDouble(), _rasterPadding.toDouble())
      ..drawParagraph(paragraph, offset);
    glyphs.add((
      picture: recorder.endRecording(),
      baseline: offset.dy + paragraph.alphabeticBaseline,
      codeUnits: paragraph.getLineBoundary(const TextPosition(offset: 0)).end,
    ));
  }
}

Future<_Raster> _rasterPicture(ui.Picture picture, Size size) async {
  final image = await picture.toImage(
    size.width.toInt() + _rasterPadding * 2,
    size.height.toInt() + _rasterPadding * 2,
  );
  final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final raster = _Raster(image.width, image.height, pixels!);
  image.dispose();
  return raster;
}

typedef _PixelMatcher = bool Function(int r, int g, int b, int a);
bool _isRed(int r, int g, int b, int a) =>
    r > 200 && g < 40 && b < 40 && a > 200;
bool _isBlue(int r, int g, int b, int a) =>
    r < 40 && g < 40 && b > 200 && a > 200;
bool _isVisible(int r, int g, int b, int a) => a > 80;

class _Raster {
  const _Raster(this.width, this.height, this.pixels);
  final int width;
  final int height;
  final ByteData pixels;

  Rect? boundsOf(_PixelMatcher matches) {
    int? left, top, right, bottom;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final offset = (y * width + x) * 4;
        if (!matches(
          pixels.getUint8(offset),
          pixels.getUint8(offset + 1),
          pixels.getUint8(offset + 2),
          pixels.getUint8(offset + 3),
        )) {
          continue;
        }
        left = left == null || x < left ? x : left;
        right = right == null || x > right ? x : right;
        top ??= y;
        bottom = y;
      }
    }
    if (left == null) return null;
    return Rect.fromLTRB(
      (left - _rasterPadding).toDouble(),
      (top! - _rasterPadding).toDouble(),
      (right! + 1 - _rasterPadding).toDouble(),
      (bottom! + 1 - _rasterPadding).toDouble(),
    );
  }
}

void _expectInside(Rect? bounds, Size size) {
  expect(bounds, isNotNull);
  expect(bounds!.left, greaterThanOrEqualTo(0));
  expect(bounds.top, greaterThanOrEqualTo(0));
  expect(bounds.right, lessThanOrEqualTo(size.width));
  expect(bounds.bottom, lessThanOrEqualTo(size.height));
}
