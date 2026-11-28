import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class SoundFontPlayer {
  static const _channel = MethodChannel('notelearn/audio/methods');
  static const _assetPath = 'assets/soundfonts/UprightPianoKW.sf2';

  final Map<int, Timer> _noteOffTimers = {};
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

  Future<void> _stopNote(int midiNote) async {
    _noteOffTimers.remove(midiNote)?.cancel();
    try {
      await _channel.invokeMethod<void>('noteOff', {
        'note': midiNote.clamp(0, 127),
      });
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _playbackRevision++;
    _cancelNotes();
    unawaited(_allNotesOff());
  }

  Future<void> _allNotesOff() async {
    try {
      await _channel.invokeMethod<void>('allNotesOff');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  void _cancelNotes() {
    for (final timer in _noteOffTimers.values) {
      timer.cancel();
    }
    _noteOffTimers.clear();
  }
}
