// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppStringsIt extends AppStrings {
  AppStringsIt([String locale = 'it']) : super(locale);

  @override
  String playOnDevice(String name) {
    return 'Suona la nota su $name.';
  }

  @override
  String get noPlayableNotes =>
      'Nessuna nota disponibile in questa estensione. Modifica la chiave, l’estensione sul pentagramma o la calibrazione nelle impostazioni.';

  @override
  String get noPlayableNotesInSelectedOctaves =>
      'Le ottave selezionate non contengono note di questo esercizio. Seleziona altre ottave sotto la tastiera o cambia l’estensione delle note nelle impostazioni dell’esercizio.';

  @override
  String get selectAllOctaves => 'Seleziona tutte le ottave';

  @override
  String get midiConnectionFailed =>
      'Connessione MIDI non riuscita. Puoi usare la tastiera sullo schermo.';

  @override
  String get staffHint =>
      'Leggi la nota e suonala su una tastiera MIDI o sulla tastiera sullo schermo.';

  @override
  String get revealHint => 'Mostra nota';

  @override
  String get hideHint => 'Nascondi nota';

  @override
  String get refresh => 'Aggiorna';

  @override
  String get appearance => 'Aspetto';

  @override
  String get sound => 'Suono del piano';

  @override
  String get validationAnyOctave => 'Qualsiasi ottava';

  @override
  String get validationExact => 'Esatta';

  @override
  String get validationKeyRange => 'Estensione';

  @override
  String get validationAnyOctaveHint =>
      'La nota corretta viene accettata in qualsiasi ottava.';

  @override
  String get validationExactHint =>
      'La nota e l’ottava devono corrispondere a quelle scritte.';

  @override
  String get validationKeyRangeHint =>
      'Le note vengono generate solo nell’estensione disponibile.';

  @override
  String get pressLowestKey => 'Premi il tasto più a sinistra.';

  @override
  String get pressHighestKey => 'Ora premi il tasto più a destra.';

  @override
  String get connectMidiToCalibrate =>
      'Collega una tastiera MIDI per calibrarla.';

  @override
  String get immediately => 'Subito';

  @override
  String delaySeconds(String value) {
    return '$value s';
  }

  @override
  String get clef => 'Chiave';

  @override
  String get key => 'Tonalità';

  @override
  String get onScreenKeyboard => 'Tastiera sullo schermo';

  @override
  String get midiInputFallback => 'Ingresso MIDI';

  @override
  String get clefTreble => 'Violino';

  @override
  String get clefBass => 'Basso';

  @override
  String get clefAlto => 'Contralto';

  @override
  String get clefTenor => 'Tenore';

  @override
  String get clefTrebleDescription => 'Chiave di violino (sol)';

  @override
  String get clefBassDescription => 'Chiave di basso (fa)';

  @override
  String get clefAltoDescription => 'Chiave di contralto (do sulla 3ª linea)';

  @override
  String get clefTenorDescription => 'Chiave di tenore (do sulla 4ª linea)';

  @override
  String get studio => 'Studio';

  @override
  String get practice => 'Pratica';

  @override
  String get exercise => 'Esercizio';

  @override
  String get instrument => 'Strumento';

  @override
  String get sightReading => 'Lettura a prima vista';

  @override
  String get practiceHint => 'Leggi una nota. Suonala. Segui il tuo ritmo.';

  @override
  String get pressPianoKey => 'Premi un tasto del piano';

  @override
  String get nextNoteAction => 'Nota successiva';

  @override
  String get useAnyOctave => 'Usa qualsiasi ottava';

  @override
  String get readyToPractice => 'Pronto per esercitarti';

  @override
  String get midiConnected => 'MIDI collegato';

  @override
  String get connecting => 'Connessione…';

  @override
  String get muteSound => 'Disattiva audio';

  @override
  String get enableSound => 'Attiva audio';

  @override
  String correctAnswer(String note) {
    return '$note · Corretto';
  }

  @override
  String tryAgain(String note) {
    return 'Hai suonato $note. Riprova.';
  }

  @override
  String majorKey(String tonic) {
    return '$tonic maggiore';
  }

  @override
  String minorKey(String tonic) {
    return '$tonic minore';
  }

  @override
  String selectedCount(int count, int total) {
    return 'Selezionati: $count / $total';
  }

  @override
  String get yourExercise => 'Il tuo esercizio';

  @override
  String get exerciseHint =>
      'Scegli una o più chiavi e tonalità per esercitarti.';

  @override
  String get readyExercises => 'Esercizi pronti';

  @override
  String get readyExercisesHint =>
      'Scegli un esercizio o personalizza il tuo qui sotto.';

  @override
  String get presetFirstNotes => 'Le prime cinque note';

  @override
  String get presetFirstNotesHint =>
      'Cinque note in chiave di violino, senza alterazioni.';

  @override
  String get presetTreble => 'Chiave di violino';

  @override
  String get presetTrebleHint =>
      'Tutte le note sul pentagramma in chiave di violino, senza tagli addizionali.';

  @override
  String get presetBass => 'Chiave di basso';

  @override
  String get presetBassHint =>
      'Tutte le note sul pentagramma in chiave di basso, senza tagli addizionali.';

  @override
  String get startExercise => 'Inizia l’esercizio';

  @override
  String get noteProgression => 'Prossimo compito';

  @override
  String get automaticAdvance => 'Automaticamente';

  @override
  String get manualAdvance => 'Manualmente';

  @override
  String get manualAdvanceHint =>
      'La risposta corretta rimane sullo schermo finché non premi «Nota successiva».';

  @override
  String get manualAnswerReady =>
      'Prenditi il tuo tempo. Premi «Nota successiva» quando sei pronto.';

  @override
  String get yourInstrument => 'Il tuo strumento';

  @override
  String get instrumentHint =>
      'Uno spazio di pratica per tastiere di ogni dimensione.';

  @override
  String get yourAtmosphere => 'La tua atmosfera';

  @override
  String get atmosphereHint =>
      'Uno sfondo tranquillo. Una nota chiara. Uno strumento familiare.';

  @override
  String get changesSaved => 'Le modifiche vengono salvate automaticamente';

  @override
  String get continuePractice => 'Continua a esercitarti';

  @override
  String get toPractice => 'Esercitati';

  @override
  String get staffRange => 'Estensione sul pentagramma';

  @override
  String get noteNames => 'Nomi delle note';

  @override
  String get autoAdvance => 'Avanzamento automatico';

  @override
  String combinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count combinazioni · Ordine casuale',
      one: '1 combinazione · Ordine casuale',
    );
    return '$_temp0';
  }

  @override
  String get ledgerLinesBelow => 'Tagli addizionali inferiori';

  @override
  String get ledgerLinesAbove => 'Tagli addizionali superiori';

  @override
  String notesRange(String low, String high) {
    return 'Note: $low — $high';
  }

  @override
  String get notationRussian => 'Russa · До Ре Ми';

  @override
  String get notationEnglish => 'Inglese · C D E F G A B';

  @override
  String get notationGerman => 'Tedesca · C D E F G A H';

  @override
  String get notationSolfege => 'Solfeggio · Do Re Mi';

  @override
  String get notationNumeric => 'Numerica · 1 2 3 4 5 6 7';

  @override
  String get livePreview => 'ANTEPRIMA';

  @override
  String get advanceDelayHint =>
      'Pausa dopo una risposta corretta. Con zero, il passaggio è immediato.';

  @override
  String get inputSource => 'Sorgente di ingresso';

  @override
  String get checkAnswer => 'Come verificare la risposta';

  @override
  String get instrumentProfile => 'Profilo dello strumento';

  @override
  String get exerciseOctaves => 'Ottave dell’esercizio';

  @override
  String get keyboardRange => 'Estensione della tastiera';

  @override
  String get rangeNotSet => 'Non impostata';

  @override
  String get cancel => 'Annulla';

  @override
  String get calibrateAgain => 'Calibra di nuovo';

  @override
  String get setKeyboardRange => 'Imposta estensione';

  @override
  String get clearRange => 'Reimposta estensione';

  @override
  String get searching => 'Ricerca…';

  @override
  String get inputSourceHint => 'Piano sullo schermo o tastiera MIDI';

  @override
  String get noMidiDevicesReady =>
      'Nessun dispositivo MIDI trovato. Il piano sullo schermo è pronto.';

  @override
  String get selectMidiDeviceReady =>
      'Il piano sullo schermo è pronto. Seleziona un dispositivo MIDI da collegare.';

  @override
  String get lowestKey => 'Tasto più grave';

  @override
  String get highestKey => 'Tasto più acuto';

  @override
  String get calibratedRangeHint =>
      'La modalità Estensione limita gli esercizi a questi tasti.';

  @override
  String get calibrationHint =>
      'Bastano due tasti per definire l’intera estensione della tua tastiera.';

  @override
  String get themePaper => 'Carta';

  @override
  String get themeNight => 'Notte';

  @override
  String get themeRose => 'Rosa scuro';

  @override
  String get themeGraphite => 'Grafite';

  @override
  String get pianoKeyLabels => 'Nomi delle note sui tasti';

  @override
  String get keyLabelsAll => 'Tutte';

  @override
  String get keyLabelsCOnly => 'Solo Do';

  @override
  String get keyLabelsHide => 'Nascondi';

  @override
  String tryAgainOctaveHigher(String note) {
    return 'Suonato $note · Nota giusta, ottava più acuta ↑';
  }

  @override
  String tryAgainOctaveLower(String note) {
    return 'Suonato $note · Nota giusta, ottava più grave ↓';
  }

  @override
  String tryAgainKeySignature(String note) {
    return 'Suonato $note · Controlla l’armatura di chiave.';
  }

  @override
  String get midiMonitorIdle => 'In attesa di nota MIDI…';

  @override
  String get openExerciseSettings => 'Tutte le impostazioni dell’esercizio…';

  @override
  String get soundHint => 'Ascolta il piano quando premi i tasti.';

  @override
  String get noAccidentals => 'Senza alterazioni';

  @override
  String get restoreKeyboardZoom => 'Ripristina lo zoom della tastiera';

  @override
  String get fitAllKeys => 'Mostra tutti gli 88 tasti';

  @override
  String get allKeys => 'Tutti gli 88 tasti';

  @override
  String get fit88 => 'Vedi 88';

  @override
  String get previousOctave => 'Ottava precedente';

  @override
  String get nextOctave => 'Ottava successiva';

  @override
  String showOctave(int octave) {
    return 'Mostra ottava $octave';
  }

  @override
  String get fullKeyboardRange => 'A0 — C8 · 88 tasti';

  @override
  String get mouseOrTouch => 'Mouse o tocco';

  @override
  String get preferencesSaveFailed =>
      'Le modifiche sono attive, ma non è stato possibile salvarle per il prossimo avvio.';

  @override
  String get retryAction => 'Riprova';

  @override
  String get allMidiDevices => 'Tutti i dispositivi MIDI';

  @override
  String get playOnMidi => 'Suona la nota sulla tastiera MIDI.';

  @override
  String get accidentals => 'Alterazioni';

  @override
  String get accidentalsKeyOnly => 'Solo armatura';

  @override
  String get accidentalsChromatic => 'Con ♯ ♭ ♮';

  @override
  String tryAgainAccidental(String note) {
    return 'Suonato $note · Controlla l’alterazione.';
  }

  @override
  String get exerciseFormat => 'Formato dell’esercizio';

  @override
  String get modeNotes => 'Note';

  @override
  String get modeChordsStaff => 'Accordi · Pentagramma';

  @override
  String get modeChordsSymbol => 'Accordi · Simbolo';

  @override
  String get chordTypes => 'Tipi di accordi';

  @override
  String get chordMajor => 'Maggiore';

  @override
  String get chordMinor => 'Minore';

  @override
  String get chordDiminished => 'Diminuito';

  @override
  String get chordAugmented => 'Aumentato';

  @override
  String get chordDominant7 => 'Dominante 7';

  @override
  String get chordMajor7 => 'Maggiore 7';

  @override
  String get chordMinor7 => 'Minore 7';

  @override
  String get chordInversions => 'Rivolti';

  @override
  String get inversionRoot => 'Stato fondamentale';

  @override
  String get inversionFirst => '1º rivolto';

  @override
  String get inversionSecond => '2º rivolto';

  @override
  String get voicingAnyInversion => 'Qualsiasi rivolto';

  @override
  String get voicingSlashBass => 'Rispetta il basso (C/E)';

  @override
  String get presetDiatonicTriads => 'Triadi della tonalità';

  @override
  String get presetDiatonicTriadsHint =>
      'Triadi maggiori, minori e diminuite in stato fondamentale, Do maggiore.';

  @override
  String get presetTriadInversions => 'Rivolti delle triadi';

  @override
  String get presetTriadInversionsHint =>
      'Stato fondamentale, 1º e 2º rivolto in chiave di violino.';

  @override
  String get presetSeventhChords => 'Accordi di settima';

  @override
  String get presetSeventhChordsHint =>
      'Accordi di settima di dominante, maggiore e minore con rivolti.';

  @override
  String get listenChord => 'Ascolta';

  @override
  String get revealNotes => 'Mostra note';

  @override
  String get hideNotes => 'Nascondi note';

  @override
  String get clearSelection => 'Cancella';

  @override
  String get nextChordAction => 'Accordo successivo';

  @override
  String get pressChordKeys => 'Seleziona le note dell’accordo sul piano';

  @override
  String get playChordOnMidi => 'Tieni premuto l’accordo sulla tastiera MIDI.';

  @override
  String playChordOnDevice(String name) {
    return 'Tieni premuto l’accordo su $name.';
  }

  @override
  String chordProgressFeedback(String notes, int matched, int total) {
    return 'Premuto: $notes ($matched/$total)';
  }

  @override
  String chordWrongNotesFeedback(String notes) {
    return 'Fuori dall’accordo: $notes · Riprova.';
  }

  @override
  String get chordWrongOctaveFeedback =>
      'Note giuste, suona nell’ottava e posizione scritte.';

  @override
  String chordWrongBassFeedback(String bass) {
    return 'Accordo giusto, metti $bass al basso.';
  }

  @override
  String get chordCategoryTriads => 'Triadi e sus';

  @override
  String get chordCategorySevenths => 'Seste e settime';

  @override
  String get chordCategoryNinths => 'Accordi di nona';

  @override
  String get chordSus2 => 'Sospeso 2';

  @override
  String get chordSus4 => 'Sospeso 4';

  @override
  String get chordSixth => 'Maggiore 6';

  @override
  String get chordMinor6 => 'Minore 6';

  @override
  String get chordHalfDiminished7 => 'Semidiminuito 7';

  @override
  String get chordDiminished7 => 'Diminuito 7';

  @override
  String get chordMinorMajor7 => 'Minore-maggiore 7';

  @override
  String get chordAugmented7 => 'Aumentato 7';

  @override
  String get chordAdd9 => 'Add 9';

  @override
  String get chordDominant9 => 'Dominante 9';

  @override
  String get chordMajor9 => 'Maggiore 9';

  @override
  String get chordMinor9 => 'Minore 9';

  @override
  String get inversionThird => '3º rivolto';

  @override
  String chordPlayedRecognizedFeedback(String chord, String notes) {
    return 'Suonato $chord ($notes) · Riprova.';
  }

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get bluetoothMidiHint =>
      'Connetti una tastiera MIDI wireless tramite Bluetooth.';

  @override
  String get bluetoothMidiUnavailable =>
      'Il MIDI Bluetooth richiede un iPhone o un iPad fisico.';

  @override
  String get metronome => 'Metronomo';

  @override
  String get startMetronome => 'Avvia metronomo';

  @override
  String get stopMetronome => 'Ferma metronomo';

  @override
  String metronomeTempo(int bpm) {
    return '$bpm BPM';
  }

  @override
  String get tapTempo => 'Tap';

  @override
  String get metronomeAccent => 'Accento';

  @override
  String get metronomeAccentOff => 'Off';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get showKeyboard => 'Mostra tastiera';

  @override
  String get hideKeyboard => 'Nascondi tastiera';

  @override
  String get chordWrongVoicingFeedback =>
      'Note giuste, suona nel rivolto scritto.';

  @override
  String get modeNotesShort => 'Note';

  @override
  String get modeChordQuiz => 'Quiz';

  @override
  String get modeChordsStaffShort => 'Accordi';

  @override
  String get modeChordsSymbolShort => 'Simboli';

  @override
  String get doneAction => 'Fatto';

  @override
  String get chordQuizPrompt => 'Scegli la sigla corretta dell’accordo';

  @override
  String chordQuizWrongFeedback(String chord) {
    return '$chord · Riprova.';
  }

  @override
  String get playPrompt => 'Riproduci nota / accordo';

  @override
  String get playPromptHint => 'Suona ogni nota o accordo appena appare.';

  @override
  String get playAnswer => 'Riproduci risposta';

  @override
  String get playAnswerHint => 'Suona le note e gli accordi quando rispondi.';

  @override
  String get modeEarNotes => 'Orecchio: note';

  @override
  String get modeEarNotesShort => 'Orecchio · Note';

  @override
  String get modeEarChords => 'Orecchio: accordi';

  @override
  String get modeEarChordsShort => 'Orecchio · Accordi';

  @override
  String get listenNote => 'Ascolta';

  @override
  String get earNotesPrompt => 'Ascolta e identifica la nota';

  @override
  String get earChordsPrompt => 'Ascolta e identifica l’accordo';

  @override
  String get earNotesSoundOffMessage =>
      'Per identificare una nota a orecchio, devi attivare l’audio';

  @override
  String get earChordsSoundOffMessage =>
      'Per identificare un accordo a orecchio, devi attivare l’audio';
}
