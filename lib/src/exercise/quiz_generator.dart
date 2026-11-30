import 'dart:math';

import '../theory/chords.dart';
import '../theory/key_signature.dart';
import '../theory/pitch.dart';
import 'quiz_settings.dart';

QuizNote? generateRandomQuizNote(
  QuizSettings settings,
  Random random, {
  int? selectedOctaveMask,
}) {
  final usePresetPositions =
      settings.preset != null && selectedOctaveMask == null;
  final activeMask = resolveActiveOctaves(settings, selectedOctaveMask);
  final allowAccidentals = settings.includeAccidentals && !usePresetPositions;

  bool isPlayable(int midi) => usePresetPositions
      ? (midi >= 21 && midi <= 108)
      : pianoOctavesContain(activeMask, midi);

  final combinations =
      <(ClefType, int, List<(Pitch, int)>, Map<String, List<(Pitch, int)>>)>[];
  for (final clef in settings.clefs) {
    final (clefMin, clefMax) = staffPositionBoundsForClef(clef);
    final minPos = usePresetPositions ? 0 : clefMin;
    final maxPos = usePresetPositions
        ? (settings.preset == ExercisePreset.firstNotes ? 4 : 8)
        : clefMax;
    for (final key in settings.keySignatures) {
      final diatonic = <(Pitch, int)>[];
      final alteredBySign = <String, List<(Pitch, int)>>{};
      for (var position = minPos; position <= maxPos; position++) {
        final basePitch = pitchForStaffPosition(clef, key, position);
        if (isPlayable(basePitch.midiNumber)) {
          diatonic.add((basePitch, position));
        }
        if (allowAccidentals) {
          for (final pitch in _alteredPitchesForStaffPosition(
            clef,
            key,
            position,
          )) {
            if (!isPlayable(pitch.midiNumber)) continue;
            final sign = writtenAccidental(pitch, key);
            if (sign != null) {
              (alteredBySign[sign] ??= []).add((pitch, position));
            }
          }
        }
      }
      if (diatonic.isNotEmpty || alteredBySign.isNotEmpty) {
        combinations.add((clef, key, diatonic, alteredBySign));
      }
    }
  }
  if (combinations.isEmpty) return null;
  final (clef, key, diatonic, alteredBySign) =
      combinations[random.nextInt(combinations.length)];

  final (Pitch pitch, int staffPosition) chosen;
  if (!allowAccidentals || alteredBySign.isEmpty) {
    chosen = diatonic[random.nextInt(diatonic.length)];
  } else if (diatonic.isEmpty || random.nextBool()) {
    final signs = alteredBySign.keys.toList(growable: false);
    final bucket = alteredBySign[signs[random.nextInt(signs.length)]]!;
    chosen = bucket[random.nextInt(bucket.length)];
  } else {
    chosen = diatonic[random.nextInt(diatonic.length)];
  }

  return QuizNote(
    pitch: chosen.$1,
    staffPosition: chosen.$2,
    clef: clef,
    keySignature: key,
  );
}

QuizChord? generateRandomQuizChord(
  QuizSettings settings,
  Random random, {
  int? selectedOctaveMask,
}) {
  final usePresetPositions =
      settings.chordPreset != null && selectedOctaveMask == null;
  final activeMask = resolveActiveOctaves(settings, selectedOctaveMask);
  final allowAccidentals = settings.includeAccidentals && !usePresetPositions;
  final configuredInversions =
      settings.exerciseMode == ExerciseMode.chordsSymbol &&
          settings.chordVoicingMode == ChordVoicingMode.anyInversion
      ? const [ChordInversion.root]
      : settings.chordInversions;

  List<ChordInversion> inversionsForQuality(ChordQuality quality) {
    final valid = [
      for (final inv in configuredInversions)
        if (inv.index < quality.noteCount) inv,
    ];
    return valid.isNotEmpty ? valid : const [ChordInversion.second];
  }

  final combinations = <List<QuizChord>>[];

  for (final clef in settings.clefs) {
    final (clefMin, clefMax) = staffPositionBoundsForClef(clef);
    final minPos = usePresetPositions ? -2 : clefMin;
    final maxPos = usePresetPositions ? 10 : clefMax;

    for (final key in settings.keySignatures) {
      final strictDiatonic = <QuizChord>[];
      final strictAltered = <QuizChord>[];
      final fallbackPool = <QuizChord>[];

      for (var position = minPos; position <= maxPos; position++) {
        final roots = <Pitch>[
          pitchForStaffPosition(clef, key, position),
          if (allowAccidentals ||
              settings.chordQualities.any(
                (q) => q.needsHarmonicAccidentalInMajor,
              ))
            ..._chromaticRootsForStaffPosition(clef, key, position),
        ];

        for (final root in roots) {
          for (final quality in settings.chordQualities) {
            final rootIsScaleDegree = writtenAccidental(root, key) == null;
            if (!allowAccidentals &&
                !rootIsScaleDegree &&
                quality != ChordQuality.diminished7) {
              continue;
            }
            for (final inversion in inversionsForQuality(quality)) {
              final chord = buildChordVoicing(
                root: root,
                quality: quality,
                inversion: inversion,
                clef: clef,
                keySignature: key,
              );
              if (chord == null) continue;
              if (chord.notes.any(
                (n) => n.staffPosition < minPos || n.staffPosition > maxPos,
              )) {
                continue;
              }

              final writtenAccCount = chord.notes
                  .where((n) => writtenAccidental(n.pitch, key) != null)
                  .length;
              final isDiatonic = writtenAccCount == 0;
              final isAllowedHarmonic =
                  quality.needsHarmonicAccidentalInMajor &&
                  writtenAccCount <= 1;

              if (!allowAccidentals && !isDiatonic && !isAllowedHarmonic) {
                continue;
              }

              final allInOctave =
                  usePresetPositions ||
                  chord.notes.every(
                    (n) => pianoOctavesContain(activeMask, n.pitch.midiNumber),
                  );
              final bassInOctave =
                  usePresetPositions ||
                  pianoOctavesContain(activeMask, chord.bassPitch.midiNumber);

              if (allInOctave) {
                if (isDiatonic) {
                  strictDiatonic.add(chord);
                } else {
                  strictAltered.add(chord);
                }
              } else if (bassInOctave) {
                fallbackPool.add(chord);
              }
            }
          }
        }
      }

      if (strictDiatonic.isNotEmpty || strictAltered.isNotEmpty) {
        if (!allowAccidentals) {
          combinations.add([...strictDiatonic, ...strictAltered]);
        } else if (strictAltered.isEmpty) {
          combinations.add(strictDiatonic);
        } else if (strictDiatonic.isEmpty) {
          combinations.add(strictAltered);
        } else {
          combinations.add([
            ...strictDiatonic,
            ...(random.nextBool() ? strictAltered : const <QuizChord>[]),
          ]);
        }
      } else if (fallbackPool.isNotEmpty) {
        combinations.add(fallbackPool);
      }
    }
  }

  if (combinations.isEmpty) return null;
  final bucket = combinations[random.nextInt(combinations.length)];
  return bucket[random.nextInt(bucket.length)];
}

QuizChord? previewQuizChord({
  required ClefType clef,
  required int keySignature,
  required QuizSettings settings,
  ChordQuality? preferredQuality,
  ChordInversion? preferredInversion,
}) {
  final quality = preferredQuality ?? settings.chordQualities.first;
  final rawInversion =
      preferredInversion ??
      (settings.exerciseMode == ExerciseMode.chordsSymbol &&
              settings.chordVoicingMode == ChordVoicingMode.anyInversion
          ? ChordInversion.root
          : settings.chordInversions.first);
  final inversion = rawInversion.index < quality.noteCount
      ? rawInversion
      : ChordInversion.second;

  final tonicLetter = tonicLetterForKeySignature(keySignature);
  // Find the staff position closest to pos = 2 whose diatonic letter is tonic.
  var tonicPos = 2;
  var bestDistance = 99;
  for (var pos = -1; pos <= 5; pos++) {
    final letter = diatonicLetterFromIndex(clef.bottomLineDiatonic + pos);
    if (letter == tonicLetter && (pos - 2).abs() < bestDistance) {
      tonicPos = pos;
      bestDistance = (pos - 2).abs();
    }
  }

  final orderedPositions = <int>[tonicPos];
  for (var offset = 0; offset <= 6; offset++) {
    for (final pos in [2 - offset, 2 + offset]) {
      if (!orderedPositions.contains(pos)) {
        orderedPositions.add(pos);
      }
    }
  }

  for (final preferAltered in [settings.includeAccidentals, false, true]) {
    for (final pos in orderedPositions) {
      final roots = <Pitch>[
        pitchForStaffPosition(clef, keySignature, pos),
        ..._chromaticRootsForStaffPosition(clef, keySignature, pos),
      ];
      for (final root in roots) {
        final chord = buildChordVoicing(
          root: root,
          quality: quality,
          inversion: inversion,
          clef: clef,
          keySignature: keySignature,
        );
        if (chord == null) continue;
        final hasWrittenAcc = chord.notes.any(
          (n) => writtenAccidental(n.pitch, keySignature) != null,
        );
        if (preferAltered == hasWrittenAcc) {
          return chord;
        }
      }
    }
  }
  return null;
}

List<Pitch> _chromaticRootsForStaffPosition(
  ClefType clef,
  int keySignature,
  int staffPosition,
) {
  final diatonic = clef.bottomLineDiatonic + staffPosition;
  final letter = diatonicLetterFromIndex(diatonic);
  final keyAccidental = accidentalForLetter(keySignature, letter);
  final pitches = <Pitch>[];
  if (keyAccidental != 0) {
    pitches.add(pitchFromDiatonicIndex(diatonic, accidental: 0));
  } else if (keySignature >= 0) {
    if (letter != NoteLetter.e && letter != NoteLetter.b) {
      pitches.add(pitchFromDiatonicIndex(diatonic, accidental: 1));
    }
  } else {
    if (letter != NoteLetter.c && letter != NoteLetter.f) {
      pitches.add(pitchFromDiatonicIndex(diatonic, accidental: -1));
    }
  }
  return pitches;
}

List<Pitch> _alteredPitchesForStaffPosition(
  ClefType clef,
  int keySignature,
  int staffPosition,
) {
  final diatonic = clef.bottomLineDiatonic + staffPosition;
  final letter = diatonicLetterFromIndex(diatonic);
  final keyAccidental = accidentalForLetter(keySignature, letter);
  final pitches = <Pitch>[];

  if (keyAccidental != 0) {
    pitches.add(pitchFromDiatonicIndex(diatonic, accidental: 0));
  }
  if (keyAccidental == 0) {
    final allowSharp =
        (letter != NoteLetter.e && letter != NoteLetter.b) ||
        (letter == NoteLetter.e && keySignature >= 2) ||
        (letter == NoteLetter.b && keySignature >= 4);
    if (allowSharp) {
      pitches.add(pitchFromDiatonicIndex(diatonic, accidental: 1));
    }
    if (letter != NoteLetter.c && letter != NoteLetter.f) {
      pitches.add(pitchFromDiatonicIndex(diatonic, accidental: -1));
    }
  }
  return pitches;
}
