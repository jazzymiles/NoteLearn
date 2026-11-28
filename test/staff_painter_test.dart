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
    // TestWidgets otherwise substitutes Ahem, whose boxes cannot verify music
    // glyph registration, font fallback, or the bounds of the real symbols.
    final loader = FontLoader(MusicGlyphs.fontFamily)
      ..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
    await loader.load();
  });

  for (final position in [-6, 14]) {
    test('three-ledger note at $position stays inside the canvas', () async {
      const size = Size(900, 260);
      final raster = await _rasterize(
        _painter(clef: ClefType.treble, position: position),
        size,
      );
      _expectInside(raster.boundsOf(_isRed), size);
    });
  }

  for (final clef in ClefType.values) {
    test('${clef.name} glyph registers to its SMuFL anchor line', () async {
      const size = Size(900, 260);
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
      // Official Bravura glyph bounding boxes, in staff spaces, above/below
      // the clef's musical origin. With a 24px staff gap the baseline must land
      // on G4 / F3 / C4, rather than the midpoint of the glyph's text box.
      final (ascent, descent) = switch (clef) {
        ClefType.treble => (4.392, 2.632),
        ClefType.bass => (1.048, 2.54),
        ClefType.alto || ClefType.tenor => (2.024, 2.024),
      };
      final anchorY = 130 + 48 - clef.glyphAnchorPosition * 12;
      final bounds = raster.boundsOf(_isRed)!;
      expect(bounds.top, closeTo(anchorY - ascent * 24, 2));
      expect(bounds.bottom, closeTo(anchorY + descent * 24, 2));
    });

    for (final size in [const Size(900, 260), const Size(220, 150)]) {
      for (final key in [-7, 7]) {
        test(
          '${clef.name}, key $key, ${size.width}: distant exact input fits',
          () async {
            for (final midi in [21, 108]) {
              final raster = await _rasterize(
                _painter(
                  clef: clef,
                  keySignature: key,
                  position: midi == 21 ? 14 : -6,
                  secondary: pitchFromMidiNumber(midi),
                ),
                size,
              );
              _expectInside(raster.boundsOf(_isRed), size);
              _expectInside(raster.boundsOf(_isBlue), size);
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
    const size = Size(500, 220);
    // Treble F4 is sharpened by G major. A played F natural needs a natural
    // glyph; its blue ink must extend distinctly left of the blue notehead.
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
    expect(bounds.width, greaterThan(40));
    _expectInside(bounds, size);
  });

  test('error ghost note omits stem and stays inside canvas bounds', () async {
    const size = Size(500, 220);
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
  final image = await picture.toImage(
    size.width.toInt() + _rasterPadding * 2,
    size.height.toInt() + _rasterPadding * 2,
  );
  final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final raster = _Raster(image.width, image.height, pixels!);
  image.dispose();
  picture.dispose();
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
