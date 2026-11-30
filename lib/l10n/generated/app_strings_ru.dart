// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppStringsRu extends AppStrings {
  AppStringsRu([String locale = 'ru']) : super(locale);

  @override
  String playOnDevice(String name) {
    return 'Играйте ноту на $name.';
  }

  @override
  String get noPlayableNotes =>
      'В выбранном диапазоне нет доступных нот. Измените ключ, диапазон стана или калибровку в настройках.';

  @override
  String get noPlayableNotesInSelectedOctaves =>
      'В выбранных октавах нет нот для этого упражнения. Выберите другие октавы под клавиатурой или измените диапазон нот в настройках упражнения.';

  @override
  String get selectAllOctaves => 'Выбрать все октавы';

  @override
  String get midiConnectionFailed =>
      'Не удалось подключить MIDI. Доступна экранная клавиатура.';

  @override
  String get staffHint =>
      'Прочитайте ноту и сыграйте её на MIDI или экранной клавиатуре.';

  @override
  String get revealHint => 'Показать ответ';

  @override
  String get hideHint => 'Скрыть ответ';

  @override
  String get refresh => 'Обновить';

  @override
  String get appearance => 'Оформление';

  @override
  String get sound => 'Звук пианино';

  @override
  String get validationAnyOctave => 'Любая октава';

  @override
  String get validationExact => 'Точно';

  @override
  String get validationKeyRange => 'Диапазон';

  @override
  String get validationAnyOctaveHint =>
      'Засчитывается правильная клавиша в любой октаве.';

  @override
  String get validationExactHint => 'Нота и написанная октава должны совпасть.';

  @override
  String get validationKeyRangeHint =>
      'Задания создаются только в доступном диапазоне.';

  @override
  String get pressLowestKey => 'Нажмите крайнюю левую клавишу.';

  @override
  String get pressHighestKey => 'Теперь нажмите крайнюю правую клавишу.';

  @override
  String get connectMidiToCalibrate => 'Подключите MIDI для калибровки.';

  @override
  String get immediately => 'Сразу';

  @override
  String delaySeconds(String value) {
    return '$value сек';
  }

  @override
  String get clef => 'Ключ';

  @override
  String get key => 'Тональность';

  @override
  String get onScreenKeyboard => 'Экранная клавиатура';

  @override
  String get midiInputFallback => 'MIDI-ввод';

  @override
  String get clefTreble => 'Скрипичный';

  @override
  String get clefBass => 'Басовый';

  @override
  String get clefAlto => 'Альтовый';

  @override
  String get clefTenor => 'Теноровый';

  @override
  String get clefTrebleDescription => 'Ключ соль';

  @override
  String get clefBassDescription => 'Ключ фа';

  @override
  String get clefAltoDescription => 'Ключ до, 3 линия';

  @override
  String get clefTenorDescription => 'Ключ до, 4 линия';

  @override
  String get studio => 'Студия';

  @override
  String get practice => 'Практика';

  @override
  String get exercise => 'Упражнение';

  @override
  String get instrument => 'Инструмент';

  @override
  String get sightReading => 'Чтение с листа';

  @override
  String get practiceHint => 'Сыграйте ноту. Продолжайте в своём ритме.';

  @override
  String get pressPianoKey => 'Нажмите клавишу на пианино';

  @override
  String get nextNoteAction => 'Следующая нота';

  @override
  String get useAnyOctave => 'Выбрать любую октаву';

  @override
  String get readyToPractice => 'Готово к практике';

  @override
  String get midiConnected => 'MIDI подключён';

  @override
  String get connecting => 'Подключение…';

  @override
  String get muteSound => 'Выключить звук';

  @override
  String get enableSound => 'Включить звук';

  @override
  String correctAnswer(String note) {
    return '$note · Верно';
  }

  @override
  String tryAgain(String note) {
    return 'Сыграно $note. Попробуйте ещё.';
  }

  @override
  String majorKey(String tonic) {
    return '$tonic мажор';
  }

  @override
  String minorKey(String tonic) {
    return '$tonic минор';
  }

  @override
  String selectedCount(int count, int total) {
    return 'Выбрано $count / $total';
  }

  @override
  String get yourExercise => 'Ваше упражнение';

  @override
  String get exerciseHint =>
      'Выберите один или несколько ключей и тональностей.';

  @override
  String get readyExercises => 'Готовые упражнения';

  @override
  String get readyExercisesHint =>
      'Выберите упражнение или настройте своё ниже.';

  @override
  String get presetFirstNotes => 'Первые пять нот';

  @override
  String get presetFirstNotesHint =>
      'Пять нот в скрипичном ключе, без знаков альтерации.';

  @override
  String get presetTreble => 'Скрипичный ключ';

  @override
  String get presetTrebleHint =>
      'Все ноты на стане в скрипичном ключе, без добавочных линеек.';

  @override
  String get presetBass => 'Басовый ключ';

  @override
  String get presetBassHint =>
      'Все ноты на стане в басовом ключе, без добавочных линеек.';

  @override
  String get startExercise => 'Начать упражнение';

  @override
  String get noteProgression => 'Следующее задание';

  @override
  String get automaticAdvance => 'Автоматически';

  @override
  String get manualAdvance => 'Вручную';

  @override
  String get manualAdvanceHint =>
      'Правильный ответ остаётся на экране до нажатия «Следующая нота».';

  @override
  String get manualAnswerReady =>
      'Не спешите. Нажмите «Следующая нота», когда будете готовы.';

  @override
  String get yourInstrument => 'Ваш инструмент';

  @override
  String get instrumentHint => 'Одна практика для клавиатуры любого размера.';

  @override
  String get yourAtmosphere => 'Ваша атмосфера';

  @override
  String get atmosphereHint =>
      'Спокойный фон. Чёткая нота. Знакомый инструмент.';

  @override
  String get changesSaved => 'Изменения сохраняются автоматически';

  @override
  String get continuePractice => 'Продолжить практику';

  @override
  String get toPractice => 'К практике';

  @override
  String get staffRange => 'Диапазон на стане';

  @override
  String get noteNames => 'Названия нот';

  @override
  String get autoAdvance => 'Автопереход';

  @override
  String combinationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count комбинации · Случайное чередование',
      many: '$count комбинаций · Случайное чередование',
      few: '$count комбинации · Случайное чередование',
      one: '$count комбинация · Случайное чередование',
    );
    return '$_temp0';
  }

  @override
  String get ledgerLinesBelow => 'Линейки снизу';

  @override
  String get ledgerLinesAbove => 'Линейки сверху';

  @override
  String notesRange(String low, String high) {
    return 'Ноты: $low — $high';
  }

  @override
  String get notationRussian => 'Русская · До Ре Ми';

  @override
  String get notationEnglish => 'Английская · C D E F G A B';

  @override
  String get notationGerman => 'Немецкая · C D E F G A H';

  @override
  String get notationSolfege => 'Сольфеджио · Do Re Mi';

  @override
  String get notationNumeric => 'Цифровая · 1 2 3 4 5 6 7';

  @override
  String get livePreview => 'ПРЕДПРОСМОТР';

  @override
  String get advanceDelayHint =>
      'Пауза после верного ответа. Ноль — переход сразу.';

  @override
  String get inputSource => 'Источник ввода';

  @override
  String get checkAnswer => 'Как проверять ответ';

  @override
  String get instrumentProfile => 'Профиль инструмента';

  @override
  String get exerciseOctaves => 'Октавы упражнения';

  @override
  String get keyboardRange => 'Диапазон клавиатуры';

  @override
  String get rangeNotSet => 'Не задан';

  @override
  String get cancel => 'Отмена';

  @override
  String get calibrateAgain => 'Калибровать заново';

  @override
  String get setKeyboardRange => 'Определить диапазон';

  @override
  String get clearRange => 'Сбросить диапазон';

  @override
  String get searching => 'Поиск…';

  @override
  String get inputSourceHint => 'Экранная или MIDI-клавиатура';

  @override
  String get noMidiDevicesReady =>
      'MIDI-устройства не найдены. Экранное пианино готово к игре.';

  @override
  String get selectMidiDeviceReady =>
      'Экранное пианино готово. Выберите MIDI-устройство для подключения.';

  @override
  String get lowestKey => 'Левая клавиша';

  @override
  String get highestKey => 'Правая клавиша';

  @override
  String get calibratedRangeHint =>
      'В режиме «Диапазон» задания ограничены этими клавишами.';

  @override
  String get calibrationHint =>
      'Два нажатия определят полный диапазон вашей клавиатуры.';

  @override
  String get themePaper => 'Бумага';

  @override
  String get themeNight => 'Ночь';

  @override
  String get themeRose => 'Тёмная роза';

  @override
  String get themeGraphite => 'Графит';

  @override
  String get pianoKeyLabels => 'Подписи клавиш пианино';

  @override
  String get keyLabelsAll => 'Все';

  @override
  String get keyLabelsCOnly => 'Только До';

  @override
  String get keyLabelsHide => 'Скрыть';

  @override
  String tryAgainOctaveHigher(String note) {
    return 'Сыграно $note · Верная нота, нужна октава выше ↑';
  }

  @override
  String tryAgainOctaveLower(String note) {
    return 'Сыграно $note · Верная нота, нужна октава ниже ↓';
  }

  @override
  String tryAgainKeySignature(String note) {
    return 'Сыграно $note · Проверьте знаки при ключе.';
  }

  @override
  String get midiMonitorIdle => 'Ожидание MIDI-ноты…';

  @override
  String get openExerciseSettings => 'Все настройки упражнения…';

  @override
  String get soundHint => 'Включить звук встроенного пианино.';

  @override
  String get noAccidentals => 'Без знаков';

  @override
  String get restoreKeyboardZoom => 'Вернуть масштаб клавиатуры';

  @override
  String get fitAllKeys => 'Уместить все 88 клавиш';

  @override
  String get allKeys => 'Все 88 клавиш';

  @override
  String get fit88 => 'Все 88';

  @override
  String get previousOctave => 'Октавой ниже';

  @override
  String get nextOctave => 'Октавой выше';

  @override
  String showOctave(int octave) {
    return 'Показать октаву $octave';
  }

  @override
  String get fullKeyboardRange => 'A0 — C8 · 88 клавиш';

  @override
  String get mouseOrTouch => 'Мышь или касание';

  @override
  String get preferencesSaveFailed =>
      'Изменения действуют сейчас, но не удалось сохранить их для следующего запуска.';

  @override
  String get retryAction => 'Повторить';

  @override
  String get allMidiDevices => 'Все MIDI-устройства';

  @override
  String get playOnMidi => 'Сыграйте ноту на MIDI-клавиатуре.';

  @override
  String get accidentals => 'Знаки альтерации';

  @override
  String get accidentalsKeyOnly => 'Только при ключе';

  @override
  String get accidentalsChromatic => 'Случайные ♯ ♭ ♮';

  @override
  String tryAgainAccidental(String note) {
    return 'Сыграно $note · Проверьте знак альтерации.';
  }

  @override
  String get exerciseFormat => 'Формат задания';

  @override
  String get modeNotes => 'Ноты';

  @override
  String get modeChordsStaff => 'Аккорды · Стан';

  @override
  String get modeChordsSymbol => 'Аккорды · Символ';

  @override
  String get chordTypes => 'Виды аккордов';

  @override
  String get chordMajor => 'Мажор';

  @override
  String get chordMinor => 'Минор';

  @override
  String get chordDiminished => 'Уменьшённый';

  @override
  String get chordAugmented => 'Увеличенный';

  @override
  String get chordDominant7 => 'Доминантсепт';

  @override
  String get chordMajor7 => 'Большой маж. 7';

  @override
  String get chordMinor7 => 'Малый мин. 7';

  @override
  String get chordInversions => 'Обращения';

  @override
  String get inversionRoot => 'Основной вид';

  @override
  String get inversionFirst => '1-е обращение';

  @override
  String get inversionSecond => '2-е обращение';

  @override
  String get voicingAnyInversion => 'Любое обращение';

  @override
  String get voicingSlashBass => 'Учитывать бас (C/E)';

  @override
  String get presetDiatonicTriads => 'Трезвучия лада';

  @override
  String get presetDiatonicTriadsHint =>
      'Мажорные, минорные и уменьшённые трезвучия в До мажоре, основной вид.';

  @override
  String get presetTriadInversions => 'Обращения трезвучий';

  @override
  String get presetTriadInversionsHint =>
      'Основной вид, секстаккорды и квартсекстаккорды в скрипичном ключе.';

  @override
  String get presetSeventhChords => 'Септаккорды';

  @override
  String get presetSeventhChordsHint =>
      'Доминантовые, большие мажорные и минорные септаккорды с обращениями.';

  @override
  String get listenChord => 'Прослушать';

  @override
  String get revealNotes => 'Показать ноты';

  @override
  String get hideNotes => 'Скрыть ноты';

  @override
  String get clearSelection => 'Сбросить';

  @override
  String get nextChordAction => 'Следующий аккорд';

  @override
  String get pressChordKeys => 'Соберите аккорд кликами на пианино';

  @override
  String get playChordOnMidi => 'Зажмите аккорд на MIDI-клавиатуре.';

  @override
  String playChordOnDevice(String name) {
    return 'Зажмите аккорд на $name.';
  }

  @override
  String chordProgressFeedback(String notes, int matched, int total) {
    return 'Нажато: $notes ($matched/$total)';
  }

  @override
  String chordWrongNotesFeedback(String notes) {
    return 'Мимо аккорда: $notes · Попробуйте ещё.';
  }

  @override
  String get chordWrongOctaveFeedback =>
      'Верные ноты аккорда, сыграйте в написанной октаве и обращении.';

  @override
  String chordWrongBassFeedback(String bass) {
    return 'Верный состав, но в басу должна быть нота $bass.';
  }

  @override
  String get chordCategoryTriads => 'Трезвучия и sus';

  @override
  String get chordCategorySevenths => 'Секстаккорды и септаккорды';

  @override
  String get chordCategoryNinths => 'Нонаккорды';

  @override
  String get chordSus2 => 'Задержанный 2';

  @override
  String get chordSus4 => 'Задержанный 4';

  @override
  String get chordSixth => 'Мажорный 6';

  @override
  String get chordMinor6 => 'Минорный 6';

  @override
  String get chordHalfDiminished7 => 'Полууменьшённый 7';

  @override
  String get chordDiminished7 => 'Уменьшённый 7';

  @override
  String get chordMinorMajor7 => 'Большой мин. 7';

  @override
  String get chordAugmented7 => 'Увеличенный 7';

  @override
  String get chordAdd9 => 'С ноной (add9)';

  @override
  String get chordDominant9 => 'Доминантовый 9';

  @override
  String get chordMajor9 => 'Большой маж. 9';

  @override
  String get chordMinor9 => 'Минорный 9';

  @override
  String get inversionThird => '3-е обращение';

  @override
  String chordPlayedRecognizedFeedback(String chord, String notes) {
    return 'Сыграно: $chord ($notes) · Попробуйте ещё.';
  }

  @override
  String get bluetoothMidi => 'Bluetooth MIDI';

  @override
  String get bluetoothMidiHint => 'Подключить беспроводное MIDI-пианино.';

  @override
  String get bluetoothMidiUnavailable =>
      'Bluetooth MIDI доступен на физическом iPhone или iPad.';

  @override
  String get metronome => 'Метроном';

  @override
  String get startMetronome => 'Включить метроном';

  @override
  String get stopMetronome => 'Остановить метроном';

  @override
  String metronomeTempo(int bpm) {
    return '$bpm BPM';
  }

  @override
  String get tapTempo => 'Темп';

  @override
  String get metronomeAccent => 'Сильная доля';

  @override
  String get metronomeAccentOff => 'Выкл';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get showKeyboard => 'Показать клавиатуру';

  @override
  String get hideKeyboard => 'Скрыть клавиатуру';

  @override
  String get chordWrongVoicingFeedback =>
      'Верные ноты аккорда, сыграйте в написанном обращении.';

  @override
  String get modeNotesShort => 'Ноты';

  @override
  String get modeChordQuiz => 'Квиз';

  @override
  String get modeChordsStaffShort => 'Аккорды';

  @override
  String get modeChordsSymbolShort => 'Символы';

  @override
  String get doneAction => 'Готово';

  @override
  String get chordQuizPrompt => 'Выберите верное обозначение аккорда';

  @override
  String chordQuizWrongFeedback(String chord) {
    return '$chord · Попробуйте ещё.';
  }

  @override
  String get playPrompt => 'Проигрывать ноту / аккорд';

  @override
  String get playPromptHint => 'Озвучивать ноту или аккорд при появлении.';

  @override
  String get playAnswer => 'Проигрывать ответ';

  @override
  String get playAnswerHint => 'Озвучивать нажатые ноты и выбранные аккорды.';

  @override
  String get modeEarNotes => 'На слух: ноты';

  @override
  String get modeEarNotesShort => 'Слух · Ноты';

  @override
  String get modeEarChords => 'На слух: аккорды';

  @override
  String get modeEarChordsShort => 'Слух · Аккорды';

  @override
  String get listenNote => 'Прослушать';

  @override
  String get earNotesPrompt => 'Прослушайте и определите ноту';

  @override
  String get earChordsPrompt => 'Прослушайте и определите аккорд';

  @override
  String get earNotesSoundOffMessage =>
      'Чтобы определить ноту на слух, вам надо включить звук';

  @override
  String get earChordsSoundOffMessage =>
      'Чтобы определить аккорд на слух, вам надо включить звук';
}
