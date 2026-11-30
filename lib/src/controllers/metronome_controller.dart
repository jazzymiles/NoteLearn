import 'dart:async';

import 'package:flutter/foundation.dart';

import '../app_preferences.dart';
import '../soundfont_player.dart';

class MetronomeController extends ChangeNotifier {
  MetronomeController({
    required SoundFontPlayer soundFontPlayer,
    int initialBpm = AppPreferences.defaultMetronomeBpm,
    int initialBeatsPerBar = AppPreferences.defaultMetronomeBeatsPerBar,
  }) : _soundFontPlayer = soundFontPlayer,
       _bpm = initialBpm.clamp(
         AppPreferences.minMetronomeBpm,
         AppPreferences.maxMetronomeBpm,
       ),
       _beatsPerBar =
           AppPreferences.supportedBeatsPerBar.contains(initialBeatsPerBar)
           ? initialBeatsPerBar
           : AppPreferences.defaultMetronomeBeatsPerBar;

  final SoundFontPlayer _soundFontPlayer;
  final Stopwatch _stopwatch = Stopwatch();
  final List<int> _tapHistoryMicros = [];
  final Stopwatch _tapClock = Stopwatch()..start();

  Timer? _timer;
  bool _running = false;
  bool _disposed = false;
  int _bpm;
  int _beatsPerBar;
  int _scheduledBeats = 0;
  int _currentBeat = -1;
  int _pulseTick = 0;

  bool get isRunning => _running;
  int get bpm => _bpm;
  int get beatsPerBar => _beatsPerBar;
  int get currentBeat => _currentBeat;
  int get pulseTick => _pulseTick;

  void applyLoadedPreferences({
    required int bpm,
    required int beatsPerBar,
  }) {
    final nextBpm = bpm.clamp(
      AppPreferences.minMetronomeBpm,
      AppPreferences.maxMetronomeBpm,
    );
    final nextBeats = AppPreferences.supportedBeatsPerBar.contains(beatsPerBar)
        ? beatsPerBar
        : AppPreferences.defaultMetronomeBeatsPerBar;
    if (_bpm == nextBpm && _beatsPerBar == nextBeats) return;
    _bpm = nextBpm;
    _beatsPerBar = nextBeats;
    if (_running) {
      _syncNativeAndRebaseSchedule();
    }
    notifyListeners();
  }

  void toggle() {
    if (_running) {
      stop();
    } else {
      start();
    }
  }

  void start() {
    if (_disposed || _running) return;
    _running = true;
    _scheduledBeats = 0;
    _currentBeat = -1;
    _stopwatch
      ..reset()
      ..start();
    unawaited(
      _soundFontPlayer.startMetronome(bpm: _bpm, beatsPerBar: _beatsPerBar),
    );
    _advanceVisualBeat();
    _scheduleNextBeat();
  }

  void stop() {
    if (!_running) return;
    _running = false;
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
    _currentBeat = -1;
    unawaited(_soundFontPlayer.stopMetronome());
    notifyListeners();
  }

  void setBpm(int value) {
    final clamped = value.clamp(
      AppPreferences.minMetronomeBpm,
      AppPreferences.maxMetronomeBpm,
    );
    if (_bpm == clamped) return;
    _bpm = clamped;
    if (_running) {
      _syncNativeAndRebaseSchedule();
    }
    notifyListeners();
  }

  void setBeatsPerBar(int value) {
    if (!AppPreferences.supportedBeatsPerBar.contains(value) ||
        _beatsPerBar == value) {
      return;
    }
    _beatsPerBar = value;
    if (_running) {
      _syncNativeAndRebaseSchedule();
    }
    notifyListeners();
  }

  /// Records a tempo tap and returns the updated BPM once at least 2 taps occur
  /// within 2.5 seconds; returns null on the very first tap of a sequence.
  int? tapTempo({int? timestampMicros}) {
    final nowMicros = timestampMicros ?? _tapClock.elapsedMicroseconds;
    if (_tapHistoryMicros.isNotEmpty &&
        nowMicros - _tapHistoryMicros.last > 2_500_000) {
      _tapHistoryMicros.clear();
    }
    _tapHistoryMicros.add(nowMicros);
    if (_tapHistoryMicros.length > 5) {
      _tapHistoryMicros.removeAt(0);
    }
    if (_tapHistoryMicros.length < 2) {
      return null;
    }
    final totalSpan = _tapHistoryMicros.last - _tapHistoryMicros.first;
    final intervals = _tapHistoryMicros.length - 1;
    if (totalSpan <= 0) return null;
    final averageMicros = totalSpan / intervals;
    final detectedBpm = (60_000_000 / averageMicros).round().clamp(
      AppPreferences.minMetronomeBpm,
      AppPreferences.maxMetronomeBpm,
    );
    setBpm(detectedBpm);
    return _bpm;
  }

  int get _beatIntervalMicros => (60_000_000 / _bpm).round();

  void _syncNativeAndRebaseSchedule() {
    _timer?.cancel();
    _scheduledBeats = 0;
    _currentBeat = 0;
    _stopwatch
      ..reset()
      ..start();
    unawaited(
      _soundFontPlayer.startMetronome(bpm: _bpm, beatsPerBar: _beatsPerBar),
    );
    _scheduleNextBeat();
  }

  void _advanceVisualBeat() {
    if (_disposed || !_running) return;
    _currentBeat = _beatsPerBar <= 0
        ? 0
        : ((_currentBeat + 1) % _beatsPerBar);
    _pulseTick++;
    notifyListeners();
  }

  void _scheduleNextBeat() {
    if (_disposed || !_running) return;
    _scheduledBeats++;
    final targetMicros = _scheduledBeats * _beatIntervalMicros;
    final elapsedMicros = _stopwatch.elapsedMicroseconds;
    final remainingMicros = targetMicros - elapsedMicros;
    final delay = remainingMicros > 0
        ? Duration(microseconds: remainingMicros)
        : Duration.zero;
    _timer = Timer(delay, () {
      if (_disposed || !_running) return;
      _advanceVisualBeat();
      _scheduleNextBeat();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _stopwatch.stop();
    _tapClock.stop();
    if (_running) {
      unawaited(_soundFontPlayer.stopMetronome());
    }
    super.dispose();
  }
}
