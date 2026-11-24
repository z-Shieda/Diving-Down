import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/stats_chart.dart';
import 'package:diving_down/ui/stats_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/navigation.dart' show scrollLobbyTo;
import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards;
import 'lobby_streak_flow_test.dart' show reviewAt, streakCard;

final now = DateTime(2026, 11, 20, 10);
DateTime daysAgo(int n) => DateTime(now.year, now.month, now.day - n, 9);

final selector = find.byKey(const ValueKey('stats-deck'));

/// O texto que o seletor mostra como escolhido.
Finder chosen(String name) => find.descendant(of: selector, matching: find.text(name));

String? shown(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data;

/// Novos, aprendendo e maduros mostrados com o prefixo [prefix].
List<String?> statesOf(WidgetTester tester, String prefix) =>
    [for (final s in ['new', 'learning', 'mature']) shown(tester, '$prefix-$s')];

List<String?> forecastOf(WidgetTester tester) => [for (var i = 0; i < 7; i++) shown(tester, 'stats-forecast-$i')];

/// Hiragana: h0 "Bom" hoje, h1 "De novo" hoje, h2 novo.
/// Kanji: k0 "Bom" ontem, k1 "Bom" há 10 dias (atrasado), k2 novo.
Future<(Deck, Deck)> twoDecks(AppDatabase db) async {
  final hiragana = await deckWithCards(db, 'Hiragana', 3);
  final kanji = await deckWithCards(db, 'Kanji', 3);
  final cards = await db.select(db.cards).get();
  int card(Deck deck, int i) => cards.where((c) => c.deckId == deck.id).elementAt(i).id;
  await ReviewService(db, now: () => now).record(card(hiragana, 0), Grade.good);
  await ReviewService(db, now: () => now).record(card(hiragana, 1), Grade.again);
  await reviewAt(db, card(kanji, 0), daysAgo(1));
  await reviewAt(db, card(kanji, 1), daysAgo(10));
  return (hiragana, kanji);
}

Future<void> pumpStats(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: StatsPage(db: db, now: () => now),
  ));
  await tester.pumpAndSettle();
}

Future<void> choose(WidgetTester tester, String name) async {
  await tester.tap(selector);
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

/// No app: Início, toque no cartão da sequência.
Future<void> openFromLobby(WidgetTester tester) async {
  await scrollLobbyTo(tester, streakCard);
  await tester.tap(streakCard);
  await tester.pumpAndSettle();
  expect(find.byType(StatsPage), findsOneWidget);
}

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('STAT-01 seletor começa em Todos os decks', (tester) async {
    final db = openDb();
    await twoDecks(db);
    await pumpStats(tester, db);

    expect(chosen('Todos os decks'), findsOneWidget);

    // Abre o seletor: "Todos os decks" primeiro, depois os decks pelo nome.
    await tester.tap(selector);
    await tester.pumpAndSettle();
    final items = [
      for (final e in find.byWidgetPredicate((w) => w is DropdownMenuItem<int?>).evaluate())
        ((e.widget as DropdownMenuItem<int?>).child as Text).data,
    ];
    expect(items.toSet().toList(), ['Todos os decks', 'Hiragana', 'Kanji']);
  });

  testWidgets('STAT-02 deck escolhido filtra os números', (tester) async {
    final db = openDb();
    await twoDecks(db);
    await pumpStats(tester, db);

    // Todos os decks: 4 respostas, 3 sem "De novo".
    expect(shown(tester, 'stats-total'), '4 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: 75%');
    expect(statesOf(tester, 'stats-states'), ['2', '4', '0']);
    expect(forecastOf(tester), ['1', '2', '1', '0', '0', '0', '0']);

    await choose(tester, 'Hiragana');
    expect(chosen('Hiragana'), findsOneWidget);
    expect(shown(tester, 'stats-total'), '2 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: 50%');
    expect(statesOf(tester, 'stats-states'), ['1', '2', '0']);
    // "Bom" hoje vence em hoje+2; "De novo" hoje, em hoje+1.
    expect(forecastOf(tester), ['0', '1', '1', '0', '0', '0', '0']);
    // O gráfico: só as respostas de hoje, na última barra.
    expect(tester.getSize(find.byKey(const ValueKey('stats-bar-fill-29'))).height, StatsChart.height);
    expect(tester.getSize(find.byKey(const ValueKey('stats-bar-fill-28'))).height, 0);

    await choose(tester, 'Kanji');
    expect(shown(tester, 'stats-total'), '2 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: 100%');
    expect(statesOf(tester, 'stats-states'), ['1', '2', '0']);
    // O atrasado conta em hoje; "Bom" ontem vence amanhã.
    expect(forecastOf(tester), ['1', '1', '0', '0', '0', '0', '0']);
    expect(tester.getSize(find.byKey(const ValueKey('stats-bar-fill-29'))).height, 0);
    expect(tester.getSize(find.byKey(const ValueKey('stats-bar-fill-28'))).height, StatsChart.height);

    await choose(tester, 'Todos os decks');
    expect(shown(tester, 'stats-total'), '4 respostas');
  });

  testWidgets('STAT-03 sequência da tela igual à do Início', (tester) async {
    final db = openDb();
    await twoDecks(db);
    await pumpApp(tester, db, startTab: null, now: () => now);
    await scrollLobbyTo(tester, streakCard);
    final inCard = find.descendant(of: streakCard, matching: find.text('2 dias seguidos'));
    expect(inCard, findsOneWidget);
    expect(find.descendant(of: streakCard, matching: find.text('Recorde: 2 dias')), findsOneWidget);

    await openFromLobby(tester);
    expect(shown(tester, 'stats-streak'), '2 dias seguidos');
    expect(shown(tester, 'stats-best'), 'Recorde: 2 dias');

    // Com um deck escolhido, a sequência continua a geral.
    await choose(tester, 'Kanji');
    expect(shown(tester, 'stats-streak'), '2 dias seguidos');
    expect(shown(tester, 'stats-best'), 'Recorde: 2 dias');
  });

  testWidgets('STAT-08 estados por deck em Todos os decks', (tester) async {
    final db = openDb();
    final (hiragana, kanji) = await twoDecks(db);
    final empty = await deckWithCards(db, 'Vazio', 0);
    await pumpStats(tester, db);

    expect(statesOf(tester, 'stats-deck-${hiragana.id}'), ['1', '2', '0']);
    expect(statesOf(tester, 'stats-deck-${kanji.id}'), ['1', '2', '0']);
    expect(statesOf(tester, 'stats-deck-${empty.id}'), ['0', '0', '0']);
    for (final d in [hiragana, kanji, empty]) {
      expect(find.descendant(of: find.byKey(ValueKey('stats-deck-${d.id}')), matching: find.text(d.name)),
          findsOneWidget);
    }

    // Com um deck escolhido, a lista por deck some.
    await choose(tester, 'Hiragana');
    for (final d in [hiragana, kanji, empty]) {
      expect(find.byKey(ValueKey('stats-deck-${d.id}')), findsNothing);
    }
  });

  testWidgets('STAT-12 sem estudo mostra zeros e travessão', (tester) async {
    final db = openDb();
    await deckWithCards(db, 'Hiragana', 2);
    await pumpStats(tester, db);

    expect(shown(tester, 'stats-streak'), '0 dias seguidos');
    expect(shown(tester, 'stats-best'), 'Recorde: 0 dias');
    for (var i = 0; i < 30; i++) {
      expect(tester.getSize(find.byKey(ValueKey('stats-bar-fill-$i'))).height, 0, reason: 'barra $i');
    }
    expect(find.byKey(const ValueKey('stats-bar-fill-30')), findsNothing);
    expect(shown(tester, 'stats-total'), '0 respostas');
    expect(shown(tester, 'stats-accuracy'), 'Acerto: —');
  });

  testWidgets('STAT-15 deck apagado volta para Todos os decks', (tester) async {
    final db = openDb();
    final (_, kanji) = await twoDecks(db);
    await pumpApp(tester, db, startTab: null, now: () => now);

    await openFromLobby(tester);
    await choose(tester, 'Kanji');
    await back(tester);

    // Ao abrir de novo, o deck escolhido continua.
    await openFromLobby(tester);
    expect(chosen('Kanji'), findsOneWidget);
    await back(tester);

    // Apagado o deck, a tela abre em "Todos os decks" com os números de todos.
    await DeckService(db).delete(kanji.id);
    await openFromLobby(tester);
    expect(chosen('Todos os decks'), findsOneWidget);
    expect(chosen('Kanji'), findsNothing);
    expect(shown(tester, 'stats-total'), '2 respostas');
  });
}
