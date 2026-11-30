import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notelearn/src/music_theory.dart';

import 'midi_flow_test.dart' show boot, emit, staff;

TestRecordingCanvas _paint(WidgetTester tester, RenderBox box) {
  final canvas = TestRecordingCanvas();
  staff(tester).paint(canvas, box.size);
  return canvas;
}

List<Rect> _staffLines(WidgetTester tester) {
  final box = tester.renderObject<RenderBox>(
    find.byKey(const ValueKey('practice-staff')),
  );
  final canvas = _paint(tester, box);
  final lines = <Rect>[];
  for (final call in canvas.invocations) {
    if (call.invocation.memberName != #drawLine) continue;
    final start = call.invocation.positionalArguments[0] as Offset;
    final end = call.invocation.positionalArguments[1] as Offset;
    if (start.dy == end.dy && end.dx - start.dx > box.size.width / 2) {
      lines.add(
        Rect.fromPoints(box.localToGlobal(start), box.localToGlobal(end)),
      );
    }
  }
  expect(lines, hasLength(5));
  return lines..sort((a, b) => a.top.compareTo(b.top));
}

void main() {
  for (final size in const [Size(1440, 900), Size(800, 600), Size(390, 844)]) {
    testWidgets(
      'staff lines remain stationary across octaves, answers and note-name toggle at ${size.width}',
      (tester) async {
        await boot(
          tester,
          preferences: {
            'quiz_settings.clef': 'treble',
            'quiz_settings.keySignature': 0,
            'quiz_settings.notation': 'english',
            'quiz_settings.autoAdvance': false,
          },
          handler: (call) async => call.method == 'getSources'
              ? [
                  {'id': 101, 'name': 'Piano'},
                ]
              : null,
        );
        await tester.binding.setSurfaceSize(size);
        await tester.pumpAndSettle();

        final baseline = _staffLines(tester);

        // Toggle Show note ON: target note name appears above the staff and
        // stays visible across subsequent notes without moving staff lines.
        expect(find.byKey(const ValueKey('target-note-name')), findsNothing);
        await tester.tap(find.byKey(const ValueKey('reveal-note')));
        await tester.pumpAndSettle();
        expect(_staffLines(tester), baseline);

        final noteLabel = find.byKey(const ValueKey('target-note-name'));
        expect(noteLabel, findsOneWidget);
        final firstNote = staff(tester).note!;
        expect(
          tester.widget<Text>(noteLabel).data,
          firstNote.pitch.displayName(NotationSystem.english),
        );
        final labelRect = tester.getRect(noteLabel);
        final staffRect = tester.getRect(
          find.byKey(const ValueKey('practice-staff')),
        );
        expect(labelRect.bottom, lessThanOrEqualTo(staffRect.top + 2));
        if (size.width >= 700) {
          expect(labelRect.center.dx, closeTo(staffRect.center.dx, 0.5));
        }

        // Wrong answer (including distant A0) never shifts staff lines.
        await emit(tester, {
          'type': 'noteOn',
          'note': 21,
          'velocity': 100,
          'channel': 0,
          'sourceId': 101,
        });
        await tester.pumpAndSettle();
        expect(_staffLines(tester), baseline);

        // Correct answer + Next note keeps Show note enabled and updates label.
        await emit(tester, {
          'type': 'noteOn',
          'note': firstNote.pitch.midiNumber,
          'velocity': 100,
          'channel': 0,
          'sourceId': 101,
        });
        await tester.pumpAndSettle();
        expect(_staffLines(tester), baseline);
        expect(find.byKey(const ValueKey('target-note-name')), findsOneWidget);

        // Enable ledger-line octaves (C3 and C6) and step through notes.
        await tester.tap(find.byKey(const ValueKey('octave-3')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('octave-6')));
        await tester.pumpAndSettle();
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.byKey(const ValueKey('next-note')));
          await tester.pumpAndSettle();
          expect(_staffLines(tester), baseline);
          final nextNote = staff(tester).note!;
          expect(
            tester
                .widget<Text>(find.byKey(const ValueKey('target-note-name')))
                .data,
            nextNote.pitch.displayName(NotationSystem.english),
          );
        }
      },
    );
  }

  testWidgets(
    'enabling C7 shrinks staff only on small windows and stays full-size on tall windows',
    (tester) async {
      await boot(
        tester,
        preferences: {
          'quiz_settings.clef': 'treble',
          'quiz_settings.keySignature': 0,
          'quiz_settings.notation': 'english',
          'quiz_settings.autoAdvance': false,
        },
        handler: (call) async => call.method == 'getSources' ? [] : null,
      );

      // Tall desktop window (height 1100 -> staff canvas > 630px): full 24px gap
      // even when C7 is enabled!
      await tester.binding.setSurfaceSize(const Size(1600, 1100));
      await tester.pumpAndSettle();
      final tallNormalLines = _staffLines(tester);
      final tallNormalGap = tallNormalLines[1].top - tallNormalLines[0].top;
      expect(tallNormalGap, closeTo(24.0, 0.5));

      await tester.tap(find.byKey(const ValueKey('octave-7')));
      await tester.pumpAndSettle();
      final tallExtendedLines = _staffLines(tester);
      expect(
        tallExtendedLines[1].top - tallExtendedLines[0].top,
        closeTo(tallNormalGap, 0.5),
      );

      // Compact window (800x600): C7 switches cleanly to compact scale and
      // remains stationary across Next note clicks.
      await tester.binding.setSurfaceSize(const Size(800, 600));
      await tester.pumpAndSettle();
      final compactExtendedLines = _staffLines(tester);
      final compactExtendedGap =
          compactExtendedLines[1].top - compactExtendedLines[0].top;
      expect(compactExtendedGap, lessThan(16.0));
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const ValueKey('next-note')));
        await tester.pumpAndSettle();
        expect(_staffLines(tester), compactExtendedLines);
      }

      // Turning C7 off restores the larger staff on the compact window.
      await tester.tap(find.byKey(const ValueKey('octave-7')));
      await tester.pumpAndSettle();
      final compactNormalLines = _staffLines(tester);
      expect(
        compactNormalLines[1].top - compactNormalLines[0].top,
        greaterThan(compactExtendedGap * 1.2),
      );
    },
  );
}
