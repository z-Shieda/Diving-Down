import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/lobby_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var nextId = 0;

  Deck deck(String name, {DeckLanguage language = DeckLanguage.ja}) => Deck(
        id: ++nextId,
        name: name,
        language: language,
        createdAt: DateTime(2026, 11, 1),
        newCardsPerDay: 20,
        uuid: 'd$nextId',
        updatedAt: 0,
        updatedBy: '',
      );

  List<String> names(List<Deck> decks) => [for (final d in decks) d.name];

  test('LOBBY-10 total de hoje soma os decks', () {
    final a = deck('Verbos');
    final b = deck('Kanji');
    final c = deck('Frases');
    expect(LobbySummary([a, b, c], {a.id: 12, b.id: 0, c.id: 7}).totalToday, 19);
    // Deck sem número no mapa conta como 0.
    expect(LobbySummary([a, b], {a.id: 3}).totalToday, 3);
  });

  test('LOBBY-11 Revisar abre o deck com mais cartões e desempata pelo nome', () {
    final small = deck('Alfa');
    final zeta = deck('Zeta');
    final beta = deck('Beta');
    expect(LobbySummary([small, zeta, beta], {small.id: 2, zeta.id: 9, beta.id: 5}).nextToReview, zeta);
    // Empate em 9: vence o nome que vem antes na ordem alfabética.
    expect(LobbySummary([zeta, beta, small], {zeta.id: 9, beta.id: 9, small.id: 1}).nextToReview, beta);
    // Inicial acentuada fica no lugar da letra sem acento: Ábaco antes de bola e Casa.
    final abaco = deck('Ábaco');
    final bola = deck('bola');
    final casa = deck('Casa');
    expect(LobbySummary([bola, casa, abaco], {bola.id: 4, casa.id: 4, abaco.id: 4}).nextToReview, abaco);
  });

  test('LOBBY-14 sem próximo volta ao lobby sem oferta', () {
    final a = deck('Verbos');
    final b = deck('Kanji');
    expect(LobbySummary([a, b], {a.id: 0, b.id: 0}).nextToReview, isNull);
    expect(LobbySummary([a, b], const {}).nextToReview, isNull);
    expect(LobbySummary(const [], const {}).nextToReview, isNull);
  });

  test('LOBBY-15 total zero mostra Nada para revisar hoje', () {
    final a = deck('Verbos');
    final summary = LobbySummary([a], {a.id: 0});
    expect(summary.totalToday, 0);
    expect(summary.nextToReview, isNull);
  });

  test('LOBBY-17 Meus decks mostra até cinco na ordem', () {
    final decks = [
      deck('Frases'), // 3
      deck('Animais'), // 0
      deck('Verbos'), // 8
      deck('Cores'), // 3
      deck('Kanji'), // 10
      deck('Números'), // 1
    ];
    final due = {decks[0].id: 3, decks[1].id: 0, decks[2].id: 8, decks[3].id: 3, decks[4].id: 10, decks[5].id: 1};
    final summary = LobbySummary(decks, due);
    expect(names(summary.topDecks), ['Kanji', 'Verbos', 'Cores', 'Frases', 'Números']);
    expect(summary.hasMore, isTrue);

    // Todos em 0: ordem só pelo nome.
    final zero = LobbySummary(decks, const {});
    expect(names(zero.topDecks), ['Animais', 'Cores', 'Frases', 'Kanji', 'Números']);

    // Empate com nomes acentuados: a ordem ignora acentos e maiúsculas.
    final accented = [deck('Último'), deck('Ábaco'), deck('bola'), deck('Éter'), deck('casa')];
    final tie = LobbySummary(accented, {for (final d in accented) d.id: 2});
    expect(names(tie.topDecks), ['Ábaco', 'bola', 'casa', 'Éter', 'Último']);
  });

  test('LOBBY-41 até cinco decks sem Ver todos', () {
    final five = [for (final n in ['E', 'D', 'C', 'B', 'A']) deck(n)];
    final summary = LobbySummary(five, const {});
    expect(names(summary.topDecks), ['A', 'B', 'C', 'D', 'E']);
    expect(summary.hasMore, isFalse);

    final one = LobbySummary([deck('Só')], const {});
    expect(names(one.topDecks), ['Só']);
    expect(one.hasMore, isFalse);

    final none = LobbySummary(const [], const {});
    expect(none.topDecks, isEmpty);
    expect(none.hasMore, isFalse);

    final six = LobbySummary([...five, deck('F')], const {});
    expect(six.topDecks, hasLength(5));
    expect(six.hasMore, isTrue);
  });

  test('LOBBY-48 linha de decks abaixo do total', () {
    final decks = [
      deck('Frases'), // 3
      deck('Animais'), // 0
      deck('Verbos'), // 8
      deck('Cores'), // 3
      deck('Kanji'), // 10
      deck('Números'), // 1
      deck('Zoo'), // 1, fora dos 5 de Meus decks
    ];
    final due = {
      decks[0].id: 3,
      decks[1].id: 0,
      decks[2].id: 8,
      decks[3].id: 3,
      decks[4].id: 10,
      decks[5].id: 1,
      decks[6].id: 1,
    };
    final summary = LobbySummary(decks, due);
    // Só decks com cartões para hoje, na ordem de Meus decks e depois os demais.
    expect(names(summary.todayLine), ['Kanji', 'Verbos', 'Cores', 'Frases', 'Números', 'Zoo']);
    expect(LobbySummary(decks, const {}).todayLine, isEmpty);
  });

  test('LOBBY-24 vários decks japoneses pedem a escolha', () {
    final ja1 = deck('Verbos');
    final en = deck('English', language: DeckLanguage.en);
    final ja2 = deck('Kanji');
    final pt = deck('Português', language: DeckLanguage.pt);
    expect(LobbySummary([ja1, en, ja2, pt], const {}).japaneseDecks.toSet(), {ja1, ja2});
  });

  test('LOBBY-25 sem deck japonês avisa e não abre a rodada', () {
    final en = deck('English', language: DeckLanguage.en);
    final pt = deck('Português', language: DeckLanguage.pt);
    expect(LobbySummary([en, pt], const {}).japaneseDecks, isEmpty);
    expect(LobbySummary(const [], const {}).japaneseDecks, isEmpty);
  });
}
