import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeVariant { coral, navy, darkRose, monochrome }

enum PianoKeyLabelMode { all, cOnly, none }

class AppPreferences {
  const AppPreferences({
    this.theme = AppThemeVariant.coral,
    this.soundEnabled = true,
    this.keyLabelMode = PianoKeyLabelMode.all,
  });

  final AppThemeVariant theme;
  final bool soundEnabled;
  final PianoKeyLabelMode keyLabelMode;

  AppPreferences copyWith({
    AppThemeVariant? theme,
    bool? soundEnabled,
    PianoKeyLabelMode? keyLabelMode,
  }) {
    return AppPreferences(
      theme: theme ?? this.theme,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      keyLabelMode: keyLabelMode ?? this.keyLabelMode,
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
      return AppPreferences(
        theme: theme,
        soundEnabled: preferences.getBool('$_prefix.soundEnabled') ?? true,
        keyLabelMode: keyLabelMode,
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
        () => preferences.setString(
          '$_prefix.keyLabelMode',
          preferencesValue.keyLabelMode.name,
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
