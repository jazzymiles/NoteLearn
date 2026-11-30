import 'chords.dart';
import 'key_signature.dart';
import 'pitch.dart';

class DetectedChord {
  const DetectedChord({
    required this.root,
    required this.bass,
    required this.quality,
  });

  final Pitch root;
  final Pitch bass;
  final ChordQuality quality;

  bool get isInverted => root.pitchClass != bass.pitchClass;

  String symbol(NotationSystem notation) {
    final symbolNotation = notation == NotationSystem.german
        ? NotationSystem.german
        : NotationSystem.english;
    final rootText = symbolNotation.labelForLetter(
      root.letter,
      accidental: root.accidental,
    );
    final base = '$rootText${quality.symbolSuffix}';
    if (!isInverted) return base;
    final bassText = symbolNotation.labelForLetter(
      bass.letter,
      accidental: bass.accidental,
    );
    return '$base/$bassText';
  }
}

/// Recognizes a chord (root, quality, and optional slash bass) from held MIDI
/// notes, similar to Chordie. Returns null when [midiNotes] has fewer than 3
/// distinct pitch classes or does not match a known chord quality.
DetectedChord? detectPlayedChord(
  Iterable<int> midiNotes, {
  int keySignature = 0,
  QuizChord? referenceChord,
}) {
  final sortedMidis = [
    for (final m in midiNotes)
      if (m >= 0 && m <= 127) m,
  ]..sort();
  if (sortedMidis.isEmpty) return null;

  final pitchClasses = {for (final m in sortedMidis) midiPitchClass(m)};
  if (pitchClasses.length < 3) return null;

  final bassMidi = sortedMidis.first;
  final bassPc = midiPitchClass(bassMidi);

  int qualityPriority(ChordQuality q) => switch (q) {
    ChordQuality.major ||
    ChordQuality.minor ||
    ChordQuality.dominant7 ||
    ChordQuality.major7 ||
    ChordQuality.minor7 ||
    ChordQuality.halfDiminished7 ||
    ChordQuality.diminished ||
    ChordQuality.diminished7 ||
    ChordQuality.minorMajor7 => 40,
    ChordQuality.sixth || ChordQuality.minor6 => 32,
    ChordQuality.augmented ||
    ChordQuality.augmented7 ||
    ChordQuality.add9 ||
    ChordQuality.dominant9 ||
    ChordQuality.major9 ||
    ChordQuality.minor9 => 25,
    ChordQuality.sus4 => 18,
    ChordQuality.sus2 => 15,
  };

  bool matchesOffsets(ChordQuality q, Set<int> intervals) {
    final canonical = q.pitchClassOffsets;
    if (intervals.length == canonical.length &&
        intervals.containsAll(canonical)) {
      return true;
    }
    // Support standard 5th-omitted 9th voicings (1 - 3 - 7 - 9).
    if (intervals.length == 4) {
      return switch (q) {
        ChordQuality.dominant9 => intervals.containsAll(const {0, 4, 10, 2}),
        ChordQuality.major9 => intervals.containsAll(const {0, 4, 11, 2}),
        ChordQuality.minor9 => intervals.containsAll(const {0, 3, 10, 2}),
        _ => false,
      };
    }
    return false;
  }

  (int rootPc, ChordQuality quality, int score)? best;
  for (final rootPc in pitchClasses) {
    final intervals = {
      for (final pc in pitchClasses) (pc - rootPc + 12) % 12,
    };
    for (final quality in ChordQuality.values) {
      if (!matchesOffsets(quality, intervals)) continue;
      var score = qualityPriority(quality);
      if (rootPc == bassPc) {
        score += 100;
      }
      if (referenceChord != null &&
          rootPc == referenceChord.root.pitchClass &&
          quality == referenceChord.quality) {
        score += 1000;
      }
      if (best == null || score > best.$3) {
        best = (rootPc, quality, score);
      }
    }
  }

  if (best == null) return null;
  final (chosenRootPc, chosenQuality, _) = best;
  final rootMidi = sortedMidis.firstWhere(
    (m) => midiPitchClass(m) == chosenRootPc,
  );

  Pitch spellNote(int midi) {
    if (referenceChord != null) {
      final spelled = referenceChord.spellMidiNote(midi);
      if (spelled != null) return spelled;
    }
    return pitchFromMidiNumberInKey(midi, keySignature) ??
        pitchFromMidiNumber(midi)!;
  }

  return DetectedChord(
    root: spellNote(rootMidi),
    bass: spellNote(bassMidi),
    quality: chosenQuality,
  );
}
