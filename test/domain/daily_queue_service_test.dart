import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/daily_queue_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  var deckCount = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  /// Deck com o limite padrão, ou [limit] se vier.
  Future<int> addDeck({int? limit}) => db.into(db.decks).insert(DecksCompanion.insert(
        name: 'Deck ${++deckCount}',
        language: DeckLanguage.ja,
        createdAt: DateTime(2026, 10, 1),
        newCardsPerDay: limit == null ? const Value.absent() : Value(limit),
      ));

  Future<int> addCard(int deckId, {DateTime? createdAt}) => db.into(db.cards).insert(CardsCompanion.insert(
        deckId: deckId,
        front: 'frente',
        back: 'verso',
        createdAt: createdAt ?? DateTime(2026, 10, 1),
      ));

  Future<void> answer(int cardId, DateTime at, Grade grade, {bool practice = false}) =>
      ReviewService(db, now: () => at).record(cardId, grade, practice: practice);

  DailyQueueService serviceAt(DateTime now, {Random? random}) =>
      DailyQueueService(db, now: () => now, random: random);

  Future<Set<int>> queueIds(int deckId, DateTime now) async =>
      (await serviceAt(now).queueFor(deckId)).map((c) => c.id).toSet();

  final today = DateTime(2026, 11, 10, 10);

  test('DAY-01 fila tem vencidos e novos no limite', () async {
    final deck = await addDeck(limit: 1);
    final overdue = await addCard(deck);
    final dueToday = await addCard(deck);
    final future = await addCard(deck);
    final firstNew = await addCard(deck);
    await addCard(deck); // novo além do limite
    await answer(overdue, DateTime(2026, 11, 5, 9), Grade.good); // venceu em 7/11
    await answer(dueToday, DateTime(2026, 11, 8, 22), Grade.good); // vence em 10/11
    await answer(future, DateTime(2026, 11, 9, 9), Grade.good); // vence em 11/11

    final other = await addDeck();
    await addCard(other); // outro deck: não entra

    final queue = await serviceAt(today).queueFor(deck);
    expect(queue, hasLength(3));
    expect(queue.map((c) => c.id).toSet(), {overdue, dueToday, firstNew});
  });

  test('DAY-02 data futura fica fora da fila', () async {
    final deck = await addDeck();
    final again = await addCard(deck);
    final easy = await addCard(deck);
    await answer(again, today, Grade.again); // vence em 11/11
    await answer(easy, today, Grade.easy); // vence em 13/11

    expect(await queueIds(deck, today), isEmpty);
    expect(await queueIds(deck, DateTime(2026, 11, 11, 10)), {again});
    expect(await queueIds(deck, DateTime(2026, 11, 12, 10)), {again});
    expect(await queueIds(deck, DateTime(2026, 11, 13, 10)), {again, easy});
  });

  test('DAY-03 fila em ordem aleatória', () async {
    final deck = await addDeck();
    final due = [for (var i = 0; i < 3; i++) await addCard(deck)];
    final fresh = [for (var i = 0; i < 3; i++) await addCard(deck)];
    for (final id in due) {
      await answer(id, DateTime(2026, 11, 1, 9), Grade.good);
    }

    Future<List<int>> order(int seed) async =>
        (await serviceAt(today, random: Random(seed)).queueFor(deck)).map((c) => c.id).toList();

    // A mesma semente repete a ordem, e a fila continua com todos.
    expect(await order(7), await order(7));
    expect((await order(7)).toSet(), {...due, ...fresh});

    // Sementes diferentes dão ordens diferentes, misturando vencidos e novos.
    final orders = [for (var seed = 0; seed < 20; seed++) await order(seed)];
    expect(orders.map((o) => o.join(',')).toSet().length, greaterThan(1));
    final firsts = orders.map((o) => o.first).toSet();
    expect(firsts.intersection(due.toSet()), isNotEmpty);
    expect(firsts.intersection(fresh.toSet()), isNotEmpty);
  });

  test('DAY-09 dia vira à meia-noite', () async {
    final deck = await addDeck(limit: 1);
    final answered = await addCard(deck);
    final waiting = await addCard(deck);
    await answer(answered, today, Grade.hard); // vence em 11/11; gasta o limite de 10/11

    expect(await queueIds(deck, DateTime(2026, 11, 10, 23, 59, 59)), isEmpty);
    expect(await queueIds(deck, DateTime(2026, 11, 11)), {answered, waiting});
  });

  test('NEW-01 limite padrão é 20', () async {
    final deck = await addDeck();
    for (var i = 0; i < 25; i++) {
      await addCard(deck);
    }

    expect(await serviceAt(today).queueFor(deck), hasLength(20));
  });

  test('NEW-02 fila usa o limite salvo', () async {
    final deck = await addDeck();
    for (var i = 0; i < 25; i++) {
      await addCard(deck);
    }

    await DeckService(db).setNewCardsPerDay(deck, '7');

    expect(await serviceAt(today).queueFor(deck), hasLength(7));
  });

  test('NEW-02 limite 0 não traz cartão novo', () async {
    final deck = await addDeck(limit: 0);
    final due = await addCard(deck);
    await addCard(deck);
    await answer(due, DateTime(2026, 11, 1, 9), Grade.good);

    expect(await queueIds(deck, today), {due});
  });

  test('NEW-04 entram os novos mais antigos', () async {
    final deck = await addDeck(limit: 3);
    await addCard(deck, createdAt: DateTime(2026, 10, 9));
    final middle = await addCard(deck, createdAt: DateTime(2026, 10, 5));
    final oldest = await addCard(deck, createdAt: DateTime(2026, 10, 1));
    // Mesma data de criação: vale a ordem em que entraram no banco.
    final tieFirst = await addCard(deck, createdAt: DateTime(2026, 10, 7));
    await addCard(deck, createdAt: DateTime(2026, 10, 7));

    expect(await queueIds(deck, today), {oldest, middle, tieFirst});
  });

  test('NEW-05 limite atingido espera o dia seguinte', () async {
    final deck = await addDeck();
    for (var i = 0; i < 25; i++) {
      await addCard(deck);
    }

    final first = await serviceAt(today).queueFor(deck);
    expect(first, hasLength(20));
    for (final card in first) {
      await answer(card.id, today, Grade.good);
    }

    expect(await queueIds(deck, DateTime(2026, 11, 10, 22)), isEmpty);

    final next = await queueIds(deck, DateTime(2026, 11, 11, 8));
    expect(next, hasLength(5));
    expect(next.intersection(first.map((c) => c.id).toSet()), isEmpty);
  });

  test('NEW-05 só gasta o limite o novo com resposta que conta hoje', () async {
    final deck = await addDeck(limit: 3);
    final old = await addCard(deck);
    final answeredTwice = await addCard(deck);
    final practiced = await addCard(deck);
    final waiting = await addCard(deck);
    await addCard(deck); // além do limite
    await answer(old, DateTime(2026, 11, 8, 9), Grade.easy); // novo em outro dia: não gasta hoje
    await answer(old, today, Grade.good); // já não era novo
    await answer(answeredTwice, today, Grade.good); // gasta 1
    await answer(answeredTwice, today, Grade.again); // mesmo cartão, mesmo dia
    await answer(practiced, today, Grade.good, practice: true); // treino não gasta

    // Limite 3, 1 gasto: entram 2 novos, e o treinado continua novo.
    expect(await queueIds(deck, today), {practiced, waiting});
  });

  test('DAY-08 contagem é igual ao tamanho da fila', () async {
    final deck = await addDeck(limit: 3);
    final overdue = await addCard(deck);
    final dueToday = await addCard(deck);
    final future = await addCard(deck);
    for (var i = 0; i < 5; i++) {
      await addCard(deck); // 5 novos, acima do limite 3
    }
    await answer(overdue, DateTime(2026, 11, 1, 9), Grade.good);
    await answer(dueToday, DateTime(2026, 11, 8, 9), Grade.good);
    await answer(future, DateTime(2026, 11, 9, 9), Grade.easy);

    final service = serviceAt(today);
    expect(await service.countFor(deck), 5); // 2 vencidos + 3 novos
    expect(await service.countFor(deck), (await service.queueFor(deck)).length);

    // Responder um vencido tira ele da contagem.
    await answer(overdue, today, Grade.good);
    expect(await service.countFor(deck), 4);

    expect(await service.countFor(await addDeck()), 0);
  });
  test('OUVIR-02 regra: dueCardIds só traz os cartões na data do deck', () async {
    final deck = await addDeck();
    final overdue = await addCard(deck);
    final dueToday = await addCard(deck);
    final future = await addCard(deck);
    await addCard(deck); // novo: não entra
    final practiced = await addCard(deck);
    await answer(overdue, DateTime(2026, 11, 5, 9), Grade.good); // venceu em 7/11
    await answer(dueToday, DateTime(2026, 11, 8, 22), Grade.good); // vence em 10/11
    await answer(future, DateTime(2026, 11, 9, 9), Grade.good); // vence em 11/11
    await answer(practiced, DateTime(2026, 11, 1, 9), Grade.good, practice: true); // só treino

    final other = await addDeck();
    final otherDue = await addCard(other);
    await answer(otherDue, DateTime(2026, 11, 1, 9), Grade.good); // vencido, mas de outro deck

    expect(await serviceAt(today).dueCardIds(deck), {overdue, dueToday});
    expect(await serviceAt(today).dueCardIds(other), {otherDue});
  });

  test('OUVIR-15 regra: dueCardIds é igual aos vencidos de queueFor', () async {
    final deck = await addDeck(limit: 0); // sem novos: a fila é só de vencidos
    final ids = [for (var i = 0; i < 6; i++) await addCard(deck)];
    await answer(ids[0], DateTime(2026, 11, 1, 9), Grade.good);
    await answer(ids[1], DateTime(2026, 11, 8, 9), Grade.good);
    await answer(ids[2], DateTime(2026, 11, 9, 9), Grade.easy); // futuro
    await answer(ids[3], today, Grade.again); // vence amanhã
    await answer(ids[4], DateTime(2026, 11, 2, 9), Grade.hard, practice: true); // só treino: novo
    // ids[5] novo

    final service = serviceAt(today);
    final queued = (await service.queueFor(deck)).map((c) => c.id).toSet();
    expect(queued, {ids[0], ids[1]});
    expect(await service.dueCardIds(deck), queued);
  });
}
