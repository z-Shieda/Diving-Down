import 'dart:io';

import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/lessons/romaji.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

/// O catálogo real, lido do asset.
Catalog realCatalog() => Catalog.parse(File('assets/catalog/catalog_ja_v1.json').readAsStringSync());

/// Abre a revisão do deck [deckName] pela lista de decks.
Future<void> startReview(WidgetTester tester, String deckName) async {
  await tester.tap(find.widgetWithText(ListTile, deckName));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(TextButton, 'Revisar'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('KANA-05 revisão de kana sem linha de leitura', (tester) async {
    // "Mostrar romaji" e "Mostrar kana" ligados e desligados, em todas as combinações.
    for (final (romaji, kana) in [(true, true), (false, false), (true, false), (false, true)]) {
      // App novo a cada combinação: as opções são lidas ao abrir.
      await tester.pumpWidget(const SizedBox());
      SharedPreferences.setMockInitialValues({'reading_show_romaji': romaji, 'reading_show_kana': kana});
      final db = openDb();
      final hiragana = realCatalog().decks.firstWhere((d) => d.id == 'hiragana');
      await CatalogService(db).add(hiragana, 'Hiragana');
      await pumpApp(tester, db);
      await startReview(tester, 'Hiragana');

      // Três cartões seguidos: verso = romaji do kana, sem nenhuma linha de leitura.
      for (var i = 0; i < 3; i++) {
        final fronts = [
          for (final k in hiragana.kana)
            if (find.text(k).evaluate().isNotEmpty) k,
        ];
        expect(fronts, hasLength(1), reason: 'cartão $i, romaji $romaji, kana $kana');
        await tester.tap(find.text('Mostrar verso'));
        await tester.pumpAndSettle();

        final front = fronts.single;
        expect(find.text(front), findsOneWidget, reason: 'o kana aparece só na frente');
        expect(find.text(Romaji.fromKana(front)), findsOneWidget, reason: front);
        expect(find.byKey(const ValueKey('review-reading')), findsNothing, reason: front);
        expect(find.text('Toque para ver a leitura'), findsNothing, reason: front);
        final texts = [for (final e in find.byType(Text).evaluate()) (e.widget as Text).data]
            .where((t) => t != null && t != 'Revisar' && !{'Errei', 'Difícil', 'Bom', 'Fácil'}.contains(t));
        expect(texts, [front, Romaji.fromKana(front)], reason: 'só a frente e o verso no cartão');

        await tester.tap(find.widgetWithText(FilledButton, 'Bom'));
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('KANJI-03 verso de 生 cabe em 360 px rolando até as respostas', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    // Fonte grande do Android (130%): o verso de 生 passa da altura da tela.
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = openDb();
    final kanji = realCatalog().decks.firstWhere((d) => d.id == 'kanji-basicos');
    final sei = kanji.kanji.firstWhere((k) => k.kanji == '生');
    // Só o cartão 生, montado do asset real pelo mesmo serviço do catálogo.
    final only = CatalogDeck(id: kanji.id, kind: kanji.kind, kanji: [sei]);
    final back = only.cards().single.back;
    expect(back.split('\n'), hasLength(4));
    expect(sei.kun.length, greaterThanOrEqualTo(15));
    await CatalogService(db).add(only, 'Kanji básicos');
    await pumpApp(tester, db);
    await startReview(tester, 'Kanji básicos');

    expect(find.text('生'), findsOneWidget);
    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // As 4 linhas do verso aparecem, rolando se precisar.
    final lines = back.split('\n');
    final backText = find.text(back);
    expect(backText, findsOneWidget);
    await tester.ensureVisible(backText);
    await tester.pumpAndSettle();
    expect(lines[0], sei.meaning);
    expect(lines[1], sei.on.join('、'));
    expect(lines[2], sei.kun.join('、'));
    expect(lines[3], startsWith('${sei.example.writing} (${sei.example.kana}) '));
    expect(tester.getRect(backText).right, lessThanOrEqualTo(360));

    // Os botões de resposta são alcançáveis: rola até "Bom" e responde.
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Bom'));
    await tester.pumpAndSettle();
    final good = tester.getRect(find.widgetWithText(FilledButton, 'Bom'));
    expect(good.bottom, lessThanOrEqualTo(640));
    expect(good.right, lessThanOrEqualTo(360));
    await tester.tap(find.widgetWithText(FilledButton, 'Bom'));
    await tester.pumpAndSettle();
    expect(find.text('Sessão encerrada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
