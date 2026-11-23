import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:diving_down/domain/stats/stats_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  var deckCount = 0;

  final now = DateTime(2026, 11, 23, 15);
  final today = DateTime(2026, 11, 23);
  DateTime day(int offset, [int hour = 12]) => DateTime(today.year, today.month, today.day + offset, hour);
  StatsService service() => StatsService(db, now: () => now);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<int> addDeck() => db.into(db.decks).insert(DecksCompanion.insert(
        name: 'Deck ${++deckCount}',
        language: DeckLanguage.ja,
        createdAt: DateTime(2026, 9, 1),
      ));

  Future<int> addCard(int deckId) => db.into(db.cards).insert(CardsCompanion.insert(
        deckId: deckId,
        front: 'frente',
        back: 'verso',
        createdAt: DateTime(2026, 9, 1),
      ));

  Future<void> answer(int cardId, DateTime at, Grade grade, {bool practice = false}) =>
      ReviewService(db, now: () => at).record(cardId, grade, practice: practice);

  group('últimos 30 dias', () {
    test('T04 trinta dias de hoje-29 a hoje, agenda e treino somados', () async {
      final card = await addCard(await addDeck());
      await answer(card, day(0, 8), Grade.good);
      await answer(card, day(0, 9), Grade.hard, practice: true);
      await answer(card, day(0, 10), Grade.again, practice: true);
      await answer(card, day(-29, 0), Grade.easy); // primeiro dia, 00:00
      await answer(card, day(-30, 23), Grade.good); // fora: hoje-30 às 23:00
      await answer(card, day(1, 0), Grade.good); // fora: amanhã

      final days = await service().last30Days();
      expect(days, hasLength(30));
      expect(days.first.day, day(-29, 0));
      expect(days.last.day, day(0, 0));
      for (var i = 0; i < 30; i++) {
        expect(days[i].day, day(i - 29, 0));
      }

      // Hoje: 3 respostas (agenda + 2 treinos); "De novo" não conta como acerto.
      expect((days.last.total, days.last.correct, days.last.percent), (3, 2, 67));
      expect((days.first.total, days.first.correct, days.first.percent), (1, 1, 100));
      expect(days.map((d) => d.total).reduce((a, b) => a + b), 4);
    });

    test('T04 dia sem respostas tem total 0 e porcentagem nula', () async {
      final card = await addCard(await addDeck());
      await answer(card, day(-3), Grade.good);

      final days = await service().last30Days();
      final empty = days[29 - 2]; // hoje-2
      expect((empty.day, empty.total, empty.correct, empty.percent), (day(-2, 0), 0, 0, null));
      expect(days.where((d) => d.percent == null), hasLength(29));

      // Sem nenhuma resposta: 30 dias vazios e total sem porcentagem.
      await db.delete(db.reviews).go();
      final none = await service().last30Days();
      expect(none, hasLength(30));
      expect(none.every((d) => d.total == 0 && d.percent == null), isTrue);
      final sum = Answers.sum(none);
      expect((sum.total, sum.correct, sum.percent), (0, 0, null));
    });

    test('T04 total e acerto dos 30 dias com porcentagem inteira arredondada', () async {
      final card = await addCard(await addDeck());
      // 2 de 3 = 66,67% → 67.
      await answer(card, day(-10), Grade.good);
      await answer(card, day(-5), Grade.again);
      await answer(card, day(0), Grade.easy, practice: true);
      var sum = Answers.sum(await service().last30Days());
      expect((sum.total, sum.correct, sum.percent), (3, 2, 67));

      // 1 de 8 = 12,5% → 13; 7 "De novo" somam ao total mas não ao acerto.
      await db.delete(db.reviews).go();
      await answer(card, day(-1), Grade.hard);
      for (var i = 0; i < 7; i++) {
        await answer(card, day(-2, i), Grade.again);
      }
      sum = Answers.sum(await service().last30Days());
      expect((sum.total, sum.correct, sum.percent), (8, 1, 13));

      // Acerto de um dia também arredonda: hoje-1 com 1 de 3 = 33,33% → 33.
      await answer(card, day(-1, 1), Grade.again);
      await answer(card, day(-1, 2), Grade.again);
      final days = await service().last30Days();
      expect((days[28].total, days[28].correct, days[28].percent), (3, 1, 33));
    });

    test('T04 com deck escolhido conta só as respostas desse deck', () async {
      final deckA = await addDeck();
      final deckB = await addDeck();
      final a = await addCard(deckA);
      final b = await addCard(deckB);
      await answer(a, day(0), Grade.good);
      await answer(a, day(-1), Grade.again, practice: true);
      await answer(b, day(0), Grade.again);
      await answer(b, day(0, 13), Grade.again);

      final all = await service().last30Days();
      final onlyA = await service().last30Days(deckId: deckA);
      final onlyB = await service().last30Days(deckId: deckB);
      expect((all.last.total, all.last.correct), (3, 1));
      expect((onlyA.last.total, onlyA.last.correct, onlyA.last.percent), (1, 1, 100));
      expect((onlyA[28].total, onlyA[28].correct, onlyA[28].percent), (1, 0, 0));
      expect((onlyB.last.total, onlyB.last.correct, onlyB.last.percent), (2, 0, 0));
      expect(onlyB[28].total, 0);
      expect(onlyA, hasLength(30));
    });
  });

  /// Responde [grades] em dias seguidos, um por dia, terminando ontem.
  Future<void> answerDays(int card, List<Grade> grades) async {
    for (var i = 0; i < grades.length; i++) {
      await answer(card, day(i - grades.length), grades[i]);
    }
  }

  Future<int> intervalOf(int card) async =>
      Scheduler.fromHistory(await (db.select(db.reviews)..where((r) => r.cardId.equals(card))).get()).state.interval;

  (int, int, int) triple(CardStates s) => (s.fresh, s.learning, s.mature);

  group('estado dos cartões', () {
    test('STAT-07 novos aprendendo e maduros com corte em 21', () async {
      final deck = await addDeck();
      await addCard(deck); // nunca revisado: novo
      final practiced = await addCard(deck); // só treino: ainda novo
      final learning20 = await addCard(deck);
      final mature21 = await addCard(deck);
      final learning1 = await addCard(deck);

      await answer(practiced, day(-2), Grade.easy, practice: true);
      await answer(practiced, day(-1), Grade.easy, practice: true);
      await answerDays(learning20, [Grade.hard, Grade.easy, Grade.good, Grade.good]);
      await answerDays(mature21, [Grade.easy, Grade.good, Grade.good]);
      await answer(learning1, day(-1), Grade.again);

      // A agenda da revisão (AD-008) dá exatamente estes intervalos.
      expect(await intervalOf(learning20), 20);
      expect(await intervalOf(mature21), 21);
      expect(await intervalOf(learning1), 1);

      expect(triple(await service().cardStates()), (2, 2, 1));
    });

    test('T05 com deck escolhido conta só os cartões desse deck', () async {
      final deckA = await addDeck();
      final deckB = await addDeck();
      await addCard(deckA);
      final a2 = await addCard(deckA);
      final b1 = await addCard(deckB);
      await answerDays(a2, [Grade.easy, Grade.good, Grade.good]); // maduro
      await answer(b1, day(-1), Grade.good); // aprendendo

      expect(triple(await service().cardStates(deckId: deckA)), (1, 0, 1));
      expect(triple(await service().cardStates(deckId: deckB)), (0, 1, 0));
      expect(triple(await service().cardStates()), (1, 1, 1));
    });

    test('T05 estados de cada deck, inclusive o deck sem cartões', () async {
      final deckA = await addDeck();
      final deckB = await addDeck();
      final empty = await addDeck();
      await addCard(deckA);
      await addCard(deckA);
      final b1 = await addCard(deckB);
      await answer(b1, day(-1), Grade.hard);

      final byDeck = await service().cardStatesByDeck();
      expect(byDeck.keys.toSet(), {deckA, deckB, empty});
      expect(triple(byDeck[deckA]!), (2, 0, 0));
      expect(triple(byDeck[deckB]!), (0, 1, 0));
      expect(triple(byDeck[empty]!), (0, 0, 0));
    });

    test('STAT-13 deck vazio com zeros', () async {
      final other = await addDeck();
      final card = await addCard(other);
      await answer(card, day(-1), Grade.good);
      final empty = await addDeck();

      expect(triple(await service().cardStates(deckId: empty)), (0, 0, 0));
      expect(triple((await service().cardStatesByDeck())[empty]!), (0, 0, 0));
    });
  });

  Future<DateTime?> nextDateOf(int card) async =>
      Scheduler.fromHistory(await (db.select(db.reviews)..where((r) => r.cardId.equals(card))).get()).nextDate;

  /// Responde [grades] nos dias [offsets] (relativos a hoje).
  Future<void> answerOn(int card, List<int> offsets, List<Grade> grades) async {
    for (var i = 0; i < grades.length; i++) {
      await answer(card, day(offsets[i]), grades[i]);
    }
  }

  group('próximos 7 dias', () {
    test('STAT-09 previsão de 7 dias com atrasados em hoje', () async {
      final deck = await addDeck();
      final overdue = await addCard(deck);
      final dueToday = await addCard(deck);
      final dueIn6 = await addCard(deck);
      final dueIn7 = await addCard(deck);
      final dueTomorrow = await addCard(deck);
      await addCard(deck); // novo, nunca revisado: fora
      final practiced = await addCard(deck); // só treino: novo, fora
      await answer(practiced, day(-1), Grade.good, practice: true);

      await answerOn(overdue, [-5], [Grade.good]);
      await answerOn(dueToday, [-2], [Grade.good]);
      await answerOn(dueIn6, [-3, -2], [Grade.easy, Grade.good]);
      await answerOn(dueIn7, [-2, -1], [Grade.easy, Grade.good]);
      await answerOn(dueTomorrow, [-1], [Grade.good]);

      // Próximas datas pela agenda da revisão (AD-008).
      expect(await nextDateOf(overdue), day(-3, 0));
      expect(await nextDateOf(dueToday), day(0, 0));
      expect(await nextDateOf(dueIn6), day(6, 0));
      expect(await nextDateOf(dueIn7), day(7, 0));
      expect(await nextDateOf(dueTomorrow), day(1, 0));

      expect(await service().forecast(), [2, 1, 0, 0, 0, 0, 1]);
    });

    test('STAT-10 treino não muda intervalo nem data', () async {
      final deck = await addDeck();
      final mature = await addCard(deck);
      final tomorrow = await addCard(deck);
      await answerDays(mature, [Grade.easy, Grade.good, Grade.good]); // intervalo 21
      await answerOn(tomorrow, [-1], [Grade.good]); // vence amanhã

      final statesBefore = triple(await service().cardStates());
      final forecastBefore = await service().forecast();
      expect(statesBefore, (0, 1, 1));
      expect(forecastBefore, [0, 1, 0, 0, 0, 0, 0]);

      // Treinos com "De novo" e "Fácil" hoje não mexem na agenda.
      await answer(mature, day(0, 9), Grade.again, practice: true);
      await answer(tomorrow, day(0, 10), Grade.again, practice: true);
      await answer(tomorrow, day(0, 11), Grade.easy, practice: true);

      expect(triple(await service().cardStates()), statesBefore);
      expect(await service().forecast(), forecastBefore);

      // A mesma resposta como revisão da agenda muda: o cartão maduro volta a aprender e vence amanhã.
      await answer(mature, day(0, 12), Grade.again);
      expect(triple(await service().cardStates()), (0, 2, 0));
      expect(await service().forecast(), [0, 2, 0, 0, 0, 0, 0]);
    });

    test('T06 previsão com deck escolhido conta só esse deck', () async {
      final deckA = await addDeck();
      final deckB = await addDeck();
      final a = await addCard(deckA);
      final b = await addCard(deckB);
      await answerOn(a, [-5], [Grade.good]); // atrasado
      await answerOn(b, [-1], [Grade.good]); // amanhã

      expect(await service().forecast(deckId: deckA), [1, 0, 0, 0, 0, 0, 0]);
      expect(await service().forecast(deckId: deckB), [0, 1, 0, 0, 0, 0, 0]);
      expect(await service().forecast(), [1, 1, 0, 0, 0, 0, 0]);
    });
  });

  test('STAT-11 serviço calcula sem tela', () async {
    // Dois decks com revisões conhecidas: todos os números da tela saem do serviço.
    final deckA = await addDeck();
    final deckB = await addDeck();
    final a1 = await addCard(deckA);
    final a2 = await addCard(deckA);
    final b1 = await addCard(deckB);
    await addCard(deckB);

    await answerDays(a1, [Grade.easy, Grade.good, Grade.good]); // maduro, vence hoje+20
    await answer(a2, day(-1), Grade.again); // aprendendo, vence hoje
    await answer(a2, day(0, 9), Grade.good, practice: true);
    await answer(b1, day(-1), Grade.good); // aprendendo, vence amanhã

    final all = await service().last30Days();
    expect([for (final d in all.sublist(26)) (d.total, d.correct)], [(1, 1), (1, 1), (3, 2), (1, 1)]);
    final sumAll = Answers.sum(all);
    expect((sumAll.total, sumAll.correct, sumAll.percent), (6, 5, 83));
    final sumA = Answers.sum(await service().last30Days(deckId: deckA));
    expect((sumA.total, sumA.correct, sumA.percent), (5, 4, 80));
    final sumB = Answers.sum(await service().last30Days(deckId: deckB));
    expect((sumB.total, sumB.correct, sumB.percent), (1, 1, 100));

    expect(triple(await service().cardStates()), (1, 2, 1));
    expect(triple(await service().cardStates(deckId: deckA)), (0, 1, 1));
    expect(triple(await service().cardStates(deckId: deckB)), (1, 1, 0));
    final byDeck = await service().cardStatesByDeck();
    expect({for (final e in byDeck.entries) e.key: triple(e.value)}, {deckA: (0, 1, 1), deckB: (1, 1, 0)});

    expect(await service().forecast(), [1, 1, 0, 0, 0, 0, 0]);
    expect(await service().forecast(deckId: deckA), [1, 0, 0, 0, 0, 0, 0]);
    expect(await service().forecast(deckId: deckB), [0, 1, 0, 0, 0, 0, 0]);
  });
}
