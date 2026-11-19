import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/lessons/lesson_completion_service.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/navigation.dart';
import 'app_harness.dart';

const words = [
  LessonWord(writing: '今日', kana: 'きょう', translation: 'hoje'),
  LessonWord(writing: '先生', kana: 'せんせい', translation: 'professor'),
  LessonWord(writing: 'ありがとう', kana: 'ありがとう', translation: 'obrigado'),
  LessonWord(writing: '水', kana: 'みず', translation: 'água'),
  LessonWord(writing: '本', kana: 'ほん', translation: 'livro'),
];

/// Lição 1 com 5 palavras; lição 2 só para conferir que fica sem marca.
const pack = LessonPack(
  lessons: [
    Lesson(title: 'Lição 1 - Básico', language: 'ja', words: words),
    Lesson(title: 'Lição 2 - Outra', language: 'ja', words: [
      LessonWord(writing: '一', kana: 'いち', translation: 'um'),
    ]),
  ],
  sources: [],
);

final translationOf = {for (final w in words) w.writing: w.translation};

/// Abre a lição 1 pela lista de decks e passa pelas 5 palavras até o exercício.
Future<void> openExercise(WidgetTester tester, AppDatabase db) async {
  await pumpApp(tester, db, loadLessonPack: () async => pack, random: Random(7), now: () => DateTime(2026, 11, 11, 9));
  await tapTab(tester, HomeTab.lessons);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Lição 1 - Básico'));
  await tester.pumpAndSettle();
  for (var i = 0; i < words.length; i++) {
    await tester.tap(find.text('Próxima'));
    await tester.pumpAndSettle();
  }
}

/// A palavra perguntada agora.
String shownWord(WidgetTester tester) {
  final shown = [for (final w in words) if (find.text(w.writing).evaluate().isNotEmpty) w.writing];
  expect(shown, hasLength(1), reason: 'uma palavra por vez');
  return shown.single;
}

/// As opções na tela, de cima para baixo.
List<String> optionsOnScreen(WidgetTester tester) {
  final buttons = find.byWidgetPredicate((w) => w is OutlinedButton && w.key is ValueKey<String>).evaluate();
  return [for (final b in buttons) ((b.widget.key as ValueKey<String>).value).substring('exercise-option:'.length)];
}

Finder optionButton(String option) => find.byKey(ValueKey('exercise-option:$option'));

Finder markIn(String option, String mark) =>
    find.descendant(of: optionButton(option), matching: find.byKey(ValueKey('exercise-mark-$mark')));

Future<void> choose(WidgetTester tester, String option) async {
  await tester.ensureVisible(optionButton(option));
  await tester.tap(optionButton(option));
  await tester.pumpAndSettle();
}

Future<void> tapContinue(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Continuar'));
  await tester.tap(find.text('Continuar'));
  await tester.pumpAndSettle();
}

/// Responde todas as palavras, errando as de [wrong].
Future<void> answerAll(WidgetTester tester, {Set<String> wrong = const {}}) async {
  for (var i = 0; i < words.length; i++) {
    final word = shownWord(tester);
    final right = translationOf[word]!;
    await choose(tester, wrong.contains(word) ? optionsOnScreen(tester).firstWhere((o) => o != right) : right);
    await tapContinue(tester);
  }
}

void main() {
  setUp(resetPrefs);

  testWidgets('WORD-04 última palavra abre a tela do exercício', (tester) async {
    await openExercise(tester, openDb());

    expect(find.text('Exercício'), findsOneWidget);
    expect(find.text('Qual é a tradução?'), findsOneWidget);
    expect(find.text('Próxima'), findsNothing);
    expect(optionsOnScreen(tester), hasLength(4));
    expect(optionsOnScreen(tester), contains(translationOf[shownWord(tester)]));
  });

  testWidgets('EXE-01 tela pergunta cada palavra uma vez com 4 opções', (tester) async {
    await openExercise(tester, openDb());

    final asked = <String>[];
    for (var i = 0; i < words.length; i++) {
      final word = shownWord(tester);
      asked.add(word);
      final options = optionsOnScreen(tester);
      expect(options, hasLength(4), reason: word);
      expect(options.toSet(), hasLength(4), reason: 'opções sem repetição');
      expect(options, contains(translationOf[word]), reason: word);
      expect(translationOf.values, containsAll(options), reason: 'opções vêm da lição');
      await choose(tester, translationOf[word]!);
      await tapContinue(tester);
    }
    expect(asked.toSet(), translationOf.keys.toSet(), reason: 'cada palavra uma vez');
  });

  testWidgets('READ-03 exercício: tocar na palavra revela a leitura', (tester) async {
    SharedPreferences.setMockInitialValues({'reading_show_kana': false, 'reading_show_romaji': false});
    await openExercise(tester, openDb());
    const romajiOf = {'今日': 'kyou', '先生': 'sensei', 'ありがとう': 'arigatou', '水': 'mizu', '本': 'hon'};
    final kanaOf = {for (final w in words) w.writing: w.kana};

    // Cada palavra começa com a leitura escondida e mostra kana e romaji ao toque.
    for (var i = 0; i < words.length; i++) {
      final word = shownWord(tester);
      final hasKanaLine = kanaOf[word] != word;
      if (hasKanaLine) expect(find.text(kanaOf[word]!), findsNothing, reason: word);
      expect(find.text(romajiOf[word]!), findsNothing, reason: word);

      await tester.tap(find.text(word));
      await tester.pumpAndSettle();

      if (hasKanaLine) expect(find.text(kanaOf[word]!), findsOneWidget, reason: word);
      expect(find.text(romajiOf[word]!), findsOneWidget, reason: word);
      await choose(tester, translationOf[word]!);
      await tapContinue(tester);
    }
  });

  testWidgets('EXE-03 tocar certo avança', (tester) async {
    await openExercise(tester, openDb());
    final first = shownWord(tester);
    final right = translationOf[first]!;
    expect(find.text('Palavra 1 de 5'), findsOneWidget);

    await choose(tester, right);

    expect(markIn(right, 'correct'), findsOneWidget);
    expect(find.byKey(const ValueKey('exercise-mark-wrong')), findsNothing);
    expect(find.byKey(const ValueKey('exercise-mark-correct')), findsOneWidget);
    // Respondida, as opções não aceitam outro toque.
    for (final o in optionsOnScreen(tester)) {
      expect(tester.widget<OutlinedButton>(optionButton(o)).onPressed, isNull, reason: o);
    }

    // Spec EXE-03/EXE-04: depois da marca, a próxima palavra só vem com "Continuar",
    // nem depois de esperar.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(shownWord(tester), first);
    expect(find.text('Palavra 1 de 5'), findsOneWidget);
    expect(find.text('Palavra 2 de 5'), findsNothing);
    expect(find.text('Continuar'), findsOneWidget);

    await tapContinue(tester);

    expect(find.text('Palavra 2 de 5'), findsOneWidget);
    expect(find.text(first), findsNothing);
    expect(shownWord(tester), isNot(first));
    expect(find.byKey(const ValueKey('exercise-mark-correct')), findsNothing);
  });

  testWidgets('EXE-04 tocar errado mostra a certa', (tester) async {
    await openExercise(tester, openDb());
    final first = shownWord(tester);
    final right = translationOf[first]!;
    final wrong = optionsOnScreen(tester).firstWhere((o) => o != right);

    await choose(tester, wrong);

    expect(markIn(wrong, 'wrong'), findsOneWidget);
    expect(markIn(right, 'correct'), findsOneWidget);
    expect(find.byKey(const ValueKey('exercise-mark-wrong')), findsOneWidget);
    expect(find.byKey(const ValueKey('exercise-mark-correct')), findsOneWidget);

    // Spec EXE-03/EXE-04: depois da marca, a próxima palavra só vem com "Continuar",
    // nem depois de esperar.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(shownWord(tester), first);
    expect(find.text('Palavra 1 de 5'), findsOneWidget);
    expect(find.text('Palavra 2 de 5'), findsNothing);
    expect(find.text('Continuar'), findsOneWidget);

    await tapContinue(tester);

    expect(find.text('Palavra 2 de 5'), findsOneWidget);
    expect(shownWord(tester), isNot(first));
    expect(find.byKey(const ValueKey('exercise-mark-wrong')), findsNothing);
  });

  testWidgets('EXE-05 fim mostra placar e conclui', (tester) async {
    final db = openDb();
    await openExercise(tester, db);

    await answerAll(tester, wrong: {'水'});

    expect(find.text('Acertos: 4, Erros: 1'), findsOneWidget);
    expect(find.text('Lição concluída'), findsOneWidget);
    final done = await tester.runAsync(() => db.select(db.completedLessons).get());
    expect([for (final c in done!) c.lessonKey], ['pack:1']);

    // LES-03: de volta à lista, a lição aparece concluída.
    await tester.tap(find.text('Voltar às lições'));
    await tester.pumpAndSettle();
    final tile1 = find.ancestor(of: find.text('Lição 1 - Básico'), matching: find.byType(ListTile));
    final tile2 = find.ancestor(of: find.text('Lição 2 - Outra'), matching: find.byType(ListTile));
    expect(find.descendant(of: tile1, matching: find.text('Concluída')), findsOneWidget);
    expect(find.descendant(of: tile2, matching: find.text('Concluída')), findsNothing);
  });

  testWidgets('SRS-11 tela: concluir o exercício cria os cartões', (tester) async {
    final db = openDb();
    await openExercise(tester, db);

    await answerAll(tester, wrong: {'先生'});

    final (decks, cards, reviews) = (await tester.runAsync(() async => (
          await db.select(db.decks).get(),
          await db.select(db.cards).get(),
          await db.select(db.reviews).get(),
        )))!;
    expect([for (final d in decks) (d.name, d.language)], [(LessonCompletionService.deckName, DeckLanguage.ja)]);
    expect(LessonCompletionService.deckName, 'Lições de japonês');
    expect(
      {for (final c in cards) (c.front, c.back, c.reading, c.deckId)},
      {for (final w in words) (w.writing, w.translation, w.kana, decks.single.id)},
    );
    final gradeOf = {for (final r in reviews) cards.firstWhere((c) => c.id == r.cardId).front: r.grade};
    expect(gradeOf, {for (final w in words) w.writing: w.writing == '先生' ? Grade.again : Grade.good});
  });

  testWidgets('SRS-15 tela: sair do exercício no meio não cria nada', (tester) async {
    final db = openDb();
    await openExercise(tester, db);
    for (var i = 0; i < words.length - 1; i++) {
      await choose(tester, translationOf[shownWord(tester)]!);
      await tapContinue(tester);
    }

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Lição 1 - Básico'), findsOneWidget);
    expect(find.text('Concluída'), findsNothing);
    final (decks, cards, reviews, done) = (await tester.runAsync(() async => (
          await db.select(db.decks).get(),
          await db.select(db.cards).get(),
          await db.select(db.reviews).get(),
          await db.select(db.completedLessons).get(),
        )))!;
    expect(decks, isEmpty);
    expect(cards, isEmpty);
    expect(reviews, isEmpty);
    expect(done, isEmpty);
  });

  testWidgets('EXE-05 tela do exercício cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openExercise(tester, openDb());

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('Qual é a tradução?'))).brightness, Brightness.dark);
    for (final o in optionsOnScreen(tester)) {
      expect(tester.getRect(optionButton(o)).right, lessThanOrEqualTo(360), reason: o);
    }
    await answerAll(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(find.text('Acertos: 5, Erros: 0')).right, lessThanOrEqualTo(360));
  });
}
