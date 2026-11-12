import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_import_service.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
  await tester.tap(find.byTooltip('Lições'));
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

    expect(find.text('Lições'), findsOneWidget);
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
    await tester.tap(find.byTooltip('Lições'));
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
}
