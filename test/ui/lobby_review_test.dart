import 'package:diving_down/data/database.dart';
import 'package:diving_down/ui/lobby_page.dart';
import 'package:diving_down/ui/review_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards, lobbyTotal, onBoth;

const decks = {'Hiragana': 2, 'Kanji': 3, 'Kana': 3};

/// Data fixa do Início: o kanji do dia muda com a data e mexe na altura do lobby.
DateTime fixedNow() => DateTime(2026, 11, 20, 10);

/// Os três decks de [decks] e o app no Início.
Future<void> pumpLobby(WidgetTester tester, AppDatabase db) async {
  for (final MapEntry(key: name, value: cards) in decks.entries) {
    await deckWithCards(db, name, cards);
  }
  await pumpApp(tester, db, startTab: null, now: fixedNow);
}

/// A revisão aberta é a do deck [name]: o cartão na frente é um dos dele.
void expectReviewing(String name) {
  expect(find.byType(ReviewPage), findsOneWidget);
  for (final other in decks.keys) {
    final front = find.textContaining(RegExp('^$other \\d\$'));
    expect(front, other == name ? findsOneWidget : findsNothing, reason: 'revisando $name, cartão de $other');
  }
}

Future<void> tapReview(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byType(LobbyPage), matching: find.widgetWithText(FilledButton, 'Revisar')));
  await tester.pumpAndSettle();
}

/// Responde "Bom" até a sessão encerrar e toca em "Concluir".
Future<void> finishReview(WidgetTester tester) async {
  for (var i = 0; i < 20 && find.text('Sessão encerrada').evaluate().isEmpty; i++) {
    await tester.tap(find.text('Mostrar verso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bom'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.widgetWithText(FilledButton, 'Concluir'));
  await tester.pumpAndSettle();
}

final offer = find.byType(AlertDialog);
final nextButton = find.widgetWithText(FilledButton, 'Revisar o próximo deck');
final backHome = find.widgetWithText(TextButton, 'Voltar ao início');

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-11 Revisar abre o deck com mais cartões e desempata pelo nome', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);

      await tapReview(tester);

      // Kana e Kanji têm 3; Kana vem antes pelo nome.
      expectReviewing('Kana');
    });
  });

  testWidgets('LOBBY-12 ao terminar oferece o próximo deck', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);
      await tapReview(tester);

      await finishReview(tester);

      expect(find.byType(ReviewPage), findsNothing);
      expect(offer, findsOneWidget);
      expect(find.descendant(of: offer, matching: find.text('Kanji: 3 cartões para hoje')), findsOneWidget);
      expect(nextButton, findsOneWidget);
      expect(backHome, findsOneWidget);

      // "Voltar ao início" fecha a oferta e mostra o Início atualizado.
      await tester.tap(backHome);
      await tester.pumpAndSettle();
      expect(offer, findsNothing);
      expect(find.byType(ReviewPage), findsNothing);
      expect(lobbyTotal(tester), '5');
    });
  });

  testWidgets('LOBBY-13 próximo deck abre a revisão oferecida', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);
      await tapReview(tester);
      await finishReview(tester);

      await tester.tap(nextButton);
      await tester.pumpAndSettle();

      expect(offer, findsNothing);
      expectReviewing('Kanji');

      // E depois do Kanji, o Hiragana com 2.
      await finishReview(tester);
      expect(find.descendant(of: offer, matching: find.text('Hiragana: 2 cartões para hoje')), findsOneWidget);
      await tester.tap(nextButton);
      await tester.pumpAndSettle();
      expectReviewing('Hiragana');
    });
  });

  testWidgets('LOBBY-14 sem próximo volta ao lobby sem oferta', (tester) async {
    // O último deck com cartões: termina e volta ao Início sem oferta.
    await onBoth(tester, (platform, db) async {
      await deckWithCards(db, 'Hiragana', 2);
      await deckWithCards(db, 'Vazio', 0);
      await pumpApp(tester, db, startTab: null, now: fixedNow);
      await tapReview(tester);
      expectReviewing('Hiragana');

      await finishReview(tester);

      expect(find.byType(ReviewPage), findsNothing);
      expect(offer, findsNothing);
      expect(find.byType(LobbyPage), findsOneWidget);
      expect(lobbyTotal(tester), '0');
      expect(find.text('Nada para revisar hoje'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Revisar'), findsNothing);
    });

    // Saindo no meio, com outro deck pendente: volta sem oferta.
    await onBoth(tester, (platform, db) async {
      await pumpLobby(tester, db);
      await tapReview(tester);
      await tester.tap(find.text('Mostrar verso'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bom'));
      await tester.pumpAndSettle();

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(ReviewPage), findsNothing);
      expect(offer, findsNothing);
      expect(lobbyTotal(tester), '7');
    });
  });
}
