import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/lesson_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/navigation.dart';
import 'app_harness.dart';

const lesson = Lesson(title: 'Lição 1 - Cumprimentos', language: 'ja', words: [
  LessonWord(
    writing: '今日',
    kana: 'きょう',
    translation: 'hoje',
    example: '今日は暑いです。',
    exampleTranslation: 'Hoje está quente.',
  ),
  LessonWord(writing: 'ありがとう', kana: 'ありがとう', translation: 'obrigado'),
  LessonWord(
    writing: '先生',
    kana: 'せんせい',
    translation: 'professor',
    example: '先生は優しいです。',
    exampleTranslation: 'O professor é gentil.',
  ),
]);

/// Abre a lição direto, com as opções de leitura guardadas em [prefs].
Future<int Function()> pumpLesson(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final reading = ReadingSettings(await SharedPreferences.getInstance());
  var started = 0;
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: LessonPage(lesson: lesson, reading: reading, onStartExercise: () => started++),
  ));
  await tester.pumpAndSettle();
  return () => started;
}

Future<void> tapNext(WidgetTester tester) async {
  await tester.tap(find.text('Próxima'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('WORD-01 tela mostra a palavra completa', (tester) async {
    await pumpLesson(tester);

    for (final shown in ['今日', 'きょう', 'kyou', 'hoje', '今日は暑いです。', 'Hoje está quente.', 'Palavra 1 de 3']) {
      expect(find.text(shown), findsOneWidget, reason: shown);
    }
    // Uma palavra por vez.
    expect(find.text('ありがとう'), findsNothing);
    expect(find.text('先生'), findsNothing);
    expect(find.text('Toque para ver a leitura'), findsNothing);
  });

  testWidgets('WORD-02 palavra sem kanji não repete o kana', (tester) async {
    await pumpLesson(tester);
    await tapNext(tester);

    expect(find.text('ありがとう'), findsOneWidget);
    expect(find.text('arigatou'), findsOneWidget);
    expect(find.text('obrigado'), findsOneWidget);
    // Sem exemplo no arquivo, a tela não mostra frase.
    expect(find.text('今日は暑いです。'), findsNothing);
  });

  testWidgets('WORD-03 próxima mostra a palavra seguinte', (tester) async {
    final started = await pumpLesson(tester);

    await tapNext(tester);
    expect(find.text('Palavra 2 de 3'), findsOneWidget);
    expect(find.text('今日'), findsNothing);
    expect(find.text('hoje'), findsNothing);

    await tapNext(tester);
    for (final shown in ['先生', 'せんせい', 'sensei', 'professor', '先生は優しいです。', 'O professor é gentil.', 'Palavra 3 de 3']) {
      expect(find.text(shown), findsOneWidget, reason: shown);
    }
    expect(find.text('ありがとう'), findsNothing);
    expect(started(), 0);
  });

  testWidgets('WORD-04 última palavra inicia o exercício', (tester) async {
    final started = await pumpLesson(tester);
    await tapNext(tester);
    await tapNext(tester);
    expect(started(), 0, reason: 'antes da última palavra o exercício não começa');

    await tapNext(tester);

    expect(started(), 1);
  });

  testWidgets('READ-01 esconder romaji na lição', (tester) async {
    await pumpLesson(tester, prefs: {'reading_show_romaji': false});

    expect(find.text('今日'), findsOneWidget);
    expect(find.text('きょう'), findsOneWidget);
    expect(find.text('kyou'), findsNothing);
    expect(find.text('Toque para ver a leitura'), findsOneWidget);

    // Palavra sem kanji: o romaji também some.
    await tapNext(tester);
    expect(find.text('ありがとう'), findsOneWidget);
    expect(find.text('arigatou'), findsNothing);
  });

  testWidgets('READ-02 esconder kana na lição', (tester) async {
    await pumpLesson(tester, prefs: {'reading_show_kana': false});

    expect(find.text('今日'), findsOneWidget);
    expect(find.text('hoje'), findsOneWidget);
    expect(find.text('きょう'), findsNothing);
    expect(find.text('kyou'), findsNothing);
    expect(find.text('Toque para ver a leitura'), findsOneWidget);
  });

  testWidgets('READ-03 tocar revela a leitura', (tester) async {
    await pumpLesson(tester, prefs: {'reading_show_kana': false, 'reading_show_romaji': false});

    await tester.tap(find.text('今日'));
    await tester.pumpAndSettle();

    expect(find.text('きょう'), findsOneWidget);
    expect(find.text('kyou'), findsOneWidget);
    expect(find.text('Toque para ver a leitura'), findsNothing);

    // A próxima palavra volta escondida.
    await tapNext(tester);
    await tapNext(tester);
    expect(find.text('先生'), findsOneWidget);
    expect(find.text('せんせい'), findsNothing);
    expect(find.text('sensei'), findsNothing);
    await tester.tap(find.text('先生'));
    await tester.pumpAndSettle();
    expect(find.text('せんせい'), findsOneWidget);
    expect(find.text('sensei'), findsOneWidget);
  });

  testWidgets('WORD-01 lição abre pela lista, cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, openDb(),
        loadLessonPack: () async => const LessonPack(lessons: [lesson], sources: []));

    await tapTab(tester, HomeTab.lessons);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lição 1 - Cumprimentos'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final shown in ['今日', 'きょう', 'kyou', 'hoje', '今日は暑いです。', 'Hoje está quente.']) {
      expect(find.text(shown), findsOneWidget, reason: shown);
      expect(tester.getRect(find.text(shown)).right, lessThanOrEqualTo(360), reason: shown);
    }
    expect(Theme.of(tester.element(find.text('今日'))).brightness, Brightness.dark);
    final next = find.text('Próxima');
    await tester.ensureVisible(next);
    expect(tester.getRect(next).right, lessThanOrEqualTo(360));
  });
}
