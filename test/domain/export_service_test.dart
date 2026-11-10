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
    await reviews.record(kanji.id, correct: false);
    clock = t2;
    await reviews.record(arigatou.id, correct: true);
    clock = t3;
    await reviews.record(dog.id, correct: true); // outro deck: não sai no arquivo

    final file = await ExportService(db).exportDeck(deck.id);

    expect(jsonDecode(file), {
      'versao_formato': 1,
      'deck': {'nome': 'Japonês N5', 'idioma': 'ja'},
      'cartoes': [
        {'frente': 'ありがとう', 'verso': 'obrigado', 'leitura': 'arigatou'},
        {'frente': '漢字', 'verso': 'kanji', 'leitura': null},
      ],
      'revisoes': [
        {'cartao': 1, 'acertou': false, 'data': t1.toUtc().toIso8601String()},
        {'cartao': 0, 'acertou': true, 'data': t2.toUtc().toIso8601String()},
      ],
    });
    expect(DateTime.parse(jsonDecode(file)['revisoes'][0]['data'] as String).isUtc, isTrue);
  });
}
