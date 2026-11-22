import 'package:diving_down/data/database.dart';
import 'package:diving_down/ui/cards_page.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards, on, onBoth, selectedTab;

/// A seção Meus decks do Início.
final section = find.byKey(const ValueKey('lobby-decks'));

Finder inSection(Finder finder) => find.descendant(of: section, matching: finder);

/// Abre o Início no tamanho das capturas: 390×844 no celular, 1280×800 no Windows.
Future<void> pumpLobby(WidgetTester tester, AppDatabase db, TargetPlatform platform) async {
  tester.view.physicalSize = platform == TargetPlatform.windows ? const Size(1280, 800) : const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await pumpApp(tester, db, startTab: null);
}

/// Os nomes dos decks da seção na ordem da tela: de cima para baixo no
/// Windows, da esquerda para a direita no celular.
List<String> shownDecks(WidgetTester tester, List<String> names, TargetPlatform platform) {
  final shown = [for (final n in names) if (inSection(find.text(n)).evaluate().isNotEmpty) n];
  double at(String n) {
    final p = tester.getTopLeft(inSection(find.text(n)));
    return platform == TargetPlatform.windows ? p.dy : p.dx;
  }

  return shown..sort((a, b) => at(a).compareTo(at(b)));
}

/// O número mostrado ao lado do deck [name].
Finder dueOf(String name, String text) => find.descendant(
      of: find.ancestor(of: inSection(find.text(name)), matching: find.byWidgetPredicate((w) => w is ListTile || w is InkWell)).first,
      matching: find.text(text),
    );

const six = {'Hiragana': 2, 'Kanji': 5, 'Kana': 5, 'Verbos': 1, 'Vazio': 0, 'Adjetivos': 3};

Future<void> addDecks(AppDatabase db, Map<String, int> decks) async {
  for (final MapEntry(key: name, value: cards) in decks.entries) {
    await deckWithCards(db, name, cards);
  }
}

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-17 Meus decks mostra até cinco na ordem', (tester) async {
    await onBoth(tester, (platform, db) async {
      await addDecks(db, six);
      await pumpLobby(tester, db, platform);

      expect(inSection(find.text('Meus decks')), findsOneWidget);
      // Por cartões para hoje (maior primeiro) e depois nome; o sexto fica de fora.
      expect(shownDecks(tester, six.keys.toList(), platform), ['Kana', 'Kanji', 'Adjetivos', 'Hiragana', 'Verbos']);
      expect(inSection(find.text('Vazio')), findsNothing);
      // Cada um com o número para hoje.
      expect(dueOf('Kana', '5 para hoje'), findsOneWidget);
      expect(dueOf('Kanji', '5 para hoje'), findsOneWidget);
      expect(dueOf('Adjetivos', '3 para hoje'), findsOneWidget);
      expect(dueOf('Hiragana', '2 para hoje'), findsOneWidget);
      expect(dueOf('Verbos', '1 para hoje'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-18 tocar no deck abre o deck', (tester) async {
    await onBoth(tester, (platform, db) async {
      await addDecks(db, six);
      await pumpLobby(tester, db, platform);

      // No celular o terceiro cartão fica além da borda: rola até ele.
      await tester.ensureVisible(inSection(find.text('Adjetivos')));
      await tester.pumpAndSettle();
      await tester.tap(inSection(find.text('Adjetivos')));
      await tester.pumpAndSettle();

      // A mesma tela que a aba Decks abre: a lista de cartões do deck.
      expect(find.byType(CardsPage), findsOneWidget);
      expect(find.descendant(of: find.byType(AppBar), matching: find.text('Adjetivos')), findsOneWidget);
      expect(find.text('Adjetivos 0'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-19 Ver todos abre a aba Decks', (tester) async {
    await onBoth(tester, (platform, db) async {
      await addDecks(db, six);
      await pumpLobby(tester, db, platform);

      await tester.tap(inSection(find.text('Ver todos')));
      await tester.pumpAndSettle();

      expect(selectedTab(tester), HomeTab.decks.index);
      expect(find.byType(DecksPage), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'Vazio'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-41 até cinco decks sem Ver todos', (tester) async {
    final five = Map.of(six)..remove('Vazio');
    await onBoth(tester, (platform, db) async {
      await addDecks(db, five);
      await pumpLobby(tester, db, platform);

      expect(shownDecks(tester, five.keys.toList(), platform), ['Kana', 'Kanji', 'Adjetivos', 'Hiragana', 'Verbos']);
      // Sem "Ver todos" no Android; no Windows ele fica sempre (LOBBY-54).
      expect(find.text('Ver todos'), platform == TargetPlatform.android ? findsNothing : findsOneWidget);
    });

    // Um deck só também aparece, sem "Ver todos" no Android.
    await onBoth(tester, (platform, db) async {
      await addDecks(db, {'Hiragana': 2});
      await pumpLobby(tester, db, platform);

      expect(inSection(find.text('Hiragana')), findsOneWidget);
      expect(find.text('Ver todos'), platform == TargetPlatform.android ? findsNothing : findsOneWidget);
    });

    // Com 6, aparece.
    await onBoth(tester, (platform, db) async {
      await addDecks(db, six);
      await pumpLobby(tester, db, platform);

      expect(inSection(find.text('Ver todos')), findsOneWidget);
    });
  });

  testWidgets('LOBBY-50 deck sem cartões mostra em dia', (tester) async {
    await onBoth(tester, (platform, db) async {
      await addDecks(db, {'Hiragana': 2, 'Vazio': 0});
      await pumpLobby(tester, db, platform);

      expect(dueOf('Vazio', 'em dia'), findsOneWidget);
      expect(inSection(find.text('0 para hoje')), findsNothing);
      expect(dueOf('Hiragana', '2 para hoje'), findsOneWidget);
      expect(inSection(find.text('em dia')), findsOneWidget);
    });
  });

  testWidgets('LOBBY-54 Windows mostra Ver todos com poucos decks', (tester) async {
    for (final decks in [
      {'Hiragana': 2},
      {'Hiragana': 2, 'Kanji': 0, 'Verbos': 1},
    ]) {
      await on(TargetPlatform.windows, () async {
        final db = openDb();
        await addDecks(db, decks);
        await pumpLobby(tester, db, TargetPlatform.windows);

        // Na janela da captura (1280×800), ao lado de "Meus decks", como no desenho.
        final seeAll = inSection(find.text('Ver todos'));
        expect(seeAll, findsOneWidget);
        expect(tester.getTopLeft(seeAll).dy, closeTo(tester.getTopLeft(inSection(find.text('Meus decks'))).dy, 16));

        await tester.tap(seeAll);
        await tester.pumpAndSettle();

        expect(selectedTab(tester), HomeTab.decks.index);
        expect(find.byType(DecksPage), findsOneWidget);
        for (final name in decks.keys) {
          expect(find.widgetWithText(ListTile, name), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox());
        await db.close();
      });
    }

    // No Android, com 5 decks ou menos, continua sem "Ver todos" (LOBBY-41).
    await on(TargetPlatform.android, () async {
      final db = openDb();
      await addDecks(db, {'Hiragana': 2, 'Kanji': 0, 'Verbos': 1});
      await pumpLobby(tester, db, TargetPlatform.android);

      expect(inSection(find.text('Verbos')), findsOneWidget);
      expect(find.text('Ver todos'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await db.close();
    });
  });
}
