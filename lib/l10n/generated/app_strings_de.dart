// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppStringsDe extends AppStrings {
  AppStringsDe([String locale = 'de']) : super(locale);

  @override
  String playOnDevice(String name) {
    return 'Spiele die Note auf $name.';
  }

  @override
  String get noPlayableNotes =>
      'In diesem Bereich sind keine Noten spielbar. Ändere den Schlüssel, den Notenbereich oder die Kalibrierung in den Einstellungen.';

  @override
  String get noPlayableNotesInSelectedOctaves =>
      'In den ausgewählten Oktaven liegen keine Noten für diese Übung. Wähle unter der Klaviatur andere Oktaven oder ändere den Tonumfang in den Übungseinstellungen.';

  @override
  String get selectAllOctaves => 'Alle Oktaven auswählen';

  @override
  String get midiConnectionFailed =>
      'MIDI-Verbindung fehlgeschlagen. Die Bildschirmklaviatur ist verfügbar.';

  @override
  String get staffHint =>
      'Lies die Note und spiele sie über MIDI oder auf der Bildschirmklaviatur.';

  @override
  String get revealHint => 'Note anzeigen';

  @override
  String get hideHint => 'Note ausblenden';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get appearance => 'Darstellung';

  @override
  String get sound => 'Klavierklang';

  @override
  String get validationAnyOctave => 'Beliebige Oktave';

  @override
  String get validationExact => 'Exakt';

  @override
  String get validationKeyRange => 'Tonumfang';

  @override
  String get validationAnyOctaveHint =>
      'Der richtige Ton wird in jeder Oktave akzeptiert.';

  @override
  String get validationExactHint =>
      'Ton und notierte Oktave müssen übereinstimmen.';

  @override
  String get validationKeyRangeHint =>
      'Aufgaben werden nur im spielbaren Tonumfang erzeugt.';

  @override
  String get pressLowestKey => 'Drücke die Taste ganz links.';

  @override
  String get pressHighestKey => 'Drücke jetzt die Taste ganz rechts.';

  @override
  String get connectMidiToCalibrate =>
      'Verbinde ein MIDI-Keyboard zur Kalibrierung.';

  @override
  String get immediately => 'Sofort';

  @override
  String delaySeconds(String value) {
    return '$value Sek.';
  }

  @override
  String get clef => 'Notenschlüssel';

  @override
  String get key => 'Tonart';

  @override
  String get onScreenKeyboard => 'Bildschirmklaviatur';

  @override
  String get midiInputFallback => 'MIDI-Eingang';

  @override
  String get clefTreble => 'Violin';

  @override
  String get clefBass => 'Bass';

  @override
  String get clefAlto => 'Alt';

  @override
  String get clefTenor => 'Tenor';

  @override
  String get clefTrebleDescription => 'Violinschlüssel (G-Schlüssel)';

  @override
  String get clefBassDescription => 'Bassschlüssel (F-Schlüssel)';

  @override
  String get clefAltoDescription => 'Altschlüssel (C auf der 3. Linie)';

  @override
  String get clefTenorDescription => 'Tenorschlüssel (C auf der 4. Linie)';

  @override
  String get studio => 'Studio';

  @override
  String get practice => 'Üben';

  @override
  String get exercise => 'Übung';

  @override
  String get instrument => 'Instrument';

  @override
  String get sightReading => 'Vom Blatt lesen';

  @override
  String get practiceHint =>
      'Lies eine Note. Spiele sie. Finde deinen Rhythmus.';

  @override
  String get pressPianoKey => 'Drücke eine Klaviertaste';

  @override
  String get nextNoteAction => 'Nächste Note';

  @override
  String get useAnyOctave => 'Beliebige Oktave verwenden';

  @override
  String get readyToPractice => 'Bereit zum Üben';

  @override
  String get midiConnected => 'MIDI verbunden';

  @override
  String get connecting => 'Verbindung wird hergestellt…';

  @override
  String get muteSound => 'Ton ausschalten';

  @override
  String get enableSound => 'Ton einschalten';

  @override
  String correctAnswer(String note) {
    return '$note · Richtig';
  }

  @override
  String tryAgain(String note) {
    return 'Gespielt: $note. Versuche es noch einmal.';
  }

  @override
  String majorKey(String tonic) {
    return '$tonic-Dur';
  }

  @override
  String minorKey(String tonic) {
    return '$tonic-Moll';
  }

  @override
  String selectedCount(int count, int total) {
    return 'Ausgewählt: $count / $total';
  }

  @override
  String get yourExercise => 'Deine Übung';

  @override
  String get exerciseHint =>
      'Wähle einen oder mehrere Schlüssel und Tonarten zum Üben.';

  @override
  String get readyExercises => 'Fertige Übungen';

  @override
  String get readyExercisesHint =>
      'Wähle eine Übung oder stelle unten deine eigene zusammen.';

  @override
  String get presetFirstNotes => 'Die ersten fünf Noten';

  @override
  String get presetFirstNotesHint =>
      'Fünf Noten im Violinschlüssel, ohne Vorzeichen.';

  @override
  String get presetTreble => 'Violinschlüssel';

  @override
  String get presetTrebleHint =>
      'Alle Noten im Violinschlüssel innerhalb der Notenlinien, ohne Hilfslinien.';

  @override
  String get presetBass => 'Bassschlüssel';

  @override
  String get presetBassHint =>
      'Alle Noten im Bassschlüssel innerhalb der Notenlinien, ohne Hilfslinien.';

  @override
  String get startExercise => 'Übung starten';

  @override
  String get noteProgression => 'Nächste Aufgabe';

  @override
  String get automaticAdvance => 'Automatisch';

  @override
  String get manualAdvance => 'Manuell';

  @override
  String get manualAdvanceHint =>
      'Die richtige Antwort bleibt sichtbar, bis du auf „Nächste Note“ drückst.';

  @override
  String get manualAnswerReady =>
      'Lass dir Zeit. Drücke auf „Nächste Note“, wenn du bereit bist.';

  @override
  String get yourInstrument => 'Dein Instrument';

  @override
  String get instrumentHint => 'Ein Übungsraum für Klaviaturen jeder Größe.';

  @override
  String get yourAtmosphere => 'Deine Atmosphäre';

  @override
  String get atmosphereHint =>
      'Ein ruhiger Hintergrund. Eine klare Note. Ein vertrautes Instrument.';

  @override
  String get changesSaved => 'Änderungen werden automatisch gespeichert';

  @override
  String get continuePractice => 'Weiterüben';

  @override
  String get toPractice => 'Zum Üben';

  @override
  String get staffRange => 'Notenbereich';

  @override
  String get noteNames => 'Notennamen';

  @override
  String get autoAdvance => 'Automatisch weiter';

  @override
  String combinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kombinationen · Zufällige Reihenfolge',
      one: '1 Kombination · Zufällige Reihenfolge',
    );
    return '$_temp0';
  }

  @override
  String get ledgerLinesBelow => 'Hilfslinien unten';

  @override
  String get ledgerLinesAbove => 'Hilfslinien oben';

  @override
  String notesRange(String low, String high) {
    return 'Noten: $low — $high';
  }

  @override
  String get notationRussian => 'Russisch · До Ре Ми';

  @override
  String get notationEnglish => 'Englisch · C D E F G A B';

  @override
  String get notationGerman => 'Deutsch · C D E F G A H';

  @override
  String get notationSolfege => 'Solmisation · Do Re Mi';

  @override
  String get notationNumeric => 'Zahlen · 1 2 3 4 5 6 7';

  @override
  String get livePreview => 'VORSCHAU';

  @override
  String get advanceDelayHint =>
      'Pause nach einer richtigen Antwort. Bei null geht es sofort weiter.';

  @override
  String get inputSource => 'Eingabequelle';

  @override
  String get checkAnswer => 'So wird deine Antwort geprüft';

  @override
  String get instrumentProfile => 'Instrumentenprofil';

  @override
  String get exerciseOctaves => 'Oktaven der Übung';

  @override
  String get keyboardRange => 'Tonumfang der Klaviatur';

  @override
  String get rangeNotSet => 'Nicht festgelegt';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get calibrateAgain => 'Erneut kalibrieren';

  @override
  String get setKeyboardRange => 'Tonumfang festlegen';

  @override
  String get clearRange => 'Tonumfang zurücksetzen';

  @override
  String get searching => 'Suche läuft…';

  @override
  String get inputSourceHint => 'Bildschirmklaviatur oder MIDI-Keyboard';

  @override
  String get noMidiDevicesReady =>
      'Keine MIDI-Geräte gefunden. Die Bildschirmklaviatur ist spielbereit.';

  @override
  String get selectMidiDeviceReady =>
      'Die Bildschirmklaviatur ist bereit. Wähle ein MIDI-Gerät zum Verbinden.';

  @override
  String get lowestKey => 'Tiefste Taste';

  @override
  String get highestKey => 'Höchste Taste';

  @override
  String get calibratedRangeHint =>
      'Im Modus „Tonumfang“ sind die Übungen auf diese Tasten begrenzt.';

  @override
  String get calibrationHint =>
      'Zwei Tastendrücke legen den gesamten Tonumfang deiner Klaviatur fest.';

  @override
  String get themePaper => 'Papier';

  @override
  String get themeNight => 'Nacht';

  @override
  String get themeRose => 'Dunkelrosa';

  @override
  String get themeGraphite => 'Graphit';

  @override
  String get pianoKeyLabels => 'Beschriftung der Klaviertasten';

  @override
  String get keyLabelsAll => 'Alle';

  @override
  String get keyLabelsCOnly => 'Nur C';

  @override
  String get keyLabelsHide => 'Aus';

  @override
  String tryAgainOctaveHigher(String note) {
    return 'Gespielt: $note · Richtiger Ton, Oktave höher ↑';
  }

  @override
  String tryAgainOctaveLower(String note) {
    return 'Gespielt: $note · Richtiger Ton, Oktave tiefer ↓';
  }

  @override
  String tryAgainKeySignature(String note) {
    return 'Gespielt: $note · Vorzeichen beachten.';
  }

  @override
  String get midiMonitorIdle => 'Warte auf MIDI-Note…';

  @override
  String get openExerciseSettings => 'Alle Übungseinstellungen…';

  @override
  String get soundHint => 'Klavierklänge beim Drücken der Tasten abspielen.';

  @override
  String get noAccidentals => 'Keine Vorzeichen';

  @override
  String get restoreKeyboardZoom => 'Klaviaturzoom wiederherstellen';

  @override
  String get fitAllKeys => 'Alle 88 Tasten einpassen';

  @override
  String get allKeys => 'Alle 88 Tasten';

  @override
  String get fit88 => 'Alle 88';

  @override
  String get previousOctave => 'Vorherige Oktave';

  @override
  String get nextOctave => 'Nächste Oktave';

  @override
  String showOctave(int octave) {
    return 'Oktave $octave anzeigen';
  }

  @override
  String get fullKeyboardRange => 'A0 — C8 · 88 Tasten';

  @override
  String get mouseOrTouch => 'Maus oder Touch';

  @override
  String get preferencesSaveFailed =>
      'Die Änderungen gelten jetzt, konnten aber nicht für den nächsten Start gespeichert werden.';

  @override
  String get retryAction => 'Erneut versuchen';

  @override
  String get allMidiDevices => 'Alle MIDI-Geräte';

  @override
  String get playOnMidi => 'Spiele die Note auf dem MIDI-Keyboard.';

  @override
  String get accidentals => 'Versetzungszeichen';

  @override
  String get accidentalsKeyOnly => 'Nur Vorzeichen';

  @override
  String get accidentalsChromatic => 'Mit ♯ ♭ ♮';

  @override
  String tryAgainAccidental(String note) {
    return 'Gespielt: $note · Versetzungszeichen beachten.';
  }

  @override
  String get exerciseFormat => 'Übungsformat';

  @override
  String get modeNotes => 'Einzelnoten';

  @override
  String get modeChordsStaff => 'Akkorde · Noten';

  @override
  String get modeChordsSymbol => 'Akkorde · Symbole';

  @override
  String get chordTypes => 'Akkordtypen';

  @override
  String get chordMajor => 'Dur';

  @override
  String get chordMinor => 'Moll';

  @override
  String get chordDiminished => 'Vermindert';

  @override
  String get chordAugmented => 'Übermäßig';

  @override
  String get chordDominant7 => 'Dominant 7';

  @override
  String get chordMajor7 => 'Major 7';

  @override
  String get chordMinor7 => 'Moll 7';

  @override
  String get chordInversions => 'Umkehrungen';

  @override
  String get inversionRoot => 'Grundstellung';

  @override
  String get inversionFirst => '1. Umkehrung';

  @override
  String get inversionSecond => '2. Umkehrung';

  @override
  String get voicingAnyInversion => 'Beliebige Lage';

  @override
  String get voicingSlashBass => 'Bass beachten (C/E)';

  @override
  String get presetDiatonicTriads => 'Stufendreiklänge';

  @override
  String get presetDiatonicTriadsHint =>
      'Dur-, Moll- und verminderte Dreiklänge in Grundstellung, C-Dur.';

  @override
  String get presetTriadInversions => 'Dreiklangsumkehrungen';

  @override
  String get presetTriadInversionsHint =>
      'Grundstellung, Sext- und Quartsextakkorde im Violinschlüssel.';

  @override
  String get presetSeventhChords => 'Septakkorde';

  @override
  String get presetSeventhChordsHint =>
      'Dominant-, Major- und Mollseptakkorde mit Umkehrungen.';

  @override
  String get listenChord => 'Anhören';

  @override
  String get revealNotes => 'Noten zeigen';

  @override
  String get hideNotes => 'Noten ausblenden';

  @override
  String get clearSelection => 'Löschen';

  @override
  String get nextChordAction => 'Nächster Akkord';

  @override
  String get pressChordKeys => 'Wähle die Akkordtöne auf dem Klavier';

  @override
  String get playChordOnMidi => 'Halte den Akkord auf dem MIDI-Keyboard.';

  @override
  String playChordOnDevice(String name) {
    return 'Halte den Akkord auf $name.';
  }

  @override
  String chordProgressFeedback(String notes, int matched, int total) {
    return 'Gehalten: $notes ($matched/$total)';
  }

  @override
  String chordWrongNotesFeedback(String notes) {
    return 'Nicht im Akkord: $notes · Noch einmal.';
  }

  @override
  String get chordWrongOctaveFeedback =>
      'Richtige Akkordtöne, spiele die notierte Oktave und Lage.';

  @override
  String chordWrongBassFeedback(String bass) {
    return 'Richtiger Akkord, spiele $bass im Bass.';
  }

  @override
  String get chordCategoryTriads => 'Dreiklänge & Sus';

  @override
  String get chordCategorySevenths => 'Sext- & Septakkorde';

  @override
  String get chordCategoryNinths => 'Nonenakkorde';

  @override
  String get chordSus2 => 'Sus 2';

  @override
  String get chordSus4 => 'Sus 4';

  @override
  String get chordSixth => 'Dur 6';

  @override
  String get chordMinor6 => 'Moll 6';

  @override
  String get chordHalfDiminished7 => 'Halbvermindert 7';

  @override
  String get chordDiminished7 => 'Vermindert 7';

  @override
  String get chordMinorMajor7 => 'Moll-Major 7';

  @override
  String get chordAugmented7 => 'Übermäßig 7';

  @override
  String get chordAdd9 => 'Add 9';

  @override
  String get chordDominant9 => 'Dominant 9';

  @override
  String get chordMajor9 => 'Major 9';

  @override
  String get chordMinor9 => 'Moll 9';

  @override
  String get inversionThird => '3. Umkehrung';

  @override
  String chordPlayedRecognizedFeedback(String chord, String notes) {
    return 'Gespielt: $chord ($notes) · Noch einmal.';
  }

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get bluetoothMidiHint =>
      'Kabelloses Bluetooth-MIDI-Keyboard verbinden.';

  @override
  String get bluetoothMidiUnavailable =>
      'Bluetooth MIDI erfordert ein physisches iPhone oder iPad.';

  @override
  String get metronome => 'Metronom';

  @override
  String get startMetronome => 'Metronom starten';

  @override
  String get stopMetronome => 'Metronom stoppen';

  @override
  String metronomeTempo(int bpm) {
    return '$bpm BPM';
  }

  @override
  String get tapTempo => 'Tap';

  @override
  String get metronomeAccent => 'Betonung';

  @override
  String get metronomeAccentOff => 'Aus';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get showKeyboard => 'Tastatur einblenden';

  @override
  String get hideKeyboard => 'Tastatur ausblenden';

  @override
  String get chordWrongVoicingFeedback =>
      'Richtige Akkordtöne, spiele die notierte Umkehrung.';

  @override
  String get modeNotesShort => 'Noten';

  @override
  String get modeChordQuiz => 'Quiz';

  @override
  String get modeChordsStaffShort => 'Akkorde';

  @override
  String get modeChordsSymbolShort => 'Symbole';

  @override
  String get doneAction => 'Fertig';

  @override
  String get chordQuizPrompt => 'Wähle das passende Akkordsymbol';

  @override
  String chordQuizWrongFeedback(String chord) {
    return '$chord · Noch einmal.';
  }

  @override
  String get playPrompt => 'Note / Akkord abspielen';

  @override
  String get playPromptHint =>
      'Neue Noten oder Akkorde beim Erscheinen abspielen.';

  @override
  String get playAnswer => 'Antwort abspielen';

  @override
  String get playAnswerHint =>
      'Gespielte Noten und gewählte Akkorde wiedergeben.';

  @override
  String get modeEarNotes => 'Gehörbildung: Noten';

  @override
  String get modeEarNotesShort => 'Gehör · Noten';

  @override
  String get modeEarChords => 'Gehörbildung: Akkorde';

  @override
  String get modeEarChordsShort => 'Gehör · Akkorde';

  @override
  String get listenNote => 'Anhören';

  @override
  String get earNotesPrompt => 'Höre zu und bestimme die Note';

  @override
  String get earChordsPrompt => 'Höre zu und bestimme den Akkord';

  @override
  String get earNotesSoundOffMessage =>
      'Um eine Note nach Gehör zu bestimmen, musst du den Ton einschalten';

  @override
  String get earChordsSoundOffMessage =>
      'Um einen Akkord nach Gehör zu bestimmen, musst du den Ton einschalten';
}
