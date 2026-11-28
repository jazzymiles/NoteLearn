import 'package:shared_preferences/shared_preferences.dart';

enum NoteValidationMode { anyOctave, exact, calibratedRange }

enum KeyboardCalibrationStep { idle, waitingForFirstKey, waitingForSecondKey }

class KeyboardProfile {
  const KeyboardProfile({
    this.validationMode = NoteValidationMode.anyOctave,
    this.minMidiNote,
    this.maxMidiNote,
  });

  final NoteValidationMode validationMode;
  final int? minMidiNote;
  final int? maxMidiNote;

  bool get hasCalibratedRange =>
      minMidiNote != null &&
      maxMidiNote != null &&
      minMidiNote! >= 0 &&
      maxMidiNote! <= 127 &&
      minMidiNote! <= maxMidiNote!;

  bool accepts({required int targetMidiNote, required int playedMidiNote}) {
    return switch (validationMode) {
      NoteValidationMode.anyOctave =>
        _pitchClass(targetMidiNote) == _pitchClass(playedMidiNote),
      NoteValidationMode.exact ||
      NoteValidationMode.calibratedRange => targetMidiNote == playedMidiNote,
    };
  }

  KeyboardProfile copyWith({
    NoteValidationMode? validationMode,
    int? minMidiNote,
    int? maxMidiNote,
  }) {
    return KeyboardProfile(
      validationMode: validationMode ?? this.validationMode,
      minMidiNote: minMidiNote ?? this.minMidiNote,
      maxMidiNote: maxMidiNote ?? this.maxMidiNote,
    );
  }

  KeyboardProfile withoutRange() {
    return KeyboardProfile(
      validationMode: validationMode == NoteValidationMode.calibratedRange
          ? NoteValidationMode.exact
          : validationMode,
    );
  }
}

class KeyboardProfileStore {
  static const _prefix = 'midi_keyboard_profile';
  Future<bool> _pendingSave = Future<bool>.value(true);

  Future<KeyboardProfile> load(int sourceId) async {
    await _pendingSave;
    try {
      final preferences = await SharedPreferences.getInstance();
      final modeName = preferences.getString(_key(sourceId, 'mode'));
      final validationMode = NoteValidationMode.values.firstWhere(
        (mode) => mode.name == modeName,
        orElse: () => NoteValidationMode.anyOctave,
      );

      final profile = KeyboardProfile(
        validationMode: validationMode,
        minMidiNote: preferences.getInt(_key(sourceId, 'min')),
        maxMidiNote: preferences.getInt(_key(sourceId, 'max')),
      );
      return profile.hasCalibratedRange ? profile : profile.withoutRange();
    } catch (_) {
      return const KeyboardProfile();
    }
  }

  Future<bool> save(int sourceId, KeyboardProfile profile) {
    return _pendingSave = _pendingSave.then((_) => _save(sourceId, profile));
  }

  Future<bool> _save(int sourceId, KeyboardProfile profile) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final writes = <Future<bool> Function()>[
        () => preferences.setString(
          _key(sourceId, 'mode'),
          profile.validationMode.name,
        ),
        if (profile.hasCalibratedRange) ...[
          () => preferences.setInt(_key(sourceId, 'min'), profile.minMidiNote!),
          () => preferences.setInt(_key(sourceId, 'max'), profile.maxMidiNote!),
        ] else ...[
          () => preferences.remove(_key(sourceId, 'min')),
          () => preferences.remove(_key(sourceId, 'max')),
        ],
      ];
      var saved = true;
      for (final write in writes) {
        try {
          if (!await write()) saved = false;
        } catch (_) {
          saved = false;
        }
      }
      return saved;
    } catch (_) {
      return false;
    }
  }

  String _key(int sourceId, String field) => '$_prefix.$sourceId.$field';
}

int _pitchClass(int midiNote) => (midiNote % 12 + 12) % 12;
