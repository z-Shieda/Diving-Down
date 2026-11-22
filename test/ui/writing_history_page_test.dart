import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/writing/writing_deck.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:diving_down/ui/kanji_info_sheet.dart';
import 'package:diving_down/ui/writing_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;
import 'kanji_info_sheet_test.dart' show shownCharacter;
import 'writing_page_test.dart';

WritingHistoryService historyOf(AppDatabase db) => WritingHistoryService(db, WritingData.load().kanji);

/// Abre a aba Escrever e o histórico pela barra.
Future<void> openHistory(WidgetTester tester, AppDatabase db, {FakeWritingKit? kit}) async {
  await pumpWriting(tester, db, kit ?? FakeWritingKit());
  await tester.tap(find.byTooltip('Histórico'));
  await tester.pumpAndSettle();
  expect(find.byType(WritingHistoryPage), findsOneWidget);
}

Future<void> openSentencesTab(WidgetTester tester) async {
  await tester.tap(find.text('Frases'));
  await tester.pumpAndSettle();
}

Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('history-search')), text);
  await tester.pumpAndSettle();
}

/// Os kanji listados, de cima para baixo.
List<String> listed(WidgetTester tester) {
  final rows = find.descendant(of: find.byKey(const ValueKey('history-kanji-list')), matching: find.byType(ListTile));
  final tiles = [
    for (final e in rows.evaluate())
      (tester.getTopLeft(find.byWidget(e.widget)).dy, ((e.widget as ListTile).key! as ValueKey<String>).value.substring(8)),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final t in tiles) t.$2];
}

Finder row(String kanji) => find.byKey(ValueKey('history-$kanji'));

String subtitleOf(WidgetTester tester, Finder tile) =>
    (tester.widget<ListTile>(tile).subtitle! as Text).data!;

ButtonStyleButton addButton(WidgetTester tester) => button(tester, 'Adicionar ao deck');

void main() {
  setUp(resetPrefs);

  testWidgets('HIST-02 histórico lista do mais recente', (tester) async {
    await onBoth(tester, (platform, db) async {
      final h = historyOf(db);
      await h.recordCandidate('日', DateTime(2026, 11, 22, 9));
      await h.recordCandidate('日', DateTime(2026, 11, 22, 10));
      await h.recordCandidate('月', DateTime(2026, 11, 22, 11));
      await openHistory(tester, db);

      expect(listed(tester), ['月', '日']);
      final sun = WritingData.load().kanji.lookup('日')!.meaningPt;
      final moon = WritingData.load().kanji.lookup('月')!.meaningPt;
      expect(find.descendant(of: row('日'), matching: find.text(sun)), findsOneWidget);
      expect(find.descendant(of: row('月'), matching: find.text(moon)), findsOneWidget);
      expect(subtitleOf(tester, row('日')), startsWith('2 vezes · '));
      expect(subtitleOf(tester, row('日')), contains('10:00'));
      expect(subtitleOf(tester, row('月')), startsWith('1 vez · '));
      expect(subtitleOf(tester, row('月')), contains('11:00'));
    });
  });

  testWidgets('HIST-03 busca por kanji kana romaji e significado', (tester) async {
    await onBoth(tester, (platform, db) async {
      final h = historyOf(db);
      await h.recordCandidate('日', DateTime(2026, 11, 22, 9));
      await h.recordCandidate('月', DateTime(2026, 11, 22, 10));
      await h.recordCandidate('火', DateTime(2026, 11, 22, 11));
      await openHistory(tester, db);

      for (final (query, expected) in [
        ('月', ['月']),
        ('ニチ', ['日']),
        ('NICHI', ['日']),
        ('japao', ['日']),
        ('JAPÃO', ['日']),
        ('ひ', ['火', '日']),
      ]) {
        await search(tester, query);
        expect(listed(tester), expected, reason: query);
      }
      await search(tester, '');
      expect(listed(tester), ['火', '月', '日']);
    });
  });

  testWidgets('HIST-04 kanji do histórico abre a tradução', (tester) async {
    await onBoth(tester, (platform, db) async {
      await historyOf(db).recordCandidate('日月', DateTime(2026, 11, 22, 9));
      await openHistory(tester, db);

      await tester.tap(row('日'));
      await tester.pumpAndSettle();

      expect(find.byType(KanjiInfoSheet), findsOneWidget);
      expect(shownCharacter(tester), '日');
      expect(find.descendant(of: find.byType(KanjiInfoSheet), matching: find.text('ニチ、ジツ')), findsOneWidget);
    });
  });

  testWidgets('HIST-05 histórico vazio avisa', (tester) async {
    await onBoth(tester, (platform, db) async {
      await openHistory(tester, db);

      expect(find.text('Nenhum kanji escrito ainda.'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
    });
  });

  testWidgets('HIST-06 busca vazia avisa', (tester) async {
    await onBoth(tester, (platform, db) async {
      await historyOf(db).recordCandidate('日', DateTime(2026, 11, 22, 9));
      await openHistory(tester, db);

      await search(tester, 'xyz');

      expect(find.text('Nada encontrado.'), findsOneWidget);
      expect(find.text('Nenhum kanji escrito ainda.'), findsNothing);
      expect(listed(tester), isEmpty);
    });
  });

  testWidgets('FRASE-12 frases da mais recente', (tester) async {
    await onBoth(tester, (platform, db) async {
      final h = historyOf(db);
      await h.saveSentence('日本語を勉強します', DateTime(2026, 11, 21, 9));
      await h.saveSentence('月が出た', DateTime(2026, 11, 22, 10));
      await openHistory(tester, db);
      await openSentencesTab(tester);

      final newer = find.widgetWithText(ListTile, '月が出た');
      final older = find.widgetWithText(ListTile, '日本語を勉強します');
      expect(tester.getTopLeft(newer).dy, lessThan(tester.getTopLeft(older).dy));
      expect(subtitleOf(tester, newer), allOf(contains('22'), contains('10:00')));
      expect(subtitleOf(tester, older), allOf(contains('21'), contains('09:00')));
    });
  });

  testWidgets('FRASE-13 frase da lista volta para a linha', (tester) async {
    await onBoth(tester, (platform, db) async {
      await historyOf(db).saveSentence('日本語を勉強します', DateTime(2026, 11, 21, 9));
      await openHistory(tester, db);
      await openSentencesTab(tester);

      await tester.tap(find.text('日本語を勉強します'));
      await tester.pumpAndSettle();

      expect(find.byType(WritingHistoryPage), findsNothing);
      expect(sentenceLine(tester), '日本語を勉強します');
      final words = find.byKey(const ValueKey('writing-words'));
      for (final text in ['日本語', 'wo', '勉強', 'shimasu', 'estudo']) {
        expect(find.descendant(of: words, matching: find.text(text)), findsOneWidget, reason: text);
      }
    });
  });

  testWidgets('FRASE-14 frases vazia avisa', (tester) async {
    await onBoth(tester, (platform, db) async {
      await historyOf(db).recordCandidate('日', DateTime(2026, 11, 22, 9));
      await openHistory(tester, db);
      await openSentencesTab(tester);

      expect(find.text('Nenhuma frase ainda.'), findsOneWidget);
    });
  });

  testWidgets('DECK-04 aviso com o número adicionado', (tester) async {
    await onBoth(tester, (platform, db) async {
      final h = historyOf(db);
      await h.recordCandidate('日', DateTime(2026, 11, 22, 9));
      await h.recordCandidate('月', DateTime(2026, 11, 22, 10));
      await openHistory(tester, db);

      await tester.tap(find.text('Adicionar ao deck'));
      await tester.pumpAndSettle();
      expect(find.text('2 kanji adicionados ao deck Kanji escritos.'), findsOneWidget);
      final deck = (await DeckService(db).list()).singleWhere((d) => d.name == WritingDeck.deckName);
      expect({for (final c in await CardService(db).listByDeck(deck.id)) c.front}, {'日', '月'});

      // Snackbar anterior some antes do próximo toque.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Adicionar ao deck'));
      await tester.pumpAndSettle();
      expect(find.text('0 kanji adicionados ao deck Kanji escritos.'), findsOneWidget);
    });
  });

  testWidgets('DECK-05 adicionar desativado sem histórico', (tester) async {
    await onBoth(tester, (platform, db) async {
      await openHistory(tester, db);
      expect(addButton(tester).onPressed, isNull);

      await tester.tap(find.text('Adicionar ao deck'));
      await tester.pumpAndSettle();
      expect(find.textContaining('adicionados ao deck'), findsNothing);
      expect(await DeckService(db).list(), isEmpty);
    });
  });

  testWidgets('EDGE-05 histórico grande monta só o visível', (tester) async {
    await onBoth(tester, (platform, db) async {
      final base = DateTime(2026, 1, 1);
      await db.batch((b) => b.insertAll(db.writtenKanji, [
            for (var i = 0; i < 3000; i++)
              WrittenKanjiCompanion.insert(
                kanji: String.fromCharCode(0x4E00 + i),
                count: 1,
                lastWrittenAt: base.add(Duration(minutes: i)),
              ),
          ]));
      await openHistory(tester, db);

      final built = find.descendant(of: find.byKey(const ValueKey('history-kanji-list')), matching: find.byType(ListTile));
      expect(built.evaluate().length, inInclusiveRange(1, 40));
      // O primeiro é o mais recente.
      expect(listed(tester).first, String.fromCharCode(0x4E00 + 2999));

      await tester.drag(find.byKey(const ValueKey('history-kanji-list')), const Offset(0, -3000));
      await tester.pumpAndSettle();
      expect(built.evaluate().length, inInclusiveRange(1, 40));
      expect(row(String.fromCharCode(0x4E00 + 2999)), findsNothing);
    });
  });
}
