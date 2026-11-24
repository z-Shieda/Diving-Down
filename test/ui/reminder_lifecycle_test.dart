import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_notifier.dart';
import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards, expectHome, on;

final now = DateTime(2026, 11, 20, 10);

/// 30 avisos às 20:00 de hoje em diante; sem o de hoje, os 29 a partir de amanhã.
List<DateTime> from(DateTime first, int count) =>
    [for (var i = 0; i < count; i++) DateTime(first.year, first.month, first.day + i, 20)];

final fromToday = from(DateTime(2026, 11, 20), 30);
final fromTomorrow = from(DateTime(2026, 11, 21), 29);

/// O app com o lembrete ligado às 20:00, no Android.
Future<(AppDatabase, FakeNotifier)> openWithReminder(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'reminder_enabled': true, 'reminder_hour': 20, 'reminder_minute': 0});
  final db = openDb();
  await deckWithCards(db, 'Hiragana', 1);
  final notifier = FakeNotifier();
  await pumpApp(tester, db, startTab: null, now: () => now, notifier: notifier);
  return (db, notifier);
}

Future<void> studyNow(AppDatabase db) async {
  final card = (await db.select(db.cards).get()).first.id;
  await ReviewService(db, now: () => now).record(card, Grade.good);
}

Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
  tester.binding.handleAppLifecycleStateChanged(state);
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('T20 abrir o app agenda os avisos na língua da interface', (tester) async {
    await on(TargetPlatform.android, () async {
      final (_, notifier) = await openWithReminder(tester);

      expect(notifier.scheduled, fromToday);
      expect(notifier.title, 'Diving Down');
      expect(notifier.body, 'Você ainda não estudou japonês hoje.');
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('T20 abrir com o lembrete desligado cancela os avisos', (tester) async {
    await on(TargetPlatform.android, () async {
      final notifier = FakeNotifier()..scheduled = fromToday;
      await pumpApp(tester, openDb(), startTab: null, now: () => now, notifier: notifier);

      expect(notifier.cancels, 1);
      expect(notifier.scheduled, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('T20 depois de estudar e ir para o segundo plano o primeiro horário é amanhã', (tester) async {
    await on(TargetPlatform.android, () async {
      final (db, notifier) = await openWithReminder(tester);
      expect(notifier.scheduled, fromToday);

      await studyNow(db);
      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.paused);

      expect(notifier.scheduled, fromTomorrow);
      // O app volta ao primeiro plano para os próximos testes.
      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.resumed);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('T20 voltar do segundo plano refaz os avisos', (tester) async {
    await on(TargetPlatform.android, () async {
      final (db, notifier) = await openWithReminder(tester);
      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.paused);
      expect(notifier.scheduled, fromToday);

      // Estudou em outro caminho enquanto o app estava fechado; ao voltar, o de hoje sai.
      await studyNow(db);
      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.resumed);

      expect(notifier.scheduled, fromTomorrow);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('T20 voltar ao Início refaz os avisos', (tester) async {
    await on(TargetPlatform.android, () async {
      final (db, notifier) = await openWithReminder(tester);
      await openTab(tester, HomeTab.decks);
      await studyNow(db);
      expect(notifier.scheduled, fromToday);

      await openTab(tester, HomeTab.home);

      expectHome(tester);
      expect(notifier.scheduled, fromTomorrow);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-08 estudo fora do Início reagenda o lembrete', (tester) async {
    await on(TargetPlatform.android, () async {
      final (db, notifier) = await openWithReminder(tester);
      await openTab(tester, HomeTab.decks);
      expect(notifier.scheduled, fromToday);

      // Estuda com o app aberto em Decks, sem trocar de aba nem de ciclo de vida.
      await studyNow(db);
      await tester.pumpAndSettle();

      expect(notifier.scheduled, fromTomorrow);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('LEMB-09 toque na notificação volta ao Início', (tester) async {
    await on(TargetPlatform.android, () async {
      final (_, notifier) = await openWithReminder(tester);
      await openTab(tester, HomeTab.decks);
      // Uma tela aberta por cima da aba Decks.
      Navigator.of(tester.element(find.byType(DecksPage)))
          .push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('tela por cima'))));
      await tester.pumpAndSettle();
      expect(find.text('tela por cima'), findsOneWidget);

      notifier.tap();
      await tester.pumpAndSettle();

      expect(find.text('tela por cima'), findsNothing);
      expectHome(tester);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
