import '../music_theory.dart';

typedef SettingsChanged =
    void Function(QuizSettings settings, {bool regenerate});

enum StudioPage { practice, exercise, instrument, appearance }
