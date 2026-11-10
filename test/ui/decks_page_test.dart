import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// Abre o formulário de criar deck, preenche e toca em Salvar.
Future<void> submitDeck(WidgetTester tester, String name, {String? language}) async {
  await tester.tap(find.widgetWithText(FloatingActionButton, 'Criar deck'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), name);
  if (language != null) {
    await tester.tap(find.widgetWithText(ChoiceChip, language));
    await tester.pump();
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('DECK-05 lista vazia mostra aviso e botão', (tester) async {
    await pumpApp(tester, openDb());

    expect(find.text('Nenhum deck ainda'), findsOneWidget);
    final button = find.widgetWithText(FloatingActionButton, 'Criar deck');
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Salvar'), findsOneWidget);
  });

  testWidgets('DECK-01 tela mostra o deck criado na lista', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);

    await submitDeck(tester, 'Japonês N5', language: 'Japonês');

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.widgetWithText(ListTile, 'Japonês N5'), findsOneWidget);
    expect(find.text('Nenhum deck ainda'), findsNothing);
    final saved = await DeckService(db).list();
    expect(saved.map((d) => (d.name, d.language)), [('Japonês N5', DeckLanguage.ja)]);
  });

  testWidgets('DECK-02 tela mostra "O deck precisa de um nome."', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);

    await submitDeck(tester, '   ', language: 'Japonês');

    expect(find.text('O deck precisa de um nome.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await DeckService(db).list(), isEmpty);
  });

  testWidgets('DECK-03 tela mostra "Escolha o idioma do deck."', (tester) async {
    final db = openDb();
    await pumpApp(tester, db);

    await submitDeck(tester, 'Japonês N5');

    expect(find.text('Escolha o idioma do deck.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(await DeckService(db).list(), isEmpty);
  });

  testWidgets('DECK-04 tela mostra "Já existe um deck com esse nome."', (tester) async {
    final db = openDb();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await pumpApp(tester, db);

    await submitDeck(tester, ' japonês n5 ', language: 'Inglês');

    expect(find.text('Já existe um deck com esse nome.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect((await DeckService(db).list()).map((d) => d.name), ['Japonês N5']);
  });
}
