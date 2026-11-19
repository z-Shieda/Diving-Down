import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart';
import 'app_harness.dart';

void main() {
  setUp(resetPrefs);

  Future<void> chooseEnglish(WidgetTester tester) async {
    await openSettings(tester);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
  }

  testWidgets('UI-01 trocar idioma muda a interface', (tester) async {
    await pumpApp(tester, openDb());
    expect(find.text('Meus decks'), findsOneWidget);

    await chooseEnglish(tester);
    // A própria tela de configurações troca na hora.
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Interface language'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openTab(tester, HomeTab.decks);
    expect(find.text('My decks'), findsOneWidget);
    expect(find.text('Meus decks'), findsNothing);

    // E volta para português.
    await openSettings(tester, tooltip: 'Settings');
    expect(find.text('Interface language'), findsOneWidget);
    await tester.tap(find.text('Português'));
    await tester.pumpAndSettle();
    expect(find.text('Idioma da interface'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await openTab(tester, HomeTab.decks);
    expect(find.text('Meus decks'), findsOneWidget);
  });

  testWidgets('UI-01 escolha de idioma fica guardada ao reabrir', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);
    await chooseEnglish(tester);

    // Reabrir: app novo, mesmo aparelho, sistema em português.
    await tester.pumpWidget(const SizedBox());
    await db.close();
    await pumpApp(tester, openDb());
    expect(find.text('My decks'), findsOneWidget);
  });

  testWidgets('UI-02 primeira abertura em sistema inglês mostra inglês', (tester) async {
    await pumpApp(tester, openDb(), system: const Locale('en', 'US'));
    expect(find.text('My decks'), findsOneWidget);
  });
}
