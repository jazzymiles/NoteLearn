// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppStringsEn extends AppStrings {
  AppStringsEn([String locale = 'en']) : super(locale);

  @override
  String playOnDevice(String name) {
    return 'Play the note on $name.';
  }

  @override
  String get noPlayableNotes =>
      'No playable notes in this range. Change the clef, staff range or calibration in Settings.';

  @override
  String get midiConnectionFailed =>
      'Could not connect MIDI. The on-screen keyboard is available.';

  @override
  String get staffHint =>
      'Read the note and play it on MIDI or the on-screen keyboard.';

  @override
  String get revealHint => 'Show note';

  @override
  String get hideHint => 'Hide note';

  @override
  String get refresh => 'Refresh';

  @override
  String get appearance => 'Appearance';

  @override
  String get sound => 'Piano sound';

  @override
  String get validationAnyOctave => 'Any octave';

  @override
  String get validationExact => 'Exact';

  @override
  String get validationKeyRange => 'Key range';

  @override
  String get validationAnyOctaveHint =>
      'The correct key is accepted in any octave.';

  @override
  String get validationExactHint => 'The note and written octave must match.';

  @override
  String get validationKeyRangeHint =>
      'Notes are generated only inside the playable range.';

  @override
  String get pressLowestKey => 'Press the leftmost key.';

  @override
  String get pressHighestKey => 'Now press the rightmost key.';

  @override
  String get connectMidiToCalibrate => 'Connect MIDI to calibrate.';

  @override
  String get immediately => 'Immediately';

  @override
  String delaySeconds(String value) {
    return '$value sec';
  }

  @override
  String get clef => 'Clef';

  @override
  String get key => 'Key';

  @override
  String get onScreenKeyboard => 'On-screen keyboard';

  @override
  String get midiInputFallback => 'MIDI input';

  @override
  String get clefTreble => 'Treble';

  @override
  String get clefBass => 'Bass';

  @override
  String get clefAlto => 'Alto';

  @override
  String get clefTenor => 'Tenor';

  @override
  String get clefTrebleDescription => 'G clef';

  @override
  String get clefBassDescription => 'F clef';

  @override
  String get clefAltoDescription => 'C clef on line 3';

  @override
  String get clefTenorDescription => 'C clef on line 4';

  @override
  String get studio => 'Studio';

  @override
  String get practice => 'Practice';

  @override
  String get exercise => 'Exercise';

  @override
  String get instrument => 'Instrument';

  @override
  String get sightReading => 'Sight reading';

  @override
  String get practiceHint => 'Read a note. Play it. Find your own rhythm.';

  @override
  String get pressPianoKey => 'Play a key on the piano';

  @override
  String get nextNoteAction => 'Next note';

  @override
  String get useAnyOctave => 'Use any octave';

  @override
  String get readyToPractice => 'Ready to practice';

  @override
  String get midiConnected => 'MIDI connected';

  @override
  String get connecting => 'Connecting…';

  @override
  String get muteSound => 'Mute sound';

  @override
  String get enableSound => 'Enable sound';

  @override
  String correctAnswer(String note) {
    return '$note · Correct';
  }

  @override
  String tryAgain(String note) {
    return 'Played $note. Try again.';
  }

  @override
  String majorKey(String tonic) {
    return '$tonic major';
  }

  @override
  String minorKey(String tonic) {
    return '$tonic minor';
  }

  @override
  String selectedCount(int count, int total) {
    return 'Selected $count / $total';
  }

  @override
  String get yourExercise => 'Your exercise';

  @override
  String get exerciseHint => 'Choose one or more clefs and keys to practise.';

  @override
  String get readyExercises => 'Ready-made exercises';

  @override
  String get readyExercisesHint =>
      'Choose an exercise or customize your own below.';

  @override
  String get presetFirstNotes => 'First five notes';

  @override
  String get presetFirstNotesHint =>
      'Five notes in treble clef, no accidentals.';

  @override
  String get presetTreble => 'Treble clef';

  @override
  String get presetTrebleHint =>
      'All notes on the treble staff, no ledger lines.';

  @override
  String get presetBass => 'Bass clef';

  @override
  String get presetBassHint => 'All notes on the bass staff, no ledger lines.';

  @override
  String get startExercise => 'Start exercise';

  @override
  String get noteProgression => 'Next note';

  @override
  String get automaticAdvance => 'Automatically';

  @override
  String get manualAdvance => 'Manually';

  @override
  String get manualAdvanceHint =>
      'The correct answer stays on screen until you press “Next note”.';

  @override
  String get manualAnswerReady =>
      'Take your time. Press “Next note” when you are ready.';

  @override
  String get yourInstrument => 'Your instrument';

  @override
  String get instrumentHint => 'A practice space for a keyboard of any size.';

  @override
  String get yourAtmosphere => 'Your atmosphere';

  @override
  String get atmosphereHint =>
      'A calm backdrop. A clear note. A familiar instrument.';

  @override
  String get changesSaved => 'Changes are saved automatically';

  @override
  String get continuePractice => 'Continue practice';

  @override
  String get toPractice => 'To practice';

  @override
  String get staffRange => 'Staff range';

  @override
  String get noteNames => 'Note names';

  @override
  String get autoAdvance => 'Auto advance';

  @override
  String combinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count combinations · Random order',
      one: '1 combination · Random order',
    );
    return '$_temp0';
  }

  @override
  String get ledgerLinesBelow => 'Ledger lines below';

  @override
  String get ledgerLinesAbove => 'Ledger lines above';

  @override
  String notesRange(String low, String high) {
    return 'Notes: $low — $high';
  }

  @override
  String get notationRussian => 'Russian · До Ре Ми';

  @override
  String get notationEnglish => 'English · C D E F G A B';

  @override
  String get notationGerman => 'German · C D E F G A H';

  @override
  String get notationSolfege => 'Solfège · Do Re Mi';

  @override
  String get notationNumeric => 'Numeric · 1 2 3 4 5 6 7';

  @override
  String get livePreview => 'LIVE PREVIEW';

  @override
  String get advanceDelayHint =>
      'Pause after a correct answer. Zero advances immediately.';

  @override
  String get inputSource => 'Input source';

  @override
  String get checkAnswer => 'How to check your answer';

  @override
  String get instrumentProfile => 'Instrument profile';

  @override
  String get keyboardRange => 'Keyboard range';

  @override
  String get rangeNotSet => 'Not set';

  @override
  String get cancel => 'Cancel';

  @override
  String get calibrateAgain => 'Calibrate again';

  @override
  String get setKeyboardRange => 'Set keyboard range';

  @override
  String get clearRange => 'Clear range';

  @override
  String get searching => 'Searching…';

  @override
  String get inputSourceHint => 'On-screen piano or MIDI keyboard';

  @override
  String get noMidiDevicesReady =>
      'No MIDI devices found. The on-screen piano is ready to play.';

  @override
  String get selectMidiDeviceReady =>
      'The on-screen piano is ready. Select a MIDI device to connect.';

  @override
  String get lowestKey => 'Lowest key';

  @override
  String get highestKey => 'Highest key';

  @override
  String get calibratedRangeHint =>
      'Key range mode limits exercises to these keys.';

  @override
  String get calibrationHint =>
      'Two key presses will define the full range of your keyboard.';

  @override
  String get themePaper => 'Paper';

  @override
  String get themeNight => 'Night';

  @override
  String get themeRose => 'Dark Rose';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get keyLabelsAll => 'All';

  @override
  String get keyLabelsCOnly => 'C only';

  @override
  String get keyLabelsHide => 'Hide';

  @override
  String tryAgainOctaveHigher(String note) {
    return 'Played $note · Right note, play higher ↑';
  }

  @override
  String tryAgainOctaveLower(String note) {
    return 'Played $note · Right note, play lower ↓';
  }

  @override
  String tryAgainKeySignature(String note) {
    return 'Played $note · Check the key signature.';
  }

  @override
  String get midiMonitorIdle => 'Waiting for MIDI note…';

  @override
  String get openExerciseSettings => 'All exercise settings…';

  @override
  String get soundHint => 'Play piano sounds as you press the keys.';

  @override
  String get noAccidentals => 'No accidentals';

  @override
  String get restoreKeyboardZoom => 'Restore keyboard zoom';

  @override
  String get fitAllKeys => 'Fit all 88 keys';

  @override
  String get allKeys => 'All 88 keys';

  @override
  String get fit88 => 'Fit 88';

  @override
  String get previousOctave => 'Previous octave';

  @override
  String get nextOctave => 'Next octave';

  @override
  String showOctave(int octave) {
    return 'Show octave $octave';
  }

  @override
  String get fullKeyboardRange => 'A0 — C8 · 88 keys';

  @override
  String get mouseOrTouch => 'Mouse or touch';

  @override
  String get preferencesSaveFailed =>
      'Your changes apply now, but could not be saved for the next launch.';

  @override
  String get retryAction => 'Retry';
}
