import 'dart:convert';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  test('EXP-01 exporta versão, deck, cartões e revisões', () async {
    final decks = DeckService(db);
    final cards = CardService(db);
    final deck = await decks.create('Japonês N5', DeckLanguage.ja);
    final other = await decks.create('Inglês', DeckLanguage.en);
    final arigatou = await cards.add(deck.id, 'ありがとう', 'obrigado', 'arigatou');
    final kanji = await cards.add(deck.id, '漢字', 'kanji', null);
    final dog = await cards.add(other.id, 'dog', 'cachorro', null);

    final t1 = DateTime(2026, 11, 9, 17, 30, 5);
    final t2 = DateTime(2026, 11, 9, 17, 31, 10);
    final t3 = DateTime(2026, 11, 9, 17, 32);
    var clock = t1;
    final reviews = ReviewService(db, now: () => clock);
    await reviews.record(kanji.id, Grade.again);
    clock = t2;
    await reviews.record(arigatou.id, Grade.good);
    clock = t3;
    await reviews.record(dog.id, Grade.good); // outro deck: não sai no arquivo

    final file = await ExportService(db).exportDeck(deck.id);

    expect(jsonDecode(file), {
      'versao_formato': 2,
      'deck': {'nome': 'Japonês N5', 'idioma': 'ja', 'limite_novos': 20},
      'cartoes': [
        {'frente': 'ありがとう', 'verso': 'obrigado', 'leitura': 'arigatou'},
        {'frente': '漢字', 'verso': 'kanji', 'leitura': null},
      ],
      'revisoes': [
        {'cartao': 1, 'resposta': 'errei', 'treino': false, 'data': t1.toUtc().toIso8601String()},
        {'cartao': 0, 'resposta': 'bom', 'treino': false, 'data': t2.toUtc().toIso8601String()},
      ],
    });
    expect(DateTime.parse(jsonDecode(file)['revisoes'][0]['data'] as String).isUtc, isTrue);
  });

  test('EXP-06 exporta versão 2', () async {
    final decks = DeckService(db);
    final deck = await decks.create('Japonês N5', DeckLanguage.ja);
    await decks.setNewCardsPerDay(deck.id, '7');
    final card = await CardService(db).add(deck.id, '漢字', 'kanji', null);

    final times = [for (var m = 0; m < 5; m++) DateTime(2026, 11, 9, 17, m)];
    var clock = times[0];
    final reviews = ReviewService(db, now: () => clock);
    await reviews.record(card.id, Grade.again);
    clock = times[1];
    await reviews.record(card.id, Grade.hard);
    clock = times[2];
    await reviews.record(card.id, Grade.good);
    clock = times[3];
    await reviews.record(card.id, Grade.easy);
    clock = times[4];
    await reviews.record(card.id, Grade.good, practice: true);

    final file = await ExportService(db).exportDeck(deck.id);

    String at(int i) => times[i].toUtc().toIso8601String();
    expect(jsonDecode(file), {
      'versao_formato': 2,
      'deck': {'nome': 'Japonês N5', 'idioma': 'ja', 'limite_novos': 7},
      'cartoes': [
        {'frente': '漢字', 'verso': 'kanji', 'leitura': null},
      ],
      'revisoes': [
        {'cartao': 0, 'resposta': 'errei', 'treino': false, 'data': at(0)},
        {'cartao': 0, 'resposta': 'dificil', 'treino': false, 'data': at(1)},
        {'cartao': 0, 'resposta': 'bom', 'treino': false, 'data': at(2)},
        {'cartao': 0, 'resposta': 'facil', 'treino': false, 'data': at(3)},
        {'cartao': 0, 'resposta': 'bom', 'treino': true, 'data': at(4)},
      ],
    });
  });
}
