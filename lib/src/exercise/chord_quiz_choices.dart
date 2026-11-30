import 'dart:math';

import '../theory/chords.dart';
import '../theory/key_signature.dart';
import '../theory/pitch.dart';
import 'quiz_settings.dart';

const List<Pitch> chromaticSharpNoteChoices = [
  Pitch(letter: NoteLetter.c, octave: 4),
  Pitch(letter: NoteLetter.c, octave: 4, accidental: 1),
  Pitch(letter: NoteLetter.d, octave: 4),
  Pitch(letter: NoteLetter.d, octave: 4, accidental: 1),
  Pitch(letter: NoteLetter.e, octave: 4),
  Pitch(letter: NoteLetter.f, octave: 4),
  Pitch(letter: NoteLetter.f, octave: 4, accidental: 1),
  Pitch(letter: NoteLetter.g, octave: 4),
  Pitch(letter: NoteLetter.g, octave: 4, accidental: 1),
  Pitch(letter: NoteLetter.a, octave: 4),
  Pitch(letter: NoteLetter.a, octave: 4, accidental: 1),
  Pitch(letter: NoteLetter.b, octave: 4),
];

class ChordQuizChoice {
  const ChordQuizChoice({
    required this.chord,
    required this.isCorrect,
  });

  final QuizChord chord;
  final bool isCorrect;

  String symbol(NotationSystem notation, {required bool includeSlashBass}) =>
      chord.symbol(notation, includeSlashBass: includeSlashBass);
}

List<ChordQuizChoice> generateChordQuizChoices({
  required QuizChord target,
  required QuizSettings settings,
  required Random random,
  int count = 4,
}) {
  final includeSlashBass =
      settings.exerciseMode != ExerciseMode.earChords &&
      (settings.chordInversions.length > 1 ||
          target.inversion != ChordInversion.root);

  final chosen = <QuizChord>[target];
  final usedEnglishSymbols = <String>{
    target.symbol(NotationSystem.english, includeSlashBass: includeSlashBass),
  };
  final usedGermanSymbols = <String>{
    target.symbol(NotationSystem.german, includeSlashBass: includeSlashBass),
  };

  bool isAmbiguousWithTarget(QuizChord candidate) {
    final samePitchClasses =
        candidate.pitchClasses.length == target.pitchClasses.length &&
        candidate.pitchClasses.containsAll(target.pitchClasses);
    if (!samePitchClasses) return false;
    if (!includeSlashBass) return true;
    return candidate.bassPitch.pitchClass == target.bassPitch.pitchClass;
  }

  bool tryAccept(QuizChord? candidate, List<QuizChord> bucket) {
    if (candidate == null) return false;
    final enSym = candidate.symbol(
      NotationSystem.english,
      includeSlashBass: includeSlashBass,
    );
    final deSym = candidate.symbol(
      NotationSystem.german,
      includeSlashBass: includeSlashBass,
    );
    if (usedEnglishSymbols.contains(enSym) ||
        usedGermanSymbols.contains(deSym)) {
      return false;
    }
    if (isAmbiguousWithTarget(candidate)) return false;
    if (bucket.any(
      (existing) =>
          existing.symbol(
                NotationSystem.english,
                includeSlashBass: includeSlashBass,
              ) ==
              enSym ||
          existing.symbol(
                NotationSystem.german,
                includeSlashBass: includeSlashBass,
              ) ==
              deSym,
    )) {
      return false;
    }
    bucket.add(candidate);
    return true;
  }

  QuizChord? makeCandidate(
    Pitch root,
    ChordQuality quality,
    ChordInversion inversion,
  ) {
    final safeInv = inversion.index < quality.noteCount
        ? inversion
        : ChordInversion.root;
    // Build on treble C4..B4 register if target register overflows clef bounds
    // so distractor symbols are always constructible.
    return buildChordVoicing(
          root: root,
          quality: quality,
          inversion: safeInv,
          clef: target.clef,
          keySignature: target.keySignature,
        ) ??
        buildChordVoicing(
          root: Pitch(
            letter: root.letter,
            octave: 4,
            accidental: root.accidental,
          ),
          quality: quality,
          inversion: safeInv,
          clef: ClefType.treble,
          keySignature: target.keySignature,
        );
  }

  Pitch diatonicNeighborRoot(int stepDelta) {
    final diatonic = target.root.diatonicIndex + stepDelta;
    final letter = diatonicLetterFromIndex(diatonic);
    final keyAcc = accidentalForLetter(target.keySignature, letter);
    return pitchFromDiatonicIndex(diatonic, accidental: keyAcc);
  }

  final tier1SameRoot = <QuizChord>[];
  final configuredQualities = [
    ...settings.chordQualities,
    for (final q in ChordQuality.values)
      if (q.category == target.quality.category &&
          !settings.chordQualities.contains(q))
        q,
    ChordQuality.major,
    ChordQuality.minor,
    ChordQuality.dominant7,
    ChordQuality.major7,
    ChordQuality.minor7,
  ];
  for (final q in configuredQualities) {
    if (q == target.quality) continue;
    tryAccept(makeCandidate(target.root, q, target.inversion), tier1SameRoot);
  }

  final tier2RelativeAndInversion = <QuizChord>[];
  if (includeSlashBass) {
    for (final inv in settings.chordInversions) {
      if (inv == target.inversion) continue;
      tryAccept(
        makeCandidate(target.root, target.quality, inv),
        tier2RelativeAndInversion,
      );
    }
    for (final q in settings.chordQualities) {
      tryAccept(
        makeCandidate(target.bassPitch, q, ChordInversion.root),
        tier2RelativeAndInversion,
      );
    }
  }
  for (final step in const [2, -2, 5, -5]) {
    final neighborRoot = diatonicNeighborRoot(step);
    for (final q in settings.chordQualities) {
      tryAccept(
        makeCandidate(neighborRoot, q, target.inversion),
        tier2RelativeAndInversion,
      );
    }
  }

  final tier3StepNeighbors = <QuizChord>[];
  for (final step in const [1, -1, 3, -3, 4, -4]) {
    final neighborRoot = diatonicNeighborRoot(step);
    for (final q in configuredQualities) {
      tryAccept(
        makeCandidate(neighborRoot, q, target.inversion),
        tier3StepNeighbors,
      );
    }
  }

  tier1SameRoot.shuffle(random);
  tier2RelativeAndInversion.shuffle(random);
  tier3StepNeighbors.shuffle(random);

  void pickFrom(List<QuizChord> pool, int maxTake) {
    var taken = 0;
    for (final candidate in pool) {
      if (chosen.length >= count || taken >= maxTake) break;
      final enSym = candidate.symbol(
        NotationSystem.english,
        includeSlashBass: includeSlashBass,
      );
      final deSym = candidate.symbol(
        NotationSystem.german,
        includeSlashBass: includeSlashBass,
      );
      if (usedEnglishSymbols.contains(enSym) ||
          usedGermanSymbols.contains(deSym)) {
        continue;
      }
      chosen.add(candidate);
      usedEnglishSymbols.add(enSym);
      usedGermanSymbols.add(deSym);
      taken++;
    }
  }

  // Mix 1 same-root quality contrast + 1 relative/inversion contrast + 1 step/extra
  // so the 4 buttons always feel varied and realistic.
  pickFrom(tier1SameRoot, 1);
  pickFrom(tier2RelativeAndInversion, 1);
  pickFrom(tier3StepNeighbors, 1);
  pickFrom(tier1SameRoot, count);
  pickFrom(tier2RelativeAndInversion, count);
  pickFrom(tier3StepNeighbors, count);

  final options = [
    for (var i = 0; i < chosen.length; i++)
      ChordQuizChoice(chord: chosen[i], isCorrect: i == 0),
  ]..shuffle(random);

  return List<ChordQuizChoice>.unmodifiable(options);
}
