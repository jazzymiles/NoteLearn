import 'dart:async';
import 'dart:collection';
import 'dart:math';

import 'package:flutter/material.dart';

import '../midi_bridge.dart';
import '../music_theory.dart';
import '../soundfont_player.dart';

class PracticeController extends ChangeNotifier {
  PracticeController({
    SoundFontPlayer? soundFontPlayer,
    Random? random,
  }) : _soundFontPlayer = soundFontPlayer ?? SoundFontPlayer(),
       _random = random ?? Random() {
    _currentNote = _generateQuizNote();
  }

  final SoundFontPlayer _soundFontPlayer;
  final Random _random;

  SoundFontPlayer get soundFontPlayer => _soundFontPlayer;

  QuizSettings _settings = QuizSettings.initial();
  int? _selectedOctaveMask;
  QuizNote? _currentNote;
  QuizChord? _currentChord;
  List<ChordQuizChoice> _chordQuizChoices = const [];
  final Set<int> _wrongQuizIndices = <int>{};
  int? _lastWrongQuizIndex;
  int? _lastWrongEarNoteIndex;
  final Set<int> _heldMidiNotes = <int>{};
  final Set<int> _latchedScreenNotes = <int>{};
  ChordAttemptEvaluation? _lastChordEvaluation;
  Set<int> _lastChordInputSnapshot = const {};
  MidiNoteEvent? _lastMidiNote;
  Pitch? _displayedPlayedPitch;
  bool? _lastAttemptCorrect;
  Timer? _advanceTimer;
  Timer? _screenChordResetTimer;
  Timer? _promptDelayTimer;
  bool _screenChordAutoResetPending = false;
  bool _isPracticePageActive = true;
  bool _soundEnabled = true;
  bool _playPromptSound = false;
  bool _playAnswerSound = true;
  bool _startupReadyForPrompt = false;
  bool _promptPlayedForCurrentTarget = false;
  bool _disposed = false;

  QuizSettings get settings => _settings;
  QuizNote? get currentNote => _currentNote;
  QuizChord? get currentChord => _currentChord;
  List<ChordQuizChoice> get chordQuizChoices => _chordQuizChoices;
  Set<int> get wrongQuizIndices => UnmodifiableSetView(_wrongQuizIndices);
  ChordQuizChoice? get lastWrongQuizChoice =>
      _lastWrongQuizIndex != null &&
          _lastWrongQuizIndex! >= 0 &&
          _lastWrongQuizIndex! < _chordQuizChoices.length
      ? _chordQuizChoices[_lastWrongQuizIndex!]
      : null;
  Pitch? get lastWrongEarNoteChoice =>
      _lastWrongEarNoteIndex != null &&
          _lastWrongEarNoteIndex! >= 0 &&
          _lastWrongEarNoteIndex! < chromaticSharpNoteChoices.length
      ? chromaticSharpNoteChoices[_lastWrongEarNoteIndex!]
      : null;
  bool get soundEnabled => _soundEnabled;
  bool get isEarModeBlockedByMutedSound =>
      _settings.exerciseMode.isEarMode && !_soundEnabled;
  Set<int> get heldMidiNotes => UnmodifiableSetView(_heldMidiNotes);
  Set<int> get latchedScreenNotes => UnmodifiableSetView(_latchedScreenNotes);
  int get latchedScreenCount => _latchedScreenNotes.length;
  ChordAttemptEvaluation? get lastChordEvaluation => _lastChordEvaluation;
  Set<int> get lastChordInputSnapshot => _lastChordInputSnapshot;
  MidiNoteEvent? get lastMidiNote => _lastMidiNote;
  Pitch? get displayedPlayedPitch => _displayedPlayedPitch;
  bool? get lastAttemptCorrect => _lastAttemptCorrect;

  int get availableOctaveMask => availableOctavesForSettings(_settings);

  int get activeOctaveMask =>
      resolveActiveOctaves(_settings, _selectedOctaveMask);

  void cancelAdvanceTimer() {
    _advanceTimer?.cancel();
    _screenChordResetTimer?.cancel();
    _promptDelayTimer?.cancel();
    _screenChordAutoResetPending = false;
  }

  void setSoundEnabled(bool enabled) {
    final turnedOn = enabled && !_soundEnabled;
    _soundEnabled = enabled;
    if (!enabled) {
      _promptDelayTimer?.cancel();
    }
    unawaited(
      _soundFontPlayer.setEnabled(enabled).then((_) {
        if (turnedOn && !_disposed && _soundEnabled) {
          _promptPlayedForCurrentTarget = false;
          _maybePlayPrompt();
        }
      }),
    );
    notifyListeners();
  }

  void setPlayPromptSound(bool enabled) {
    final turnedOn = enabled && !_playPromptSound;
    _playPromptSound = enabled;
    if (!enabled && !_settings.exerciseMode.isEarMode) {
      _promptDelayTimer?.cancel();
    } else if (turnedOn) {
      _promptPlayedForCurrentTarget = false;
      _maybePlayPrompt();
    }
  }

  void setPlayAnswerSound(bool enabled) {
    _playAnswerSound = enabled;
  }

  void markStartupReady() {
    _startupReadyForPrompt = true;
    _maybePlayPrompt();
  }

  bool get _shouldAutoPlayPrompt =>
      _playPromptSound || _settings.exerciseMode.isEarMode;

  void _playTargetAudioNow() {
    if (!_soundEnabled || _disposed) return;
    if (_settings.exerciseMode.isChordMode) {
      final chord = _currentChord;
      if (chord == null) return;
      unawaited(
        _soundFontPlayer.playChord(
          chord.notes.map((n) => n.pitch.midiNumber),
          velocity: 88,
          stagger: Duration.zero,
        ),
      );
      return;
    }
    final note = _currentNote;
    if (note == null) return;
    unawaited(_soundFontPlayer.playNote(note.pitch.midiNumber, velocity: 92));
  }

  void _maybePlayPrompt({bool delaySlightly = false}) {
    _promptDelayTimer?.cancel();
    if (!_soundEnabled ||
        !_shouldAutoPlayPrompt ||
        !_startupReadyForPrompt ||
        !_isPracticePageActive ||
        _promptPlayedForCurrentTarget) {
      return;
    }
    _promptPlayedForCurrentTarget = true;
    if (delaySlightly) {
      _promptDelayTimer = Timer(const Duration(milliseconds: 220), () {
        if (!_disposed &&
            _soundEnabled &&
            _shouldAutoPlayPrompt &&
            _isPracticePageActive) {
          _playTargetAudioNow();
        }
      });
      return;
    }
    _playTargetAudioNow();
  }

  void setPracticePageActive(bool active) {
    _advanceTimer?.cancel();
    if (!active) {
      _promptDelayTimer?.cancel();
      if (_screenChordAutoResetPending) {
        _screenChordResetTimer?.cancel();
        _screenChordAutoResetPending = false;
        _latchedScreenNotes.clear();
      }
    }
    _isPracticePageActive = active;
    if (active) {
      if (_lastAttemptCorrect == true) {
        _scheduleAdvance();
      } else {
        _maybePlayPrompt();
      }
    }
  }

  void applyLoadedQuizSettings(QuizSettings settings) {
    _advanceTimer?.cancel();
    _settings = settings;
    _resetAttemptInternal();
    notifyListeners();
  }

  void applyLoadedSelectedOctaveMask(int? selectedOctaveMask) {
    _selectedOctaveMask = selectedOctaveMask;
    if (!_currentTargetFitsMask(activeOctaveMask)) {
      _resetAttemptInternal();
    }
    notifyListeners();
  }

  void applySettings(QuizSettings nextSettings, {bool regenerate = true}) {
    final progressionChanged =
        nextSettings.autoAdvance != _settings.autoAdvance ||
        nextSettings.advanceDelayMs != _settings.advanceDelayMs;
    if (regenerate || progressionChanged) {
      _advanceTimer?.cancel();
    }
    _settings = nextSettings;
    if (regenerate) {
      _resetAttemptInternal();
      _maybePlayPrompt();
    }
    notifyListeners();
    if (!regenerate && progressionChanged) {
      _scheduleAdvance();
    }
  }

  void applyPresetSettings(QuizSettings nextSettings) {
    _advanceTimer?.cancel();
    _settings = nextSettings;
    _selectedOctaveMask = null;
    _isPracticePageActive = true;
    _resetAttemptInternal();
    _maybePlayPrompt();
    notifyListeners();
  }

  void updateSelectedOctaveMask(int sanitizedMask, QuizSettings nextSettings) {
    _settings = nextSettings;
    _selectedOctaveMask = sanitizedMask;
    if (!_currentTargetFitsMask(sanitizedMask)) {
      _resetAttemptInternal();
      _maybePlayPrompt();
    }
    notifyListeners();
  }

  void resetAttemptQuietly() {
    _resetAttemptInternal();
    if (_startupReadyForPrompt && _settings.exerciseMode.isEarMode) {
      _maybePlayPrompt();
    }
  }

  void nextTask({bool fromAutoAdvance = false}) {
    _resetAttemptInternal();
    _maybePlayPrompt(
      delaySlightly:
          fromAutoAdvance &&
          _playAnswerSound &&
          _settings.advanceDelayMs < 220,
    );
    notifyListeners();
  }

  void clearChordSelection() {
    if (!_settings.exerciseMode.isChordMode || _lastAttemptCorrect == true) {
      return;
    }
    _screenChordResetTimer?.cancel();
    _screenChordAutoResetPending = false;
    _heldMidiNotes.clear();
    _latchedScreenNotes.clear();
    _lastChordEvaluation = null;
    _lastChordInputSnapshot = const {};
    _lastAttemptCorrect = null;
    notifyListeners();
  }

  void playTargetChord() {
    final chord = _currentChord;
    if (chord == null || !_soundEnabled) return;
    unawaited(
      _soundFontPlayer.playChord(
        chord.notes.map((n) => n.pitch.midiNumber),
        velocity: 88,
      ),
    );
  }

  void playTargetNote() {
    final note = _currentNote;
    if (note == null || !_soundEnabled) return;
    unawaited(_soundFontPlayer.playNote(note.pitch.midiNumber, velocity: 92));
  }

  void handleMidiNote(
    MidiNoteEvent event, {
    required bool canAcceptInput,
    bool octaveAgnostic = false,
  }) {
    if (event.velocity <= 0) {
      handleMidiNoteOff(event.midiNote, octaveAgnostic: octaveAgnostic);
      return;
    }
    if (event.pitch == null || !canAcceptInput) {
      return;
    }
    if (_soundEnabled && _playAnswerSound) {
      unawaited(
        _soundFontPlayer.playNote(event.midiNote, velocity: event.velocity),
      );
    }
    _heldMidiNotes.add(event.midiNote);

    if (!_isPracticePageActive || isEarModeBlockedByMutedSound) {
      _lastMidiNote = event;
      notifyListeners();
      return;
    }

    if (_settings.exerciseMode.isChordMode) {
      final currentChord = _currentChord;
      if (currentChord == null || _lastAttemptCorrect == true) {
        _lastMidiNote = event;
        notifyListeners();
        return;
      }
      _evaluateChordInput(
        _heldMidiNotes,
        triggerEvent: event,
        octaveAgnostic: octaveAgnostic,
      );
      return;
    }

    final currentNote = _currentNote;
    if (currentNote == null) {
      _lastMidiNote = event;
      notifyListeners();
      return;
    }
    if (!_settings.autoAdvance && _lastAttemptCorrect == true) return;

    final effectiveMidi = octaveAgnostic
        ? _resolveOctaveAgnosticNoteMidi(event.midiNote)
        : event.midiNote;
    final pressedPitch = pitchFromMidiNumberInKey(
      effectiveMidi,
      currentNote.keySignature,
    );
    if (pressedPitch == null) return;

    _advanceTimer?.cancel();

    final isCorrect = effectiveMidi == currentNote.pitch.midiNumber;
    final displayedPitch = isCorrect ? currentNote.pitch : pressedPitch;

    _lastWrongEarNoteIndex = null;
    _lastMidiNote = event;
    _displayedPlayedPitch = displayedPitch;
    _lastAttemptCorrect = isCorrect;
    notifyListeners();

    if (isCorrect) {
      _scheduleAdvance();
    }
  }

  void handleMidiNoteOff(int midiNote, {bool octaveAgnostic = false}) {
    final removed = _heldMidiNotes.remove(midiNote);
    if (!removed) return;
    if (!_settings.exerciseMode.isChordMode ||
        !_isPracticePageActive ||
        isEarModeBlockedByMutedSound ||
        _lastAttemptCorrect == true) {
      notifyListeners();
      return;
    }
    _evaluateChordInput(_heldMidiNotes, octaveAgnostic: octaveAgnostic);
  }

  void handleMidiAllNotesOff() {
    if (_heldMidiNotes.isEmpty) return;
    _heldMidiNotes.clear();
    if (!_settings.exerciseMode.isChordMode ||
        !_isPracticePageActive ||
        isEarModeBlockedByMutedSound ||
        _lastAttemptCorrect == true) {
      notifyListeners();
      return;
    }
    _evaluateChordInput(_heldMidiNotes);
  }

  void handleChordQuizChoice(
    int index, {
    required bool canAcceptInput,
  }) {
    final supportsChordChoices =
        _settings.exerciseMode == ExerciseMode.chordQuiz ||
        _settings.exerciseMode == ExerciseMode.earChords;
    if (!canAcceptInput ||
        !_isPracticePageActive ||
        !supportsChordChoices ||
        isEarModeBlockedByMutedSound ||
        _lastAttemptCorrect == true ||
        index < 0 ||
        index >= _chordQuizChoices.length) {
      return;
    }
    _advanceTimer?.cancel();
    _screenChordResetTimer?.cancel();
    _screenChordAutoResetPending = false;
    _latchedScreenNotes.clear();
    _lastChordEvaluation = null;
    _lastChordInputSnapshot = const {};

    final choice = _chordQuizChoices[index];
    if (_soundEnabled && _playAnswerSound) {
      final chordToPlay = choice.isCorrect
          ? (_currentChord ?? choice.chord)
          : choice.chord;
      unawaited(
        _soundFontPlayer.playChord(
          chordToPlay.notes.map((n) => n.pitch.midiNumber),
          velocity: 88,
          stagger: Duration.zero,
        ),
      );
    }
    if (choice.isCorrect) {
      _lastWrongQuizIndex = null;
      _lastAttemptCorrect = true;
      notifyListeners();
      _scheduleAdvance();
      return;
    }
    _wrongQuizIndices.add(index);
    _lastWrongQuizIndex = index;
    _lastAttemptCorrect = false;
    notifyListeners();
  }

  void handleEarNoteChoice(
    int index, {
    required bool canAcceptInput,
  }) {
    final currentNote = _currentNote;
    if (!canAcceptInput ||
        !_isPracticePageActive ||
        _settings.exerciseMode != ExerciseMode.earNotes ||
        isEarModeBlockedByMutedSound ||
        currentNote == null ||
        _lastAttemptCorrect == true ||
        index < 0 ||
        index >= chromaticSharpNoteChoices.length) {
      return;
    }
    _advanceTimer?.cancel();
    final choicePitch = chromaticSharpNoteChoices[index];
    final isCorrect = choicePitch.pitchClass == currentNote.pitch.pitchClass;
    if (_soundEnabled && _playAnswerSound) {
      final midiToPlay = isCorrect
          ? currentNote.pitch.midiNumber
          : _resolveOctaveAgnosticNoteMidi(choicePitch.midiNumber);
      unawaited(_soundFontPlayer.playNote(midiToPlay, velocity: 92));
    }
    _lastMidiNote = null;
    if (isCorrect) {
      _lastWrongEarNoteIndex = null;
      _lastMidiNote = MidiNoteEvent(
        midiNote: currentNote.pitch.midiNumber,
        velocity: 92,
        channel: 0,
        sourceId: -1,
        sourceName: '',
      );
      _displayedPlayedPitch = currentNote.pitch;
      _lastAttemptCorrect = true;
      notifyListeners();
      _scheduleAdvance();
      return;
    }
    _wrongQuizIndices.add(index);
    _lastWrongEarNoteIndex = index;
    _displayedPlayedPitch = null;
    _lastAttemptCorrect = false;
    notifyListeners();
  }

  int _resolveOctaveAgnosticNoteMidi(int tappedMidi) {
    final target = _currentNote;
    if (target == null) return tappedMidi;
    final pc = midiPitchClass(tappedMidi);
    final targetMidi = target.pitch.midiNumber;
    if (pc == target.pitch.pitchClass) {
      return targetMidi;
    }
    final base = (targetMidi ~/ 12) * 12 + pc;
    var best = base;
    for (final candidate in [base - 12, base, base + 12]) {
      if (candidate < 21 || candidate > 108) continue;
      if ((candidate - targetMidi).abs() < (best - targetMidi).abs()) {
        best = candidate;
      }
    }
    return best.clamp(21, 108);
  }

  int _resolveChordAudioMidi(int screenMidi, {required bool octaveAgnostic}) {
    if (!octaveAgnostic) return screenMidi;
    final chord = _currentChord;
    if (chord == null) return screenMidi;
    final pc = midiPitchClass(screenMidi);
    for (final note in chord.notes) {
      if (note.pitch.pitchClass == pc) {
        return note.pitch.midiNumber;
      }
    }
    final octaveShift = ((chord.bassPitch.midiNumber - 60) / 12).round() * 12;
    return (screenMidi + octaveShift).clamp(21, 108);
  }

  void handleScreenKeyTap(
    int midiNote, {
    required bool canAcceptInput,
    required String sourceName,
    bool octaveAgnostic = false,
  }) {
    if (!canAcceptInput ||
        !_isPracticePageActive ||
        isEarModeBlockedByMutedSound) {
      return;
    }

    if (_settings.exerciseMode.isChordMode) {
      if (_lastAttemptCorrect == true) {
        return;
      }
      if (_screenChordAutoResetPending) {
        _screenChordResetTimer?.cancel();
        _screenChordAutoResetPending = false;
        _latchedScreenNotes.clear();
      }
      final soundMidi = _resolveChordAudioMidi(
        midiNote,
        octaveAgnostic: octaveAgnostic,
      );
      final event = MidiNoteEvent(
        midiNote: soundMidi,
        velocity: 100,
        channel: 0,
        sourceId: -1,
        sourceName: sourceName,
      );
      if (_latchedScreenNotes.contains(midiNote)) {
        _latchedScreenNotes.remove(midiNote);
        _evaluateChordInput(
          _latchedScreenNotes,
          isScreenTap: true,
          octaveAgnostic: octaveAgnostic,
        );
      } else {
        _latchedScreenNotes.add(midiNote);
        final targetLen = _currentChord?.notes.length ?? 0;
        final willTriggerChordPlayback =
            targetLen > 1 && _latchedScreenNotes.length >= targetLen;
        if (_soundEnabled && _playAnswerSound && !willTriggerChordPlayback) {
          unawaited(_soundFontPlayer.playNote(soundMidi, velocity: 100));
        }
        _evaluateChordInput(
          _latchedScreenNotes,
          triggerEvent: event,
          isScreenTap: true,
          octaveAgnostic: octaveAgnostic,
        );
      }
      return;
    }

    final effectiveMidi = octaveAgnostic
        ? _resolveOctaveAgnosticNoteMidi(midiNote)
        : midiNote;
    handleMidiNote(
      MidiNoteEvent(
        midiNote: effectiveMidi,
        velocity: 100,
        channel: 0,
        sourceId: -1,
        sourceName: sourceName,
      ),
      canAcceptInput: canAcceptInput,
    );
  }

  Map<int, Color> buildChordKeyColors({
    required bool midiConnected,
    required Color successColor,
    required Color warningColor,
    bool octaveAgnostic = false,
  }) {
    if (!_settings.exerciseMode.isChordMode || _currentChord == null) {
      return const {};
    }
    if (_lastAttemptCorrect == true &&
        _lastChordInputSnapshot.isEmpty &&
        _latchedScreenNotes.isEmpty) {
      return {
        for (final midi in _currentChord!.midiNumbers) midi: successColor,
      };
    }
    final liveNotes = !midiConnected
        ? _latchedScreenNotes
        : (_lastAttemptCorrect == true
              ? _lastChordInputSnapshot
              : _heldMidiNotes);
    if (liveNotes.isEmpty) return const {};

    final evaluation = evaluateChordAttempt(
      chord: _currentChord!,
      mode: _settings.exerciseMode,
      voicingMode: _settings.chordVoicingMode,
      activeMidiNotes: liveNotes,
      octaveAgnosticStaffVoicing: octaveAgnostic,
    );
    final lowestMidi = liveNotes.reduce(min);
    final colors = <int, Color>{};
    for (final midi in liveNotes) {
      if (evaluation.wrongInputMidis.contains(midi) ||
          evaluation.wrongOctaveOrVoicing ||
          evaluation.wrongVoicingOnly ||
          (evaluation.wrongBass && midi == lowestMidi)) {
        colors[midi] = warningColor;
      } else {
        colors[midi] = successColor;
      }
    }
    return colors;
  }

  void _evaluateChordInput(
    Set<int> inputNotes, {
    MidiNoteEvent? triggerEvent,
    bool isScreenTap = false,
    bool octaveAgnostic = false,
  }) {
    final currentChord = _currentChord;
    if (currentChord == null) {
      notifyListeners();
      return;
    }
    _advanceTimer?.cancel();
    _lastWrongQuizIndex = null;

    if (inputNotes.isEmpty) {
      if (triggerEvent != null) _lastMidiNote = triggerEvent;
      _lastChordEvaluation = null;
      _lastChordInputSnapshot = const {};
      _lastAttemptCorrect = null;
      notifyListeners();
      return;
    }

    final evaluation = evaluateChordAttempt(
      chord: currentChord,
      mode: _settings.exerciseMode,
      voicingMode: _settings.chordVoicingMode,
      activeMidiNotes: inputNotes,
      octaveAgnosticStaffVoicing: octaveAgnostic,
    );
    final snapshot = Set<int>.unmodifiable(inputNotes);

    void playScreenChordSnapshot() {
      if (!_soundEnabled ||
          !_playAnswerSound ||
          !isScreenTap ||
          snapshot.length <= 1) {
        return;
      }
      final sorted = snapshot
          .map((m) => _resolveChordAudioMidi(m, octaveAgnostic: octaveAgnostic))
          .toList()
        ..sort();
      unawaited(
        _soundFontPlayer.playChord(
          sorted,
          velocity: 78,
          stagger: Duration.zero,
        ),
      );
    }

    if (evaluation.isComplete) {
      playScreenChordSnapshot();
      if (triggerEvent != null) _lastMidiNote = triggerEvent;
      _lastChordEvaluation = evaluation;
      _lastChordInputSnapshot = snapshot;
      _lastAttemptCorrect = true;
      notifyListeners();
      _scheduleAdvance();
      return;
    }

    if (triggerEvent != null) _lastMidiNote = triggerEvent;
    _lastChordEvaluation = evaluation;
    _lastChordInputSnapshot = snapshot;
    _lastAttemptCorrect = evaluation.hasError ? false : null;
    if (isScreenTap && inputNotes.length >= currentChord.notes.length) {
      playScreenChordSnapshot();
      _screenChordResetTimer?.cancel();
      _screenChordAutoResetPending = true;
      _screenChordResetTimer = Timer(const Duration(milliseconds: 750), () {
        if (_disposed || !_screenChordAutoResetPending) return;
        clearChordSelection();
      });
    }
    notifyListeners();
  }

  bool _currentTargetFitsMask(int mask) {
    if (_settings.exerciseMode.isChordMode) {
      final chord = _currentChord;
      if (chord == null) return false;
      return pianoOctavesContain(mask, chord.bassPitch.midiNumber);
    }
    final pitch = _currentNote?.pitch;
    return pitch != null && pianoOctavesContain(mask, pitch.midiNumber);
  }

  void _resetAttemptInternal() {
    _advanceTimer?.cancel();
    _screenChordResetTimer?.cancel();
    _promptDelayTimer?.cancel();
    _screenChordAutoResetPending = false;
    _promptPlayedForCurrentTarget = false;
    if (_settings.exerciseMode.isChordMode) {
      _currentChord = _generateQuizChord();
      _currentNote = null;
      final needsChordChoices =
          _settings.exerciseMode == ExerciseMode.chordQuiz ||
          _settings.exerciseMode == ExerciseMode.earChords;
      _chordQuizChoices = needsChordChoices && _currentChord != null
          ? generateChordQuizChoices(
              target: _currentChord!,
              settings: _settings,
              random: _random,
            )
          : const [];
    } else {
      _currentNote = _generateQuizNote();
      _currentChord = null;
      _chordQuizChoices = const [];
    }
    _wrongQuizIndices.clear();
    _lastWrongQuizIndex = null;
    _lastWrongEarNoteIndex = null;
    _heldMidiNotes.clear();
    _latchedScreenNotes.clear();
    _lastChordEvaluation = null;
    _lastChordInputSnapshot = const {};
    _lastMidiNote = null;
    _displayedPlayedPitch = null;
    _lastAttemptCorrect = null;
  }

  void _scheduleAdvance() {
    _advanceTimer?.cancel();
    if (!_settings.autoAdvance ||
        !_isPracticePageActive ||
        _lastAttemptCorrect != true) {
      return;
    }
    _advanceTimer = Timer(Duration(milliseconds: _settings.advanceDelayMs), () {
      if (!_disposed && _settings.autoAdvance && _isPracticePageActive) {
        nextTask(fromAutoAdvance: true);
      }
    });
  }

  QuizNote? _generateQuizNote() => generateRandomQuizNote(
    _settings,
    _random,
    selectedOctaveMask: _selectedOctaveMask,
  );

  QuizChord? _generateQuizChord() => generateRandomQuizChord(
    _settings,
    _random,
    selectedOctaveMask: _selectedOctaveMask,
  );

  @override
  void dispose() {
    _disposed = true;
    _advanceTimer?.cancel();
    _screenChordResetTimer?.cancel();
    _promptDelayTimer?.cancel();
    _soundFontPlayer.dispose();
    super.dispose();
  }
}
