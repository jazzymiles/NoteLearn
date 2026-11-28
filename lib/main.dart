import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show
        LicenseEntryWithLineBreaks,
        LicenseRegistry,
        TargetPlatform,
        defaultTargetPlatform;
import 'package:flutter/services.dart'
    show LogicalKeyboardKey, MethodCall, MethodChannel, rootBundle;
import 'package:intl/intl.dart' show NumberFormat;

import 'l10n/generated/app_strings.dart';

import 'src/keyboard_profile.dart';
import 'src/midi_bridge.dart';
import 'src/music_theory.dart';
import 'src/app_preferences.dart';
import 'src/quiz_settings_store.dart';
import 'src/soundfont_player.dart';
import 'src/staff_painter.dart';
import 'src/music_glyphs.dart';

part 'src/app_strings.dart';
part 'src/ui/app_theme.dart';
part 'src/ui/piano_keyboard.dart';
part 'src/ui/settings_pane.dart';
part 'src/ui/theme_presets.dart';
part 'src/ui/trainer_widgets.dart';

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

typedef SettingsChanged =
    void Function(QuizSettings settings, {bool regenerate});

enum StudioPage { practice, exercise, instrument, appearance }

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
        theme: _studioTheme(variant),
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
  final MidiBridge _midiBridge = MidiBridge();
  final AppPreferencesStore _appPreferencesStore = AppPreferencesStore();
  final KeyboardProfileStore _keyboardProfileStore = KeyboardProfileStore();
  final QuizSettingsStore _quizSettingsStore = QuizSettingsStore();
  final SoundFontPlayer _soundFontPlayer = SoundFontPlayer();
  final Random _random = Random();

  QuizSettings _settings = QuizSettings.initial();
  List<MidiSourceInfo> _sources = const [];
  MidiSourceInfo? _selectedSource;
  QuizNote? _currentNote;
  MidiNoteEvent? _lastMidiNote;
  Pitch? _displayedPlayedPitch;
  StreamSubscription<MidiBridgeEvent>? _midiSubscription;
  Timer? _advanceTimer;
  KeyboardProfile _keyboardProfile = const KeyboardProfile();
  AppPreferences _appPreferences = const AppPreferences();
  KeyboardCalibrationStep _calibrationStep = KeyboardCalibrationStep.idle;
  int? _firstCalibrationMidiNote;

  bool? _lastAttemptCorrect;
  bool _loadingSources = true;
  int _sourceRequest = 0;
  bool _keyboardProfileLoaded = false;
  bool _quizSettingsLoaded = false;
  bool _appPreferencesLoaded = false;
  bool _connectionInProgress = false;
  bool _refreshAfterConnection = false;
  bool _showTargetNote = false;
  int _noteSequence = 0;
  StudioPage _selectedPage = StudioPage.practice;
  bool _useOnScreenKeyboard = false;
  final Map<String, int> _preferenceSaveRequests = {};
  final Map<String, Future<bool> Function()> _failedPreferenceSaves = {};
  bool _preferenceNoticeVisible = false;
  int _preferenceNoticeId = 0;

  // Listing endpoints does not interrupt the current connection. Block input
  // only before its profile is ready or while actually switching endpoints.
  bool get _inputReady => _keyboardProfileLoaded && !_connectionInProgress;

  @override
  void initState() {
    super.initState();
    _currentNote = _generateQuizNote();
    _appChannel.setMethodCallHandler(_handleAppMethodCall);
    _midiSubscription = _midiBridge.events.listen(
      _handleMidiEvent,
      onError: (_) {
        if (!mounted) {
          return;
        }
        setState(() {
          _loadingSources = false;
        });
      },
    );
    unawaited(_loadSources());
    unawaited(_loadQuizSettings());
    unawaited(_loadAppPreferences());
  }

  @override
  void dispose() {
    _appChannel.setMethodCallHandler(null);
    _advanceTimer?.cancel();
    _midiSubscription?.cancel();
    _soundFontPlayer.dispose();
    _midiBridge.dispose();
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

  Future<void> _loadSources({bool preserveSelection = true}) async {
    if (!mounted) return;
    if (_connectionInProgress) {
      _refreshAfterConnection = true;
      return;
    }
    final request = ++_sourceRequest;
    setState(() => _loadingSources = true);
    final sources = await _midiBridge.fetchSources();
    if (!mounted || request != _sourceRequest) return;

    MidiSourceInfo? nextSelected;
    if (sources.isNotEmpty && !(preserveSelection && _useOnScreenKeyboard)) {
      if (preserveSelection && _selectedSource != null) {
        nextSelected = _findSourceById(sources, _selectedSource!.id);
      }
      nextSelected ??= sources.first;
    }

    // Device notifications also arrive for unrelated MIDI changes. Keep the
    // active exercise and connection when the selected endpoint still exists.
    if (_keyboardProfileLoaded && nextSelected?.id == _selectedSource?.id) {
      setState(() {
        _sources = sources;
        _selectedSource = nextSelected;
        _loadingSources = false;
      });
      return;
    }
    await _connectSource(nextSelected, request, sources: sources);
  }

  Future<void> _connectSource(
    MidiSourceInfo? source,
    int request, {
    List<MidiSourceInfo>? sources,
  }) async {
    _connectionInProgress = true;
    try {
      _advanceTimer?.cancel();
      var connectedSource = source;
      var connectionFailed = false;
      if (source == null) {
        await _midiBridge.disconnect();
      } else {
        final connected = await _midiBridge.selectSource(source.id);
        if (!connected) {
          connectedSource = null;
          connectionFailed = true;
        }
      }
      if (!mounted || request != _sourceRequest) return;
      final profile = await _keyboardProfileStore.load(
        connectedSource?.id ?? -1,
      );
      if (!mounted || request != _sourceRequest) return;

      setState(() {
        if (sources != null) _sources = sources;
        _selectedSource = connectedSource;
        _keyboardProfile = profile;
        _keyboardProfileLoaded = true;
        _calibrationStep = KeyboardCalibrationStep.idle;
        _firstCalibrationMidiNote = null;
        _loadingSources = false;
        _currentNote = _generateQuizNote();
        _lastMidiNote = null;
        _displayedPlayedPitch = null;
        _lastAttemptCorrect = null;
        _showTargetNote = false;
      });
      if (connectionFailed) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_strings.midiConnectionFailed)));
      }
    } finally {
      if (request == _sourceRequest) {
        _connectionInProgress = false;
        if (mounted && _refreshAfterConnection) {
          _refreshAfterConnection = false;
          unawaited(_loadSources());
        }
      }
    }
  }

  MidiSourceInfo? _findSourceById(List<MidiSourceInfo> sources, int id) {
    for (final source in sources) {
      if (source.id == id) {
        return source;
      }
    }
    return null;
  }

  Future<void> _selectSource(MidiSourceInfo? source) async {
    if (!mounted) return;
    final request = ++_sourceRequest;
    setState(() {
      _useOnScreenKeyboard = source == null;
      _loadingSources = true;
    });
    await _connectSource(source, request);
  }

  void _handleMidiEvent(MidiBridgeEvent event) {
    switch (event) {
      case MidiNoteEvent():
        if (_inputReady &&
            _selectedSource != null &&
            (event.sourceId == null || event.sourceId == _selectedSource!.id)) {
          _handleMidiNote(event);
        }
      case MidiSourcesChangedEvent():
        unawaited(_loadSources());
    }
  }

  void _handleMidiNote(MidiNoteEvent event) {
    if (event.velocity <= 0 ||
        event.pitch == null ||
        !_inputReady ||
        !_quizSettingsLoaded ||
        !_appPreferencesLoaded) {
      return;
    }
    unawaited(
      _soundFontPlayer.playNote(event.midiNote, velocity: event.velocity),
    );
    if (_calibrationStep != KeyboardCalibrationStep.idle) {
      _captureCalibrationNote(event);
      return;
    }

    // While configuring the instrument, notes are audible but are not graded.
    final currentNote = _currentNote;
    if (currentNote == null || _selectedPage != StudioPage.practice) {
      return;
    }
    // A completed manual exercise stays available for review. Further keys may
    // still sound, but only the Next note action starts another attempt.
    if (!_settings.autoAdvance && _lastAttemptCorrect == true) return;

    final pressedPitch = pitchFromMidiNumberInKey(
      event.midiNote,
      currentNote.keySignature,
    );

    if (pressedPitch == null) {
      return;
    }

    _advanceTimer?.cancel();

    final isCorrect = _keyboardProfile.accepts(
      targetMidiNote: currentNote.pitch.midiNumber,
      playedMidiNote: event.midiNote,
    );
    final displayedPitch = isCorrect
        ? currentNote.pitch
        : _keyboardProfile.validationMode == NoteValidationMode.anyOctave
        ? pitchForMidiNoteNearTarget(
            event.midiNote,
            currentNote.pitch,
            keySignature: currentNote.keySignature,
          )
        : pressedPitch;

    if (isCorrect) {
      setState(() {
        _lastMidiNote = event;
        _displayedPlayedPitch = displayedPitch;
        _lastAttemptCorrect = true;
        _showTargetNote = false;
      });

      _scheduleAdvance();
      return;
    }

    setState(() {
      _lastMidiNote = event;
      _displayedPlayedPitch = displayedPitch;
      _lastAttemptCorrect = false;
    });
  }

  void _captureCalibrationNote(MidiNoteEvent event) {
    if (_calibrationStep == KeyboardCalibrationStep.waitingForFirstKey) {
      setState(() {
        _firstCalibrationMidiNote = event.midiNote;
        _calibrationStep = KeyboardCalibrationStep.waitingForSecondKey;
        _lastMidiNote = event;
        _displayedPlayedPitch = event.pitch;
        _lastAttemptCorrect = null;
      });
      return;
    }

    final firstMidiNote = _firstCalibrationMidiNote;
    if (firstMidiNote == null || event.midiNote == firstMidiNote) {
      return;
    }

    final minMidiNote = min(firstMidiNote, event.midiNote);
    final maxMidiNote = max(firstMidiNote, event.midiNote);
    final profile = _keyboardProfile.copyWith(
      validationMode: NoteValidationMode.calibratedRange,
      minMidiNote: minMidiNote,
      maxMidiNote: maxMidiNote,
    );

    setState(() {
      _keyboardProfile = profile;
      _calibrationStep = KeyboardCalibrationStep.idle;
      _firstCalibrationMidiNote = null;
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
      _lastAttemptCorrect = null;
      _currentNote = _generateQuizNote();
    });
    _saveKeyboardProfile(profile);
  }

  void _handleScreenKeyTap(int midiNote) {
    _handleMidiNote(
      MidiNoteEvent(
        midiNote: midiNote,
        velocity: 100,
        channel: 0,
        sourceId: -1,
        sourceName: _strings.onScreenKeyboard,
      ),
    );
  }

  void _applySettings(QuizSettings settings, {bool regenerate = true}) {
    final progressionChanged =
        settings.autoAdvance != _settings.autoAdvance ||
        settings.advanceDelayMs != _settings.advanceDelayMs;
    if (regenerate || progressionChanged) {
      _advanceTimer?.cancel();
    }
    setState(() {
      _settings = settings;
      if (regenerate) {
        _currentNote = _generateQuizNote();
        _lastMidiNote = null;
        _displayedPlayedPitch = null;
        _lastAttemptCorrect = null;
        _showTargetNote = false;
      }
    });
    if (!regenerate && progressionChanged) _scheduleAdvance();
    unawaited(
      _persistPreferences('exercise', () => _quizSettingsStore.save(settings)),
    );
  }

  Future<void> _loadQuizSettings() async {
    final settings = await _quizSettingsStore.load();
    if (!mounted) {
      return;
    }
    _advanceTimer?.cancel();
    setState(() {
      _settings = settings;
      _quizSettingsLoaded = true;
      _currentNote = _generateQuizNote();
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
      _lastAttemptCorrect = null;
      _showTargetNote = false;
    });
  }

  Future<void> _loadAppPreferences() async {
    final preferences = await _appPreferencesStore.load();
    if (!mounted) {
      return;
    }
    appThemeVariant.value = preferences.theme;
    unawaited(_soundFontPlayer.setEnabled(preferences.soundEnabled));
    setState(() {
      _appPreferences = preferences;
      _appPreferencesLoaded = true;
    });
  }

  void _setTheme(AppThemeVariant theme) {
    final preferences = _appPreferences.copyWith(theme: theme);
    appThemeVariant.value = theme;
    setState(() {
      _appPreferences = preferences;
    });
    unawaited(
      _persistPreferences(
        'appearance',
        () => _appPreferencesStore.save(preferences),
      ),
    );
  }

  void _setSoundEnabled(bool enabled) {
    final preferences = _appPreferences.copyWith(soundEnabled: enabled);
    setState(() {
      _appPreferences = preferences;
    });
    unawaited(_soundFontPlayer.setEnabled(enabled));
    unawaited(
      _persistPreferences(
        'appearance',
        () => _appPreferencesStore.save(preferences),
      ),
    );
  }

  void _setKeyLabelMode(PianoKeyLabelMode mode) {
    if (_appPreferences.keyLabelMode == mode) return;
    final preferences = _appPreferences.copyWith(keyLabelMode: mode);
    setState(() {
      _appPreferences = preferences;
    });
    unawaited(
      _persistPreferences(
        'appearance',
        () => _appPreferencesStore.save(preferences),
      ),
    );
  }

  void _nextNote() {
    _advanceTimer?.cancel();
    setState(() {
      _currentNote = _generateQuizNote();
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
      _lastAttemptCorrect = null;
      _showTargetNote = false;
    });
  }

  void _toggleTargetNoteVisibility() {
    setState(() {
      _showTargetNote = !_showTargetNote;
    });
  }

  void _navigateTo(StudioPage page) {
    if (_selectedPage == page) return;
    _advanceTimer?.cancel();
    setState(() {
      _selectedPage = page;
      if (page != StudioPage.instrument) {
        if (_calibrationStep != KeyboardCalibrationStep.idle) {
          _lastMidiNote = null;
          _displayedPlayedPitch = null;
          _lastAttemptCorrect = null;
        }
        _calibrationStep = KeyboardCalibrationStep.idle;
        _firstCalibrationMidiNote = null;
      }
    });
    if (page == StudioPage.practice && _lastAttemptCorrect == true) {
      _scheduleAdvance();
    }
  }

  void _cancelKeyboardCalibration() {
    setState(() {
      _calibrationStep = KeyboardCalibrationStep.idle;
      _firstCalibrationMidiNote = null;
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
    });
  }

  void _scheduleAdvance() {
    _advanceTimer?.cancel();
    if (!_settings.autoAdvance ||
        _selectedPage != StudioPage.practice ||
        _lastAttemptCorrect != true) {
      return;
    }
    _advanceTimer = Timer(Duration(milliseconds: _settings.advanceDelayMs), () {
      if (mounted &&
          _settings.autoAdvance &&
          _selectedPage == StudioPage.practice) {
        _nextNote();
      }
    });
  }

  QuizNote? _generateQuizNote() {
    _noteSequence++;
    final useRange =
        _keyboardProfile.validationMode == NoteValidationMode.calibratedRange &&
        _keyboardProfile.hasCalibratedRange;
    return generateRandomQuizNote(
      _settings,
      _random,
      minMidiNote: useRange ? _keyboardProfile.minMidiNote : null,
      maxMidiNote: useRange ? _keyboardProfile.maxMidiNote : null,
    );
  }

  void _setValidationMode(NoteValidationMode validationMode) {
    if (_loadingSources) return;
    if (validationMode == NoteValidationMode.calibratedRange &&
        !_keyboardProfile.hasCalibratedRange) {
      _startKeyboardCalibration();
      return;
    }
    final profile = _keyboardProfile.copyWith(validationMode: validationMode);
    _advanceTimer?.cancel();
    setState(() {
      _keyboardProfile = profile;
      _calibrationStep = KeyboardCalibrationStep.idle;
      _firstCalibrationMidiNote = null;
      _currentNote = _generateQuizNote();
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
      _lastAttemptCorrect = null;
      _showTargetNote = false;
    });
    _saveKeyboardProfile(profile);
  }

  void _startKeyboardCalibration() {
    if (_selectedSource == null || _loadingSources) {
      return;
    }
    _advanceTimer?.cancel();
    setState(() {
      _calibrationStep = KeyboardCalibrationStep.waitingForFirstKey;
      _firstCalibrationMidiNote = null;
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
      _lastAttemptCorrect = null;
      _showTargetNote = false;
    });
  }

  void _clearKeyboardCalibration() {
    if (_loadingSources) return;
    _advanceTimer?.cancel();
    final profile = _keyboardProfile.withoutRange();
    setState(() {
      _keyboardProfile = profile;
      _calibrationStep = KeyboardCalibrationStep.idle;
      _firstCalibrationMidiNote = null;
      _currentNote = _generateQuizNote();
      _lastMidiNote = null;
      _displayedPlayedPitch = null;
      _lastAttemptCorrect = null;
      _showTargetNote = false;
    });
    _saveKeyboardProfile(profile);
  }

  void _saveKeyboardProfile(KeyboardProfile profile) {
    final sourceId = _selectedSource?.id ?? -1;
    unawaited(
      _persistPreferences(
        'instrument:$sourceId',
        () => _keyboardProfileStore.save(sourceId, profile),
      ),
    );
  }

  Future<void> _persistPreferences(
    String key,
    Future<bool> Function() save,
  ) async {
    if (!mounted) return;
    final request = (_preferenceSaveRequests[key] ?? 0) + 1;
    _preferenceSaveRequests[key] = request;
    // A new edit supersedes any failed snapshot for this settings group.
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
    // Keep a single current error. Closing an arbitrary queued or expired
    // SnackBar controller can dismiss a different notice or assert in Flutter.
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
            // Retry every failed group using its latest snapshot, including
            // profiles for devices that are no longer selected.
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

  AppStrings get _strings => AppStrings.of(context);

  @override
  Widget build(BuildContext context) {
    // Load the saved exercise and preferences before accepting edits. Otherwise
    // a late startup read can overwrite the user's first choice (including mute).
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
    final pressedNoteColor = switch (_lastAttemptCorrect) {
      true => AppPalette.success,
      false => AppPalette.warning,
      null => AppPalette.accentStrong,
    };
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.comma, meta: true):
            _openSettings,
        const SingleActivator(LogicalKeyboardKey.digit1, meta: true): () =>
            _navigateTo(StudioPage.practice),
        const SingleActivator(LogicalKeyboardKey.digit2, meta: true): () =>
            _navigateTo(StudioPage.exercise),
        const SingleActivator(LogicalKeyboardKey.digit3, meta: true): () =>
            _navigateTo(StudioPage.instrument),
        const SingleActivator(LogicalKeyboardKey.digit4, meta: true): () =>
            _navigateTo(StudioPage.appearance),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: SafeArea(
            child: _StudioShell(
              page: _selectedPage,
              strings: strings,
              preferences: _appPreferences,
              settings: _settings,
              keyboardProfile: _keyboardProfile,
              selectedSource: _selectedSource,
              lastMidiNote: _lastMidiNote,
              loadingSources: _loadingSources,
              onNavigate: _navigateTo,
              onSoundToggle: () =>
                  _setSoundEnabled(!_appPreferences.soundEnabled),
              child: _selectedPage == StudioPage.practice
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final keyboardHeight = (constraints.maxHeight * .31)
                            .clamp(192.0, 252.0);
                        return Column(
                          children: [
                            Expanded(
                              child: _StudioPractice(
                                settings: _settings,
                                keyboardProfile: _keyboardProfile,
                                currentNote: _currentNote,
                                noteSequence: _noteSequence,
                                lastAttemptCorrect: _lastAttemptCorrect,
                                lastMidiNote: _lastMidiNote,
                                displayedPlayedPitch: _displayedPlayedPitch,
                                pressedNoteColor: pressedNoteColor,
                                showTargetNote: _showTargetNote,
                                selectedSource: _selectedSource,
                                strings: strings,
                                onSettingsChanged: _applySettings,
                                onNextNote: _nextNote,
                                onToggleTargetNote: _toggleTargetNoteVisibility,
                                onNavigate: _navigateTo,
                                onRecoverRange: () => _setValidationMode(
                                  NoteValidationMode.anyOctave,
                                ),
                              ),
                            ),
                            _StudioKeyboardPanel(
                              lastMidiNote: _lastMidiNote,
                              keyboardProfile: _keyboardProfile,
                              keyLabelMode: _appPreferences.keyLabelMode,
                              onKeyLabelModeChanged: _setKeyLabelMode,
                              highlightColor: pressedNoteColor,
                              height: keyboardHeight,
                              onKeyTap: _selectedSource == null && _inputReady
                                  ? _handleScreenKeyTap
                                  : null,
                              currentNote: _currentNote,
                              settings: _currentNote == null
                                  ? _settings
                                  : _settings.copyWith(
                                      clef: _currentNote!.clef,
                                      keySignature: _currentNote!.keySignature,
                                    ),
                              strings: strings,
                              selectedSource: _selectedSource,
                            ),
                          ],
                        );
                      },
                    )
                  : _StudioSettingsPage(
                      page: _selectedPage,
                      settings: _settings,
                      appPreferences: _appPreferences,
                      keyboardProfile: _keyboardProfile,
                      selectedSource: _selectedSource,
                      sources: _sources,
                      loadingSources: _loadingSources,
                      calibrationStep: _calibrationStep,
                      onChanged: _applySettings,
                      onThemeChanged: _setTheme,
                      onSoundEnabledChanged: _setSoundEnabled,
                      onValidationModeChanged: _setValidationMode,
                      onStartCalibration: _startKeyboardCalibration,
                      onClearCalibration: _clearKeyboardCalibration,
                      onCancelCalibration: _cancelKeyboardCalibration,
                      onPractice: () => _navigateTo(StudioPage.practice),
                      onRefreshSources: () => unawaited(_loadSources()),
                      onSelectSource: (source) =>
                          unawaited(_selectSource(source)),
                      strings: strings,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
