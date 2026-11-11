import 'dart:convert';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/lessons/lesson_file.dart';
import 'package:diving_down/domain/lessons/lesson_import_service.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const pack = LessonPack(
  lessons: [
    Lesson(title: 'Lição 1 - Cumprimentos', language: 'ja', words: [
      LessonWord(writing: 'おはよう', kana: 'おはよう', translation: 'bom dia'),
    ]),
    Lesson(title: 'Lição 2 - Números', language: 'ja', words: [
      LessonWord(writing: '一', kana: 'いち', translation: 'um'),
    ]),
  ],
  sources: [],
);

String lessonFile(String title) => jsonEncode({
      'tipo': 'licao',
      'versao_formato': 1,
      'titulo': title,
      'idioma': 'ja',
      'palavras': [
        {
          'escrita': '今日',
          'kana': 'きょう',
          'traducao': 'hoje',
          'exemplo': '今日は暑いです。',
          'exemplo_traducao': 'Hoje está quente.',
        },
        {'escrita': '水', 'kana': 'みず', 'traducao': 'água'},
        {'escrita': 'ありがとう', 'kana': 'ありがとう', 'traducao': 'obrigado'},
      ],
    });

void main() {
  late AppDatabase db;
  late LessonImportService service;
  late LessonRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    service = LessonImportService(db, pack, now: () => DateTime(2026, 11, 11, 10));
    repository = LessonRepository(db, pack);
  });

  test('LFILE-01 lição importada entra no fim da lista', () async {
    final first = await service.importLesson(lessonFile('Do PDF da TUFS'));
    final second = await service.importLesson(lessonFile('Sobre comida'));

    final list = await repository.list();
    expect(list.map((e) => e.title), ['Lição 1 - Cumprimentos', 'Lição 2 - Números', 'Do PDF da TUFS', 'Sobre comida']);
    expect(list[2].key, first.key);
    expect(list[3].key, second.key);
    expect(first.key, startsWith('imported:'));
    expect(list[2].wordCount, 3);
    expect(list[2].completed, isFalse);

    final lesson = await repository.load(first.key);
    expect(lesson.title, 'Do PDF da TUFS');
    expect(lesson.words.map((w) => w.writing), ['今日', '水', 'ありがとう']);
    expect(lesson.words.map((w) => w.kana), ['きょう', 'みず', 'ありがとう']);
    expect(lesson.words.map((w) => w.translation), ['hoje', 'água', 'obrigado']);
    expect(lesson.words[0].example, '今日は暑いです。');
    expect(lesson.words[0].exampleTranslation, 'Hoje está quente.');
    expect(lesson.words[1].example, isNull);
    expect(lesson.words[1].exampleTranslation, isNull);
  });

  test('LFILE-04 título repetido vira cópia', () async {
    final a = await service.importLesson(lessonFile('Sobre comida'));
    final b = await service.importLesson(lessonFile('Sobre comida'));
    final c = await service.importLesson(lessonFile('  sobre COMIDA '));

    expect(a.title, 'Sobre comida');
    expect(b.title, 'Sobre comida (cópia)');
    expect(c.title, 'sobre COMIDA (cópia 2)');
    expect((await repository.list()).skip(2).map((e) => e.title), [a.title, b.title, c.title]);
  });

  test('LFILE-04 título igual a uma lição do pacote vira cópia', () async {
    final imported = await service.importLesson(lessonFile('Lição 2 - Números'));

    expect(imported.title, 'Lição 2 - Números (cópia)');
    expect((await repository.list()).last.title, 'Lição 2 - Números (cópia)');
  });

  test('LFILE-02 arquivo inválido não grava nada', () async {
    await service.importLesson(lessonFile('Sobre comida'));
    final bad = jsonDecode(lessonFile('Ruim')) as Map<String, Object?>;
    (bad['palavras'] as List)[2] = {'escrita': '猫', 'kana': 'ねこ', 'traducao': ' '};

    await expectLater(
      service.importLesson(jsonEncode(bad)),
      throwsA(isA<RuleError>()
          .having((e) => e.importReason, 'importReason', ImportReason.lessonWordFieldsEmpty)
          .having((e) => e.detail, 'detail', '3')),
    );
    await expectLater(service.importLesson('não é json'), throwsA(isA<RuleError>()));

    expect((await db.select(db.lessons).get()).map((l) => l.title), ['Sobre comida']);
    expect(await db.select(db.lessonWords).get(), hasLength(3));
  });
}
