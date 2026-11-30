import 'dart:async';
import 'dart:math' show min;

import 'package:flutter/foundation.dart'
    show
        LicenseEntryWithLineBreaks,
        LicenseRegistry,
        TargetPlatform,
        defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, MethodChannel, rootBundle;

import 'l10n/generated/app_strings.dart';
import 'src/app_preferences.dart';
import 'src/controllers/metronome_controller.dart';
import 'src/controllers/midi_session_controller.dart';
import 'src/controllers/practice_controller.dart';
import 'src/music_theory.dart';
import 'src/quiz_settings_store.dart';
import 'src/ui/app_theme.dart';
import 'src/ui/mobile_shell.dart';
import 'src/ui/piano_keyboard.dart';
import 'src/ui/practice_page.dart';
import 'src/ui/settings/studio_settings_page.dart';
import 'src/ui/studio_navigation.dart';
import 'src/ui/studio_shell.dart';
import 'src/ui/theme_presets.dart';

export 'src/app_strings.dart' show AppStringsMusic;
export 'src/ui/app_theme.dart' show AppPalette;
export 'src/ui/studio_navigation.dart' show SettingsChanged, StudioPage;
export 'src/ui/theme_presets.dart' show appThemeVariant;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Bravura',
    ], await rootBundle.loadString('assets/fonts/Bravura-LICENSE.txt'));
    yield LicenseEntryWithLineBreaks(
      ['Upright Piano KW'],
      await rootBundle.loadString(
        'assets/soundfonts/UprightPianoKW-LICENSE.txt',
      ),
    );
  });
  runApp(const NoteLearnApp());
}

class NoteLearnApp extends StatelessWidget {
  const NoteLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppThemeVariant>(
      valueListenable: appThemeVariant,
      builder: (context, variant, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'NoteLearn',
        localizationsDelegates: AppStrings.localizationsDelegates,
        supportedLocales: AppStrings.supportedLocales,
        theme: studioTheme(variant),
        home: const NoteLearnHomePage(),
      ),
    );
  }
}

class NoteLearnHomePage extends StatefulWidget {
  const NoteLearnHomePage({super.key});

  @override
  State<NoteLearnHomePage> createState() => _NoteLearnHomePageState();
}

class _NoteLearnHomePageState extends State<NoteLearnHomePage> {
  static const MethodChannel _appChannel = MethodChannel(
    'notelearn/app/methods',
  );

  final AppPreferencesStore _appPreferencesStore = AppPreferencesStore();
  final QuizSettingsStore _quizSettingsStore = QuizSettingsStore();
  late final PracticeController _practice;
  late final MetronomeController _metronome;
  late final MidiSessionController _midiSession;
  late final Listenable _combinedController;

  AppPreferences _appPreferences = const AppPreferences();
  bool _quizSettingsLoaded = false;
  bool _appPreferencesLoaded = false;
  bool _showMobileKeyboardWithMidi = false;
  StudioPage _selectedPage = StudioPage.practice;

  final Map<String, int> _preferenceSaveRequests = {};
  final Map<String, Future<bool> Function()> _failedPreferenceSaves = {};
  bool _preferenceNoticeVisible = false;
  int _preferenceNoticeId = 0;

  bool get _canAcceptInput =>
      _midiSession.inputReady && _quizSettingsLoaded && _appPreferencesLoaded;

  bool get _isIosEarMode =>
      defaultTargetPlatform == TargetPlatform.iOS &&
      _practice.settings.exerciseMode.isEarMode;

  AppStrings get _strings => AppStrings.of(context);

  @override
  void initState() {
    super.initState();
    _practice = PracticeController();
    _metronome = MetronomeController(
      soundFontPlayer: _practice.soundFontPlayer,
    );
    _midiSession = MidiSessionController(
      currentMidiInputPreference: () => _appPreferences.midiInput,
      canReloadOnSourcesChanged: () => _appPreferencesLoaded,
      onNoteOn: (event) => _practice.handleMidiNote(
        event,
        canAcceptInput: _canAcceptInput,
        octaveAgnostic: _isIosEarMode,
      ),
      onNoteOff: (midi) =>
          _practice.handleMidiNoteOff(midi, octaveAgnostic: _isIosEarMode),
      onAllNotesOff: _practice.handleMidiAllNotesOff,
      onCancelAdvanceTimer: _practice.cancelAdvanceTimer,
      onResetAttempt: _practice.resetAttemptQuietly,
      onConnectionFailed: () {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_strings.midiConnectionFailed)));
      },
    );
    _combinedController = Listenable.merge([_practice, _midiSession]);

    _appChannel.setMethodCallHandler(_handleAppMethodCall);
    _midiSession.startListening();
    unawaited(_initializeStartup());
  }

  Future<void> _initializeStartup() async {
    await Future.wait([_loadQuizSettings(), _loadAppPreferences()]);
    if (!mounted) return;
    await _midiSession.loadSources();
    if (!mounted) return;
    _practice.markStartupReady();
  }

  @override
  void dispose() {
    _appChannel.setMethodCallHandler(null);
    _metronome.dispose();
    _midiSession.dispose();
    _practice.dispose();
    super.dispose();
  }

  Future<void> _handleAppMethodCall(MethodCall call) async {
    if (!mounted || !_quizSettingsLoaded || !_appPreferencesLoaded) return;
    if (call.method == 'openSettings') {
      _openSettings();
    }
  }

  void _openSettings() {
    if (_selectedPage == StudioPage.practice) {
      _navigateTo(StudioPage.exercise);
    }
  }

  void _navigateTo(StudioPage page) {
    if (_selectedPage == page) return;
    setState(() => _selectedPage = page);
    _practice.setPracticePageActive(page == StudioPage.practice);
  }

  void _saveAppPreferences(AppPreferences nextPreferences) {
    setState(() => _appPreferences = nextPreferences);
    unawaited(
      _persistPreferences(
        'appearance',
        () => _appPreferencesStore.save(nextPreferences),
      ),
    );
  }

  void _saveQuizSettings(QuizSettings nextSettings) {
    unawaited(
      _persistPreferences('exercise', () => _quizSettingsStore.save(nextSettings)),
    );
  }

  Future<void> _selectMidiInput(String choice) async {
    if (!mounted) return;
    final nextPreferences = _midiSession.resolvePreferenceForChoice(
      choice,
      _appPreferences,
    );
    if (nextPreferences == null) return;

    _saveAppPreferences(nextPreferences);
    await _midiSession.connectChoice(choice);
  }

  void _applySettings(QuizSettings settings, {bool regenerate = true}) {
    _practice.applySettings(settings, regenerate: regenerate);
    _saveQuizSettings(settings);
  }

  void _applyPresetTransition(QuizSettings nextSettings) {
    final nextPreferences = _appPreferences.copyWith(
      clearSelectedOctaveMask: true,
    );
    setState(() {
      _appPreferences = nextPreferences;
      _selectedPage = StudioPage.practice;
    });
    _practice.applyPresetSettings(nextSettings);
    _saveQuizSettings(nextSettings);
    unawaited(
      _persistPreferences(
        'appearance',
        () => _appPreferencesStore.save(nextPreferences),
      ),
    );
  }

  void _applyPreset(ExercisePreset preset) =>
      _applyPresetTransition(_practice.settings.withPreset(preset));

  void _applyChordPreset(ChordExercisePreset preset) =>
      _applyPresetTransition(_practice.settings.withChordPreset(preset));

  Future<void> _loadQuizSettings() async {
    final settings = await _quizSettingsStore.load();
    if (!mounted) return;
    setState(() => _quizSettingsLoaded = true);
    _practice.applyLoadedQuizSettings(settings);
  }

  Future<void> _loadAppPreferences() async {
    final preferences = await _appPreferencesStore.load();
    if (!mounted) return;
    appThemeVariant.value = preferences.theme;
    _practice.setSoundEnabled(preferences.soundEnabled);
    _practice.setPlayPromptSound(preferences.playPromptSound);
    _practice.setPlayAnswerSound(preferences.playAnswerSound);
    _metronome.applyLoadedPreferences(
      bpm: preferences.metronomeBpm,
      beatsPerBar: preferences.metronomeBeatsPerBar,
    );
    setState(() {
      _appPreferences = preferences;
      _appPreferencesLoaded = true;
    });
    _practice.applyLoadedSelectedOctaveMask(preferences.selectedOctaveMask);
  }

  void _setMetronomeBpm(int bpm) {
    final clamped = bpm.clamp(
      AppPreferences.minMetronomeBpm,
      AppPreferences.maxMetronomeBpm,
    );
    _metronome.setBpm(clamped);
    if (_appPreferences.metronomeBpm == clamped) return;
    _saveAppPreferences(_appPreferences.copyWith(metronomeBpm: clamped));
  }

  void _setMetronomeBeatsPerBar(int beats) {
    if (!AppPreferences.supportedBeatsPerBar.contains(beats)) return;
    _metronome.setBeatsPerBar(beats);
    if (_appPreferences.metronomeBeatsPerBar == beats) return;
    _saveAppPreferences(_appPreferences.copyWith(metronomeBeatsPerBar: beats));
  }

  Future<void> _openBluetoothMidi() async {
    final opened = await _midiSession.openBluetoothMidi();
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_strings.bluetoothMidiUnavailable)),
      );
      return;
    }
    await _midiSession.loadSources();
  }

  void _setTheme(AppThemeVariant theme) {
    appThemeVariant.value = theme;
    _saveAppPreferences(_appPreferences.copyWith(theme: theme));
  }

  void _setSoundEnabled(bool enabled) {
    _practice.setSoundEnabled(enabled);
    _saveAppPreferences(_appPreferences.copyWith(soundEnabled: enabled));
  }

  void _setPlayPromptSound(bool enabled) {
    if (_appPreferences.playPromptSound == enabled) return;
    _practice.setPlayPromptSound(enabled);
    _saveAppPreferences(_appPreferences.copyWith(playPromptSound: enabled));
  }

  void _setPlayAnswerSound(bool enabled) {
    if (_appPreferences.playAnswerSound == enabled) return;
    _practice.setPlayAnswerSound(enabled);
    _saveAppPreferences(_appPreferences.copyWith(playAnswerSound: enabled));
  }

  void _setKeyLabelMode(PianoKeyLabelMode mode) {
    if (_appPreferences.keyLabelMode == mode) return;
    _saveAppPreferences(_appPreferences.copyWith(keyLabelMode: mode));
  }

  void _toggleShowNoteName() {
    _saveAppPreferences(
      _appPreferences.copyWith(showNoteName: !_appPreferences.showNoteName),
    );
  }

  void _setSelectedOctaveMask(int mask) {
    final sanitized = mask & _practice.availableOctaveMask;
    if (sanitized == 0 || _appPreferences.selectedOctaveMask == sanitized) {
      return;
    }
    final currentSettings = _practice.settings;
    final clearedPreset =
        currentSettings.preset != null || currentSettings.chordPreset != null;
    final nextSettings = clearedPreset
        ? currentSettings.copyWith(clearPreset: true)
        : currentSettings;
    _practice.updateSelectedOctaveMask(sanitized, nextSettings);
    if (clearedPreset) {
      _saveQuizSettings(nextSettings);
    }
    _saveAppPreferences(
      _appPreferences.copyWith(selectedOctaveMask: sanitized),
    );
  }

  void _setFit88(bool fit88) {
    if (_appPreferences.fit88 == fit88) return;
    _saveAppPreferences(_appPreferences.copyWith(fit88: fit88));
  }

  Future<void> _persistPreferences(
    String key,
    Future<bool> Function() save,
  ) async {
    if (!mounted) return;
    final request = (_preferenceSaveRequests[key] ?? 0) + 1;
    _preferenceSaveRequests[key] = request;
    _failedPreferenceSaves.remove(key);
    _updatePreferenceNotice();
    final saved = await save();
    if (!mounted || _preferenceSaveRequests[key] != request) return;
    if (!saved) _failedPreferenceSaves[key] = save;
    _updatePreferenceNotice();
  }

  void _updatePreferenceNotice() {
    final messenger = ScaffoldMessenger.of(context);
    if (_failedPreferenceSaves.isEmpty) {
      if (_preferenceNoticeVisible) {
        _preferenceNoticeVisible = false;
        _preferenceNoticeId++;
        messenger.removeCurrentSnackBar();
      }
      return;
    }
    if (_preferenceNoticeVisible) return;
    messenger.clearSnackBars();
    messenger.removeCurrentSnackBar();
    _preferenceNoticeVisible = true;
    final notice = ++_preferenceNoticeId;
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(_strings.preferencesSaveFailed),
        showCloseIcon: true,
        action: SnackBarAction(
          label: _strings.retryAction,
          onPressed: () {
            final failed = Map.of(_failedPreferenceSaves);
            for (final entry in failed.entries) {
              unawaited(_persistPreferences(entry.key, entry.value));
            }
          },
        ),
      ),
    );
    unawaited(
      controller.closed.then((_) {
        if (_preferenceNoticeId == notice) _preferenceNoticeVisible = false;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_quizSettingsLoaded || !_appPreferencesLoaded) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            key: ValueKey('preferences-loading'),
          ),
        ),
      );
    }

    final strings = _strings;
    final isIosMobile = defaultTargetPlatform == TargetPlatform.iOS;

    return LayoutBuilder(
      builder: (context, viewport) {
        final compactPhone =
            isIosMobile && min(viewport.maxWidth, viewport.maxHeight) < 600;

        return ListenableBuilder(
          listenable: _combinedController,
          builder: (context, _) {
            final settings = _practice.settings;
            final currentNote = _practice.currentNote;
            final currentChord = _practice.currentChord;
            final midiConnected = _midiSession.midiConnected;
            final pressedNoteColor = switch (_practice.lastAttemptCorrect) {
              true => AppPalette.success,
              false => AppPalette.warning,
              null => AppPalette.accentStrong,
            };
            final chordKeyColors = _practice.buildChordKeyColors(
              midiConnected: midiConnected,
              successColor: AppPalette.success,
              warningColor: AppPalette.warning,
              octaveAgnostic: compactPhone,
            );
            final keyboardSettings = settings.copyWith(
              clef: currentChord?.clef ?? currentNote?.clef ?? settings.clef,
              keySignature:
                  currentChord?.keySignature ??
                  currentNote?.keySignature ??
                  settings.keySignature,
            );

            Widget buildPracticeBody({required bool mobile}) {
              final earMuted =
                  settings.exerciseMode.isEarMode &&
                  !_appPreferences.soundEnabled;
              final includeQuizSlashBass =
                  settings.exerciseMode == ExerciseMode.chordQuiz &&
                  (settings.chordInversions.length > 1 ||
                      (currentChord != null &&
                          currentChord.inversion != ChordInversion.root));
              final lastWrongQuizSymbol = _practice.lastWrongQuizChoice?.symbol(
                settings.notation,
                includeSlashBass: includeQuizSlashBass,
              );
              final wrongEarPitch = _practice.lastWrongEarNoteChoice;
              final lastWrongEarNoteLabel = wrongEarPitch == null
                  ? null
                  : settings.notation.labelForLetter(
                      wrongEarPitch.letter,
                      accidental: wrongEarPitch.accidental,
                    );
              final canAnswer = _canAcceptInput && !earMuted;

              StudioPracticePage buildPracticeCard() {
                return StudioPracticePage(
                  compactMobile: mobile,
                  liveSettingsListenable: mobile ? _practice : null,
                  liveSettingsGetter: mobile ? () => _practice.settings : null,
                  settings: settings,
                  activeOctaveMask: _practice.activeOctaveMask,
                  currentNote: currentNote,
                  currentChord: currentChord,
                  chordEvaluation: _practice.lastChordEvaluation,
                  chordInputSnapshot: _practice.lastChordInputSnapshot,
                  latchedScreenCount: _practice.latchedScreenCount,
                  chordQuizChoices: _practice.chordQuizChoices,
                  wrongChoiceIndices: _practice.wrongQuizIndices,
                  lastWrongQuizSymbol: lastWrongQuizSymbol,
                  lastWrongEarNoteLabel: lastWrongEarNoteLabel,
                  lastAttemptCorrect: _practice.lastAttemptCorrect,
                  lastMidiNote: _practice.lastMidiNote,
                  displayedPlayedPitch: _practice.displayedPlayedPitch,
                  pressedNoteColor: pressedNoteColor,
                  showTargetNote: _appPreferences.showNoteName,
                  soundEnabled: _appPreferences.soundEnabled,
                  onEnableSound: () => _setSoundEnabled(true),
                  midiConnected: midiConnected,
                  sources: _midiSession.sources,
                  selectedSource: _midiSession.selectedSource,
                  strings: strings,
                  onSettingsChanged: _applySettings,
                  onNextNote: _practice.nextTask,
                  onClearChord: _practice.clearChordSelection,
                  onListenChord: _appPreferences.soundEnabled
                      ? _practice.playTargetChord
                      : null,
                  onListenNote: _appPreferences.soundEnabled
                      ? _practice.playTargetNote
                      : null,
                  onSelectChordChoice: !mobile && canAnswer
                      ? (index) => _practice.handleChordQuizChoice(
                          index,
                          canAcceptInput: _canAcceptInput,
                        )
                      : null,
                  onSelectEarNoteChoice: !mobile && canAnswer
                      ? (index) => _practice.handleEarNoteChoice(
                          index,
                          canAcceptInput: _canAcceptInput,
                        )
                      : null,
                  onToggleTargetNote: _toggleShowNoteName,
                  onNavigate: _navigateTo,
                );
              }

              return LayoutBuilder(
                builder: (context, constraints) {
                  if (mobile) {
                    final isLandscape =
                        constraints.maxWidth > constraints.maxHeight;
                    final deckHeight = isLandscape
                        ? (constraints.maxHeight * 0.36).clamp(108.0, 144.0)
                        : (constraints.maxHeight * 0.25).clamp(162.0, 190.0);
                    final isChordChoiceDeck =
                        settings.exerciseMode.hasMobileChoiceDeck;
                    return Column(
                      children: [
                        Expanded(child: buildPracticeCard()),
                        if (isChordChoiceDeck)
                          MobileChordQuizDeck(
                            choices: _practice.chordQuizChoices,
                            wrongIndices: _practice.wrongQuizIndices,
                            solved: _practice.lastAttemptCorrect == true,
                            notation: settings.notation,
                            includeSlashBass: includeQuizSlashBass,
                            height: deckHeight,
                            disabled: earMuted,
                            onSelectChoice: canAnswer
                                ? (index) => _practice.handleChordQuizChoice(
                                    index,
                                    canAcceptInput: _canAcceptInput,
                                  )
                                : null,
                          )
                        else
                          MobileKeyboardPanel(
                            collapsed:
                                midiConnected && !_showMobileKeyboardWithMidi,
                            midiConnected: midiConnected,
                            lastMidiNote: _practice.lastMidiNote,
                            highlightedMidiColors: chordKeyColors,
                            keyLabelMode: _appPreferences.keyLabelMode,
                            highlightColor: pressedNoteColor,
                            height: deckHeight,
                            disabled: earMuted,
                            onKeyTap: !midiConnected && canAnswer
                                ? (midi) => _practice.handleScreenKeyTap(
                                    midi,
                                    canAcceptInput: _canAcceptInput,
                                    sourceName: strings.onScreenKeyboard,
                                    octaveAgnostic: true,
                                  )
                                : null,
                            settings: keyboardSettings,
                          ),
                      ],
                    );
                  }

                  final keyboardHeight = (constraints.maxHeight * .31).clamp(
                    192.0,
                    252.0,
                  );
                  return Column(
                    children: [
                      Expanded(child: buildPracticeCard()),
                      StudioKeyboardPanel(
                        lastMidiNote: _practice.lastMidiNote,
                        highlightedMidiColors: chordKeyColors,
                        keyLabelMode: _appPreferences.keyLabelMode,
                        activeOctaveMask: _practice.activeOctaveMask,
                        availableOctaveMask: _practice.availableOctaveMask,
                        fit88: _appPreferences.fit88,
                        onFit88Changed: _setFit88,
                        onSelectedOctaveMaskChanged: _setSelectedOctaveMask,
                        highlightColor: pressedNoteColor,
                        height: keyboardHeight,
                        onKeyTap: !midiConnected && canAnswer
                            ? (midi) => _practice.handleScreenKeyTap(
                                midi,
                                canAcceptInput: _canAcceptInput,
                                sourceName: strings.onScreenKeyboard,
                              )
                            : null,
                        settings: keyboardSettings,
                        strings: strings,
                      ),
                    ],
                  );
                },
              );
            }

            Widget buildSettingsPage({required bool mobile}) {
              return StudioSettingsPage(
                page: _selectedPage,
                settings: settings,
                appPreferences: _appPreferences,
                midiConnected: midiConnected,
                selectedSource: _midiSession.selectedSource,
                sources: _midiSession.sources,
                lastMidiNote: _practice.lastMidiNote,
                heldMidiNotes: _practice.heldMidiNotes,
                loadingSources: _midiSession.loadingSources,
                onChanged: _applySettings,
                onPresetSelected: _applyPreset,
                onChordPresetSelected: _applyChordPreset,
                onThemeChanged: _setTheme,
                onKeyLabelModeChanged: _setKeyLabelMode,
                onSoundEnabledChanged: _setSoundEnabled,
                onPlayPromptChanged: _setPlayPromptSound,
                onPlayAnswerChanged: _setPlayAnswerSound,
                onRefreshSources: () => unawaited(_midiSession.loadSources()),
                onSelectMidiInput: (choice) =>
                    unawaited(_selectMidiInput(choice)),
                onOpenBluetoothMidi: () => unawaited(_openBluetoothMidi()),
                activeOctaveMask: mobile ? _practice.activeOctaveMask : null,
                availableOctaveMask: mobile
                    ? _practice.availableOctaveMask
                    : null,
                onSelectedOctaveMaskChanged: mobile
                    ? _setSelectedOctaveMask
                    : null,
                compactMobile: mobile,
                strings: strings,
              );
            }

            return CallbackShortcuts(
              bindings: <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.comma, meta: true):
                    _openSettings,
                const SingleActivator(
                  LogicalKeyboardKey.digit1,
                  meta: true,
                ): () => _navigateTo(StudioPage.practice),
                const SingleActivator(
                  LogicalKeyboardKey.digit2,
                  meta: true,
                ): () => _navigateTo(StudioPage.exercise),
                const SingleActivator(
                  LogicalKeyboardKey.digit3,
                  meta: true,
                ): () => _navigateTo(StudioPage.instrument),
                const SingleActivator(
                  LogicalKeyboardKey.digit4,
                  meta: true,
                ): () => _navigateTo(StudioPage.appearance),
                if (_selectedPage == StudioPage.practice &&
                    (settings.exerciseMode == ExerciseMode.chordQuiz ||
                        settings.exerciseMode == ExerciseMode.earChords) &&
                    (!settings.exerciseMode.isEarMode ||
                        _appPreferences.soundEnabled) &&
                    _canAcceptInput) ...{
                  const SingleActivator(LogicalKeyboardKey.digit1): () =>
                      _practice.handleChordQuizChoice(0, canAcceptInput: true),
                  const SingleActivator(LogicalKeyboardKey.digit2): () =>
                      _practice.handleChordQuizChoice(1, canAcceptInput: true),
                  const SingleActivator(LogicalKeyboardKey.digit3): () =>
                      _practice.handleChordQuizChoice(2, canAcceptInput: true),
                  const SingleActivator(LogicalKeyboardKey.digit4): () =>
                      _practice.handleChordQuizChoice(3, canAcceptInput: true),
                },
                if (_selectedPage == StudioPage.practice &&
                    settings.exerciseMode.isChordMode)
                  const SingleActivator(LogicalKeyboardKey.escape):
                      _practice.clearChordSelection,
              },
              child: Focus(
                autofocus: true,
                child: Scaffold(
                  body: SafeArea(
                    child: compactPhone
                        ? MobilePracticeShell(
                            page: _selectedPage,
                            strings: strings,
                            preferences: _appPreferences,
                            metronome: _metronome,
                            midiConnected: midiConnected,
                            canToggleKeyboardWithMidi:
                                !settings.exerciseMode.hasMobileChoiceDeck,
                            sources: _midiSession.sources,
                            selectedSource: _midiSession.selectedSource,
                            loadingSources: _midiSession.loadingSources,
                            showKeyboardWithMidi: _showMobileKeyboardWithMidi,
                            onToggleKeyboardWithMidi: () => setState(
                              () => _showMobileKeyboardWithMidi =
                                  !_showMobileKeyboardWithMidi,
                            ),
                            onNavigate: _navigateTo,
                            onSoundToggle: () => _setSoundEnabled(
                              !_appPreferences.soundEnabled,
                            ),
                            onMetronomeBpmChanged: _setMetronomeBpm,
                            onMetronomeBeatsChanged: _setMetronomeBeatsPerBar,
                            practiceChild: buildPracticeBody(mobile: true),
                            settingsChild: buildSettingsPage(mobile: true),
                          )
                        : StudioShell(
                            page: _selectedPage,
                            strings: strings,
                            preferences: _appPreferences,
                            settings: settings,
                            metronome: _metronome,
                            midiConnected: midiConnected,
                            sources: _midiSession.sources,
                            selectedSource: _midiSession.selectedSource,
                            lastMidiNote: _practice.lastMidiNote,
                            heldMidiNotes: !midiConnected
                                ? _practice.latchedScreenNotes
                                : _practice.heldMidiNotes,
                            currentChord: currentChord,
                            loadingSources: _midiSession.loadingSources,
                            onNavigate: _navigateTo,
                            onSoundToggle: () => _setSoundEnabled(
                              !_appPreferences.soundEnabled,
                            ),
                            onMetronomeBpmChanged: _setMetronomeBpm,
                            onMetronomeBeatsChanged: _setMetronomeBeatsPerBar,
                            child: _selectedPage == StudioPage.practice
                                ? buildPracticeBody(mobile: false)
                                : buildSettingsPage(mobile: false),
                          ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
