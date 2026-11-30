import 'dart:async';

import 'package:flutter/foundation.dart';

import '../app_preferences.dart';
import '../midi_bridge.dart';

class MidiSessionController extends ChangeNotifier {
  MidiSessionController({
    MidiBridge? midiBridge,
    required this.currentMidiInputPreference,
    required this.canReloadOnSourcesChanged,
    required this.onNoteOn,
    required this.onNoteOff,
    required this.onAllNotesOff,
    required this.onCancelAdvanceTimer,
    required this.onResetAttempt,
    required this.onConnectionFailed,
  }) : _midiBridge = midiBridge ?? MidiBridge();

  final MidiBridge _midiBridge;
  final String? Function() currentMidiInputPreference;
  final bool Function() canReloadOnSourcesChanged;
  final ValueChanged<MidiNoteEvent> onNoteOn;
  final ValueChanged<int> onNoteOff;
  final VoidCallback onAllNotesOff;
  final VoidCallback onCancelAdvanceTimer;
  final VoidCallback onResetAttempt;
  final VoidCallback onConnectionFailed;

  List<MidiSourceInfo> _sources = const [];
  List<int> _connectedSourceIds = const [];
  MidiSourceInfo? _selectedSource;
  bool _midiConnected = false;
  bool _loadingSources = true;
  int _sourceRequest = 0;
  bool _sourceInitialized = false;
  bool _connectionInProgress = false;
  bool _refreshAfterConnection = false;
  bool _disposed = false;
  StreamSubscription<MidiBridgeEvent>? _midiSubscription;

  List<MidiSourceInfo> get sources => _sources;
  MidiSourceInfo? get selectedSource => _selectedSource;
  bool get midiConnected => _midiConnected;
  bool get loadingSources => _loadingSources;
  bool get inputReady => _sourceInitialized && !_connectionInProgress;

  Future<bool> openBluetoothMidi() => _midiBridge.openBluetoothMidi();

  void startListening() {
    _midiSubscription = _midiBridge.events.listen(
      _handleMidiEvent,
      onError: (_) {
        if (_disposed) return;
        _loadingSources = false;
        _sourceInitialized = true;
        notifyListeners();
      },
    );
  }

  Future<void> loadSources() async {
    if (_disposed) return;
    if (_connectionInProgress) {
      _refreshAfterConnection = true;
      return;
    }
    final request = ++_sourceRequest;
    _loadingSources = true;
    notifyListeners();

    final sources = await _midiBridge.fetchSources();
    if (_disposed || request != _sourceRequest) return;

    final (connect, singleSource) = _resolveDesiredMidiTarget(sources);
    if (_sourceInitialized &&
        _isAlreadyConnectedTo(connect, singleSource, sources)) {
      _sources = sources;
      _selectedSource = singleSource;
      _loadingSources = false;
      notifyListeners();
      return;
    }

    final preserveAttempt =
        _sourceInitialized &&
        _midiConnected &&
        connect &&
        _selectedSource == null &&
        singleSource == null;
    await _connectMidiTarget(
      connect: connect,
      singleSource: singleSource,
      request: request,
      sources: sources,
      resetAttempt: !preserveAttempt,
    );
  }

  AppPreferences? resolvePreferenceForChoice(
    String choice,
    AppPreferences currentPreferences,
  ) {
    if (choice == 'screen') {
      return currentPreferences.copyWith(
        midiInput: AppPreferences.screenMidiInput,
      );
    }
    if (choice == 'all') {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        return currentPreferences.copyWith(
          midiInput: AppPreferences.allMidiInput,
        );
      }
      return currentPreferences.copyWith(clearMidiInput: true);
    }
    if (choice.startsWith('midi:')) {
      final id = int.tryParse(choice.substring(5));
      final source = id == null ? null : _findSourceById(_sources, id);
      if (source == null) return null;
      return currentPreferences.copyWith(
        midiInput: AppPreferences.encodeMidiSource(
          id: source.id,
          name: source.name,
        ),
      );
    }
    return null;
  }

  Future<void> connectChoice(String choice) async {
    if (_disposed) return;
    final bool connect;
    final MidiSourceInfo? singleSource;
    if (choice == 'screen') {
      connect = false;
      singleSource = null;
    } else if (choice == 'all') {
      connect = _sources.isNotEmpty;
      singleSource = null;
    } else if (choice.startsWith('midi:')) {
      final id = int.tryParse(choice.substring(5));
      final source = id == null ? null : _findSourceById(_sources, id);
      if (source == null) return;
      connect = true;
      singleSource = source;
    } else {
      return;
    }

    final request = ++_sourceRequest;
    _loadingSources = true;
    notifyListeners();

    await _connectMidiTarget(
      connect: connect,
      singleSource: singleSource,
      request: request,
      sources: _sources,
    );
  }

  (bool, MidiSourceInfo?) _resolveDesiredMidiTarget(
    List<MidiSourceInfo> sources,
  ) {
    final preference = currentMidiInputPreference();
    if (sources.isEmpty || preference == AppPreferences.screenMidiInput) {
      return (false, null);
    }
    if (AppPreferences.decodeMidiSource(preference) case (
      final int id,
      final String name,
    )) {
      final matched =
          _findSourceById(sources, id) ?? _findSourceByName(sources, name);
      if (matched == null && defaultTargetPlatform == TargetPlatform.iOS) {
        return (false, null);
      }
      return (true, matched);
    }
    return (true, null);
  }

  bool _isAlreadyConnectedTo(
    bool connect,
    MidiSourceInfo? singleSource,
    List<MidiSourceInfo> sources,
  ) {
    if (!connect) return !_midiConnected;
    if (!_midiConnected) return false;
    if (singleSource != null) return _selectedSource?.id == singleSource.id;
    return _selectedSource == null &&
        _connectedSourceIds.length == sources.length &&
        [
          for (var i = 0; i < sources.length; i++)
            _connectedSourceIds[i] == sources[i].id,
        ].every((same) => same);
  }

  Future<void> _connectMidiTarget({
    required bool connect,
    required MidiSourceInfo? singleSource,
    required int request,
    required List<MidiSourceInfo> sources,
    bool resetAttempt = true,
  }) async {
    _connectionInProgress = true;
    try {
      if (resetAttempt) {
        onCancelAdvanceTimer();
      }
      var midiConnected = connect;
      var connectedSingle = singleSource;
      var connectedIds = const <int>[];
      var connectionFailed = false;
      if (!connect) {
        await _midiBridge.disconnect();
      } else if (singleSource != null) {
        final ok = await _midiBridge.selectSource(singleSource.id);
        if (ok) {
          connectedIds = [singleSource.id];
        } else {
          midiConnected = false;
          connectedSingle = null;
          connectionFailed = true;
        }
      } else {
        final ok = await _midiBridge.selectAllSources();
        if (ok) {
          connectedIds = [for (final source in sources) source.id];
        } else {
          midiConnected = false;
          connectionFailed = true;
        }
      }
      if (_disposed || request != _sourceRequest) return;

      _sources = sources;
      _midiConnected = midiConnected;
      _selectedSource = connectedSingle;
      _connectedSourceIds = connectedIds;
      _sourceInitialized = true;
      _loadingSources = false;
      if (resetAttempt) {
        onResetAttempt();
      }
      notifyListeners();

      if (connectionFailed) {
        onConnectionFailed();
      }
    } finally {
      if (request == _sourceRequest) {
        _connectionInProgress = false;
        if (!_disposed && _refreshAfterConnection) {
          _refreshAfterConnection = false;
          unawaited(loadSources());
        }
      }
    }
  }

  MidiSourceInfo? _findSourceById(List<MidiSourceInfo> sources, int id) {
    for (final source in sources) {
      if (source.id == id) return source;
    }
    return null;
  }

  MidiSourceInfo? _findSourceByName(List<MidiSourceInfo> sources, String name) {
    for (final source in sources) {
      if (source.name == name) return source;
    }
    return null;
  }

  bool _acceptsMidiSource(int? sourceId) {
    if (!inputReady || !_midiConnected) return false;
    if (_selectedSource != null) {
      return sourceId == null || sourceId == _selectedSource!.id;
    }
    return sourceId == null ||
        _sources.any((source) => source.id == sourceId);
  }

  void _handleMidiEvent(MidiBridgeEvent event) {
    switch (event) {
      case MidiNoteEvent():
        if (_acceptsMidiSource(event.sourceId)) {
          onNoteOn(event);
        }
      case MidiNoteOffEvent():
        if (_acceptsMidiSource(event.sourceId)) {
          onNoteOff(event.midiNote);
        }
      case MidiAllNotesOffEvent():
        if (_acceptsMidiSource(event.sourceId)) {
          onAllNotesOff();
        }
      case MidiSourcesChangedEvent():
        if (canReloadOnSourcesChanged()) {
          unawaited(loadSources());
        }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _midiSubscription?.cancel();
    _midiBridge.dispose();
    super.dispose();
  }
}
