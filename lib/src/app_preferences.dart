import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeVariant { coral, navy, darkRose, monochrome }

enum PianoKeyLabelMode { all, cOnly, none }

class AppPreferences {
  const AppPreferences({
    this.theme = AppThemeVariant.coral,
    this.soundEnabled = true,
    this.playPromptSound = false,
    this.playAnswerSound = true,
    this.keyLabelMode = PianoKeyLabelMode.all,
    this.showNoteName = false,
    this.selectedOctaveMask,
    this.fit88 = false,
    this.midiInput,
    this.metronomeBpm = defaultMetronomeBpm,
    this.metronomeBeatsPerBar = defaultMetronomeBeatsPerBar,
  });

  static const String screenMidiInput = 'screen';
  static const String allMidiInput = 'all';
  static const int minMetronomeBpm = 40;
  static const int maxMetronomeBpm = 208;
  static const int defaultMetronomeBpm = 80;
  static const int defaultMetronomeBeatsPerBar = 4;
  static const List<int> supportedBeatsPerBar = [0, 2, 3, 4];

  static String encodeMidiSource({required int id, required String name}) =>
      'midi:$id:$name';

  static (int, String)? decodeMidiSource(String? value) {
    if (value == null || !value.startsWith('midi:')) return null;
    final rest = value.substring(5);
    final separator = rest.indexOf(':');
    if (separator <= 0) return null;
    final id = int.tryParse(rest.substring(0, separator));
    if (id == null) return null;
    return (id, rest.substring(separator + 1));
  }

  final AppThemeVariant theme;
  final bool soundEnabled;
  final bool playPromptSound;
  final bool playAnswerSound;
  final PianoKeyLabelMode keyLabelMode;
  final bool showNoteName;
  // Null keeps the default exercise octaves until the first manual selection.
  final int? selectedOctaveMask;
  final bool fit88;
  // Null selects all available MIDI inputs; 'screen' selects on-screen keys;
  // 'midi:<id>:<name>' pins a chosen MIDI source.
  final String? midiInput;
  final int metronomeBpm;
  final int metronomeBeatsPerBar;

  AppPreferences copyWith({
    AppThemeVariant? theme,
    bool? soundEnabled,
    bool? playPromptSound,
    bool? playAnswerSound,
    PianoKeyLabelMode? keyLabelMode,
    bool? showNoteName,
    int? selectedOctaveMask,
    bool clearSelectedOctaveMask = false,
    bool? fit88,
    String? midiInput,
    bool clearMidiInput = false,
    int? metronomeBpm,
    int? metronomeBeatsPerBar,
  }) {
    return AppPreferences(
      theme: theme ?? this.theme,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      playPromptSound: playPromptSound ?? this.playPromptSound,
      playAnswerSound: playAnswerSound ?? this.playAnswerSound,
      keyLabelMode: keyLabelMode ?? this.keyLabelMode,
      showNoteName: showNoteName ?? this.showNoteName,
      selectedOctaveMask: clearSelectedOctaveMask
          ? null
          : (selectedOctaveMask ?? this.selectedOctaveMask),
      fit88: fit88 ?? this.fit88,
      midiInput: clearMidiInput ? null : (midiInput ?? this.midiInput),
      metronomeBpm: metronomeBpm ?? this.metronomeBpm,
      metronomeBeatsPerBar: metronomeBeatsPerBar ?? this.metronomeBeatsPerBar,
    );
  }
}

class AppPreferencesStore {
  static const _prefix = 'app_preferences';
  Future<bool> _pendingSave = Future<bool>.value(true);

  Future<AppPreferences> load() async {
    await _pendingSave;
    try {
      final preferences = await SharedPreferences.getInstance();
      final themeName = preferences.getString('$_prefix.theme');
      final theme = AppThemeVariant.values.firstWhere(
        (variant) => variant.name == themeName,
        orElse: () => AppThemeVariant.coral,
      );
      final labelModeName = preferences.getString('$_prefix.keyLabelMode');
      final keyLabelMode = PianoKeyLabelMode.values.firstWhere(
        (mode) => mode.name == labelModeName,
        orElse: () => PianoKeyLabelMode.all,
      );
      final octaves = preferences.get('$_prefix.selectedOctaveMask');
      final rawMidiInput = preferences.get('$_prefix.midiInput');
      final String? midiInput;
      if (rawMidiInput is String &&
          (rawMidiInput == AppPreferences.screenMidiInput ||
              rawMidiInput == AppPreferences.allMidiInput ||
              AppPreferences.decodeMidiSource(rawMidiInput) != null)) {
        midiInput = rawMidiInput;
      } else if (rawMidiInput == null &&
          defaultTargetPlatform == TargetPlatform.iOS) {
        midiInput = AppPreferences.screenMidiInput;
      } else {
        midiInput = null;
      }
      final rawBpm = preferences.get('$_prefix.metronomeBpm');
      final metronomeBpm =
          rawBpm is int &&
              rawBpm >= AppPreferences.minMetronomeBpm &&
              rawBpm <= AppPreferences.maxMetronomeBpm
          ? rawBpm
          : AppPreferences.defaultMetronomeBpm;
      final rawBeats = preferences.get('$_prefix.metronomeBeatsPerBar');
      final metronomeBeatsPerBar =
          rawBeats is int &&
              AppPreferences.supportedBeatsPerBar.contains(rawBeats)
          ? rawBeats
          : AppPreferences.defaultMetronomeBeatsPerBar;
      return AppPreferences(
        theme: theme,
        soundEnabled: preferences.getBool('$_prefix.soundEnabled') ?? true,
        playPromptSound:
            preferences.getBool('$_prefix.playPromptSound') ?? false,
        playAnswerSound:
            preferences.getBool('$_prefix.playAnswerSound') ?? true,
        keyLabelMode: keyLabelMode,
        showNoteName: preferences.get('$_prefix.showNoteName') == true,
        selectedOctaveMask: octaves is int && octaves > 0 && octaves <= 0xff
            ? octaves
            : null,
        fit88: preferences.get('$_prefix.fit88') == true,
        midiInput: midiInput,
        metronomeBpm: metronomeBpm,
        metronomeBeatsPerBar: metronomeBeatsPerBar,
      );
    } catch (_) {
      return const AppPreferences();
    }
  }

  Future<bool> save(AppPreferences preferencesValue) {
    return _pendingSave = _pendingSave.then((_) => _save(preferencesValue));
  }

  Future<bool> _save(AppPreferences preferencesValue) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final writes = <Future<bool> Function()>[
        () => preferences.setString(
          '$_prefix.theme',
          preferencesValue.theme.name,
        ),
        () => preferences.setBool(
          '$_prefix.soundEnabled',
          preferencesValue.soundEnabled,
        ),
        () => preferences.setBool(
          '$_prefix.playPromptSound',
          preferencesValue.playPromptSound,
        ),
        () => preferences.setBool(
          '$_prefix.playAnswerSound',
          preferencesValue.playAnswerSound,
        ),
        () => preferences.setString(
          '$_prefix.keyLabelMode',
          preferencesValue.keyLabelMode.name,
        ),
        () => preferences.setBool(
          '$_prefix.showNoteName',
          preferencesValue.showNoteName,
        ),
        () => preferencesValue.selectedOctaveMask == null
            ? preferences.remove('$_prefix.selectedOctaveMask')
            : preferences.setInt(
                '$_prefix.selectedOctaveMask',
                preferencesValue.selectedOctaveMask!,
              ),
        () => preferences.setBool('$_prefix.fit88', preferencesValue.fit88),
        () => preferencesValue.midiInput == null
            ? preferences.remove('$_prefix.midiInput')
            : preferences.setString(
                '$_prefix.midiInput',
                preferencesValue.midiInput!,
              ),
        () => preferences.setInt(
          '$_prefix.metronomeBpm',
          preferencesValue.metronomeBpm.clamp(
            AppPreferences.minMetronomeBpm,
            AppPreferences.maxMetronomeBpm,
          ),
        ),
        () => preferences.setInt(
          '$_prefix.metronomeBeatsPerBar',
          AppPreferences.supportedBeatsPerBar.contains(
                preferencesValue.metronomeBeatsPerBar,
              )
              ? preferencesValue.metronomeBeatsPerBar
              : AppPreferences.defaultMetronomeBeatsPerBar,
        ),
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
}
