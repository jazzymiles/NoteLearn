import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notelearn/src/app_preferences.dart';

void main() {
  test('theme, sound and key label mode persist between launches', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppPreferencesStore();
    const expected = AppPreferences(
      theme: AppThemeVariant.darkRose,
      soundEnabled: false,
      keyLabelMode: PianoKeyLabelMode.cOnly,
    );

    await store.save(expected);
    final actual = await store.load();

    expect(actual.theme, AppThemeVariant.darkRose);
    expect(actual.soundEnabled, isFalse);
    expect(actual.keyLabelMode, PianoKeyLabelMode.cOnly);
  });
}
