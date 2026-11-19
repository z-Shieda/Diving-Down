import 'package:diving_down/data/database.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/deck_review_launcher.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_harness.dart';

final now = DateTime(2026, 11, 13, 10);

/// Deck com os cartões あ e い; com [reviewedToday], os dois já foram revisados hoje.
Future<(AppDatabase, int)> deckWithCards({required bool reviewedToday}) async {
  final db = openDb();
  final deckId = await db
      .into(db.decks)
      .insert(DecksCompanion.insert(name: 'Hiragana', language: DeckLanguage.ja, createdAt: DateTime(2026, 11, 1)));
  for (final (front, back) in [('あ', 'a'), ('い', 'i')]) {
    final cardId = await db
        .into(db.cards)
        .insert(CardsCompanion.insert(deckId: deckId, front: front, back: back, createdAt: DateTime(2026, 11, 1)));
    if (reviewedToday) {
      await db.into(db.reviews).insert(
          ReviewsCompanion.insert(cardId: cardId, grade: Grade.good, reviewedAt: DateTime(2026, 11, 13, 9)));
    }
  }
  return (db, deckId);
}

/// Uma tela com o botão "Iniciar" que chama [startDeckReview].
Future<void> pumpLauncher(WidgetTester tester, AppDatabase db, int deckId) async {
  SharedPreferences.setMockInitialValues({});
  final reading = ReadingSettings(await SharedPreferences.getInstance());
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => startDeckReview(context, db: db, deckId: deckId, reading: reading, now: () => now),
          child: const Text('Iniciar'),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> start(WidgetTester tester) async {
  await tester.tap(find.text('Iniciar'));
  await tester.pumpAndSettle();
}

/// Como [pumpLauncher], guardando em [results] o que [startDeckReview] devolve.
Future<void> pumpLauncherWithResult(WidgetTester tester, AppDatabase db, int deckId, List<bool> results) async {
  SharedPreferences.setMockInitialValues({});
  final reading = ReadingSettings(await SharedPreferences.getInstance());
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              results.add(await startDeckReview(context, db: db, deckId: deckId, reading: reading, now: () => now)),
          child: const Text('Iniciar'),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('DECK-03 início reaproveitável: deck com cartões para hoje abre a revisão', (tester) async {
    final (db, deckId) = await deckWithCards(reviewedToday: false);
    await pumpLauncher(tester, db, deckId);

    await start(tester);

    expect(find.text('Nada para revisar hoje'), findsNothing);
    expect(find.text('Mostrar verso'), findsOneWidget);
    expect(find.text('あ').evaluate().length + find.text('い').evaluate().length, 1);
  });

  testWidgets('DECK-03 início reaproveitável: deck sem nada para hoje pede confirmação do treino livre', (tester) async {
    final (db, deckId) = await deckWithCards(reviewedToday: true);
    await pumpLauncher(tester, db, deckId);

    await start(tester);

    expect(find.text('Nada para revisar hoje'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Revisar tudo mesmo assim'), findsOneWidget);
    expect(find.text('Mostrar verso'), findsNothing);

    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Nada para revisar hoje'), findsNothing);
    expect(find.text('Mostrar verso'), findsNothing);
    expect(find.text('Iniciar'), findsOneWidget);

    await start(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Revisar tudo mesmo assim'));
    await tester.pumpAndSettle();
    expect(find.text('Mostrar verso'), findsOneWidget);
  });

  testWidgets('startDeckReview devolve true ao concluir e false ao sair no meio', (tester) async {
    final (db, deckId) = await deckWithCards(reviewedToday: false);
    final results = <bool>[];
    await pumpLauncherWithResult(tester, db, deckId, results);

    // Sai no meio: voltar antes de responder o primeiro cartão.
    await start(tester);
    expect(find.text('Mostrar verso'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar'), findsOneWidget);
    expect(results, [false]);

    // Conclui: responde até a sessão acabar e toca em "Concluir".
    await start(tester);
    for (var i = 0; i < 10 && find.text('Sessão encerrada').evaluate().isEmpty; i++) {
      await tester.tap(find.text('Mostrar verso'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bom'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Sessão encerrada'), findsOneWidget);
    expect(results, [false]);
    await tester.tap(find.widgetWithText(FilledButton, 'Concluir'));
    await tester.pumpAndSettle();
    expect(find.text('Iniciar'), findsOneWidget);
    expect(results, [false, true]);
  });

  testWidgets('startDeckReview devolve false quando o treino livre é cancelado', (tester) async {
    final (db, deckId) = await deckWithCards(reviewedToday: true);
    final results = <bool>[];
    await pumpLauncherWithResult(tester, db, deckId, results);

    await start(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(results, [false]);
  });
}
