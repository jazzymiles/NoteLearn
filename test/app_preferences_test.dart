import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/src/app_preferences.dart';

void main() {
  test(
    'theme, sound, key labels, note-name toggle and octaves persist',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = AppPreferencesStore();
      final expected = AppPreferences(
        theme: AppThemeVariant.darkRose,
        soundEnabled: false,
        playPromptSound: true,
        playAnswerSound: false,
        keyLabelMode: PianoKeyLabelMode.cOnly,
        showNoteName: true,
        selectedOctaveMask: 0x38,
        fit88: true,
        midiInput: AppPreferences.encodeMidiSource(
          id: -1042,
          name: 'Studiologic: SL88',
        ),
        metronomeBpm: 116,
        metronomeBeatsPerBar: 3,
      );

      await store.save(expected);
      final actual = await store.load();

      expect(actual.theme, AppThemeVariant.darkRose);
      expect(actual.soundEnabled, isFalse);
      expect(actual.playPromptSound, isTrue);
      expect(actual.playAnswerSound, isFalse);
      expect(actual.keyLabelMode, PianoKeyLabelMode.cOnly);
      expect(actual.showNoteName, isTrue);
      expect(actual.selectedOctaveMask, 0x38);
      expect(actual.fit88, isTrue);
      expect(actual.metronomeBpm, 116);
      expect(actual.metronomeBeatsPerBar, 3);
      expect(AppPreferences.decodeMidiSource(actual.midiInput), (
        -1042,
        'Studiologic: SL88',
      ));

      await store.save(
        actual.copyWith(
          fit88: false,
          clearSelectedOctaveMask: true,
          midiInput: AppPreferences.screenMidiInput,
        ),
      );
      final zoomed = await store.load();
      expect(zoomed.fit88, isFalse);
      expect(zoomed.showNoteName, isTrue);
      expect(zoomed.selectedOctaveMask, isNull);
      expect(zoomed.midiInput, AppPreferences.screenMidiInput);

      await store.save(zoomed.copyWith(clearMidiInput: true));
      expect((await store.load()).midiInput, isNull);
    },
  );

  test('invalid midiInput values fall back to all MIDI devices', () async {
    for (final value in [null, 42, 'unknown', 'midi:', 'midi:notAnInt:Name']) {
      SharedPreferences.setMockInitialValues({
        'app_preferences.soundEnabled': false,
        'app_preferences.midiInput': ?value,
      });
      final loaded = await AppPreferencesStore().load();
      expect(loaded.midiInput, isNull);
      expect(loaded.soundEnabled, isFalse);
    }
  });

  test('missing or invalid fit88 values preserve other settings', () async {
    for (final value in [null, 1, 'true']) {
      SharedPreferences.setMockInitialValues({
        'app_preferences.fit88': ?value,
        'app_preferences.theme': 'darkRose',
        'app_preferences.soundEnabled': false,
        'app_preferences.keyLabelMode': 'none',
        'app_preferences.showNoteName': true,
        'app_preferences.selectedOctaveMask': 0x30,
      });
      final loaded = await AppPreferencesStore().load();
      expect(loaded.fit88, isFalse);
      expect(loaded.showNoteName, isTrue);
      expect(loaded.selectedOctaveMask, 0x30);
      expect(loaded.theme, AppThemeVariant.darkRose);
      expect(loaded.soundEnabled, isFalse);
      expect(loaded.keyLabelMode, PianoKeyLabelMode.none);
    }
  });

  test(
    'older and invalid octave selections retain other preferences',
    () async {
      for (final value in [null, 0, -1, 256, '4']) {
        SharedPreferences.setMockInitialValues({
          'app_preferences.soundEnabled': false,
          'app_preferences.selectedOctaveMask': ?value,
        });
        final loaded = await AppPreferencesStore().load();
        expect(loaded.selectedOctaveMask, isNull);
        expect(loaded.soundEnabled, isFalse);
      }
    },
  );
}
