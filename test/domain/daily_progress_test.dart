import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/daily_progress.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  var deckCount = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  Future<int> addDeck() => db.into(db.decks).insert(DecksCompanion.insert(
        name: 'Deck ${++deckCount}',
        language: DeckLanguage.ja,
        createdAt: DateTime(2026, 10, 1),
      ));

  Future<int> addCard(int deckId) => db.into(db.cards).insert(CardsCompanion.insert(
        deckId: deckId,
        front: 'frente',
        back: 'verso',
        createdAt: DateTime(2026, 10, 1),
      ));

  Future<void> answer(int cardId, DateTime at, {bool practice = false}) =>
      ReviewService(db, now: () => at).record(cardId, Grade.good, practice: practice);

  final now = DateTime(2026, 11, 18, 15);
  Future<int> reviewedToday() => DailyProgress(db, now: () => now).reviewedToday();

  test('LOBBY-49 barra de progresso do dia', () async {
    final deckA = await addDeck();
    final deckB = await addDeck();
    final a1 = await addCard(deckA);
    final a2 = await addCard(deckA);
    final b1 = await addCard(deckB);

    // Sem nenhuma revisão.
    expect(await reviewedToday(), 0);

    // Revisões de ontem, até 23:59, não contam.
    await answer(a1, DateTime(2026, 11, 17, 9));
    await answer(a2, DateTime(2026, 11, 17, 23, 59, 59));
    expect(await reviewedToday(), 0);

    // O mesmo cartão revisado 2 vezes hoje conta uma vez; 00:00 já é hoje.
    await answer(a1, DateTime(2026, 11, 18));
    await answer(a1, DateTime(2026, 11, 18, 14));
    expect(await reviewedToday(), 1);

    // Cartões de vários decks somam.
    await answer(a2, DateTime(2026, 11, 18, 10));
    await answer(b1, DateTime(2026, 11, 18, 11));
    expect(await reviewedToday(), 3);

    // Treino livre (isPractice) não conta, nem num cartão ainda não revisado hoje.
    final b3 = await addCard(deckB);
    await answer(b3, DateTime(2026, 11, 18, 12), practice: true);
    await answer(b1, DateTime(2026, 11, 18, 13), practice: true);
    expect(await reviewedToday(), 3);

    // Amanhã (depois do "agora") não conta como hoje.
    final b2 = await addCard(deckB);
    await answer(b2, DateTime(2026, 11, 19));
    expect(await reviewedToday(), 3);

    // Fração: revisados ÷ (revisados + para hoje); vazia sem nenhum dos dois.
    expect(DailyProgress.fraction(3, 9), 0.25);
    expect(DailyProgress.fraction(0, 5), 0);
    expect(DailyProgress.fraction(4, 0), 1);
    expect(DailyProgress.fraction(0, 0), 0);
  });
}
