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
  String get noPlayableNotesInSelectedOctaves =>
      'The selected octaves contain no notes for this exercise. Select other octaves below the keyboard or change the note range in Exercise settings.';

  @override
  String get selectAllOctaves => 'Select all octaves';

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
  String get noteProgression => 'Next task';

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
  String get exerciseOctaves => 'Exercise octaves';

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
  String get pianoKeyLabels => 'Piano key labels';

  @override
  String get keyLabelsAll => 'All';

  @override
  String get keyLabelsCOnly => 'C only';

  @override
  String get keyLabelsHide => 'Off';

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
  String get soundHint => 'Enable built-in piano audio.';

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

  @override
  String get allMidiDevices => 'All MIDI devices';

  @override
  String get playOnMidi => 'Play the note on your MIDI keyboard.';

  @override
  String get accidentals => 'Accidentals';

  @override
  String get accidentalsKeyOnly => 'Key signature only';

  @override
  String get accidentalsChromatic => 'Accidentals ♯ ♭ ♮';

  @override
  String tryAgainAccidental(String note) {
    return 'Played $note · Check the accidental.';
  }

  @override
  String get exerciseFormat => 'Exercise format';

  @override
  String get modeNotes => 'Single notes';

  @override
  String get modeChordsStaff => 'Chords · Staff';

  @override
  String get modeChordsSymbol => 'Chords · Symbols';

  @override
  String get chordTypes => 'Chord types';

  @override
  String get chordMajor => 'Major';

  @override
  String get chordMinor => 'Minor';

  @override
  String get chordDiminished => 'Diminished';

  @override
  String get chordAugmented => 'Augmented';

  @override
  String get chordDominant7 => 'Dominant 7';

  @override
  String get chordMajor7 => 'Major 7';

  @override
  String get chordMinor7 => 'Minor 7';

  @override
  String get chordInversions => 'Inversions';

  @override
  String get inversionRoot => 'Root position';

  @override
  String get inversionFirst => '1st inversion';

  @override
  String get inversionSecond => '2nd inversion';

  @override
  String get voicingAnyInversion => 'Any inversion';

  @override
  String get voicingSlashBass => 'Match bass (C/E)';

  @override
  String get presetDiatonicTriads => 'Key triads';

  @override
  String get presetDiatonicTriadsHint =>
      'Major, minor and diminished triads in root position, C major.';

  @override
  String get presetTriadInversions => 'Triad inversions';

  @override
  String get presetTriadInversionsHint =>
      'Root position, 1st and 2nd inversions in treble clef.';

  @override
  String get presetSeventhChords => 'Seventh chords';

  @override
  String get presetSeventhChordsHint =>
      'Dominant, major and minor seventh chords with inversions.';

  @override
  String get listenChord => 'Listen';

  @override
  String get revealNotes => 'Show notes';

  @override
  String get hideNotes => 'Hide notes';

  @override
  String get clearSelection => 'Clear';

  @override
  String get nextChordAction => 'Next chord';

  @override
  String get pressChordKeys => 'Select the chord keys on the piano';

  @override
  String get playChordOnMidi => 'Hold the chord on your MIDI keyboard.';

  @override
  String playChordOnDevice(String name) {
    return 'Hold the chord on $name.';
  }

  @override
  String chordProgressFeedback(String notes, int matched, int total) {
    return 'Held: $notes ($matched/$total)';
  }

  @override
  String chordWrongNotesFeedback(String notes) {
    return 'Outside chord: $notes · Try again.';
  }

  @override
  String get chordWrongOctaveFeedback =>
      'Right chord tones, match the written octave and voicing.';

  @override
  String chordWrongBassFeedback(String bass) {
    return 'Right chord, place $bass in the bass.';
  }

  @override
  String get chordCategoryTriads => 'Triads & suspended';

  @override
  String get chordCategorySevenths => 'Sixths & sevenths';

  @override
  String get chordCategoryNinths => 'Ninth chords';

  @override
  String get chordSus2 => 'Suspended 2';

  @override
  String get chordSus4 => 'Suspended 4';

  @override
  String get chordSixth => 'Major 6';

  @override
  String get chordMinor6 => 'Minor 6';

  @override
  String get chordHalfDiminished7 => 'Half-diminished 7';

  @override
  String get chordDiminished7 => 'Diminished 7';

  @override
  String get chordMinorMajor7 => 'Minor-major 7';

  @override
  String get chordAugmented7 => 'Augmented 7';

  @override
  String get chordAdd9 => 'Add 9';

  @override
  String get chordDominant9 => 'Dominant 9';

  @override
  String get chordMajor9 => 'Major 9';

  @override
  String get chordMinor9 => 'Minor 9';

  @override
  String get inversionThird => '3rd inversion';

  @override
  String chordPlayedRecognizedFeedback(String chord, String notes) {
    return 'Played $chord ($notes) · Try again.';
  }

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get bluetoothMidiHint => 'Connect a wireless Bluetooth MIDI keyboard.';

  @override
  String get bluetoothMidiUnavailable =>
      'Bluetooth MIDI requires a physical iPhone or iPad.';

  @override
  String get metronome => 'Metronome';

  @override
  String get startMetronome => 'Start metronome';

  @override
  String get stopMetronome => 'Stop metronome';

  @override
  String metronomeTempo(int bpm) {
    return '$bpm BPM';
  }

  @override
  String get tapTempo => 'Tap';

  @override
  String get metronomeAccent => 'Accent';

  @override
  String get metronomeAccentOff => 'Off';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get showKeyboard => 'Show keyboard';

  @override
  String get hideKeyboard => 'Hide keyboard';

  @override
  String get chordWrongVoicingFeedback =>
      'Right chord tones, match the written inversion.';

  @override
  String get modeNotesShort => 'Notes';

  @override
  String get modeChordQuiz => 'Quiz';

  @override
  String get modeChordsStaffShort => 'Chords';

  @override
  String get modeChordsSymbolShort => 'Symbols';

  @override
  String get doneAction => 'Done';

  @override
  String get chordQuizPrompt => 'Choose the matching chord symbol';

  @override
  String chordQuizWrongFeedback(String chord) {
    return '$chord · Try again.';
  }

  @override
  String get playPrompt => 'Play note / chord';

  @override
  String get playPromptHint => 'Sound each note or chord when it appears.';

  @override
  String get playAnswer => 'Play answer';

  @override
  String get playAnswerHint => 'Sound notes and chords when you answer.';

  @override
  String get modeEarNotes => 'Ear training: notes';

  @override
  String get modeEarNotesShort => 'Ear · Notes';

  @override
  String get modeEarChords => 'Ear training: chords';

  @override
  String get modeEarChordsShort => 'Ear · Chords';

  @override
  String get listenNote => 'Listen';

  @override
  String get earNotesPrompt => 'Listen and identify the note';

  @override
  String get earChordsPrompt => 'Listen and identify the chord';

  @override
  String get earNotesSoundOffMessage =>
      'To identify a note by ear, you need to turn on sound';

  @override
  String get earChordsSoundOffMessage =>
      'To identify a chord by ear, you need to turn on sound';
}
