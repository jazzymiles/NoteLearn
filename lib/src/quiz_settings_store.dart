import 'package:shared_preferences/shared_preferences.dart';

import 'music_theory.dart';

class QuizSettingsStore {
  static const _prefix = 'quiz_settings';
  Future<bool> _pendingSave = Future<bool>.value(true);

  Future<QuizSettings> load() async {
    await _pendingSave;
    final fallback = QuizSettings.initial();
    try {
      final preferences = await SharedPreferences.getInstance();
      final clef = _enumByName(
        ClefType.values,
        preferences.getString('$_prefix.clef'),
        fallback.clef,
      );
      final notation = _enumByName(
        NotationSystem.values,
        preferences.getString('$_prefix.notation'),
        fallback.notation,
      );
      final keySignature =
          (preferences.getInt('$_prefix.keySignature') ?? fallback.keySignature)
              .clamp(-7, 7)
              .toInt();
      final storedClefs = preferences.getStringList('$_prefix.clefs');
      final clefs = storedClefs == null
          ? [clef]
          : [
              for (final name in storedClefs)
                for (final value in ClefType.values)
                  if (value.name == name) value,
            ];
      final storedKeys = preferences.getStringList('$_prefix.keySignatures');
      final keys = <int>[
        for (final text in storedKeys ?? [keySignature.toString()])
          if (int.tryParse(text) case final int key)
            if (key >= -7 && key <= 7) key,
      ];
      final legacyLedgerLines = preferences.getInt('$_prefix.ledgerLines');
      final lowerStaffRangeValue =
          preferences.getInt('$_prefix.lowerStaffRange') ??
          (legacyLedgerLines == null
              ? fallback.lowerStaffRange
              : -legacyLedgerLines);
      final upperStaffRangeValue =
          preferences.getInt('$_prefix.upperStaffRange') ??
          legacyLedgerLines ??
          fallback.upperStaffRange;
      final advanceDelayMs =
          (preferences.getInt('$_prefix.advanceDelayMs') ??
                  fallback.advanceDelayMs)
              .clamp(0, 2000)
              .toInt();

      return QuizSettings(
        clef: clef,
        keySignature: keySignature,
        clefs: clefs.isEmpty ? [clef] : clefs,
        keySignatures: keys.isEmpty ? [keySignature] : keys,
        notation: notation,
        lowerStaffRange:
            QuizSettings.lowerStaffRangeOptions.contains(lowerStaffRangeValue)
            ? lowerStaffRangeValue
            : fallback.lowerStaffRange,
        upperStaffRange:
            QuizSettings.upperStaffRangeOptions.contains(upperStaffRangeValue)
            ? upperStaffRangeValue
            : fallback.upperStaffRange,
        advanceDelayMs: advanceDelayMs,
        autoAdvance:
            preferences.getBool('$_prefix.autoAdvance') ?? fallback.autoAdvance,
        preset: _enumByNameOrNull(
          ExercisePreset.values,
          preferences.getString('$_prefix.preset'),
        ),
      );
    } catch (_) {
      return fallback;
    }
  }

  Future<bool> save(QuizSettings settings) {
    // A slider can trigger another save while the previous write is pending.
    // Keep each complete settings snapshot in the order it was requested.
    return _pendingSave = _pendingSave.then((_) => _save(settings));
  }

  Future<bool> _save(QuizSettings settings) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final preset = settings.preset;
      final writes = <Future<bool> Function()>[
        () => preferences.setString('$_prefix.clef', settings.clef.name),
        () =>
            preferences.setInt('$_prefix.keySignature', settings.keySignature),
        () => preferences.setStringList(
          '$_prefix.clefs',
          settings.clefs.map((clef) => clef.name).toList(),
        ),
        () => preferences.setStringList(
          '$_prefix.keySignatures',
          settings.keySignatures.map((key) => key.toString()).toList(),
        ),
        () =>
            preferences.setString('$_prefix.notation', settings.notation.name),
        () => preferences.setInt(
          '$_prefix.lowerStaffRange',
          settings.lowerStaffRange,
        ),
        () => preferences.setInt(
          '$_prefix.upperStaffRange',
          settings.upperStaffRange,
        ),
        () => preferences.setInt(
          '$_prefix.advanceDelayMs',
          settings.advanceDelayMs,
        ),
        () => preferences.setBool('$_prefix.autoAdvance', settings.autoAdvance),
        if (preset == null)
          () => preferences.remove('$_prefix.preset')
        else
          () => preferences.setString('$_prefix.preset', preset.name),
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

  T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
    return values.firstWhere(
      (value) => value.name == name,
      orElse: () => fallback,
    );
  }

  T? _enumByNameOrNull<T extends Enum>(List<T> values, String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
