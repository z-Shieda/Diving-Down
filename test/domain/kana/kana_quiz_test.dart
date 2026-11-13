import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/catalog/catalog_service.dart';
import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/domain/kana/kana_quiz.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const rounds = 200;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  final answeredAt = DateTime(2026, 11, 13, 14, 5, 9);
  late Catalog catalog;
  late KanaChart hiragana;
  late KanaChart katakana;

  setUpAll(() async {
    catalog = Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));
    CatalogDeck deck(KanaScript s) => catalog.decks.singleWhere((d) => d.id == s.catalogId);
    hiragana = KanaChart.build(KanaScript.hiragana, deck(KanaScript.hiragana));
    katakana = KanaChart.build(KanaScript.katakana, deck(KanaScript.katakana));
  });

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Set<String> allRows(KanaChart c) => {for (final r in c.rows) r.id};

  /// [rounds] rodadas com semente fixa.
  List<List<KanaQuestion>> play(KanaChart chart, Set<String> rows) {
    final random = Random(8);
    return [for (var i = 0; i < rounds; i++) KanaQuiz.build(chart, rows, random)];
  }

  /// O par (kana, romaji) que a pergunta pede, conferido contra o quadro.
  void expectCorrect(KanaQuestion q) {
    final pairs = q.item.sign == null
        ? [(q.item.kana, q.item.romaji)]
        : [for (final w in q.item.words) (w.kana, w.romaji)];
    final correct = q.options[q.correctIndex];
    final toRomaji = q.direction == KanaQuizDirection.kanaToRomaji;
    expect(pairs.contains(toRomaji ? (q.prompt, correct) : (correct, q.prompt)), isTrue,
        reason: '${q.item.kana}: ${q.prompt} -> $correct');
  }

  test('QUIZ-03 rodada de 10 das linhas marcadas', () {
    for (final round in play(hiragana, {'あ', 'か'})) {
      expect(round, hasLength(10));
      expect(round.map((q) => q.item.kana).toSet(), {'あ', 'い', 'う', 'え', 'お', 'か', 'き', 'く', 'け', 'こ'});
    }
    for (final round in play(katakana, allRows(katakana))) {
      expect(round, hasLength(10));
      expect(round.map((q) => q.item.kana).toSet(), hasLength(10));
      round.forEach(expectCorrect);
    }
  });

  test('QUIZ-03 só あ行 marcada repete os cinco kana até 10 perguntas', () {
    for (final round in play(hiragana, {'あ'})) {
      expect(round, hasLength(10));
      final times = <String, int>{};
      for (final q in round) {
        times[q.item.kana] = (times[q.item.kana] ?? 0) + 1;
      }
      expect(times, {'あ': 2, 'い': 2, 'う': 2, 'え': 2, 'お': 2});
    }
  });

  test('QUIZ-04 dois sentidos de pergunta', () {
    final questions = [for (final r in play(hiragana, allRows(hiragana))) ...r];
    final romaji = {for (final i in hiragana.items) if (i.sign == null) i.romaji};
    final kana = {for (final i in hiragana.items) if (i.sign == null) i.kana};
    var toRomaji = 0, toKana = 0;
    for (final q in questions.where((q) => q.item.sign == null)) {
      expectCorrect(q);
      if (q.direction == KanaQuizDirection.kanaToRomaji) {
        toRomaji++;
        expect(q.prompt, q.item.kana);
        expect(romaji.containsAll(q.options), isTrue, reason: '${q.options}');
      } else {
        toKana++;
        expect(q.prompt, q.item.romaji);
        expect(kana.containsAll(q.options), isTrue, reason: '${q.options}');
      }
    }
    expect(toRomaji, greaterThan(questions.length * 0.4));
    expect(toKana, greaterThan(questions.length * 0.4));
  });

  test('QUIZ-05 quatro alternativas distintas', () {
    for (final chart in [hiragana, katakana]) {
      final romajiOf = {for (final i in chart.items) if (i.sign == null) i.kana: i.romaji};
      final kanaSet = romajiOf.keys.toSet();
      final romajiSet = romajiOf.values.toSet();
      for (final q in [for (final r in play(chart, allRows(chart))) ...r].where((q) => q.item.sign == null)) {
        expect(q.options, hasLength(4));
        expect(q.options.toSet(), hasLength(4), reason: '${q.options}');
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expectCorrect(q);
        if (q.direction == KanaQuizDirection.kanaToRomaji) {
          expect(romajiSet.containsAll(q.options), isTrue, reason: '${chart.script}: ${q.options}');
        } else {
          expect(kanaSet.containsAll(q.options), isTrue, reason: '${chart.script}: ${q.options}');
          expect(q.options.map((k) => romajiOf[k]).toSet(), hasLength(4), reason: '${q.options}');
        }
      }
    }
  });

  test('QUIZ-05 ヂ e ディ (os dois "di") nunca aparecem juntos', () {
    final random = Random(3);
    for (var i = 0; i < rounds; i++) {
      for (final q in KanaQuiz.build(katakana, {'ダ', KanaChart.extraRowId}, random)) {
        expect(q.options.where((o) => o == 'ヂ' || o == 'ディ'), hasLength(lessThan(2)), reason: '${q.options}');
        expect(q.options.where((o) => o == 'ヅ' || o == 'ドゥ'), hasLength(lessThan(2)), reason: '${q.options}');
        expect(q.options.toSet(), hasLength(4));
        expectCorrect(q);
      }
    }
  });

  test('QUIZ-06 sinal pergunta por palavra', () {
    const hiraWords = {'きって': 'kitte', 'がっこう': 'gakkou', 'ざっし': 'zasshi', 'いっぱい': 'ippai'};
    for (final q in [for (final r in play(hiragana, {KanaChart.extraRowId})) ...r]) {
      expect(q.item.kana, 'っ');
      expect(q.options.toSet(), hasLength(4));
      final toRomaji = q.direction == KanaQuizDirection.kanaToRomaji;
      expect(toRomaji ? hiraWords.keys : hiraWords.values, contains(q.prompt));
      expect((toRomaji ? hiraWords.values : hiraWords.keys).toSet(), q.options.toSet());
      expectCorrect(q);
    }

    const kataWords = {
      'ベッド': 'beddo', 'カップ': 'kappu', 'ネット': 'netto', 'ロボット': 'robotto', //
      'コーヒー': 'koohii', 'ケーキ': 'keeki', 'ルール': 'ruuru', 'スーパー': 'suupaa',
    };
    var signs = 0;
    for (final q in [for (final r in play(katakana, {KanaChart.extraRowId})) ...r]) {
      expect(q.options.toSet(), hasLength(4));
      expectCorrect(q);
      if (q.item.sign == null) continue;
      signs++;
      final toRomaji = q.direction == KanaQuizDirection.kanaToRomaji;
      final words = {for (final w in q.item.words) toRomaji ? w.kana : w.romaji};
      expect(words, contains(q.prompt));
      expect((toRomaji ? kataWords.values : kataWords.keys).toSet().containsAll(q.options), isTrue,
          reason: '${q.options}');
    }
    expect(signs, greaterThan(0));
  });

  test('domínio: QUIZ-02 sem linha marcada a rodada é recusada', () {
    expect(
      () => KanaQuiz.build(hiragana, const {}, Random(1)),
      throwsA(isA<RuleError>().having((e) => e.code, 'code', RuleCode.kanaQuizNoRows)),
    );
  });

  test('domínio: QUIZ-07 a resposta grava kana, acerto e hora', () async {
    final service = KanaQuizService(db, now: () => answeredAt);
    await service.record('ティ', true);
    await service.record('っ', false);

    final rows = await db.select(db.kanaQuizAttempts).get();
    expect(rows.map((a) => (a.kana, a.correct, a.answeredAt)), [
      ('ティ', true, answeredAt),
      ('っ', false, answeredAt),
    ]);
  });

  test('QUIZ-10 quiz não cria revisões', () async {
    final deck = await CatalogService(db).add(catalog.decks.singleWhere((d) => d.id == 'hiragana'), 'Hiragana');
    final card = await (db.select(db.cards)..where((c) => c.deckId.equals(deck.id) & c.front.equals('あ')))
        .getSingle();
    await db.into(db.reviews).insert(
        ReviewsCompanion.insert(cardId: card.id, grade: Grade.good, reviewedAt: DateTime(2026, 11, 12, 9)));
    final before = await db.select(db.reviews).get();
    final cardsBefore = await db.select(db.cards).get();

    final service = KanaQuizService(db, now: () => answeredAt);
    await service.record('あ', true);
    await service.record('あ', false);
    await service.record('い', true);

    expect(await db.select(db.reviews).get(), before);
    expect(await db.select(db.cards).get(), cardsBefore);
    expect(await db.select(db.kanaQuizAttempts).get(), hasLength(3));
  });
}
