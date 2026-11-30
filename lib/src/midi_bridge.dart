import 'dart:async';

import 'package:flutter/services.dart';

import 'music_theory.dart';

class MidiBridge {
  static const MethodChannel _methodChannel = MethodChannel(
    'notelearn/midi/methods',
  );
  static const EventChannel _eventChannel = EventChannel(
    'notelearn/midi/events',
  );

  Stream<MidiBridgeEvent> get events =>
      _eventChannel.receiveBroadcastStream().map(
        (dynamic event) =>
            MidiBridgeEvent.fromMap(Map<String, dynamic>.from(event as Map)),
      );

  Future<List<MidiSourceInfo>> fetchSources() async {
    try {
      final result = await _methodChannel.invokeListMethod<dynamic>(
        'getSources',
      );

      return (result ?? const [])
          .map(
            (dynamic source) => MidiSourceInfo.fromMap(
              Map<String, dynamic>.from(source as Map),
            ),
          )
          .toList(growable: false);
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  Future<bool> selectAllSources() async {
    try {
      await _methodChannel.invokeMethod<void>('selectAllSources');
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> selectSource(int sourceId) async {
    try {
      await _methodChannel.invokeMethod<void>('selectSource', <String, dynamic>{
        'id': sourceId,
      });
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await _methodChannel.invokeMethod<void>('disconnect');
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
  }

  Future<bool> openBluetoothMidi() async {
    try {
      final opened = await _methodChannel.invokeMethod<bool>(
        'openBluetoothMidi',
      );
      return opened ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  void dispose() {
    unawaited(disconnect());
  }
}

class MidiSourceInfo {
  const MidiSourceInfo({required this.id, required this.name});

  final int id;
  final String name;

  factory MidiSourceInfo.fromMap(Map<String, dynamic> map) {
    return MidiSourceInfo(id: map['id'] as int, name: map['name'] as String);
  }
}

sealed class MidiBridgeEvent {
  const MidiBridgeEvent();

  factory MidiBridgeEvent.fromMap(Map<String, dynamic> map) {
    final type = map['type'] as String? ?? '';

    return switch (type) {
      'noteOn' => MidiNoteEvent.fromMap(map),
      'noteOff' => MidiNoteOffEvent.fromMap(map),
      'allNotesOff' => MidiAllNotesOffEvent.fromMap(map),
      'sourcesChanged' => const MidiSourcesChangedEvent(),
      _ => const MidiSourcesChangedEvent(),
    };
  }
}

class MidiSourcesChangedEvent extends MidiBridgeEvent {
  const MidiSourcesChangedEvent();
}

class MidiNoteOffEvent extends MidiBridgeEvent {
  const MidiNoteOffEvent({
    required this.midiNote,
    required this.channel,
    this.sourceId,
    this.sourceName,
  });

  final int midiNote;
  final int channel;
  final int? sourceId;
  final String? sourceName;

  factory MidiNoteOffEvent.fromMap(Map<String, dynamic> map) {
    return MidiNoteOffEvent(
      midiNote: map['note'] as int,
      channel: (map['channel'] as int?) ?? 0,
      sourceId: map['sourceId'] as int?,
      sourceName: map['sourceName'] as String?,
    );
  }
}

class MidiAllNotesOffEvent extends MidiBridgeEvent {
  const MidiAllNotesOffEvent({
    this.channel = 0,
    this.sourceId,
    this.sourceName,
  });

  final int channel;
  final int? sourceId;
  final String? sourceName;

  factory MidiAllNotesOffEvent.fromMap(Map<String, dynamic> map) {
    return MidiAllNotesOffEvent(
      channel: (map['channel'] as int?) ?? 0,
      sourceId: map['sourceId'] as int?,
      sourceName: map['sourceName'] as String?,
    );
  }
}

class MidiNoteEvent extends MidiBridgeEvent {
  const MidiNoteEvent({
    required this.midiNote,
    required this.velocity,
    required this.channel,
    this.sourceId,
    this.sourceName,
  });

  final int midiNote;
  final int velocity;
  final int channel;
  final int? sourceId;
  final String? sourceName;

  Pitch? get pitch => pitchFromMidiNumber(midiNote);

  factory MidiNoteEvent.fromMap(Map<String, dynamic> map) {
    return MidiNoteEvent(
      midiNote: map['note'] as int,
      velocity: (map['velocity'] as int?) ?? 0,
      channel: (map['channel'] as int?) ?? 0,
      sourceId: map['sourceId'] as int?,
      sourceName: map['sourceName'] as String?,
    );
  }
}
