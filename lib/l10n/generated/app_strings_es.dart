// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppStringsEs extends AppStrings {
  AppStringsEs([String locale = 'es']) : super(locale);

  @override
  String playOnDevice(String name) {
    return 'Toca la nota en $name.';
  }

  @override
  String get noPlayableNotes =>
      'No hay notas disponibles en este rango. Cambia la clave, el rango del pentagrama o la calibración en los ajustes.';

  @override
  String get noPlayableNotesInSelectedOctaves =>
      'Las octavas seleccionadas no contienen notas de este ejercicio. Selecciona otras octavas debajo del teclado o cambia el rango de notas en los ajustes del ejercicio.';

  @override
  String get selectAllOctaves => 'Seleccionar todas las octavas';

  @override
  String get midiConnectionFailed =>
      'No se ha podido conectar el dispositivo MIDI. Puedes usar el teclado en pantalla.';

  @override
  String get staffHint =>
      'Lee la nota y tócala en un teclado MIDI o en el teclado en pantalla.';

  @override
  String get revealHint => 'Mostrar nota';

  @override
  String get hideHint => 'Ocultar nota';

  @override
  String get refresh => 'Actualizar';

  @override
  String get appearance => 'Apariencia';

  @override
  String get sound => 'Sonido de piano';

  @override
  String get validationAnyOctave => 'Cualquier octava';

  @override
  String get validationExact => 'Exacta';

  @override
  String get validationKeyRange => 'Rango';

  @override
  String get validationAnyOctaveHint =>
      'Se acepta la nota correcta en cualquier octava.';

  @override
  String get validationExactHint =>
      'La nota y la octava deben coincidir con las escritas.';

  @override
  String get validationKeyRangeHint =>
      'Solo se generan notas dentro del rango disponible.';

  @override
  String get pressLowestKey => 'Pulsa la tecla del extremo izquierdo.';

  @override
  String get pressHighestKey => 'Ahora pulsa la tecla del extremo derecho.';

  @override
  String get connectMidiToCalibrate =>
      'Conecta un teclado MIDI para calibrarlo.';

  @override
  String get immediately => 'Al instante';

  @override
  String delaySeconds(String value) {
    return '$value s';
  }

  @override
  String get clef => 'Clave';

  @override
  String get key => 'Tonalidad';

  @override
  String get onScreenKeyboard => 'Teclado en pantalla';

  @override
  String get midiInputFallback => 'Entrada MIDI';

  @override
  String get clefTreble => 'Sol';

  @override
  String get clefBass => 'Fa';

  @override
  String get clefAlto => 'Do 3.ª';

  @override
  String get clefTenor => 'Do 4.ª';

  @override
  String get clefTrebleDescription => 'Clave de sol';

  @override
  String get clefBassDescription => 'Clave de fa';

  @override
  String get clefAltoDescription => 'Clave de do en tercera línea';

  @override
  String get clefTenorDescription => 'Clave de do en cuarta línea';

  @override
  String get studio => 'Estudio';

  @override
  String get practice => 'Práctica';

  @override
  String get exercise => 'Ejercicio';

  @override
  String get instrument => 'Instrumento';

  @override
  String get sightReading => 'Lectura a primera vista';

  @override
  String get practiceHint => 'Lee una nota. Tócala. Sigue a tu ritmo.';

  @override
  String get pressPianoKey => 'Pulsa una tecla del piano';

  @override
  String get nextNoteAction => 'Siguiente nota';

  @override
  String get useAnyOctave => 'Usar cualquier octava';

  @override
  String get readyToPractice => 'Listo para practicar';

  @override
  String get midiConnected => 'MIDI conectado';

  @override
  String get connecting => 'Conectando…';

  @override
  String get muteSound => 'Silenciar';

  @override
  String get enableSound => 'Activar sonido';

  @override
  String correctAnswer(String note) {
    return '$note · Correcto';
  }

  @override
  String tryAgain(String note) {
    return 'Has tocado $note. Inténtalo de nuevo.';
  }

  @override
  String majorKey(String tonic) {
    return '$tonic mayor';
  }

  @override
  String minorKey(String tonic) {
    return '$tonic menor';
  }

  @override
  String selectedCount(int count, int total) {
    return 'Seleccionados: $count / $total';
  }

  @override
  String get yourExercise => 'Tu ejercicio';

  @override
  String get exerciseHint =>
      'Elige una o varias claves y tonalidades para practicar.';

  @override
  String get readyExercises => 'Ejercicios preparados';

  @override
  String get readyExercisesHint =>
      'Elige un ejercicio o personaliza el tuyo a continuación.';

  @override
  String get presetFirstNotes => 'Las primeras cinco notas';

  @override
  String get presetFirstNotesHint =>
      'Cinco notas en clave de sol, sin alteraciones.';

  @override
  String get presetTreble => 'Clave de sol';

  @override
  String get presetTrebleHint =>
      'Todas las notas del pentagrama en clave de sol, sin líneas adicionales.';

  @override
  String get presetBass => 'Clave de fa';

  @override
  String get presetBassHint =>
      'Todas las notas del pentagrama en clave de fa, sin líneas adicionales.';

  @override
  String get startExercise => 'Empezar ejercicio';

  @override
  String get noteProgression => 'Siguiente tarea';

  @override
  String get automaticAdvance => 'Automáticamente';

  @override
  String get manualAdvance => 'Manualmente';

  @override
  String get manualAdvanceHint =>
      'La respuesta correcta permanece en pantalla hasta que pulses «Siguiente nota».';

  @override
  String get manualAnswerReady =>
      'Tómate tu tiempo. Pulsa «Siguiente nota» cuando estés listo.';

  @override
  String get yourInstrument => 'Tu instrumento';

  @override
  String get instrumentHint =>
      'Un espacio de práctica para teclados de cualquier tamaño.';

  @override
  String get yourAtmosphere => 'Tu ambiente';

  @override
  String get atmosphereHint =>
      'Un fondo tranquilo. Una nota clara. Un instrumento familiar.';

  @override
  String get changesSaved => 'Los cambios se guardan automáticamente';

  @override
  String get continuePractice => 'Seguir practicando';

  @override
  String get toPractice => 'Practicar';

  @override
  String get staffRange => 'Rango del pentagrama';

  @override
  String get noteNames => 'Nombres de las notas';

  @override
  String get autoAdvance => 'Avance automático';

  @override
  String combinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count combinaciones · Orden aleatorio',
      one: '1 combinación · Orden aleatorio',
    );
    return '$_temp0';
  }

  @override
  String get ledgerLinesBelow => 'Líneas adicionales inferiores';

  @override
  String get ledgerLinesAbove => 'Líneas adicionales superiores';

  @override
  String notesRange(String low, String high) {
    return 'Notas: $low — $high';
  }

  @override
  String get notationRussian => 'Rusa · До Ре Ми';

  @override
  String get notationEnglish => 'Inglesa · C D E F G A B';

  @override
  String get notationGerman => 'Alemana · C D E F G A H';

  @override
  String get notationSolfege => 'Solfeo · Do Re Mi';

  @override
  String get notationNumeric => 'Numérica · 1 2 3 4 5 6 7';

  @override
  String get livePreview => 'VISTA PREVIA';

  @override
  String get advanceDelayHint =>
      'Pausa tras una respuesta correcta. Con cero, el avance es inmediato.';

  @override
  String get inputSource => 'Fuente de entrada';

  @override
  String get checkAnswer => 'Cómo comprobar la respuesta';

  @override
  String get instrumentProfile => 'Perfil del instrumento';

  @override
  String get exerciseOctaves => 'Octavas del ejercicio';

  @override
  String get keyboardRange => 'Rango del teclado';

  @override
  String get rangeNotSet => 'Sin definir';

  @override
  String get cancel => 'Cancelar';

  @override
  String get calibrateAgain => 'Volver a calibrar';

  @override
  String get setKeyboardRange => 'Definir rango';

  @override
  String get clearRange => 'Restablecer rango';

  @override
  String get searching => 'Buscando…';

  @override
  String get inputSourceHint => 'Piano en pantalla o teclado MIDI';

  @override
  String get noMidiDevicesReady =>
      'No se han encontrado dispositivos MIDI. El piano en pantalla está listo.';

  @override
  String get selectMidiDeviceReady =>
      'El piano en pantalla está listo. Selecciona un dispositivo MIDI para conectarlo.';

  @override
  String get lowestKey => 'Tecla más grave';

  @override
  String get highestKey => 'Tecla más aguda';

  @override
  String get calibratedRangeHint =>
      'El modo Rango limita los ejercicios a estas teclas.';

  @override
  String get calibrationHint =>
      'Dos pulsaciones definirán el rango completo de tu teclado.';

  @override
  String get themePaper => 'Papel';

  @override
  String get themeNight => 'Noche';

  @override
  String get themeRose => 'Rosa oscuro';

  @override
  String get themeGraphite => 'Grafito';

  @override
  String get pianoKeyLabels => 'Nombres de las notas en las teclas';

  @override
  String get keyLabelsAll => 'Todas';

  @override
  String get keyLabelsCOnly => 'Solo Do';

  @override
  String get keyLabelsHide => 'Ocultar';

  @override
  String tryAgainOctaveHigher(String note) {
    return 'Has tocado $note · Nota correcta, octava superior ↑';
  }

  @override
  String tryAgainOctaveLower(String note) {
    return 'Has tocado $note · Nota correcta, octava inferior ↓';
  }

  @override
  String tryAgainKeySignature(String note) {
    return 'Has tocado $note · Revisa la armadura.';
  }

  @override
  String get midiMonitorIdle => 'Esperando nota MIDI…';

  @override
  String get openExerciseSettings => 'Todos los ajustes del ejercicio…';

  @override
  String get soundHint => 'Escucha el piano al pulsar las teclas.';

  @override
  String get noAccidentals => 'Sin alteraciones';

  @override
  String get restoreKeyboardZoom => 'Restaurar zoom del teclado';

  @override
  String get fitAllKeys => 'Mostrar las 88 teclas';

  @override
  String get allKeys => 'Las 88 teclas';

  @override
  String get fit88 => 'Ver 88';

  @override
  String get previousOctave => 'Octava anterior';

  @override
  String get nextOctave => 'Octava siguiente';

  @override
  String showOctave(int octave) {
    return 'Mostrar octava $octave';
  }

  @override
  String get fullKeyboardRange => 'A0 — C8 · 88 teclas';

  @override
  String get mouseOrTouch => 'Ratón o toque';

  @override
  String get preferencesSaveFailed =>
      'Los cambios se aplican ahora, pero no se han podido guardar para el próximo inicio.';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get allMidiDevices => 'Todos los dispositivos MIDI';

  @override
  String get playOnMidi => 'Toca la nota en el teclado MIDI.';

  @override
  String get accidentals => 'Alteraciones';

  @override
  String get accidentalsKeyOnly => 'Solo armadura';

  @override
  String get accidentalsChromatic => 'Con ♯ ♭ ♮';

  @override
  String tryAgainAccidental(String note) {
    return 'Has tocado $note · Revisa la alteración.';
  }

  @override
  String get exerciseFormat => 'Formato del ejercicio';

  @override
  String get modeNotes => 'Notas';

  @override
  String get modeChordsStaff => 'Acordes · Pentagrama';

  @override
  String get modeChordsSymbol => 'Acordes · Símbolo';

  @override
  String get chordTypes => 'Tipos de acordes';

  @override
  String get chordMajor => 'Mayor';

  @override
  String get chordMinor => 'Menor';

  @override
  String get chordDiminished => 'Disminuido';

  @override
  String get chordAugmented => 'Aumentado';

  @override
  String get chordDominant7 => 'Dominante 7';

  @override
  String get chordMajor7 => 'Mayor 7';

  @override
  String get chordMinor7 => 'Menor 7';

  @override
  String get chordInversions => 'Inversiones';

  @override
  String get inversionRoot => 'Estado fundamental';

  @override
  String get inversionFirst => '1.ª inversión';

  @override
  String get inversionSecond => '2.ª inversión';

  @override
  String get voicingAnyInversion => 'Cualquier inversión';

  @override
  String get voicingSlashBass => 'Respetar bajo (C/E)';

  @override
  String get presetDiatonicTriads => 'Tríadas de la tonalidad';

  @override
  String get presetDiatonicTriadsHint =>
      'Tríadas mayores, menores y disminuidas en estado fundamental, Do mayor.';

  @override
  String get presetTriadInversions => 'Inversiones de tríadas';

  @override
  String get presetTriadInversionsHint =>
      'Estado fundamental, 1.ª y 2.ª inversión en clave de sol.';

  @override
  String get presetSeventhChords => 'Acordes de séptima';

  @override
  String get presetSeventhChordsHint =>
      'Acordes de séptima dominante, mayor y menor con inversiones.';

  @override
  String get listenChord => 'Escuchar';

  @override
  String get revealNotes => 'Mostrar notas';

  @override
  String get hideNotes => 'Ocultar notas';

  @override
  String get clearSelection => 'Borrar';

  @override
  String get nextChordAction => 'Siguiente acorde';

  @override
  String get pressChordKeys => 'Selecciona las notas del acorde en el piano';

  @override
  String get playChordOnMidi => 'Mantén el acorde en el teclado MIDI.';

  @override
  String playChordOnDevice(String name) {
    return 'Mantén el acorde en $name.';
  }

  @override
  String chordProgressFeedback(String notes, int matched, int total) {
    return 'Pulsado: $notes ($matched/$total)';
  }

  @override
  String chordWrongNotesFeedback(String notes) {
    return 'Fuera del acorde: $notes · Inténtalo de nuevo.';
  }

  @override
  String get chordWrongOctaveFeedback =>
      'Notas correctas, toca en la octava y disposición escritas.';

  @override
  String chordWrongBassFeedback(String bass) {
    return 'Acorde correcto, coloca $bass en el bajo.';
  }

  @override
  String get chordCategoryTriads => 'Tríadas y sus';

  @override
  String get chordCategorySevenths => 'Sextas y séptimas';

  @override
  String get chordCategoryNinths => 'Acordes de novena';

  @override
  String get chordSus2 => 'Suspendido 2';

  @override
  String get chordSus4 => 'Suspendido 4';

  @override
  String get chordSixth => 'Mayor 6';

  @override
  String get chordMinor6 => 'Menor 6';

  @override
  String get chordHalfDiminished7 => 'Semidisminuido 7';

  @override
  String get chordDiminished7 => 'Disminuido 7';

  @override
  String get chordMinorMajor7 => 'Menor-mayor 7';

  @override
  String get chordAugmented7 => 'Aumentado 7';

  @override
  String get chordAdd9 => 'Add 9';

  @override
  String get chordDominant9 => 'Dominante 9';

  @override
  String get chordMajor9 => 'Mayor 9';

  @override
  String get chordMinor9 => 'Menor 9';

  @override
  String get inversionThird => '3.ª inversión';

  @override
  String chordPlayedRecognizedFeedback(String chord, String notes) {
    return 'Has tocado $chord ($notes) · Inténtalo de nuevo.';
  }

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get bluetoothMidiHint =>
      'Conectar un teclado MIDI inalámbrico por Bluetooth.';

  @override
  String get bluetoothMidiUnavailable =>
      'Bluetooth MIDI requiere un iPhone o iPad físico.';

  @override
  String get metronome => 'Metrónomo';

  @override
  String get startMetronome => 'Iniciar metrónomo';

  @override
  String get stopMetronome => 'Detener metrónomo';

  @override
  String metronomeTempo(int bpm) {
    return '$bpm PPM';
  }

  @override
  String get tapTempo => 'Tap';

  @override
  String get metronomeAccent => 'Acento';

  @override
  String get metronomeAccentOff => 'No';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get showKeyboard => 'Mostrar teclado';

  @override
  String get hideKeyboard => 'Ocultar teclado';

  @override
  String get chordWrongVoicingFeedback =>
      'Notas correctas, toca en la inversión escrita.';

  @override
  String get modeNotesShort => 'Notas';

  @override
  String get modeChordQuiz => 'Quiz';

  @override
  String get modeChordsStaffShort => 'Acordes';

  @override
  String get modeChordsSymbolShort => 'Símbolos';

  @override
  String get doneAction => 'Listo';

  @override
  String get chordQuizPrompt => 'Elige el cifrado correcto del acorde';

  @override
  String chordQuizWrongFeedback(String chord) {
    return '$chord · Inténtalo de nuevo.';
  }

  @override
  String get playPrompt => 'Reproducir nota / acorde';

  @override
  String get playPromptHint => 'Sonar cada nota o acorde al aparecer.';

  @override
  String get playAnswer => 'Reproducir respuesta';

  @override
  String get playAnswerHint => 'Sonar las notas y acordes al responder.';

  @override
  String get modeEarNotes => 'Oído: notas';

  @override
  String get modeEarNotesShort => 'Oído · Notas';

  @override
  String get modeEarChords => 'Oído: acordes';

  @override
  String get modeEarChordsShort => 'Oído · Acordes';

  @override
  String get listenNote => 'Escuchar';

  @override
  String get earNotesPrompt => 'Escucha e identifica la nota';

  @override
  String get earChordsPrompt => 'Escucha e identifica el acorde';

  @override
  String get earNotesSoundOffMessage =>
      'Para identificar una nota de oído, debes activar el sonido';

  @override
  String get earChordsSoundOffMessage =>
      'Para identificar un acorde de oído, debes activar el sonido';
}
