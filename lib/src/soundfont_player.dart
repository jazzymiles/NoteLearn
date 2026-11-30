import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SoundFontPlayer {
  static const _channel = MethodChannel('notelearn/audio/methods');
  static const _assetPath = 'assets/soundfonts/UprightPianoKW.sf2';

  final Map<int, Timer> _noteOffTimers = {};
  final List<Timer> _chordTimers = [];
  Future<void>? _initialization;
  bool _initialized = false;
  bool _enabled = true;
  bool _disposed = false;
  int _playbackRevision = 0;
  final Map<int, int> _noteRevisions = {};

  Future<void> initialize({required bool enabled}) async {
    if (_disposed) return;
    _enabled = enabled;
    if (_initialized) {
      return;
    }

    final pending = _initialization;
    if (pending != null) {
      await pending;
      return;
    }

    final initialization = _initializeNative();
    _initialization = initialization;
    await initialization;
    if (!_initialized) {
      // A channel can be briefly unavailable while the macOS window starts.
      // Let the next key press retry instead of caching that failure forever.
      _initialization = null;
    }
  }

  Future<void> _initializeNative() async {
    try {
      await _channel.invokeMethod<void>('initialize', {
        'asset': _assetPath,
        'muted': !_enabled,
      });
      _initialized = true;
    } on MissingPluginException catch (error) {
      debugPrint('NoteLearn audio channel is unavailable: $error');
      return;
    } on PlatformException catch (error) {
      debugPrint(
        'NoteLearn soundfont initialization failed: '
        '${error.code}: ${error.message}',
      );
      return;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (_disposed) return;
    _enabled = enabled;
    final revision = ++_playbackRevision;
    Future<void>? silencing;
    if (!enabled) {
      _cancelNotes();
      // Stop the voices when their timers are cancelled, even if another
      // toggle supersedes this mute request before initialization completes.
      silencing = _allNotesOff();
    }
    await initialize(enabled: enabled);
    await silencing;
    if (_disposed || revision != _playbackRevision || !_initialized) return;
    try {
      await _channel.invokeMethod<void>('setMuted', {'muted': !enabled});
    } on MissingPluginException catch (error) {
      debugPrint('NoteLearn audio channel is unavailable: $error');
      return;
    } on PlatformException catch (error) {
      debugPrint(
        'NoteLearn mute update failed: ${error.code}: ${error.message}',
      );
      return;
    }
  }

  Future<void> playNote(int midiNote, {int velocity = 100}) async {
    if (!_enabled || _disposed || midiNote < 0 || midiNote > 127) {
      return;
    }
    final revision = _playbackRevision;
    final noteRevision = (_noteRevisions[midiNote] ?? 0) + 1;
    _noteRevisions[midiNote] = noteRevision;
    await initialize(enabled: _enabled);
    if (!_initialized ||
        !_enabled ||
        _disposed ||
        revision != _playbackRevision ||
        _noteRevisions[midiNote] != noteRevision) {
      return;
    }
    try {
      _noteOffTimers.remove(midiNote)?.cancel();
      final noteOn = _channel.invokeMethod<void>('noteOn', {
        'note': midiNote.clamp(0, 127),
        'velocity': velocity.clamp(1, 127),
      });
      // Start the release deadline when the note is sent. A failed or delayed
      // reply must not leave an existing voice without its note-off timer.
      // Mute, disposal and later notes can cancel this timer while we await.
      _noteOffTimers[midiNote] = Timer(
        const Duration(milliseconds: 900),
        () => unawaited(_stopNote(midiNote)),
      );
      await noteOn;
    } on MissingPluginException catch (error) {
      debugPrint('NoteLearn audio channel is unavailable: $error');
      return;
    } on PlatformException catch (error) {
      debugPrint('NoteLearn note-on failed: ${error.code}: ${error.message}');
      return;
    }
  }

  Future<void> playChord(
    Iterable<int> midiNotes, {
    int velocity = 90,
    Duration stagger = Duration.zero,
  }) async {
    if (!_enabled || _disposed) return;
    for (final timer in _chordTimers) {
      timer.cancel();
    }
    _chordTimers.clear();
    final notes = [
      for (final n in midiNotes)
        if (n >= 0 && n <= 127) n,
    ];
    if (notes.isEmpty) return;

    if (stagger == Duration.zero) {
      final revision = _playbackRevision;
      final noteRevisions = <int, int>{};
      for (final note in notes) {
        final nextRev = (_noteRevisions[note] ?? 0) + 1;
        _noteRevisions[note] = nextRev;
        noteRevisions[note] = nextRev;
      }
      await initialize(enabled: _enabled);
      if (!_initialized ||
          !_enabled ||
          _disposed ||
          revision != _playbackRevision) {
        return;
      }
      final pending = <Future<void>>[];
      final clampedVelocity = velocity.clamp(1, 127);
      for (final note in notes) {
        if (_noteRevisions[note] != noteRevisions[note]) continue;
        _noteOffTimers.remove(note)?.cancel();
        pending.add(
          _channel
              .invokeMethod<void>('noteOn', {
                'note': note,
                'velocity': clampedVelocity,
              })
              .catchError((_) {}),
        );
        _noteOffTimers[note] = Timer(
          const Duration(milliseconds: 900),
          () => unawaited(_stopNote(note)),
        );
      }
      await Future.wait(pending);
      return;
    }

    final revision = _playbackRevision;
    await playNote(notes.first, velocity: velocity);
    if (_disposed || !_enabled || revision != _playbackRevision) return;
    for (var i = 1; i < notes.length; i++) {
      final note = notes[i];
      late final Timer timer;
      timer = Timer(stagger * i, () {
        _chordTimers.remove(timer);
        if (_disposed || !_enabled || revision != _playbackRevision) return;
        unawaited(playNote(note, velocity: velocity));
      });
      _chordTimers.add(timer);
    }
  }

  Future<void> _invokeQuietly(
    String method, [
    Map<String, Object?>? arguments,
  ]) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<void> _stopNote(int midiNote) async {
    _noteOffTimers.remove(midiNote)?.cancel();
    await _invokeQuietly('noteOff', {'note': midiNote.clamp(0, 127)});
  }

  Future<void> playMetronomeClick({bool accent = false}) async {
    if (_disposed) return;
    await _invokeQuietly('metronomeClick', {'accent': accent});
  }

  Future<void> startMetronome({
    required int bpm,
    required int beatsPerBar,
  }) async {
    if (_disposed) return;
    await _invokeQuietly('startMetronome', {
      'bpm': bpm,
      'beatsPerBar': beatsPerBar,
    });
  }

  Future<void> stopMetronome() => _invokeQuietly('stopMetronome');

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _playbackRevision++;
    _cancelNotes();
    unawaited(stopMetronome());
    unawaited(_allNotesOff());
  }

  Future<void> _allNotesOff() => _invokeQuietly('allNotesOff');

  void _cancelNotes() {
    for (final timer in _chordTimers) {
      timer.cancel();
    }
    _chordTimers.clear();
    for (final timer in _noteOffTimers.values) {
      timer.cancel();
    }
    _noteOffTimers.clear();
  }
}
