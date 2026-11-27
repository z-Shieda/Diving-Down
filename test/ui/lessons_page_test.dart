import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_import_service.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/lesson_page.dart';
import 'package:diving_down/ui/lessons_page.dart' show loadBundledLessonPack;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/navigation.dart';
import 'app_harness.dart';

/// Pacote de teste: 3 lições com 2, 3 e 1 palavras.
const testPack = LessonPack(
  lessons: [
    Lesson(title: 'Lição 1 - Cumprimentos', language: 'ja', words: [
      LessonWord(writing: 'おはよう', kana: 'おはよう', translation: 'bom dia'),
      LessonWord(writing: '今晩は', kana: 'こんばんは', translation: 'boa noite'),
    ]),
    Lesson(title: 'Lição 2 - Números', language: 'ja', words: [
      LessonWord(writing: '一', kana: 'いち', translation: 'um'),
      LessonWord(writing: '二', kana: 'に', translation: 'dois'),
      LessonWord(writing: '三', kana: 'さん', translation: 'três'),
    ]),
    Lesson(title: 'Lição 3 - Tempo', language: 'ja', words: [
      LessonWord(writing: '今日', kana: 'きょう', translation: 'hoje'),
    ]),
  ],
  sources: [],
);

Future<LessonPack> loadTestPack() async => testPack;

String lessonFile(String title, int words) => jsonEncode({
      'tipo': 'licao',
      'versao_formato': 1,
      'titulo': title,
      'idioma': 'ja',
      'palavras': [
        for (var i = 1; i <= words; i++) {'escrita': '語$i', 'kana': 'ご', 'traducao': 'palavra $i'},
      ],
    });

Future<void> openLessons(WidgetTester tester) async {
  await tapTab(tester, HomeTab.lessons);
  await tester.pumpAndSettle();
}

/// Os títulos na ordem em que aparecem na tela, de cima para baixo.
List<String> titlesOnScreen(WidgetTester tester, List<String> titles) {
  final shown = [for (final t in titles) (t, tester.getTopLeft(find.text(t)).dy)]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (t, _) in shown) t];
}

/// O ListTile da lição [title].
Finder tileOf(String title) => find.ancestor(of: find.text(title), matching: find.byType(ListTile));

void main() {
  setUp(resetPrefs);

  testWidgets('LES-01 tela lista as lições em ordem', (tester) async {
    await pumpApp(tester, openDb(), loadLessonPack: loadTestPack);
    await openLessons(tester);

    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Lições')), findsOneWidget);
    const titles = ['Lição 1 - Cumprimentos', 'Lição 2 - Números', 'Lição 3 - Tempo'];
    expect(titlesOnScreen(tester, titles), titles);
    expect(find.descendant(of: tileOf(titles[0]), matching: find.text('2 palavras')), findsOneWidget);
    expect(find.descendant(of: tileOf(titles[1]), matching: find.text('3 palavras')), findsOneWidget);
    expect(find.descendant(of: tileOf(titles[2]), matching: find.text('1 palavra')), findsOneWidget);
    expect(find.text('Concluída'), findsNothing);
  });

  testWidgets('LES-01 tela lista as lições do pacote embutido', (tester) async {
    final asset = jsonDecode(File('assets/lessons/pack_ja_v1.json').readAsStringSync()) as Map<String, Object?>;
    final first = ((asset['licoes'] as List).first as Map<String, Object?>)['titulo'] as String;
    final second = ((asset['licoes'] as List)[1] as Map<String, Object?>)['titulo'] as String;

    await pumpApp(tester, openDb());
    await tapTab(tester, HomeTab.lessons);
    await tester.pump();
    // O asset é lido de verdade, fora do relógio falso.
    for (var i = 0; i < 50 && find.text(first).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(titlesOnScreen(tester, [first, second]), [first, second]);
    expect(find.descendant(of: tileOf(first), matching: find.text('10 palavras')), findsOneWidget);
  });

  testWidgets('LES-02 tela mostra importadas no fim', (tester) async {
    final db = openDb();
    final import = LessonImportService(db, testPack);
    await tester.runAsync(() async {
      await import.importLesson(lessonFile('Do PDF da TUFS', 4));
      await import.importLesson(lessonFile('Sobre comida', 2));
    });

    await pumpApp(tester, db, loadLessonPack: loadTestPack);
    await openLessons(tester);

    const titles = ['Lição 1 - Cumprimentos', 'Lição 2 - Números', 'Lição 3 - Tempo', 'Do PDF da TUFS', 'Sobre comida'];
    expect(titlesOnScreen(tester, titles), titles);
    expect(find.descendant(of: tileOf('Do PDF da TUFS'), matching: find.text('4 palavras')), findsOneWidget);
    expect(find.descendant(of: tileOf('Sobre comida'), matching: find.text('2 palavras')), findsOneWidget);
  });

  testWidgets('LES-03 tela marca lição concluída', (tester) async {
    final db = openDb();
    await tester.runAsync(() async {
      await LessonImportService(db, testPack).importLesson(lessonFile('Sobre comida', 2));
      final key = (await LessonRepository(db, testPack).list()).last.key;
      for (final done in ['pack:2', key]) {
        await db.into(db.completedLessons).insert(
              CompletedLessonsCompanion.insert(lessonKey: done, completedAt: DateTime(2026, 11, 11)),
            );
      }
    });

    await pumpApp(tester, db, loadLessonPack: loadTestPack);
    await openLessons(tester);

    expect(find.text('Concluída'), findsNWidgets(2));
    expect(find.descendant(of: tileOf('Lição 2 - Números'), matching: find.text('Concluída')), findsOneWidget);
    expect(find.descendant(of: tileOf('Sobre comida'), matching: find.text('Concluída')), findsOneWidget);
    expect(find.descendant(of: tileOf('Lição 1 - Cumprimentos'), matching: find.text('Concluída')), findsNothing);
    expect(find.descendant(of: tileOf('Lição 3 - Tempo'), matching: find.text('Concluída')), findsNothing);
  });

  testWidgets('LOBBY-31 entrar na lição grava a última aberta', (tester) async {
    final db = openDb();
    await pumpApp(tester, db, loadLessonPack: loadTestPack);
    await openLessons(tester);
    final prefs = await SharedPreferences.getInstance();
    expect(await LastLessonStore(db, prefs).key(), isNull);

    // Entrar na lição 2 a grava.
    await tester.tap(find.text('Lição 2 - Números'));
    await tester.pumpAndSettle();
    expect(find.byType(LessonPage), findsOneWidget);
    expect(await LastLessonStore(db, prefs).key(), 'pack:2');

    // Sair sem terminar e entrar na lição 3 substitui a anterior.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lição 3 - Tempo'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Lição 3 - Tempo')), findsOneWidget);
    expect(await LastLessonStore(db, prefs).key(), 'pack:3');
  });

  testWidgets('LES-01 tela de lições cabe em 360 px no tema escuro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = openDb();
    await tester.runAsync(() async {
      await db.into(db.completedLessons).insert(
            CompletedLessonsCompanion.insert(lessonKey: 'pack:1', completedAt: DateTime(2026, 11, 11)),
          );
    });

    await pumpApp(tester, db, loadLessonPack: loadTestPack);
    await openLessons(tester);

    expect(tester.takeException(), isNull);
    expect(Theme.of(tester.element(find.text('Lição 1 - Cumprimentos'))).brightness, Brightness.dark);
    expect(tester.getRect(find.text('Concluída')).right, lessThanOrEqualTo(360));
  });
  testWidgets('LES-05 botão não cobre a última lição', (tester) async {
    // Celular de 360 x 640 com a barra de navegação do Android embaixo (48 px).
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.reset);
    final pack = LessonPack(
      lessons: [
        for (var i = 1; i <= 30; i++)
          Lesson(title: 'Lição $i', language: 'ja', words: const [
            LessonWord(writing: '一', kana: 'いち', translation: 'um'),
          ]),
      ],
      sources: const [],
    );
    await pumpApp(tester, openDb(), loadLessonPack: () async => pack);
    await openLessons(tester);

    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();

    final last = tester.getRect(tileOf('Lição 30'));
    final button = tester.getRect(find.byType(FloatingActionButton));
    expect(last.bottom, lessThanOrEqualTo(button.top), reason: 'última lição $last, botão $button');
  });

  testWidgets('PACK2-01 tela mostra as lições 31 a 60 depois da 30 e antes das importadas', (tester) async {
    final t30 = assetLessonTitle('pack_ja_v1.json', 29);
    final t31 = assetLessonTitle('pack_ja_v2.json', 0);
    final t59 = assetLessonTitle('pack_ja_v2.json', 28);
    final t60 = assetLessonTitle('pack_ja_v2.json', 29);
    expect([t30, t31, t60], everyElement(isNotEmpty));
    expect(t30, startsWith('Lição 30 - '));
    expect(t31, startsWith('Lição 31 - '));
    expect(t60, startsWith('Lição 60 - '));
    final db = openDb();
    await tester.runAsync(() async {
      final pack = await loadBundledLessonPack();
      await LessonImportService(db, pack).importLesson(lessonFile('Sobre comida', 2));
    });

    await openBundledLessons(tester, db);

    await scrollTo(tester, t31);
    expect(find.text(t30), findsOneWidget);
    expect(tester.getRect(tileOf(t31)).top, closeTo(tester.getRect(tileOf(t30)).bottom, 1));

    // No fim da lista: a 59, a 60 e a importada.
    await tester.drag(find.byType(ListView), const Offset(0, -100000));
    await tester.pumpAndSettle();
    expect(find.text(t60), findsOneWidget);
    expect(tester.getRect(tileOf(t60)).top, closeTo(tester.getRect(tileOf(t59)).bottom, 1));
    expect(tester.getRect(tileOf('Sobre comida')).top, closeTo(tester.getRect(tileOf(t60)).bottom, 1));
    expect(find.descendant(of: tileOf(t60), matching: find.text('10 palavras')), findsOneWidget);
  });

  testWidgets('PACK2-05 lição 1 continua concluída e a 31 não', (tester) async {
    final t1 = assetLessonTitle('pack_ja_v1.json', 0);
    final t31 = assetLessonTitle('pack_ja_v2.json', 0);
    final db = openDb();
    await tester.runAsync(() async {
      await db.into(db.completedLessons).insert(
            CompletedLessonsCompanion.insert(lessonKey: 'pack:1', completedAt: DateTime(2026, 11, 11)),
          );
    });

    await openBundledLessons(tester, db);

    expect(find.descendant(of: tileOf(t1), matching: find.text('Concluída')), findsOneWidget);
    await scrollTo(tester, t31);
    expect(find.descendant(of: tileOf(t31), matching: find.text('Concluída')), findsNothing);
    expect(find.text('Concluída'), findsNothing, reason: 'só a lição 1 está concluída');
  });
}

/// Título da lição [index] (a partir de 0) no asset [file].
String assetLessonTitle(String file, int index) {
  final asset = jsonDecode(File('assets/lessons/$file').readAsStringSync()) as Map<String, Object?>;
  return ((asset['licoes'] as List)[index] as Map<String, Object?>)['titulo'] as String;
}

/// Abre a tela Lições com os pacotes embutidos, lidos de verdade.
Future<void> openBundledLessons(WidgetTester tester, AppDatabase db) async {
  final first = assetLessonTitle('pack_ja_v1.json', 0);
  await pumpApp(tester, db);
  await tapTab(tester, HomeTab.lessons);
  await tester.pump();
  for (var i = 0; i < 50 && find.text(first).evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
  expect(find.text(first), findsOneWidget);
}

/// Rola a lista aos poucos até a lição [title] entrar inteira na tela.
Future<void> scrollTo(WidgetTester tester, String title) async {
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  for (var i = 0; i < 200; i++) {
    final shown = find.text(title).evaluate().isNotEmpty && tester.getRect(tileOf(title)).bottom <= height;
    if (shown) return;
    await tester.drag(find.byType(ListView), const Offset(0, -50));
    await tester.pumpAndSettle();
  }
  fail('lição "$title" não apareceu');
}
