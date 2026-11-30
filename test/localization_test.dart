import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notelearn/l10n/generated/app_strings.dart';
import 'package:notelearn/main.dart';
import 'package:notelearn/src/music_theory.dart';
import 'package:notelearn/src/staff_painter.dart';

import 'widget_test.dart' show bootStudio;

void main() {
  test('every language has a complete catalog and matching placeholders', () {
    Map<String, dynamic> read(String locale) =>
        jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
            as Map<String, dynamic>;
    final english = read('en');
    final keys = english.keys.where((key) => !key.startsWith('@')).toSet();
    for (final locale in AppStrings.supportedLocales) {
      final catalog = read(locale.languageCode);
      expect(catalog.keys.where((key) => !key.startsWith('@')).toSet(), keys);
      for (final key in keys) {
        final message = catalog[key] as String;
        expect(message.trim(), isNotEmpty, reason: '$locale: $key');
        final attributes = english['@$key'] as Map<String, dynamic>?;
        final placeholders =
            attributes?['placeholders'] as Map<String, dynamic>?;
        if (placeholders != null) {
          for (final placeholder in placeholders.keys) {
            expect(message, contains('{$placeholder'), reason: '$locale: $key');
          }
        }
      }
    }
  });

  test('musical key names follow local conventions', () async {
    final german = await AppStrings.delegate.load(const Locale('de'));
    expect(german.keyName(-2), 'B-Dur');
    expect(german.keyName(5), 'H-Dur');
    expect(german.keyName(-3), 'Es-Dur');
    expect(german.keyName(-4), 'As-Dur');
    expect(german.relativeMinorName(2), 'h-Moll');
    final french = await AppStrings.delegate.load(const Locale('fr'));
    expect(french.keyName(2), 'Ré majeur');
    expect(french.relativeMinorName(0), 'La mineur');
    final russian = await AppStrings.delegate.load(const Locale('ru'));
    expect(russian.keyName(-2), 'Си♭ мажор');
    final italian = await AppStrings.delegate.load(const Locale('it'));
    expect(italian.keyName(0), 'Do maggiore');
    final spanish = await AppStrings.delegate.load(const Locale('es'));
    expect(spanish.keyName(0), 'Do mayor');
  });

  test('plural forms and decimal separators use the selected locale', () async {
    final russian = await AppStrings.delegate.load(const Locale('ru'));
    expect(russian.combinationCount(1), startsWith('1 комбинация'));
    expect(russian.combinationCount(2), startsWith('2 комбинации'));
    expect(russian.combinationCount(5), startsWith('5 комбинаций'));
    expect(russian.combinationCount(21), startsWith('21 комбинация'));
    for (final locale in AppStrings.supportedLocales) {
      final strings = await AppStrings.delegate.load(locale);
      expect(strings.advanceDelayLabel(0), strings.immediately);
      expect(
        strings.advanceDelayLabel(250),
        startsWith(locale.languageCode == 'en' ? '0.25' : '0,25'),
      );
      expect(strings.combinationCount(1), isNot(strings.combinationCount(2)));
    }
  });

  for (final (locale, navLabel) in [
    (const Locale('es', 'MX'), 'Práctica'),
    (const Locale('fr', 'CA'), 'Pratique'),
    (const Locale('de', 'AT'), 'Üben'),
    (const Locale('it', 'CH'), 'Pratica'),
    (const Locale('ja'), 'Practice'),
  ]) {
    testWidgets('system locale $locale selects the expected interface', (
      tester,
    ) async {
      await bootStudio(tester, const Size(1050, 680), 'en');
      tester.binding.platformDispatcher.localesTestValue = [locale];
      await tester.pumpAndSettle();
      expect(find.text(navLabel), findsOneWidget);
      final context = tester.element(find.byType(NoteLearnHomePage));
      expect(
        Localizations.localeOf(context).languageCode,
        locale.languageCode == 'ja' ? 'en' : locale.languageCode,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'language changes preserve the current note, notation and settings page',
    (tester) async {
      await bootStudio(tester, const Size(1050, 680), 'en');
      final staff = find.byKey(const ValueKey('practice-staff'));
      final before = tester.widget<CustomPaint>(staff).painter! as StaffPainter;
      await tester.tap(find.byKey(const ValueKey('reveal-note')));
      await tester.pumpAndSettle();
      tester.binding.platformDispatcher.localesTestValue = const [Locale('it')];
      await tester.pumpAndSettle();
      expect(find.text('Pratica'), findsOneWidget);
      final after = tester.widget<CustomPaint>(staff).painter! as StaffPainter;
      expect(after.note, same(before.note));
      expect(
        find.text(before.note!.pitch.displayName(NotationSystem.russian)),
        findsWidgets,
      );
      await tester.tap(find.byKey(const ValueKey('nav-exercise')));
      await tester.pumpAndSettle();
      tester.binding.platformDispatcher.localesTestValue = const [Locale('es')];
      await tester.pumpAndSettle();
      expect(find.text('Ejercicio'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('nav-appearance')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<DropdownButton<NotationSystem>>(
              find.byKey(const ValueKey('notation-selector')),
            )
            .value,
        NotationSystem.russian,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a supported secondary preferred language is used', (
    tester,
  ) async {
    await bootStudio(tester, const Size(1050, 680), 'en');
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    tester.binding.platformDispatcher.localesTestValue = const [
      Locale('ja'),
      Locale('fr', 'CA'),
    ];
    await tester.pumpAndSettle();
    expect(find.text('Pratique'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
