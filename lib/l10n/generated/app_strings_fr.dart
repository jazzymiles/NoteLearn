// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppStringsFr extends AppStrings {
  AppStringsFr([String locale = 'fr']) : super(locale);

  @override
  String playOnDevice(String name) {
    return 'Jouez la note sur $name.';
  }

  @override
  String get noPlayableNotes =>
      'Aucune note disponible dans cette étendue. Modifiez la clé, l’étendue sur la portée ou le calibrage dans les réglages.';

  @override
  String get noPlayableNotesInSelectedOctaves =>
      'Les octaves sélectionnées ne contiennent aucune note de cet exercice. Sélectionnez d’autres octaves sous le clavier ou modifiez l’étendue des notes dans les réglages de l’exercice.';

  @override
  String get selectAllOctaves => 'Sélectionner toutes les octaves';

  @override
  String get midiConnectionFailed =>
      'Connexion MIDI impossible. Le clavier à l’écran reste disponible.';

  @override
  String get staffHint =>
      'Lisez la note et jouez-la sur un clavier MIDI ou sur le clavier à l’écran.';

  @override
  String get revealHint => 'Voir la note';

  @override
  String get hideHint => 'Masquer la note';

  @override
  String get refresh => 'Actualiser';

  @override
  String get appearance => 'Apparence';

  @override
  String get sound => 'Son du piano';

  @override
  String get validationAnyOctave => 'Toute octave';

  @override
  String get validationExact => 'Exacte';

  @override
  String get validationKeyRange => 'Étendue';

  @override
  String get validationAnyOctaveHint =>
      'La bonne note est acceptée dans n’importe quelle octave.';

  @override
  String get validationExactHint =>
      'La note et l’octave doivent correspondre à celles écrites.';

  @override
  String get validationKeyRangeHint =>
      'Les notes sont générées uniquement dans l’étendue jouable.';

  @override
  String get pressLowestKey => 'Appuyez sur la touche la plus à gauche.';

  @override
  String get pressHighestKey =>
      'Appuyez maintenant sur la touche la plus à droite.';

  @override
  String get connectMidiToCalibrate =>
      'Connectez un clavier MIDI pour le calibrage.';

  @override
  String get immediately => 'Immédiatement';

  @override
  String delaySeconds(String value) {
    return '$value s';
  }

  @override
  String get clef => 'Clé';

  @override
  String get key => 'Tonalité';

  @override
  String get onScreenKeyboard => 'Clavier à l’écran';

  @override
  String get midiInputFallback => 'Entrée MIDI';

  @override
  String get clefTreble => 'Sol';

  @override
  String get clefBass => 'Fa';

  @override
  String get clefAlto => 'Ut 3';

  @override
  String get clefTenor => 'Ut 4';

  @override
  String get clefTrebleDescription => 'Clé de sol';

  @override
  String get clefBassDescription => 'Clé de fa';

  @override
  String get clefAltoDescription => 'Clé d’ut sur la 3e ligne';

  @override
  String get clefTenorDescription => 'Clé d’ut sur la 4e ligne';

  @override
  String get studio => 'Studio';

  @override
  String get practice => 'Pratique';

  @override
  String get exercise => 'Exercice';

  @override
  String get instrument => 'Instrument';

  @override
  String get sightReading => 'Lecture à vue';

  @override
  String get practiceHint =>
      'Lisez une note. Jouez-la. Avancez à votre rythme.';

  @override
  String get pressPianoKey => 'Appuyez sur une touche du piano';

  @override
  String get nextNoteAction => 'Note suivante';

  @override
  String get useAnyOctave => 'Accepter toute octave';

  @override
  String get readyToPractice => 'Prêt à jouer';

  @override
  String get midiConnected => 'MIDI connecté';

  @override
  String get connecting => 'Connexion…';

  @override
  String get muteSound => 'Couper le son';

  @override
  String get enableSound => 'Activer le son';

  @override
  String correctAnswer(String note) {
    return '$note · Correct';
  }

  @override
  String tryAgain(String note) {
    return 'Vous avez joué $note. Réessayez.';
  }

  @override
  String majorKey(String tonic) {
    return '$tonic majeur';
  }

  @override
  String minorKey(String tonic) {
    return '$tonic mineur';
  }

  @override
  String selectedCount(int count, int total) {
    return 'Sélection : $count / $total';
  }

  @override
  String get yourExercise => 'Votre exercice';

  @override
  String get exerciseHint =>
      'Choisissez une ou plusieurs clés et tonalités à travailler.';

  @override
  String get readyExercises => 'Exercices prêts à jouer';

  @override
  String get readyExercisesHint =>
      'Choisissez un exercice ou personnalisez le vôtre ci-dessous.';

  @override
  String get presetFirstNotes => 'Les cinq premières notes';

  @override
  String get presetFirstNotesHint =>
      'Cinq notes en clé de sol, sans altérations.';

  @override
  String get presetTreble => 'Clé de sol';

  @override
  String get presetTrebleHint =>
      'Toutes les notes de la portée en clé de sol, sans lignes supplémentaires.';

  @override
  String get presetBass => 'Clé de fa';

  @override
  String get presetBassHint =>
      'Toutes les notes de la portée en clé de fa, sans lignes supplémentaires.';

  @override
  String get startExercise => 'Commencer l’exercice';

  @override
  String get noteProgression => 'Question suivante';

  @override
  String get automaticAdvance => 'Automatiquement';

  @override
  String get manualAdvance => 'Manuellement';

  @override
  String get manualAdvanceHint =>
      'La bonne réponse reste affichée jusqu’à ce que vous appuyiez sur « Note suivante ».';

  @override
  String get manualAnswerReady =>
      'Prenez votre temps. Appuyez sur « Note suivante » quand vous êtes prêt.';

  @override
  String get yourInstrument => 'Votre instrument';

  @override
  String get instrumentHint =>
      'Un espace de pratique pour les claviers de toutes tailles.';

  @override
  String get yourAtmosphere => 'Votre ambiance';

  @override
  String get atmosphereHint =>
      'Un cadre apaisant. Une note bien lisible. Un instrument familier.';

  @override
  String get changesSaved =>
      'Les modifications sont enregistrées automatiquement';

  @override
  String get continuePractice => 'Continuer à jouer';

  @override
  String get toPractice => 'Pratiquer';

  @override
  String get staffRange => 'Étendue sur la portée';

  @override
  String get noteNames => 'Noms des notes';

  @override
  String get autoAdvance => 'Passage automatique';

  @override
  String combinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count combinaisons · Ordre aléatoire',
      one: '1 combinaison · Ordre aléatoire',
    );
    return '$_temp0';
  }

  @override
  String get ledgerLinesBelow => 'Lignes supplémentaires en bas';

  @override
  String get ledgerLinesAbove => 'Lignes supplémentaires en haut';

  @override
  String notesRange(String low, String high) {
    return 'Notes : $low — $high';
  }

  @override
  String get notationRussian => 'Russe · До Ре Ми';

  @override
  String get notationEnglish => 'Anglaise · C D E F G A B';

  @override
  String get notationGerman => 'Allemande · C D E F G A H';

  @override
  String get notationSolfege => 'Solfège · Do Ré Mi';

  @override
  String get notationNumeric => 'Chiffres · 1 2 3 4 5 6 7';

  @override
  String get livePreview => 'APERÇU';

  @override
  String get advanceDelayHint =>
      'Pause après une réponse juste. À zéro, le passage est immédiat.';

  @override
  String get inputSource => 'Source d’entrée';

  @override
  String get checkAnswer => 'Vérification de la réponse';

  @override
  String get instrumentProfile => 'Profil de l’instrument';

  @override
  String get exerciseOctaves => 'Octaves de l’exercice';

  @override
  String get keyboardRange => 'Étendue du clavier';

  @override
  String get rangeNotSet => 'Non définie';

  @override
  String get cancel => 'Annuler';

  @override
  String get calibrateAgain => 'Recalibrer';

  @override
  String get setKeyboardRange => 'Définir l’étendue';

  @override
  String get clearRange => 'Réinitialiser l’étendue';

  @override
  String get searching => 'Recherche…';

  @override
  String get inputSourceHint => 'Piano à l’écran ou clavier MIDI';

  @override
  String get noMidiDevicesReady =>
      'Aucun appareil MIDI détecté. Le piano à l’écran est prêt.';

  @override
  String get selectMidiDeviceReady =>
      'Le piano à l’écran est prêt. Sélectionnez un appareil MIDI à connecter.';

  @override
  String get lowestKey => 'Touche la plus grave';

  @override
  String get highestKey => 'Touche la plus aiguë';

  @override
  String get calibratedRangeHint =>
      'Le mode Étendue limite les exercices à ces touches.';

  @override
  String get calibrationHint =>
      'Deux touches suffisent pour définir toute l’étendue de votre clavier.';

  @override
  String get themePaper => 'Papier';

  @override
  String get themeNight => 'Nuit';

  @override
  String get themeRose => 'Rose sombre';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get pianoKeyLabels => 'Noms des notes sur les touches';

  @override
  String get keyLabelsAll => 'Toutes';

  @override
  String get keyLabelsCOnly => 'Do seul';

  @override
  String get keyLabelsHide => 'Masquer';

  @override
  String tryAgainOctaveHigher(String note) {
    return 'Joué : $note · Bonne note, octave plus haut ↑';
  }

  @override
  String tryAgainOctaveLower(String note) {
    return 'Joué : $note · Bonne note, octave plus bas ↓';
  }

  @override
  String tryAgainKeySignature(String note) {
    return 'Joué : $note · Vérifiez l’armure.';
  }

  @override
  String get midiMonitorIdle => 'En attente d’une note MIDI…';

  @override
  String get openExerciseSettings => 'Tous les réglages de l’exercice…';

  @override
  String get soundHint =>
      'Écoutez le piano lorsque vous appuyez sur les touches.';

  @override
  String get noAccidentals => 'Sans altérations';

  @override
  String get restoreKeyboardZoom => 'Rétablir le zoom du clavier';

  @override
  String get fitAllKeys => 'Afficher les 88 touches';

  @override
  String get allKeys => 'Les 88 touches';

  @override
  String get fit88 => 'Voir 88';

  @override
  String get previousOctave => 'Octave précédente';

  @override
  String get nextOctave => 'Octave suivante';

  @override
  String showOctave(int octave) {
    return 'Afficher l’octave $octave';
  }

  @override
  String get fullKeyboardRange => 'A0 — C8 · 88 touches';

  @override
  String get mouseOrTouch => 'Souris ou toucher';

  @override
  String get preferencesSaveFailed =>
      'Les modifications sont appliquées, mais n’ont pas pu être enregistrées pour le prochain lancement.';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get allMidiDevices => 'Tous les appareils MIDI';

  @override
  String get playOnMidi => 'Jouez la note sur le clavier MIDI.';

  @override
  String get accidentals => 'Altérations';

  @override
  String get accidentalsKeyOnly => 'Armure seule';

  @override
  String get accidentalsChromatic => 'Avec ♯ ♭ ♮';

  @override
  String tryAgainAccidental(String note) {
    return 'Joué : $note · Vérifiez l’altération.';
  }

  @override
  String get exerciseFormat => 'Format de l’exercice';

  @override
  String get modeNotes => 'Notes';

  @override
  String get modeChordsStaff => 'Accords · Portée';

  @override
  String get modeChordsSymbol => 'Accords · Symbole';

  @override
  String get chordTypes => 'Types d’accords';

  @override
  String get chordMajor => 'Majeur';

  @override
  String get chordMinor => 'Mineur';

  @override
  String get chordDiminished => 'Diminué';

  @override
  String get chordAugmented => 'Augmenté';

  @override
  String get chordDominant7 => 'Dominante 7';

  @override
  String get chordMajor7 => 'Majeur 7';

  @override
  String get chordMinor7 => 'Mineur 7';

  @override
  String get chordInversions => 'Renversements';

  @override
  String get inversionRoot => 'État fondamental';

  @override
  String get inversionFirst => '1er renversement';

  @override
  String get inversionSecond => '2e renversement';

  @override
  String get voicingAnyInversion => 'Tout renversement';

  @override
  String get voicingSlashBass => 'Respecter la basse (C/E)';

  @override
  String get presetDiatonicTriads => 'Accords de la tonalité';

  @override
  String get presetDiatonicTriadsHint =>
      'Accords parfaits majeurs, mineurs et diminués en Do majeur.';

  @override
  String get presetTriadInversions => 'Renversements d’accords';

  @override
  String get presetTriadInversionsHint =>
      'État fondamental, 1er et 2e renversements en clé de sol.';

  @override
  String get presetSeventhChords => 'Accords de septième';

  @override
  String get presetSeventhChordsHint =>
      'Septièmes de dominante, majeures et mineures avec renversements.';

  @override
  String get listenChord => 'Écouter';

  @override
  String get revealNotes => 'Afficher les notes';

  @override
  String get hideNotes => 'Masquer les notes';

  @override
  String get clearSelection => 'Effacer';

  @override
  String get nextChordAction => 'Accord suivant';

  @override
  String get pressChordKeys => 'Sélectionnez les notes de l’accord au piano';

  @override
  String get playChordOnMidi => 'Maintenez l’accord sur le clavier MIDI.';

  @override
  String playChordOnDevice(String name) {
    return 'Maintenez l’accord sur $name.';
  }

  @override
  String chordProgressFeedback(String notes, int matched, int total) {
    return 'Maintenu : $notes ($matched/$total)';
  }

  @override
  String chordWrongNotesFeedback(String notes) {
    return 'Hors de l’accord : $notes · Réessayez.';
  }

  @override
  String get chordWrongOctaveFeedback =>
      'Bonnes notes, jouez dans l’octave et la position écrites.';

  @override
  String chordWrongBassFeedback(String bass) {
    return 'Bon accord, placez $bass à la basse.';
  }

  @override
  String get chordCategoryTriads => 'Accords de 3 sons & sus';

  @override
  String get chordCategorySevenths => 'Sixtes et septièmes';

  @override
  String get chordCategoryNinths => 'Accords de neuvième';

  @override
  String get chordSus2 => 'Suspendu 2';

  @override
  String get chordSus4 => 'Suspendu 4';

  @override
  String get chordSixth => 'Majeur 6';

  @override
  String get chordMinor6 => 'Mineur 6';

  @override
  String get chordHalfDiminished7 => 'Demi-diminué 7';

  @override
  String get chordDiminished7 => 'Diminué 7';

  @override
  String get chordMinorMajor7 => 'Mineur-majeur 7';

  @override
  String get chordAugmented7 => 'Augmenté 7';

  @override
  String get chordAdd9 => 'Add 9';

  @override
  String get chordDominant9 => 'Dominante 9';

  @override
  String get chordMajor9 => 'Majeur 9';

  @override
  String get chordMinor9 => 'Mineur 9';

  @override
  String get inversionThird => '3e renversement';

  @override
  String chordPlayedRecognizedFeedback(String chord, String notes) {
    return 'Joué : $chord ($notes) · Réessayez.';
  }

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get bluetoothMidiHint =>
      'Connecter un clavier MIDI sans fil par Bluetooth.';

  @override
  String get bluetoothMidiUnavailable =>
      'Le MIDI Bluetooth nécessite un iPhone ou un iPad physique.';

  @override
  String get metronome => 'Métronome';

  @override
  String get startMetronome => 'Démarrer le métronome';

  @override
  String get stopMetronome => 'Arrêter le métronome';

  @override
  String metronomeTempo(int bpm) {
    return '$bpm BPM';
  }

  @override
  String get tapTempo => 'Tap';

  @override
  String get metronomeAccent => 'Temps fort';

  @override
  String get metronomeAccentOff => 'Non';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get showKeyboard => 'Afficher le clavier';

  @override
  String get hideKeyboard => 'Masquer le clavier';

  @override
  String get chordWrongVoicingFeedback =>
      'Bonnes notes, jouez dans le renversement écrit.';

  @override
  String get modeNotesShort => 'Notes';

  @override
  String get modeChordQuiz => 'Quiz';

  @override
  String get modeChordsStaffShort => 'Accords';

  @override
  String get modeChordsSymbolShort => 'Symboles';

  @override
  String get doneAction => 'Terminé';

  @override
  String get chordQuizPrompt => 'Choisissez le chiffrage correspondant';

  @override
  String chordQuizWrongFeedback(String chord) {
    return '$chord · Réessayez.';
  }

  @override
  String get playPrompt => 'Jouer la note / l’accord';

  @override
  String get playPromptHint =>
      'Jouer chaque note ou accord dès son apparition.';

  @override
  String get playAnswer => 'Jouer la réponse';

  @override
  String get playAnswerHint =>
      'Jouer les notes et accords lors de votre réponse.';

  @override
  String get modeEarNotes => 'Oreille : notes';

  @override
  String get modeEarNotesShort => 'Oreille · Notes';

  @override
  String get modeEarChords => 'Oreille : accords';

  @override
  String get modeEarChordsShort => 'Oreille · Accords';

  @override
  String get listenNote => 'Écouter';

  @override
  String get earNotesPrompt => 'Écoutez et identifiez la note';

  @override
  String get earChordsPrompt => 'Écoutez et identifiez l’accord';

  @override
  String get earNotesSoundOffMessage =>
      'Pour identifier une note à l’oreille, vous devez activer le son';

  @override
  String get earChordsSoundOffMessage =>
      'Pour identifier un accord à l’oreille, vous devez activer le son';
}
