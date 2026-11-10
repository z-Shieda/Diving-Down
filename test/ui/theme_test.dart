import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Brilho do tema aplicado na tela em que [screenText] aparece.
Brightness brightnessOn(WidgetTester tester, String screenText) =>
    Theme.of(tester.element(find.text(screenText))).brightness;

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Configurações'));
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String option) async {
  await tester.tap(find.text(option));
  await tester.pumpAndSettle();
}

Future<void> goBack(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('THEME-01 sem escolha abre escuro', (tester) async {
    // O sistema em modo claro não muda o padrão do app.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpApp(tester, openDb());

    expect(brightnessOn(tester, 'Meus decks'), Brightness.dark);
  });

  testWidgets('THEME-02 escolher Claro muda na hora', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);
    expect(brightnessOn(tester, 'Configurações'), Brightness.dark);

    await choose(tester, 'Claro');

    expect(brightnessOn(tester, 'Configurações'), Brightness.light);
    await goBack(tester);
    expect(brightnessOn(tester, 'Meus decks'), Brightness.light);
  });

  testWidgets('THEME-03 escolher Escuro muda na hora', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);
    await choose(tester, 'Claro');
    expect(brightnessOn(tester, 'Configurações'), Brightness.light);

    await choose(tester, 'Escuro');

    expect(brightnessOn(tester, 'Configurações'), Brightness.dark);
    await goBack(tester);
    expect(brightnessOn(tester, 'Meus decks'), Brightness.dark);
  });

  testWidgets('THEME-04 tema fica guardado ao reabrir', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    await openSettings(tester);
    await choose(tester, 'Claro');

    // Reabrir: app novo, mesmo aparelho.
    await tester.pumpWidget(const SizedBox());
    await db.close();
    final reopened = openDb();
    await pumpApp(tester, reopened);
    expect(brightnessOn(tester, 'Meus decks'), Brightness.light);

    // E a volta para Escuro também fica guardada.
    await openSettings(tester);
    await choose(tester, 'Escuro');
    await tester.pumpWidget(const SizedBox());
    await reopened.close();
    await pumpApp(tester, openDb());
    expect(brightnessOn(tester, 'Meus decks'), Brightness.dark);
  });
}
