import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_strings_de.dart';
import 'app_strings_en.dart';
import 'app_strings_es.dart';
import 'app_strings_fr.dart';
import 'app_strings_it.dart';
import 'app_strings_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppStrings
/// returned by `AppStrings.of(context)`.
///
/// Applications need to include `AppStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppStrings.localizationsDelegates,
///   supportedLocales: AppStrings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppStrings.supportedLocales
/// property.
abstract class AppStrings {
  AppStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ru'),
  ];

  /// Localized interface message with dynamic values.
  ///
  /// In en, this message translates to:
  /// **'Play the note on {name}.'**
  String playOnDevice(String name);

  /// No description provided for @noPlayableNotes.
  ///
  /// In en, this message translates to:
  /// **'No playable notes in this range. Change the clef, staff range or calibration in Settings.'**
  String get noPlayableNotes;

  /// No description provided for @noPlayableNotesInSelectedOctaves.
  ///
  /// In en, this message translates to:
  /// **'The selected octaves contain no notes for this exercise. Select other octaves below the keyboard or change the note range in Exercise settings.'**
  String get noPlayableNotesInSelectedOctaves;

  /// No description provided for @selectAllOctaves.
  ///
  /// In en, this message translates to:
  /// **'Select all octaves'**
  String get selectAllOctaves;

  /// No description provided for @midiConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect MIDI. The on-screen keyboard is available.'**
  String get midiConnectionFailed;

  /// No description provided for @staffHint.
  ///
  /// In en, this message translates to:
  /// **'Read the note and play it on MIDI or the on-screen keyboard.'**
  String get staffHint;

  /// No description provided for @revealHint.
  ///
  /// In en, this message translates to:
  /// **'Show note'**
  String get revealHint;

  /// No description provided for @hideHint.
  ///
  /// In en, this message translates to:
  /// **'Hide note'**
  String get hideHint;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Piano sound'**
  String get sound;

  /// No description provided for @validationAnyOctave.
  ///
  /// In en, this message translates to:
  /// **'Any octave'**
  String get validationAnyOctave;

  /// No description provided for @validationExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get validationExact;

  /// No description provided for @validationKeyRange.
  ///
  /// In en, this message translates to:
  /// **'Key range'**
  String get validationKeyRange;

  /// No description provided for @validationAnyOctaveHint.
  ///
  /// In en, this message translates to:
  /// **'The correct key is accepted in any octave.'**
  String get validationAnyOctaveHint;

  /// No description provided for @validationExactHint.
  ///
  /// In en, this message translates to:
  /// **'The note and written octave must match.'**
  String get validationExactHint;

  /// No description provided for @validationKeyRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Notes are generated only inside the playable range.'**
  String get validationKeyRangeHint;

  /// No description provided for @pressLowestKey.
  ///
  /// In en, this message translates to:
  /// **'Press the leftmost key.'**
  String get pressLowestKey;

  /// No description provided for @pressHighestKey.
  ///
  /// In en, this message translates to:
  /// **'Now press the rightmost key.'**
  String get pressHighestKey;

  /// No description provided for @connectMidiToCalibrate.
  ///
  /// In en, this message translates to:
  /// **'Connect MIDI to calibrate.'**
  String get connectMidiToCalibrate;

  /// No description provided for @immediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get immediately;

  /// Delay in seconds; value is already formatted for the current locale.
  ///
  /// In en, this message translates to:
  /// **'{value} sec'**
  String delaySeconds(String value);

  /// No description provided for @clef.
  ///
  /// In en, this message translates to:
  /// **'Clef'**
  String get clef;

  /// No description provided for @key.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get key;

  /// No description provided for @onScreenKeyboard.
  ///
  /// In en, this message translates to:
  /// **'On-screen keyboard'**
  String get onScreenKeyboard;

  /// No description provided for @midiInputFallback.
  ///
  /// In en, this message translates to:
  /// **'MIDI input'**
  String get midiInputFallback;

  /// No description provided for @clefTreble.
  ///
  /// In en, this message translates to:
  /// **'Treble'**
  String get clefTreble;

  /// No description provided for @clefBass.
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get clefBass;

  /// No description provided for @clefAlto.
  ///
  /// In en, this message translates to:
  /// **'Alto'**
  String get clefAlto;

  /// No description provided for @clefTenor.
  ///
  /// In en, this message translates to:
  /// **'Tenor'**
  String get clefTenor;

  /// No description provided for @clefTrebleDescription.
  ///
  /// In en, this message translates to:
  /// **'G clef'**
  String get clefTrebleDescription;

  /// No description provided for @clefBassDescription.
  ///
  /// In en, this message translates to:
  /// **'F clef'**
  String get clefBassDescription;

  /// No description provided for @clefAltoDescription.
  ///
  /// In en, this message translates to:
  /// **'C clef on line 3'**
  String get clefAltoDescription;

  /// No description provided for @clefTenorDescription.
  ///
  /// In en, this message translates to:
  /// **'C clef on line 4'**
  String get clefTenorDescription;

  /// No description provided for @studio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get studio;

  /// No description provided for @practice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practice;

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// No description provided for @instrument.
  ///
  /// In en, this message translates to:
  /// **'Instrument'**
  String get instrument;

  /// No description provided for @sightReading.
  ///
  /// In en, this message translates to:
  /// **'Sight reading'**
  String get sightReading;

  /// No description provided for @practiceHint.
  ///
  /// In en, this message translates to:
  /// **'Read a note. Play it. Find your own rhythm.'**
  String get practiceHint;

  /// No description provided for @pressPianoKey.
  ///
  /// In en, this message translates to:
  /// **'Play a key on the piano'**
  String get pressPianoKey;

  /// No description provided for @nextNoteAction.
  ///
  /// In en, this message translates to:
  /// **'Next note'**
  String get nextNoteAction;

  /// No description provided for @useAnyOctave.
  ///
  /// In en, this message translates to:
  /// **'Use any octave'**
  String get useAnyOctave;

  /// No description provided for @readyToPractice.
  ///
  /// In en, this message translates to:
  /// **'Ready to practice'**
  String get readyToPractice;

  /// No description provided for @midiConnected.
  ///
  /// In en, this message translates to:
  /// **'MIDI connected'**
  String get midiConnected;

  /// No description provided for @connecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get connecting;

  /// No description provided for @muteSound.
  ///
  /// In en, this message translates to:
  /// **'Mute sound'**
  String get muteSound;

  /// No description provided for @enableSound.
  ///
  /// In en, this message translates to:
  /// **'Enable sound'**
  String get enableSound;

  /// Localized interface message with dynamic values.
  ///
  /// In en, this message translates to:
  /// **'{note} · Correct'**
  String correctAnswer(String note);

  /// Localized interface message with dynamic values.
  ///
  /// In en, this message translates to:
  /// **'Played {note}. Try again.'**
  String tryAgain(String note);

  /// Major key name; tonic is a localized note name.
  ///
  /// In en, this message translates to:
  /// **'{tonic} major'**
  String majorKey(String tonic);

  /// Relative minor key name; tonic is a localized note name.
  ///
  /// In en, this message translates to:
  /// **'{tonic} minor'**
  String minorKey(String tonic);

  /// Localized interface message with dynamic values.
  ///
  /// In en, this message translates to:
  /// **'Selected {count} / {total}'**
  String selectedCount(int count, int total);

  /// No description provided for @yourExercise.
  ///
  /// In en, this message translates to:
  /// **'Your exercise'**
  String get yourExercise;

  /// No description provided for @exerciseHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more clefs and keys to practise.'**
  String get exerciseHint;

  /// No description provided for @readyExercises.
  ///
  /// In en, this message translates to:
  /// **'Ready-made exercises'**
  String get readyExercises;

  /// No description provided for @readyExercisesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose an exercise or customize your own below.'**
  String get readyExercisesHint;

  /// No description provided for @presetFirstNotes.
  ///
  /// In en, this message translates to:
  /// **'First five notes'**
  String get presetFirstNotes;

  /// No description provided for @presetFirstNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Five notes in treble clef, no accidentals.'**
  String get presetFirstNotesHint;

  /// No description provided for @presetTreble.
  ///
  /// In en, this message translates to:
  /// **'Treble clef'**
  String get presetTreble;

  /// No description provided for @presetTrebleHint.
  ///
  /// In en, this message translates to:
  /// **'All notes on the treble staff, no ledger lines.'**
  String get presetTrebleHint;

  /// No description provided for @presetBass.
  ///
  /// In en, this message translates to:
  /// **'Bass clef'**
  String get presetBass;

  /// No description provided for @presetBassHint.
  ///
  /// In en, this message translates to:
  /// **'All notes on the bass staff, no ledger lines.'**
  String get presetBassHint;

  /// No description provided for @startExercise.
  ///
  /// In en, this message translates to:
  /// **'Start exercise'**
  String get startExercise;

  /// No description provided for @noteProgression.
  ///
  /// In en, this message translates to:
  /// **'Next task'**
  String get noteProgression;

  /// No description provided for @automaticAdvance.
  ///
  /// In en, this message translates to:
  /// **'Automatically'**
  String get automaticAdvance;

  /// No description provided for @manualAdvance.
  ///
  /// In en, this message translates to:
  /// **'Manually'**
  String get manualAdvance;

  /// No description provided for @manualAdvanceHint.
  ///
  /// In en, this message translates to:
  /// **'The correct answer stays on screen until you press “Next note”.'**
  String get manualAdvanceHint;

  /// No description provided for @manualAnswerReady.
  ///
  /// In en, this message translates to:
  /// **'Take your time. Press “Next note” when you are ready.'**
  String get manualAnswerReady;

  /// No description provided for @yourInstrument.
  ///
  /// In en, this message translates to:
  /// **'Your instrument'**
  String get yourInstrument;

  /// No description provided for @instrumentHint.
  ///
  /// In en, this message translates to:
  /// **'A practice space for a keyboard of any size.'**
  String get instrumentHint;

  /// No description provided for @yourAtmosphere.
  ///
  /// In en, this message translates to:
  /// **'Your atmosphere'**
  String get yourAtmosphere;

  /// No description provided for @atmosphereHint.
  ///
  /// In en, this message translates to:
  /// **'A calm backdrop. A clear note. A familiar instrument.'**
  String get atmosphereHint;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes are saved automatically'**
  String get changesSaved;

  /// No description provided for @continuePractice.
  ///
  /// In en, this message translates to:
  /// **'Continue practice'**
  String get continuePractice;

  /// No description provided for @toPractice.
  ///
  /// In en, this message translates to:
  /// **'To practice'**
  String get toPractice;

  /// No description provided for @staffRange.
  ///
  /// In en, this message translates to:
  /// **'Staff range'**
  String get staffRange;

  /// No description provided for @noteNames.
  ///
  /// In en, this message translates to:
  /// **'Note names'**
  String get noteNames;

  /// No description provided for @autoAdvance.
  ///
  /// In en, this message translates to:
  /// **'Auto advance'**
  String get autoAdvance;

  /// Number of selected clef and key combinations, followed by the random-order hint.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 combination · Random order} other{{count} combinations · Random order}}'**
  String combinationCount(int count);

  /// No description provided for @ledgerLinesBelow.
  ///
  /// In en, this message translates to:
  /// **'Ledger lines below'**
  String get ledgerLinesBelow;

  /// No description provided for @ledgerLinesAbove.
  ///
  /// In en, this message translates to:
  /// **'Ledger lines above'**
  String get ledgerLinesAbove;

  /// Localized interface message with dynamic values.
  ///
  /// In en, this message translates to:
  /// **'Notes: {low} — {high}'**
  String notesRange(String low, String high);

  /// No description provided for @notationRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian · До Ре Ми'**
  String get notationRussian;

  /// No description provided for @notationEnglish.
  ///
  /// In en, this message translates to:
  /// **'English · C D E F G A B'**
  String get notationEnglish;

  /// No description provided for @notationGerman.
  ///
  /// In en, this message translates to:
  /// **'German · C D E F G A H'**
  String get notationGerman;

  /// No description provided for @notationSolfege.
  ///
  /// In en, this message translates to:
  /// **'Solfège · Do Re Mi'**
  String get notationSolfege;

  /// No description provided for @notationNumeric.
  ///
  /// In en, this message translates to:
  /// **'Numeric · 1 2 3 4 5 6 7'**
  String get notationNumeric;

  /// No description provided for @livePreview.
  ///
  /// In en, this message translates to:
  /// **'LIVE PREVIEW'**
  String get livePreview;

  /// No description provided for @advanceDelayHint.
  ///
  /// In en, this message translates to:
  /// **'Pause after a correct answer. Zero advances immediately.'**
  String get advanceDelayHint;

  /// No description provided for @inputSource.
  ///
  /// In en, this message translates to:
  /// **'Input source'**
  String get inputSource;

  /// No description provided for @checkAnswer.
  ///
  /// In en, this message translates to:
  /// **'How to check your answer'**
  String get checkAnswer;

  /// No description provided for @instrumentProfile.
  ///
  /// In en, this message translates to:
  /// **'Instrument profile'**
  String get instrumentProfile;

  /// No description provided for @exerciseOctaves.
  ///
  /// In en, this message translates to:
  /// **'Exercise octaves'**
  String get exerciseOctaves;

  /// No description provided for @keyboardRange.
  ///
  /// In en, this message translates to:
  /// **'Keyboard range'**
  String get keyboardRange;

  /// No description provided for @rangeNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get rangeNotSet;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @calibrateAgain.
  ///
  /// In en, this message translates to:
  /// **'Calibrate again'**
  String get calibrateAgain;

  /// No description provided for @setKeyboardRange.
  ///
  /// In en, this message translates to:
  /// **'Set keyboard range'**
  String get setKeyboardRange;

  /// No description provided for @clearRange.
  ///
  /// In en, this message translates to:
  /// **'Clear range'**
  String get clearRange;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searching;

  /// No description provided for @inputSourceHint.
  ///
  /// In en, this message translates to:
  /// **'On-screen piano or MIDI keyboard'**
  String get inputSourceHint;

  /// No description provided for @noMidiDevicesReady.
  ///
  /// In en, this message translates to:
  /// **'No MIDI devices found. The on-screen piano is ready to play.'**
  String get noMidiDevicesReady;

  /// No description provided for @selectMidiDeviceReady.
  ///
  /// In en, this message translates to:
  /// **'The on-screen piano is ready. Select a MIDI device to connect.'**
  String get selectMidiDeviceReady;

  /// No description provided for @lowestKey.
  ///
  /// In en, this message translates to:
  /// **'Lowest key'**
  String get lowestKey;

  /// No description provided for @highestKey.
  ///
  /// In en, this message translates to:
  /// **'Highest key'**
  String get highestKey;

  /// No description provided for @calibratedRangeHint.
  ///
  /// In en, this message translates to:
  /// **'Key range mode limits exercises to these keys.'**
  String get calibratedRangeHint;

  /// No description provided for @calibrationHint.
  ///
  /// In en, this message translates to:
  /// **'Two key presses will define the full range of your keyboard.'**
  String get calibrationHint;

  /// No description provided for @themePaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get themePaper;

  /// No description provided for @themeNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get themeNight;

  /// No description provided for @themeRose.
  ///
  /// In en, this message translates to:
  /// **'Dark Rose'**
  String get themeRose;

  /// No description provided for @themeGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get themeGraphite;

  /// No description provided for @pianoKeyLabels.
  ///
  /// In en, this message translates to:
  /// **'Piano key labels'**
  String get pianoKeyLabels;

  /// No description provided for @keyLabelsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get keyLabelsAll;

  /// No description provided for @keyLabelsCOnly.
  ///
  /// In en, this message translates to:
  /// **'C only'**
  String get keyLabelsCOnly;

  /// No description provided for @keyLabelsHide.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get keyLabelsHide;

  /// Feedback when the pitch class matches but the played octave is too low.
  ///
  /// In en, this message translates to:
  /// **'Played {note} · Right note, play higher ↑'**
  String tryAgainOctaveHigher(String note);

  /// Feedback when the pitch class matches but the played octave is too high.
  ///
  /// In en, this message translates to:
  /// **'Played {note} · Right note, play lower ↓'**
  String tryAgainOctaveLower(String note);

  /// Feedback when the staff letter matches but the key-signature accidental was missed.
  ///
  /// In en, this message translates to:
  /// **'Played {note} · Check the key signature.'**
  String tryAgainKeySignature(String note);

  /// No description provided for @midiMonitorIdle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for MIDI note…'**
  String get midiMonitorIdle;

  /// No description provided for @openExerciseSettings.
  ///
  /// In en, this message translates to:
  /// **'All exercise settings…'**
  String get openExerciseSettings;

  /// No description provided for @soundHint.
  ///
  /// In en, this message translates to:
  /// **'Enable built-in piano audio.'**
  String get soundHint;

  /// No description provided for @noAccidentals.
  ///
  /// In en, this message translates to:
  /// **'No accidentals'**
  String get noAccidentals;

  /// No description provided for @restoreKeyboardZoom.
  ///
  /// In en, this message translates to:
  /// **'Restore keyboard zoom'**
  String get restoreKeyboardZoom;

  /// No description provided for @fitAllKeys.
  ///
  /// In en, this message translates to:
  /// **'Fit all 88 keys'**
  String get fitAllKeys;

  /// No description provided for @allKeys.
  ///
  /// In en, this message translates to:
  /// **'All 88 keys'**
  String get allKeys;

  /// No description provided for @fit88.
  ///
  /// In en, this message translates to:
  /// **'Fit 88'**
  String get fit88;

  /// No description provided for @previousOctave.
  ///
  /// In en, this message translates to:
  /// **'Previous octave'**
  String get previousOctave;

  /// No description provided for @nextOctave.
  ///
  /// In en, this message translates to:
  /// **'Next octave'**
  String get nextOctave;

  /// Localized interface message with dynamic values.
  ///
  /// In en, this message translates to:
  /// **'Show octave {octave}'**
  String showOctave(int octave);

  /// No description provided for @fullKeyboardRange.
  ///
  /// In en, this message translates to:
  /// **'A0 — C8 · 88 keys'**
  String get fullKeyboardRange;

  /// No description provided for @mouseOrTouch.
  ///
  /// In en, this message translates to:
  /// **'Mouse or touch'**
  String get mouseOrTouch;

  /// No description provided for @preferencesSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Your changes apply now, but could not be saved for the next launch.'**
  String get preferencesSaveFailed;

  /// No description provided for @retryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// No description provided for @allMidiDevices.
  ///
  /// In en, this message translates to:
  /// **'All MIDI devices'**
  String get allMidiDevices;

  /// No description provided for @playOnMidi.
  ///
  /// In en, this message translates to:
  /// **'Play the note on your MIDI keyboard.'**
  String get playOnMidi;

  /// No description provided for @accidentals.
  ///
  /// In en, this message translates to:
  /// **'Accidentals'**
  String get accidentals;

  /// No description provided for @accidentalsKeyOnly.
  ///
  /// In en, this message translates to:
  /// **'Key signature only'**
  String get accidentalsKeyOnly;

  /// No description provided for @accidentalsChromatic.
  ///
  /// In en, this message translates to:
  /// **'Accidentals ♯ ♭ ♮'**
  String get accidentalsChromatic;

  /// Feedback when the staff letter matches but a written accidental on the note was missed.
  ///
  /// In en, this message translates to:
  /// **'Played {note} · Check the accidental.'**
  String tryAgainAccidental(String note);

  /// No description provided for @exerciseFormat.
  ///
  /// In en, this message translates to:
  /// **'Exercise format'**
  String get exerciseFormat;

  /// No description provided for @modeNotes.
  ///
  /// In en, this message translates to:
  /// **'Single notes'**
  String get modeNotes;

  /// No description provided for @modeChordsStaff.
  ///
  /// In en, this message translates to:
  /// **'Chords · Staff'**
  String get modeChordsStaff;

  /// No description provided for @modeChordsSymbol.
  ///
  /// In en, this message translates to:
  /// **'Chords · Symbols'**
  String get modeChordsSymbol;

  /// No description provided for @chordTypes.
  ///
  /// In en, this message translates to:
  /// **'Chord types'**
  String get chordTypes;

  /// No description provided for @chordMajor.
  ///
  /// In en, this message translates to:
  /// **'Major'**
  String get chordMajor;

  /// No description provided for @chordMinor.
  ///
  /// In en, this message translates to:
  /// **'Minor'**
  String get chordMinor;

  /// No description provided for @chordDiminished.
  ///
  /// In en, this message translates to:
  /// **'Diminished'**
  String get chordDiminished;

  /// No description provided for @chordAugmented.
  ///
  /// In en, this message translates to:
  /// **'Augmented'**
  String get chordAugmented;

  /// No description provided for @chordDominant7.
  ///
  /// In en, this message translates to:
  /// **'Dominant 7'**
  String get chordDominant7;

  /// No description provided for @chordMajor7.
  ///
  /// In en, this message translates to:
  /// **'Major 7'**
  String get chordMajor7;

  /// No description provided for @chordMinor7.
  ///
  /// In en, this message translates to:
  /// **'Minor 7'**
  String get chordMinor7;

  /// No description provided for @chordInversions.
  ///
  /// In en, this message translates to:
  /// **'Inversions'**
  String get chordInversions;

  /// No description provided for @inversionRoot.
  ///
  /// In en, this message translates to:
  /// **'Root position'**
  String get inversionRoot;

  /// No description provided for @inversionFirst.
  ///
  /// In en, this message translates to:
  /// **'1st inversion'**
  String get inversionFirst;

  /// No description provided for @inversionSecond.
  ///
  /// In en, this message translates to:
  /// **'2nd inversion'**
  String get inversionSecond;

  /// No description provided for @voicingAnyInversion.
  ///
  /// In en, this message translates to:
  /// **'Any inversion'**
  String get voicingAnyInversion;

  /// No description provided for @voicingSlashBass.
  ///
  /// In en, this message translates to:
  /// **'Match bass (C/E)'**
  String get voicingSlashBass;

  /// No description provided for @presetDiatonicTriads.
  ///
  /// In en, this message translates to:
  /// **'Key triads'**
  String get presetDiatonicTriads;

  /// No description provided for @presetDiatonicTriadsHint.
  ///
  /// In en, this message translates to:
  /// **'Major, minor and diminished triads in root position, C major.'**
  String get presetDiatonicTriadsHint;

  /// No description provided for @presetTriadInversions.
  ///
  /// In en, this message translates to:
  /// **'Triad inversions'**
  String get presetTriadInversions;

  /// No description provided for @presetTriadInversionsHint.
  ///
  /// In en, this message translates to:
  /// **'Root position, 1st and 2nd inversions in treble clef.'**
  String get presetTriadInversionsHint;

  /// No description provided for @presetSeventhChords.
  ///
  /// In en, this message translates to:
  /// **'Seventh chords'**
  String get presetSeventhChords;

  /// No description provided for @presetSeventhChordsHint.
  ///
  /// In en, this message translates to:
  /// **'Dominant, major and minor seventh chords with inversions.'**
  String get presetSeventhChordsHint;

  /// No description provided for @listenChord.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenChord;

  /// No description provided for @revealNotes.
  ///
  /// In en, this message translates to:
  /// **'Show notes'**
  String get revealNotes;

  /// No description provided for @hideNotes.
  ///
  /// In en, this message translates to:
  /// **'Hide notes'**
  String get hideNotes;

  /// No description provided for @clearSelection.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearSelection;

  /// No description provided for @nextChordAction.
  ///
  /// In en, this message translates to:
  /// **'Next chord'**
  String get nextChordAction;

  /// No description provided for @pressChordKeys.
  ///
  /// In en, this message translates to:
  /// **'Select the chord keys on the piano'**
  String get pressChordKeys;

  /// No description provided for @playChordOnMidi.
  ///
  /// In en, this message translates to:
  /// **'Hold the chord on your MIDI keyboard.'**
  String get playChordOnMidi;

  /// Idle prompt when a named MIDI device is connected in chord mode.
  ///
  /// In en, this message translates to:
  /// **'Hold the chord on {name}.'**
  String playChordOnDevice(String name);

  /// Progress feedback while building a chord.
  ///
  /// In en, this message translates to:
  /// **'Held: {notes} ({matched}/{total})'**
  String chordProgressFeedback(String notes, int matched, int total);

  /// Error feedback when notes outside the target chord are pressed.
  ///
  /// In en, this message translates to:
  /// **'Outside chord: {notes} · Try again.'**
  String chordWrongNotesFeedback(String notes);

  /// No description provided for @chordWrongOctaveFeedback.
  ///
  /// In en, this message translates to:
  /// **'Right chord tones, match the written octave and voicing.'**
  String get chordWrongOctaveFeedback;

  /// Error feedback in slash-bass chord symbol mode when the lowest note does not match the bass.
  ///
  /// In en, this message translates to:
  /// **'Right chord, place {bass} in the bass.'**
  String chordWrongBassFeedback(String bass);

  /// No description provided for @chordCategoryTriads.
  ///
  /// In en, this message translates to:
  /// **'Triads & suspended'**
  String get chordCategoryTriads;

  /// No description provided for @chordCategorySevenths.
  ///
  /// In en, this message translates to:
  /// **'Sixths & sevenths'**
  String get chordCategorySevenths;

  /// No description provided for @chordCategoryNinths.
  ///
  /// In en, this message translates to:
  /// **'Ninth chords'**
  String get chordCategoryNinths;

  /// No description provided for @chordSus2.
  ///
  /// In en, this message translates to:
  /// **'Suspended 2'**
  String get chordSus2;

  /// No description provided for @chordSus4.
  ///
  /// In en, this message translates to:
  /// **'Suspended 4'**
  String get chordSus4;

  /// No description provided for @chordSixth.
  ///
  /// In en, this message translates to:
  /// **'Major 6'**
  String get chordSixth;

  /// No description provided for @chordMinor6.
  ///
  /// In en, this message translates to:
  /// **'Minor 6'**
  String get chordMinor6;

  /// No description provided for @chordHalfDiminished7.
  ///
  /// In en, this message translates to:
  /// **'Half-diminished 7'**
  String get chordHalfDiminished7;

  /// No description provided for @chordDiminished7.
  ///
  /// In en, this message translates to:
  /// **'Diminished 7'**
  String get chordDiminished7;

  /// No description provided for @chordMinorMajor7.
  ///
  /// In en, this message translates to:
  /// **'Minor-major 7'**
  String get chordMinorMajor7;

  /// No description provided for @chordAugmented7.
  ///
  /// In en, this message translates to:
  /// **'Augmented 7'**
  String get chordAugmented7;

  /// No description provided for @chordAdd9.
  ///
  /// In en, this message translates to:
  /// **'Add 9'**
  String get chordAdd9;

  /// No description provided for @chordDominant9.
  ///
  /// In en, this message translates to:
  /// **'Dominant 9'**
  String get chordDominant9;

  /// No description provided for @chordMajor9.
  ///
  /// In en, this message translates to:
  /// **'Major 9'**
  String get chordMajor9;

  /// No description provided for @chordMinor9.
  ///
  /// In en, this message translates to:
  /// **'Minor 9'**
  String get chordMinor9;

  /// No description provided for @inversionThird.
  ///
  /// In en, this message translates to:
  /// **'3rd inversion'**
  String get inversionThird;

  /// Error feedback when the user plays a recognizable wrong chord.
  ///
  /// In en, this message translates to:
  /// **'Played {chord} ({notes}) · Try again.'**
  String chordPlayedRecognizedFeedback(String chord, String notes);

  /// No description provided for @bluetoothMidi.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth MIDI'**
  String get bluetoothMidi;

  /// No description provided for @bluetoothMidiHint.
  ///
  /// In en, this message translates to:
  /// **'Connect a wireless Bluetooth MIDI keyboard.'**
  String get bluetoothMidiHint;

  /// No description provided for @bluetoothMidiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth MIDI requires a physical iPhone or iPad.'**
  String get bluetoothMidiUnavailable;

  /// No description provided for @metronome.
  ///
  /// In en, this message translates to:
  /// **'Metronome'**
  String get metronome;

  /// No description provided for @startMetronome.
  ///
  /// In en, this message translates to:
  /// **'Start metronome'**
  String get startMetronome;

  /// No description provided for @stopMetronome.
  ///
  /// In en, this message translates to:
  /// **'Stop metronome'**
  String get stopMetronome;

  /// Formatted metronome tempo in beats per minute.
  ///
  /// In en, this message translates to:
  /// **'{bpm} BPM'**
  String metronomeTempo(int bpm);

  /// No description provided for @tapTempo.
  ///
  /// In en, this message translates to:
  /// **'Tap'**
  String get tapTempo;

  /// No description provided for @metronomeAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get metronomeAccent;

  /// No description provided for @metronomeAccentOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get metronomeAccentOff;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @showKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Show keyboard'**
  String get showKeyboard;

  /// No description provided for @hideKeyboard.
  ///
  /// In en, this message translates to:
  /// **'Hide keyboard'**
  String get hideKeyboard;

  /// No description provided for @chordWrongVoicingFeedback.
  ///
  /// In en, this message translates to:
  /// **'Right chord tones, match the written inversion.'**
  String get chordWrongVoicingFeedback;

  /// No description provided for @modeNotesShort.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get modeNotesShort;

  /// No description provided for @modeChordQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get modeChordQuiz;

  /// No description provided for @modeChordsStaffShort.
  ///
  /// In en, this message translates to:
  /// **'Chords'**
  String get modeChordsStaffShort;

  /// No description provided for @modeChordsSymbolShort.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get modeChordsSymbolShort;

  /// No description provided for @doneAction.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneAction;

  /// No description provided for @chordQuizPrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose the matching chord symbol'**
  String get chordQuizPrompt;

  /// Feedback when the user picks an incorrect chord symbol in Quiz mode.
  ///
  /// In en, this message translates to:
  /// **'{chord} · Try again.'**
  String chordQuizWrongFeedback(String chord);

  /// No description provided for @playPrompt.
  ///
  /// In en, this message translates to:
  /// **'Play note / chord'**
  String get playPrompt;

  /// No description provided for @playPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Sound each note or chord when it appears.'**
  String get playPromptHint;

  /// No description provided for @playAnswer.
  ///
  /// In en, this message translates to:
  /// **'Play answer'**
  String get playAnswer;

  /// No description provided for @playAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Sound notes and chords when you answer.'**
  String get playAnswerHint;

  /// No description provided for @modeEarNotes.
  ///
  /// In en, this message translates to:
  /// **'Ear training: notes'**
  String get modeEarNotes;

  /// No description provided for @modeEarNotesShort.
  ///
  /// In en, this message translates to:
  /// **'Ear · Notes'**
  String get modeEarNotesShort;

  /// No description provided for @modeEarChords.
  ///
  /// In en, this message translates to:
  /// **'Ear training: chords'**
  String get modeEarChords;

  /// No description provided for @modeEarChordsShort.
  ///
  /// In en, this message translates to:
  /// **'Ear · Chords'**
  String get modeEarChordsShort;

  /// No description provided for @listenNote.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listenNote;

  /// No description provided for @earNotesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and identify the note'**
  String get earNotesPrompt;

  /// No description provided for @earChordsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and identify the chord'**
  String get earChordsPrompt;

  /// No description provided for @earNotesSoundOffMessage.
  ///
  /// In en, this message translates to:
  /// **'To identify a note by ear, you need to turn on sound'**
  String get earNotesSoundOffMessage;

  /// No description provided for @earChordsSoundOffMessage.
  ///
  /// In en, this message translates to:
  /// **'To identify a chord by ear, you need to turn on sound'**
  String get earChordsSoundOffMessage;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(lookupAppStrings(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ru',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

AppStrings lookupAppStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppStringsDe();
    case 'en':
      return AppStringsEn();
    case 'es':
      return AppStringsEs();
    case 'fr':
      return AppStringsFr();
    case 'it':
      return AppStringsIt();
    case 'ru':
      return AppStringsRu();
  }

  throw FlutterError(
    'AppStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
