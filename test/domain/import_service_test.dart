import 'dart:convert';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/domain/import_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

AppDatabase openDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

/// Arquivo no formato versão 1 do design.md.
Map<String, Object?> validFile({String name = 'Japonês N5'}) => {
      'versao_formato': 1,
      'deck': {'nome': name, 'idioma': 'ja'},
      'cartoes': [
        {'frente': 'ありがとう', 'verso': 'obrigado', 'leitura': 'arigatou'},
        {'frente': '漢字', 'verso': 'kanji', 'leitura': null},
      ],
      'revisoes': [
        {'cartao': 0, 'acertou': true, 'data': '2026-11-09T17:30:05.000Z'},
      ],
    };

/// Arquivo no formato versão 2 do design.md.
Map<String, Object?> validFile2({
  Object? limit = 20,
  Map<String, Object?> review = const {'resposta': 'bom', 'treino': false},
}) =>
    {
      'versao_formato': 2,
      'deck': {'nome': 'Coreano', 'idioma': 'ja', 'limite_novos': limit},
      'cartoes': [
        {'frente': '水', 'verso': 'água', 'leitura': null},
      ],
      'revisoes': [
        {'cartao': 0, 'data': '2026-11-09T17:30:05.000Z', ...review},
      ],
    };

/// Revisões de um deck em ordem de gravação, por cartão.
Future<List<List<Review>>> reviewsByCard(AppDatabase db, int deckId) async {
  final cards = await CardService(db).listByDeck(deckId);
  return [
    for (final card in cards)
      await (db.select(db.reviews)
            ..where((r) => r.cardId.equals(card.id))
            ..orderBy([(r) => OrderingTerm(expression: r.id)]))
          .get(),
  ];
}

Matcher throwsImportReason(ImportReason reason) => throwsA(isA<RuleError>()
    .having((e) => e.code, 'code', RuleCode.invalidImport)
    .having((e) => e.importReason, 'importReason', reason));

Future<(int, int, int)> rowCounts(AppDatabase db) async => (
      (await db.select(db.decks).get()).length,
      (await db.select(db.cards).get()).length,
      (await db.select(db.reviews).get()).length,
    );

Future<List<Deck>> decksById(AppDatabase db) =>
    (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();

/// Banco com um deck "Japonês N5" de 2 cartões e 1 revisão.
Future<Deck> seedOriginal(AppDatabase db) async {
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  final cards = CardService(db);
  final c = await cards.add(deck.id, '水', 'água', 'mizu');
  await cards.add(deck.id, '火', 'fogo', 'hi');
  await ReviewService(db, now: () => DateTime(2026, 11, 8, 10)).record(c.id, Grade.again);
  return deck;
}

Matcher throwsInvalidImport() => throwsA(isA<RuleError>()
    .having((e) => e.code, 'code', RuleCode.invalidImport)
    .having((e) => e.reason, 'reason', isA<String>().having((r) => r.trim(), 'trim', isNotEmpty)));

void main() {
  // EXP-02 abre dois bancos em memória independentes (aparelho de origem e de destino).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('EXP-02 importar recria o deck exportado', () async {
    final source = openDb();
    final deck = await DeckService(source).create('Japonês N5', DeckLanguage.ja);
    final cards = CardService(source);
    final arigatou = await cards.add(deck.id, 'ありがとう', 'obrigado', 'arigatou');
    final kanji = await cards.add(deck.id, '漢字', 'kanji', null);
    final t1 = DateTime(2026, 11, 9, 17, 30, 5);
    final t2 = DateTime(2026, 11, 9, 17, 31, 10);
    var clock = t1;
    final reviews = ReviewService(source, now: () => clock);
    await reviews.record(kanji.id, Grade.again);
    clock = t2;
    await reviews.record(arigatou.id, Grade.good);
    final file = await ExportService(source).exportDeck(deck.id);

    final target = openDb();
    final imported = await ImportService(target).importDeck(file);

    final targetDecks = await target.select(target.decks).get();
    expect(targetDecks.map((d) => (d.id, d.name, d.language)),
        [(imported.id, 'Japonês N5', DeckLanguage.ja)]);
    final importedCards = await CardService(target).listByDeck(imported.id);
    expect(importedCards.map((c) => (c.front, c.back, c.reading)), [
      ('ありがとう', 'obrigado', 'arigatou'),
      ('漢字', 'kanji', null),
    ]);
    final importedReviews = await (target.select(target.reviews)
          ..orderBy([(r) => OrderingTerm(expression: r.id)]))
        .get();
    final frontById = {for (final c in importedCards) c.id: c.front};
    expect(importedReviews.map((r) => (frontById[r.cardId], r.grade)),
        [('漢字', Grade.again), ('ありがとう', Grade.good)]);
    expect(importedReviews[0].reviewedAt.isAtSameMomentAs(t1), isTrue);
    expect(importedReviews[1].reviewedAt.isAtSameMomentAs(t2), isTrue);
    // Exportar de novo dá o mesmo arquivo.
    expect(jsonDecode(await ExportService(target).exportDeck(imported.id)), jsonDecode(file));
  });

  test('EXP-03 arquivo inválido não altera dados', () async {
    final db = openDb();
    await seedOriginal(db);
    final before = await rowCounts(db);
    expect(before, (1, 2, 1));

    final cases = <String, String>{
      'não-JSON': 'isto não é json {',
      'versão 3': jsonEncode(validFile()..['versao_formato'] = 3),
      'sem nome': jsonEncode(validFile()..['deck'] = {'idioma': 'ja'}),
      'idioma "fr"': jsonEncode(validFile()..['deck'] = {'nome': 'Francês', 'idioma': 'fr'}),
      'cartão sem verso': jsonEncode(validFile()
        ..['cartoes'] = [
          {'frente': 'ありがとう', 'verso': 'obrigado', 'leitura': null},
          {'frente': '漢字', 'leitura': null},
        ]),
    };
    for (final MapEntry(key: label, value: file) in cases.entries) {
      await expectLater(ImportService(db).importDeck(file), throwsInvalidImport(),
          reason: label);
      expect(await rowCounts(db), before, reason: label);
    }
    expect((await decksById(db)).single.name, 'Japonês N5');
  });

  test('EXP-03 recusa os demais arquivos fora do formato', () async {
    final db = openDb();
    await seedOriginal(db);
    final before = await rowCounts(db);

    final cases = <String, String>{
      'raiz não é objeto': jsonEncode([validFile()]),
      'sem versão': jsonEncode(validFile()..remove('versao_formato')),
      'nome só com espaços': jsonEncode(validFile(name: '   ')),
      'cartão com verso só de espaços': jsonEncode(validFile()
        ..['cartoes'] = [
          {'frente': 'ありがとう', 'verso': '  ', 'leitura': null},
        ]),
      'cartão sem frente': jsonEncode(validFile()
        ..['cartoes'] = [
          {'verso': 'obrigado', 'leitura': null},
        ]),
      'leitura não é texto': jsonEncode(validFile()
        ..['cartoes'] = [
          {'frente': 'ありがとう', 'verso': 'obrigado', 'leitura': 3},
        ]),
      'revisão aponta para cartão inexistente': jsonEncode(validFile()
        ..['revisoes'] = [
          {'cartao': 2, 'acertou': true, 'data': '2026-11-09T17:30:05.000Z'},
        ]),
      'acertou não é booleano': jsonEncode(validFile()
        ..['revisoes'] = [
          {'cartao': 0, 'acertou': 'sim', 'data': '2026-11-09T17:30:05.000Z'},
        ]),
      'data não é ISO 8601': jsonEncode(validFile()
        ..['revisoes'] = [
          {'cartao': 0, 'acertou': true, 'data': 'ontem'},
        ]),
    };
    for (final MapEntry(key: label, value: file) in cases.entries) {
      await expectLater(ImportService(db).importDeck(file), throwsInvalidImport(),
          reason: label);
      expect(await rowCounts(db), before, reason: label);
    }
  });

  test('EXP-04 importa com sufixo cópia', () async {
    final db = openDb();
    final original = await seedOriginal(db);

    final copy = await ImportService(db).importDeck(jsonEncode(validFile()));
    final shouting = await ImportService(db).importDeck(jsonEncode(validFile(name: ' JAPONÊS n5 ')));

    expect((await decksById(db)).map((d) => (d.id, d.name)), [
      (original.id, 'Japonês N5'),
      (copy.id, 'Japonês N5 (cópia)'),
      (shouting.id, 'JAPONÊS n5 (cópia 2)'),
    ]);
    // O deck original não muda.
    final cards = CardService(db);
    final originalCards = await cards.listByDeck(original.id);
    expect(originalCards.map((c) => (c.front, c.back, c.reading)),
        [('水', 'água', 'mizu'), ('火', 'fogo', 'hi')]);
    final originalReviews = await (db.select(db.reviews)
          ..where((r) => r.cardId.isIn(originalCards.map((c) => c.id))))
        .get();
    expect(originalReviews.map((r) => (r.cardId, r.grade)), [(originalCards[0].id, Grade.again)]);
    // A cópia tem o conteúdo do arquivo.
    expect((await cards.listByDeck(copy.id)).map((c) => (c.front, c.back, c.reading)),
        [('ありがとう', 'obrigado', 'arigatou'), ('漢字', 'kanji', null)]);
  });

  test('EXP-05 numera cópias repetidas', () async {
    final db = openDb();
    await seedOriginal(db);
    final file = jsonEncode(validFile());

    await ImportService(db).importDeck(file);
    await ImportService(db).importDeck(file);
    await ImportService(db).importDeck(file);

    expect((await decksById(db)).map((d) => d.name), [
      'Japonês N5',
      'Japonês N5 (cópia)',
      'Japonês N5 (cópia 2)',
      'Japonês N5 (cópia 3)',
    ]);
  });

  test('EXP-07 importa versão 2', () async {
    final source = openDb();
    final decks = DeckService(source);
    final deck = await decks.create('Japonês N5', DeckLanguage.ja);
    await decks.setNewCardsPerDay(deck.id, '7');
    final cards = CardService(source);
    final a = await cards.add(deck.id, '水', 'água', 'mizu');
    final b = await cards.add(deck.id, '火', 'fogo', 'hi');
    await cards.add(deck.id, '木', 'árvore', 'ki'); // sem revisões: continua novo
    var clock = DateTime(2026, 11, 1, 10);
    final reviews = ReviewService(source, now: () => clock);
    await reviews.record(a.id, Grade.good); // intervalo 2: vence em 3/11
    clock = DateTime(2026, 11, 2, 10);
    await reviews.record(b.id, Grade.again); // vence em 3/11
    clock = DateTime(2026, 11, 3, 10);
    await reviews.record(a.id, Grade.easy); // intervalo 7: vence em 10/11
    clock = DateTime(2026, 11, 5, 10);
    await reviews.record(a.id, Grade.hard, practice: true); // treino: não muda a data
    final file = await ExportService(source).exportDeck(deck.id);

    final target = openDb();
    final imported = await ImportService(target).importDeck(file);

    expect(imported.newCardsPerDay, 7);
    final original = await reviewsByCard(source, deck.id);
    final copied = await reviewsByCard(target, imported.id);
    expect(copied.map((c) => c.map((r) => (r.grade, r.isPractice, r.reviewedAt))),
        original.map((c) => c.map((r) => (r.grade, r.isPractice, r.reviewedAt))));
    expect(copied.map((c) => c.length), [3, 1, 0]);

    final dates = copied.map((c) => Scheduler.fromHistory(c).nextDate).toList();
    expect(dates, [DateTime(2026, 11, 10), DateTime(2026, 11, 3), null]);
    expect(dates, original.map((c) => Scheduler.fromHistory(c).nextDate));
  });

  test('EXP-08 importa versão 1', () async {
    const file = r'''
{
  "versao_formato": 1,
  "deck": { "nome": "Japonês N5", "idioma": "ja" },
  "cartoes": [
    { "frente": "ありがとう", "verso": "obrigado", "leitura": "arigatou" },
    { "frente": "漢字", "verso": "kanji", "leitura": null }
  ],
  "revisoes": [
    { "cartao": 1, "acertou": false, "data": "2026-11-09T17:30:05.000Z" },
    { "cartao": 0, "acertou": true, "data": "2026-11-09T17:31:10.000Z" }
  ]
}
''';
    final db = openDb();

    final imported = await ImportService(db).importDeck(file);

    expect(imported.name, 'Japonês N5');
    expect(imported.newCardsPerDay, 20);
    final byCard = await reviewsByCard(db, imported.id);
    expect(byCard[0].map((r) => (r.grade, r.isPractice)), [(Grade.good, false)]);
    expect(byCard[1].map((r) => (r.grade, r.isPractice)), [(Grade.again, false)]);
    expect(byCard[0].single.reviewedAt.isAtSameMomentAs(DateTime.utc(2026, 11, 9, 17, 31, 10)), isTrue);
    expect(byCard[1].single.reviewedAt.isAtSameMomentAs(DateTime.utc(2026, 11, 9, 17, 30, 5)), isTrue);
  });

  test('EXP-09 recusa versão desconhecida', () async {
    final db = openDb();
    await seedOriginal(db);
    final before = await rowCounts(db);

    for (final version in <Object?>[3, 0, '2', null]) {
      final file = jsonEncode(validFile2()..['versao_formato'] = version);
      await expectLater(ImportService(db).importDeck(file),
          throwsImportReason(ImportReason.unknownVersion),
          reason: '$version');
      expect(await rowCounts(db), before, reason: '$version');
    }
  });

  test('EXP-10 recusa resposta desconhecida', () async {
    final db = openDb();
    await seedOriginal(db);
    final before = await rowCounts(db);

    final cases = <Map<String, Object?>>[
      {'resposta': 'talvez', 'treino': false},
      {'resposta': 'again', 'treino': false},
      {'resposta': 1, 'treino': false},
      {'treino': false},
      {'acertou': true, 'treino': false},
    ];
    for (final review in cases) {
      final file = jsonEncode(validFile2(review: review));
      await expectLater(ImportService(db).importDeck(file),
          throwsImportReason(ImportReason.reviewAnswerUnknown),
          reason: '$review');
      expect(await rowCounts(db), before, reason: '$review');
    }
  });

  test('EXP-10 recusa treino não booleano e limite fora de 0 a 999', () async {
    final db = openDb();
    await seedOriginal(db);
    final before = await rowCounts(db);

    for (final practice in <Object?>['sim', 1, null]) {
      final file = jsonEncode(validFile2(review: {'resposta': 'bom', 'treino': practice}));
      await expectLater(ImportService(db).importDeck(file),
          throwsImportReason(ImportReason.reviewPracticeInvalid),
          reason: 'treino $practice');
      expect(await rowCounts(db), before, reason: 'treino $practice');
    }
    final noPractice = jsonEncode(validFile2(review: {'resposta': 'bom'}));
    await expectLater(ImportService(db).importDeck(noPractice),
        throwsImportReason(ImportReason.reviewPracticeInvalid));

    for (final limit in <Object?>[-1, 1000, '20', 2.5, null]) {
      final file = jsonEncode(validFile2(limit: limit));
      await expectLater(ImportService(db).importDeck(file),
          throwsImportReason(ImportReason.invalidNewCardsLimit),
          reason: 'limite $limit');
      expect(await rowCounts(db), before, reason: 'limite $limit');
    }

    for (final limit in [0, 999]) {
      final deck = await ImportService(db).importDeck(jsonEncode(validFile2(limit: limit)));
      expect(deck.newCardsPerDay, limit);
    }
  });
}