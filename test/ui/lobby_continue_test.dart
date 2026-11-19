import 'package:diving_down/data/database.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/lesson_page.dart';
import 'package:diving_down/ui/lobby_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show deckWithCards, onBoth;
import 'lessons_page_test.dart' show loadTestPack;

final continueCard = find.byKey(const ValueKey('lobby-continue'));

/// O "Continuar" com o título [title].
Finder continueWith(String title) => find.descendant(
      of: continueCard,
      matching: find.text('Continuar: $title', findRichText: true),
    );

Future<void> pumpLobby(WidgetTester tester, AppDatabase db) =>
    pumpApp(tester, db, startTab: null, loadLessonPack: loadTestPack);

/// Rola o Início até o "Continuar" aparecer.
Future<void> scrollToContinue(WidgetTester tester) async {
  final scrollable = find.descendant(of: find.byType(LobbyPage), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(continueCard, 100, scrollable: scrollable);
  await tester.pumpAndSettle();
}

/// Marca a lição [key] como concluída no banco.
Future<void> complete(WidgetTester tester, AppDatabase db, String key) => tester.runAsync(() async {
      await db.into(db.completedLessons).insert(
            CompletedLessonsCompanion.insert(lessonKey: key, completedAt: DateTime(2026, 11, 18)),
          );
    });

void main() {
  setUp(resetPrefs);

  testWidgets('LOBBY-32 Continuar mostra a lição não concluída', (tester) async {
    await onBoth(tester, (platform, db) async {
      resetPrefs();
      await deckWithCards(db, 'Hiragana', 2);
      await pumpLobby(tester, db);

      // Nenhuma lição aberta ainda: sem "Continuar".
      expect(continueCard, findsNothing);

      // Entrar na lição 2 pela aba Lições e sair sem terminar.
      await openTab(tester, HomeTab.lessons);
      await tester.tap(find.text('Lição 2 - Números'));
      await tester.pumpAndSettle();
      expect(find.byType(LessonPage), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // De volta ao Início, o "Continuar" traz o título da lição.
      await openTab(tester, HomeTab.home);
      await scrollToContinue(tester);
      expect(continueWith('Lição 2 - Números'), findsOneWidget);
    });
  });

  testWidgets('LOBBY-33 Continuar abre a lição', (tester) async {
    await onBoth(tester, (platform, db) async {
      SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'pack:3'});
      await pumpLobby(tester, db);
      await scrollToContinue(tester);
      expect(continueWith('Lição 3 - Tempo'), findsOneWidget);

      await tester.tap(continueCard);
      await tester.pumpAndSettle();

      expect(find.byType(LessonPage), findsOneWidget);
      expect(find.descendant(of: find.byType(AppBar), matching: find.text('Lição 3 - Tempo')), findsOneWidget);
      expect(find.text('今日'), findsOneWidget, reason: 'a palavra da lição 3');
      // É uma tela por cima: a barra de navegação some.
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.byType(NavigationRail), findsNothing);
    });
  });

  testWidgets('LOBBY-34 Continuar some com lição concluída ou ausente', (tester) async {
    // Tela alta: o Início inteiro fica montado e a ausência do cartão é real.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Concluída enquanto estava aberta: ao voltar, o "Continuar" some.
    await onBoth(tester, (platform, db) async {
      SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'pack:1'});
      await pumpLobby(tester, db);
      await scrollToContinue(tester);
      await tester.tap(continueCard);
      await tester.pumpAndSettle();
      await complete(tester, db, 'pack:1');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byType(LessonPage), findsNothing);
      expect(continueCard, findsNothing);
    });

    // Já concluída ao abrir o app.
    await onBoth(tester, (platform, db) async {
      SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'pack:2'});
      await complete(tester, db, 'pack:2');
      await pumpLobby(tester, db);

      expect(find.text('Diving Down'), findsWidgets);
      expect(continueCard, findsNothing);
    });

    // A lição guardada não existe mais.
    await onBoth(tester, (platform, db) async {
      SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'imported:99'});
      await pumpLobby(tester, db);

      expect(find.text('Diving Down'), findsWidgets);
      expect(continueCard, findsNothing);
    });
  });
}
