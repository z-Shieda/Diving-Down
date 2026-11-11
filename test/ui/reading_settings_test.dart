import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

void main() {
  setUp(resetPrefs);

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Configurações'));
    await tester.pumpAndSettle();
  }

  bool switchValue(WidgetTester tester, String label) =>
      tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, label)).value;

  Future<void> toggle(WidgetTester tester, String label) async {
    final tile = find.widgetWithText(SwitchListTile, label);
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  Future<ReadingSettings> saved() async => ReadingSettings(await SharedPreferences.getInstance());

  testWidgets('READ-01 opção Mostrar romaji nas configurações', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);
    expect(find.text('Leitura'), findsOneWidget);
    expect(switchValue(tester, 'Mostrar romaji'), isTrue);
    expect(switchValue(tester, 'Mostrar kana'), isTrue);

    await toggle(tester, 'Mostrar romaji');

    expect(switchValue(tester, 'Mostrar romaji'), isFalse);
    expect(switchValue(tester, 'Mostrar kana'), isTrue);
    final reading = await saved();
    expect(reading.romajiVisible, isFalse);
    expect(reading.showKana, isTrue);
  });

  testWidgets('READ-02 opção Mostrar kana esconde também o romaji', (tester) async {
    await pumpApp(tester, openDb());
    await openSettings(tester);

    await toggle(tester, 'Mostrar kana');

    expect(switchValue(tester, 'Mostrar kana'), isFalse);
    final reading = await saved();
    expect(reading.showKana, isFalse);
    expect(reading.showRomaji, isTrue);
    expect(reading.romajiVisible, isFalse);

    // Religar o kana volta a mostrar o romaji.
    await toggle(tester, 'Mostrar kana');
    expect((await saved()).romajiVisible, isTrue);
  });

  testWidgets('READ-04 opções de leitura ficam guardadas', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    await openSettings(tester);
    await toggle(tester, 'Mostrar romaji');
    await toggle(tester, 'Mostrar kana');

    // Reabrir: app novo, mesmo aparelho.
    await tester.pumpWidget(const SizedBox());
    await db.close();
    await pumpApp(tester, openDb());
    await openSettings(tester);

    expect(switchValue(tester, 'Mostrar romaji'), isFalse);
    expect(switchValue(tester, 'Mostrar kana'), isFalse);

    // Só uma desligada também fica guardada.
    await toggle(tester, 'Mostrar kana');
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, openDb());
    await openSettings(tester);
    expect(switchValue(tester, 'Mostrar romaji'), isFalse);
    expect(switchValue(tester, 'Mostrar kana'), isTrue);
  });
}
