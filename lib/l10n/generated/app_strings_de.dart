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
  String get noteProgression => 'Nächste Note';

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
}
