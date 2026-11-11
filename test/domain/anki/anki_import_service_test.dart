import 'dart:ui';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/anki/anki_collection.dart';
import 'package:diving_down/domain/anki/anki_import_service.dart';
import 'package:diving_down/domain/anki/apkg_reader.dart';
import 'package:diving_down/domain/daily_queue_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/l10n/rule_messages.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/apkg_fixture.dart';

const kana = AnkiNoteType(id: 1, name: 'Kana', fields: ['Kana', 'Romaji', 'Mnemonic', 'Audio'], isCloze: false);
const basic = AnkiNoteType(id: 2, name: 'Basic', fields: ['Front', 'Back'], isCloze: false);
const cloze = AnkiNoteType(id: 3, name: 'Cloze', fields: ['Text', 'Extra'], isCloze: true);

AnkiNote note(
  int id,
  AnkiNoteType type,
  List<String> fields, {
  int deckId = 10,
  String deckName = 'Deck',
  bool isCloze = false,
  List<AnkiReview> reviews = const [],
}) =>
    AnkiNote(
      id: id,
      noteTypeId: type.id,
      fields: fields,
      deckId: deckId,
      deckName: deckName,
      isCloze: isCloze || type.isCloze,
      reviews: reviews,
    );

Matcher throwsImportReason(ImportReason reason) => throwsA(isA<RuleError>()
    .having((e) => e.code, 'code', RuleCode.invalidImport)
    .having((e) => e.importReason, 'importReason', reason));

void main() {
  late AppDatabase db;
  late AnkiImportService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    service = AnkiImportService(db);
  });

  test('MAP-01 prévia traz campos e exemplo', () {
    final previews = service.preview(AnkiCollection(noteTypes: const [
      kana,
      basic,
      cloze,
    ], notes: [
      note(100, cloze, ['{{c1::x}}', '']),
      note(101, kana, ['{{c1::lacuna}}', 'x', '', ''], isCloze: true),
      note(102, kana, ['<b>あ</b>', 'a', '<u>A</u>&nbsp;ple<br>two', '[sound:a.mp3]']),
      note(103, kana, ['い', 'i', '', '']),
      note(104, basic, ['Front text', 'Back text']),
    ]));

    expect(previews.map((p) => (p.noteTypeId, p.name)), [(1, 'Kana'), (2, 'Basic')]);
    expect(previews[0].fields.map((f) => (f.name, f.example)), [
      ('Kana', 'あ'),
      ('Romaji', 'a'),
      ('Mnemonic', 'A ple\ntwo'),
      ('Audio', ''),
    ]);
    expect(previews[1].fields.map((f) => (f.name, f.example)), [
      ('Front', 'Front text'),
      ('Back', 'Back text'),
    ]);
  });

  test('MAP-02 prévia sugere 1º, 2º e 3º campos', () {
    final preview = service.preview(AnkiCollection(noteTypes: const [kana], notes: [
      note(100, kana, ['あ', 'a', 'm', 's']),
    ])).single;

    expect(preview.suggested.front, 0);
    expect(preview.suggested.back, 1);
    expect(preview.suggested.reading, 2);
  });

  test('MAP-02 tipo com 2 campos não sugere Leitura', () {
    final preview = service.preview(AnkiCollection(noteTypes: const [basic], notes: [
      note(100, basic, ['f', 'b']),
    ])).single;

    expect(preview.suggested.front, 0);
    expect(preview.suggested.back, 1);
    expect(preview.suggested.reading, isNull);
  });

  test('ANKI-06 prévia recusa arquivo sem cartões', () {
    const noNotes = AnkiCollection(noteTypes: [], notes: []);
    final onlyCloze = AnkiCollection(noteTypes: const [cloze], notes: [
      note(100, cloze, ['{{c1::x}}', '']),
    ]);
    final onlyEmpty = AnkiCollection(noteTypes: const [basic], notes: [
      note(100, basic, ['[sound:a.mp3]', '<img src="b.png">&nbsp;']),
    ]);

    for (final collection in [noNotes, onlyCloze, onlyEmpty]) {
      expect(
        () => service.preview(collection),
        throwsA(isA<RuleError>()
            .having((e) => e.importReason, 'importReason', ImportReason.apkgNoCards)
            .having((e) => e.reason, 'reason', 'nenhum cartão para importar')),
      );
    }
  });

  const kanaMapping = {1: AnkiFieldMapping(front: 0, back: 1, reading: 2)};
  const basicMapping = {2: AnkiFieldMapping(front: 0, back: 1)};

  /// Cartões em ordem de estudo, como a fila os ordena.
  Future<List<Card>> cardsInOrder() => (db.select(db.cards)
        ..orderBy([
          (c) => OrderingTerm(expression: c.createdAt),
          (c) => OrderingTerm(expression: c.id),
        ]))
      .get();

  Future<List<Deck>> decksById() =>
      (db.select(db.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();

  test('MAP-03 serviço usa os campos escolhidos', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [kana], notes: [
        note(100, kana, ['<b>あ</b>', 'a', 'mnemônico', 'áudio']),
      ]),
      {1: const AnkiFieldMapping(front: 1, back: 2, reading: 0)},
      DeckLanguage.ja,
    );

    final card = (await cardsInOrder()).single;
    expect(card.front, 'a');
    expect(card.back, 'mnemônico');
    expect(card.reading, 'あ');
  });

  test('MAP-04 serviço importa sem leitura', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [kana], notes: [
        note(100, kana, ['あ', 'a', 'não entra', '']),
      ]),
      {1: const AnkiFieldMapping(front: 0, back: 1)},
      DeckLanguage.ja,
    );

    final card = (await cardsInOrder()).single;
    expect(card.front, 'あ');
    expect(card.back, 'a');
    expect(card.reading, isNull);
  });

  test('MAP-04 leitura vazia depois da limpeza fica sem leitura', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [kana], notes: [
        note(100, kana, ['あ', 'a', '[sound:a.mp3]', '']),
      ]),
      kanaMapping,
      DeckLanguage.ja,
    );

    expect((await cardsInOrder()).single.reading, isNull);
  });

  test('CONT-05 ignora nota vazia', () async {
    final result = await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [
        note(100, basic, ['Entra', 'Sim']),
        note(101, basic, ['[sound:a.mp3]', 'Sem frente']),
        note(102, basic, ['Sem verso', '<img src="a.png">&nbsp;']),
        note(103, basic, ['Só um campo']),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    expect((await cardsInOrder()).map((c) => c.front), ['Entra']);
    expect(result.cards, 1);
    expect(result.ignored, 3);
  });

  test('CONT-06 ignora cloze', () async {
    final result = await service.importWith(
      AnkiCollection(noteTypes: const [basic, cloze], notes: [
        note(100, basic, ['Entra', 'Sim']),
        note(101, cloze, ['Tipo cloze', 'x']),
        note(102, basic, ['Um {{c1::buraco}}', 'x'], isCloze: true),
        note(103, cloze, ['Deck só de cloze', 'x'], deckId: 11, deckName: 'Só cloze'),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    expect((await cardsInOrder()).map((c) => c.front), ['Entra']);
    expect((await decksById()).map((d) => d.name), ['Deck']);
    expect(result.cards, 1);
    expect(result.decks, 1);
    expect(result.ignored, 3);
  });

  test('CONT-07 um cartão por nota', () async {
    const data = ApkgData(
      noteTypes: [ApkgNoteType(2, 'Basic', ['Front', 'Back'])],
      decks: [ApkgDeck(1, ['Reverso']), ApkgDeck(2, ['Normal'])],
      notes: [ApkgNote(100, 2, ['F', 'V'])],
      cards: [ApkgCard(200, 100, 1, ord: 1), ApkgCard(201, 100, 2, ord: 0)],
    );

    final result = await service.importWith(
      ApkgReader.read(buildApkg(data, ApkgFormat.latest)),
      basicMapping,
      DeckLanguage.en,
    );

    expect((await cardsInOrder()).map((c) => (c.front, c.back)), [('F', 'V')]);
    expect((await decksById()).map((d) => d.name), ['Normal']);
    expect(result.cards, 1);
    expect(result.ignored, 0);
  });

  const tofugu = ApkgData(
    noteTypes: [ApkgNoteType(2, 'Basic', ['Front', 'Back'])],
    decks: [
      ApkgDeck(1, ['Default']),
      ApkgDeck(10, ['Tofugu Hiragana Anki Deck']),
      ApkgDeck(11, ['Tofugu Hiragana Anki Deck', '1: Hiragana']),
      ApkgDeck(12, ['Tofugu Hiragana Anki Deck', '2: Dakuten']),
    ],
    notes: [
      ApkgNote(100, 2, ['あ', 'a']),
      ApkgNote(101, 2, ['い', 'i']),
      ApkgNote(102, 2, ['が', 'ga']),
    ],
    cards: [ApkgCard(200, 100, 11), ApkgCard(201, 101, 11), ApkgCard(202, 102, 12)],
  );
  const tofuguNames = ['Tofugu Hiragana Anki Deck - 1: Hiragana', 'Tofugu Hiragana Anki Deck - 2: Dakuten'];

  test('SUB-01 um deck por subdeck', () async {
    final result = await service.importWith(
      ApkgReader.read(buildApkg(tofugu, ApkgFormat.latest)),
      basicMapping,
      DeckLanguage.ja,
    );

    final decks = await decksById();
    expect(decks, hasLength(2));
    expect(decks.map((d) => d.language), [DeckLanguage.ja, DeckLanguage.ja]);
    expect(decks.map((d) => d.newCardsPerDay), [20, 20]);
    Future<List<String>> frontsOf(Deck deck) async =>
        (await (db.select(db.cards)..where((c) => c.deckId.equals(deck.id))).get()).map((c) => c.front).toList();
    expect(await frontsOf(decks[0]), ['あ', 'い']);
    expect(await frontsOf(decks[1]), ['が']);
    expect(result.decks, 2);
  });

  test('SUB-02 nome com caminho completo', () async {
    for (final format in ApkgFormat.values) {
      final other = AppDatabase(NativeDatabase.memory());
      addTearDown(other.close);

      await AnkiImportService(other).importWith(
        ApkgReader.read(buildApkg(tofugu, format)),
        basicMapping,
        DeckLanguage.ja,
      );

      final decks = await (other.select(other.decks)..orderBy([(d) => OrderingTerm(expression: d.id)])).get();
      expect(decks.map((d) => d.name), tofuguNames, reason: format.name);
    }
  });

  test('SUB-03 deck vazio não é criado', () async {
    await service.importWith(
      ApkgReader.read(buildApkg(tofugu, ApkgFormat.latest)),
      basicMapping,
      DeckLanguage.ja,
    );

    final names = (await decksById()).map((d) => d.name);
    expect(names, isNot(contains('Default')));
    expect(names, isNot(contains('Tofugu Hiragana Anki Deck')));
    expect(names, tofuguNames);
  });

  test('SUB-04 nome repetido vira cópia', () async {
    final collection = AnkiCollection(noteTypes: const [basic], notes: [
      note(100, basic, ['F', 'V'], deckName: 'Japonês'),
    ]);
    await DeckService(db).create('japonês', DeckLanguage.ja);

    await service.importWith(collection, basicMapping, DeckLanguage.ja);
    await service.importWith(collection, basicMapping, DeckLanguage.ja);

    expect((await decksById()).map((d) => d.name), ['japonês', 'Japonês (cópia)', 'Japonês (cópia 2)']);
  });

  test('SUB-05 mantém a ordem das notas', () async {
    // 22 notas no mesmo segundo, fora de ordem, e uma de um segundo antes.
    const second = 1600000000000;
    final sameSecond = [for (var i = 21; i >= 0; i--) note(second + i * 10, basic, ['n$i', 'v'])];
    final earlier = note(second - 1, basic, ['antes', 'v']);

    await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [...sameSecond, earlier]),
      basicMapping,
      DeckLanguage.en,
    );

    final expected = ['antes', for (var i = 0; i < 22; i++) 'n$i'];
    final cards = await cardsInOrder();
    expect(cards.map((c) => c.front), expected);
    expect(cards.first.createdAt, DateTime.fromMillisecondsSinceEpoch(second - 1000));
    expect(cards.last.createdAt, DateTime.fromMillisecondsSinceEpoch(second));

    // NEW-04: o limite de 20 novos pega os primeiros na ordem das notas.
    final deck = (await decksById()).single;
    final queue = await DailyQueueService(db).queueFor(deck.id);
    expect(queue.map((c) => c.front).toSet(), expected.take(20).toSet());
  });

  Future<List<Review>> reviewsInOrder() =>
      (db.select(db.reviews)..orderBy([(r) => OrderingTerm(expression: r.id)])).get();

  /// Milissegundos de um horário local, como em `revlog.id`.
  int at(int month, int day, [int hour = 12]) => DateTime(2026, month, day, hour).millisecondsSinceEpoch;

  test('HIS-01 converte respostas e data', () async {
    final times = [at(10, 1, 9), at(10, 2, 10), at(10, 3, 11), at(10, 4, 12)];
    await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [
        note(100, basic, ['F', 'V'], reviews: [
          AnkiReview(id: times[0], ease: 1, type: 0),
          AnkiReview(id: times[1], ease: 2, type: 1),
          AnkiReview(id: times[2], ease: 3, type: 2),
          AnkiReview(id: times[3], ease: 4, type: 1),
        ]),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    final card = (await cardsInOrder()).single;
    final reviews = await reviewsInOrder();
    expect(reviews.map((r) => r.grade), [Grade.again, Grade.hard, Grade.good, Grade.easy]);
    expect(reviews.map((r) => r.reviewedAt), [
      DateTime(2026, 10, 1, 9),
      DateTime(2026, 10, 2, 10),
      DateTime(2026, 10, 3, 11),
      DateTime(2026, 10, 4, 12),
    ]);
    expect(reviews.map((r) => r.cardId).toSet(), {card.id});
    expect(reviews.map((r) => r.isPractice), [false, false, false, false]);
  });

  test('HIS-02 deck filtrado vira treino', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [
        note(100, basic, ['F', 'V'], reviews: [
          AnkiReview(id: at(10, 1), ease: 3, type: 3),
          AnkiReview(id: at(10, 2), ease: 3, type: 1),
        ]),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    expect((await reviewsInOrder()).map((r) => r.isPractice), [true, false]);
  });

  test('HIS-03 ignora resposta 0', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [
        note(100, basic, ['F', 'V'], reviews: [
          AnkiReview(id: at(10, 1), ease: 0, type: 1),
          AnkiReview(id: at(10, 2), ease: 3, type: 1),
          AnkiReview(id: at(10, 3), ease: 0, type: 3),
        ]),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    final reviews = await reviewsInOrder();
    expect(reviews.map((r) => r.reviewedAt), [DateTime(2026, 10, 2, 12)]);
    expect(reviews.single.grade, Grade.good);
  });

  test('HIS-03 nota ignorada não grava revisões', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [basic, cloze], notes: [
        note(100, basic, ['F', 'V']),
        note(101, cloze, ['C', 'V'], reviews: [AnkiReview(id: at(10, 1), ease: 3, type: 1)]),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    expect(await reviewsInOrder(), isEmpty);
  });

  test('HIS-05 agenda sai das revisões importadas', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [
        note(100, basic, ['F', 'V'], reviews: [
          AnkiReview(id: at(10, 1), ease: 3, type: 0), // intervalo 2, vence em 3/10
          AnkiReview(id: at(10, 4), ease: 3, type: 1), // intervalo 5, vence em 9/10
          AnkiReview(id: at(10, 5), ease: 1, type: 3), // treino: não conta
        ]),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    final schedule = Scheduler.fromHistory(await reviewsInOrder());
    expect(schedule.isNew, isFalse);
    expect(schedule.state.interval, 5);
    expect(schedule.nextDate, DateTime(2026, 10, 9));

    final deck = (await decksById()).single;
    final dayBefore = DailyQueueService(db, now: () => DateTime(2026, 10, 8, 12));
    final dueDay = DailyQueueService(db, now: () => DateTime(2026, 10, 9, 12));
    expect(await dayBefore.queueFor(deck.id), isEmpty);
    expect((await dueDay.queueFor(deck.id)).map((c) => c.front), ['F']);
  });

  test('HIS-06 sem revisão é novo', () async {
    await service.importWith(
      AnkiCollection(noteTypes: const [basic], notes: [
        note(100, basic, ['Sem histórico', 'V']),
        note(101, basic, ['Só resposta 0', 'V'], reviews: [AnkiReview(id: at(10, 1), ease: 0, type: 1)]),
        note(102, basic, ['Só treino', 'V'], reviews: [AnkiReview(id: at(10, 2), ease: 3, type: 3)]),
      ]),
      basicMapping,
      DeckLanguage.en,
    );

    final reviews = await reviewsInOrder();
    for (final card in await cardsInOrder()) {
      expect(Scheduler.fromHistory(reviews.where((r) => r.cardId == card.id)).isNew, isTrue, reason: card.front);
    }
    final deck = (await decksById()).single;
    final queue = await DailyQueueService(db, now: () => DateTime(2026, 10, 3, 12)).queueFor(deck.id);
    expect(queue.map((c) => c.front).toSet(), {'Sem histórico', 'Só resposta 0', 'Só treino'});
  });

  Future<(int, int, int)> rowCounts() async => (
        (await db.select(db.decks).get()).length,
        (await db.select(db.cards).get()).length,
        (await db.select(db.reviews).get()).length,
      );

  test('MAP-05 serviço exige Frente e Verso', () async {
    final collection = AnkiCollection(noteTypes: const [kana, basic], notes: [
      note(100, kana, ['あ', 'a', '', '']),
      note(101, basic, ['F', 'V']),
    ]);
    const complete = AnkiFieldMapping(front: 0, back: 1);
    final missing = [
      {1: const AnkiFieldMapping(back: 1), 2: complete},
      {1: const AnkiFieldMapping(front: 0), 2: complete},
      {1: complete, 2: const AnkiFieldMapping(reading: 0)},
      {1: complete},
    ];
    final throwsMissing = throwsA(isA<RuleError>()
        .having((e) => e.code, 'code', RuleCode.ankiFieldsMissing)
        .having((e) => e.reason, 'reason', 'Escolha os campos de Frente e Verso.'));

    for (final mapping in missing) {
      await expectLater(service.importWith(collection, mapping, DeckLanguage.ja), throwsMissing);
    }
    expect(await rowCounts(), (0, 0, 0));
  });

  test('MAP-06 serviço exige idioma', () async {
    final collection = AnkiCollection(noteTypes: const [basic], notes: [note(100, basic, ['F', 'V'])]);

    await expectLater(
      service.importWith(collection, basicMapping, null),
      throwsA(isA<RuleError>().having((e) => e.code, 'code', RuleCode.deckLanguageMissing)),
    );
    expect(
      ruleMessage(lookupAppLocalizations(const Locale('pt')), const RuleError(RuleCode.deckLanguageMissing)),
      'Escolha o idioma do deck.',
    );
    expect(await rowCounts(), (0, 0, 0));
  });

  test('ANKI-06 serviço recusa importação sem cartões', () async {
    final collection = AnkiCollection(noteTypes: const [kana], notes: [
      note(100, kana, ['só o primeiro campo', '', '', '']),
    ]);

    await expectLater(
      service.importWith(collection, {1: const AnkiFieldMapping(front: 1, back: 2)}, DeckLanguage.ja),
      throwsImportReason(ImportReason.apkgNoCards),
    );
    expect(await rowCounts(), (0, 0, 0));
  });

  test('IMP-01 erro desfaz a importação', () async {
    final existing = await DeckService(db).create('Existente', DeckLanguage.ja);
    await db.into(db.cards).insert(CardsCompanion.insert(
          deckId: existing.id,
          front: 'f',
          back: 'b',
          createdAt: DateTime(2026, 10, 1),
        ));
    // A segunda revisão falha, com decks, cartões e uma revisão já gravados.
    await db.customStatement('''
      CREATE TRIGGER falha_no_meio BEFORE INSERT ON reviews
      WHEN (SELECT COUNT(*) FROM reviews) >= 1
      BEGIN SELECT RAISE(ABORT, 'falha no meio'); END
    ''');
    final collection = AnkiCollection(noteTypes: const [basic], notes: [
      note(100, basic, ['F1', 'V'], reviews: [AnkiReview(id: at(10, 1), ease: 3, type: 1)]),
      note(101, basic, ['F2', 'V'], deckId: 11, deckName: 'Outro', reviews: [AnkiReview(id: at(10, 2), ease: 3, type: 1)]),
    ]);

    await expectLater(service.importWith(collection, basicMapping, DeckLanguage.ja), throwsA(isA<Exception>()));

    expect(await rowCounts(), (1, 1, 0));
    expect((await decksById()).map((d) => d.name), ['Existente']);
  });

  test('IMP-03 serviço devolve as contagens', () async {
    final result = await service.importWith(
      AnkiCollection(noteTypes: const [basic, cloze], notes: [
        note(100, basic, ['A', 'V'], deckId: 10, deckName: 'Um'),
        note(101, basic, ['B', 'V'], deckId: 10, deckName: 'Um'),
        note(102, basic, ['C', 'V'], deckId: 11, deckName: 'Dois'),
        note(103, basic, ['[sound:x.mp3]', 'V'], deckId: 12, deckName: 'Vazio'),
        note(104, cloze, ['D', 'V'], deckId: 12, deckName: 'Vazio'),
      ]),
      basicMapping,
      DeckLanguage.pt,
    );

    expect(result.cards, 3);
    expect(result.decks, 2);
    expect(result.ignored, 2);
    expect(await rowCounts(), (2, 3, 0));
  });
}
