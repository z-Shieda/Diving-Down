import 'dart:convert';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

AppDatabase openDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

Map<String, Object?> lessonJson(String title, List<(String, String, String)> words) => {
      'tipo': 'licao',
      'versao_formato': 1,
      'titulo': title,
      'idioma': 'ja',
      'palavras': [
        for (final (writing, kana, translation) in words)
          {'escrita': writing, 'kana': kana, 'traducao': translation},
      ],
    };

/// Pacote de teste: 3 lições com 2, 3 e 1 palavras.
String testPack() => jsonEncode({
      'pacote': 'teste',
      'fontes': [
        {'nome': 'JMdict', 'licenca': 'CC BY-SA 4.0', 'site': 'https://www.edrdg.org'},
        {'nome': 'Tatoeba', 'licenca': 'CC BY 2.0 FR', 'site': 'https://tatoeba.org'},
      ],
      'licoes': [
        lessonJson('Lição 1 - Cumprimentos', [('おはよう', 'おはよう', 'bom dia'), ('今晩は', 'こんばんは', 'boa noite')]),
        lessonJson('Lição 2 - Números', [('一', 'いち', 'um'), ('二', 'に', 'dois'), ('三', 'さん', 'três')]),
        lessonJson('Lição 3 - Tempo', [('今日', 'きょう', 'hoje')]),
      ],
    });

final createdAt = DateTime(2026, 11, 11, 10);

/// Grava uma lição importada com as palavras em [positions] fora de ordem.
Future<int> insertImported(AppDatabase db, String title, List<(int, String, String, String)> words) async {
  final id = await db.into(db.lessons).insert(LessonsCompanion.insert(
        title: title,
        language: 'ja',
        createdAt: createdAt,
      ));
  for (final (position, writing, kana, translation) in words) {
    await db.into(db.lessonWords).insert(LessonWordsCompanion.insert(
          lessonId: id,
          position: position,
          writing: writing,
          kana: kana,
          translation: translation,
        ));
  }
  return id;
}

Future<void> complete(AppDatabase db, String key) =>
    db.into(db.completedLessons).insert(CompletedLessonsCompanion.insert(lessonKey: key, completedAt: createdAt));

void main() {
  test('LES-01 repositório ordena as lições do pacote com o número de palavras', () async {
    final repo = LessonRepository(openDb(), LessonPack.parse(testPack()));

    final list = await repo.list();

    expect(list.map((e) => (e.key, e.title, e.wordCount, e.completed)), [
      ('pack:1', 'Lição 1 - Cumprimentos', 2, false),
      ('pack:2', 'Lição 2 - Números', 3, false),
      ('pack:3', 'Lição 3 - Tempo', 1, false),
    ]);
  });

  test('LES-02 repositório põe as importadas depois do pacote, na ordem de importação', () async {
    final db = openDb();
    final first = await insertImported(db, 'Do PDF', [(0, '駅', 'えき', 'estação'), (1, '電車', 'でんしゃ', 'trem')]);
    final second = await insertImported(db, 'Sobre comida', [(0, '水', 'みず', 'água')]);
    final repo = LessonRepository(db, LessonPack.parse(testPack()));

    final list = await repo.list();

    expect(list.map((e) => (e.key, e.title, e.wordCount)), [
      ('pack:1', 'Lição 1 - Cumprimentos', 2),
      ('pack:2', 'Lição 2 - Números', 3),
      ('pack:3', 'Lição 3 - Tempo', 1),
      ('imported:$first', 'Do PDF', 2),
      ('imported:$second', 'Sobre comida', 1),
    ]);
  });

  test('LES-03 repositório marca só as lições concluídas', () async {
    final db = openDb();
    final first = await insertImported(db, 'Do PDF', [(0, '駅', 'えき', 'estação')]);
    final second = await insertImported(db, 'Sobre comida', [(0, '水', 'みず', 'água')]);
    await complete(db, 'pack:2');
    await complete(db, 'imported:$second');
    final repo = LessonRepository(db, LessonPack.parse(testPack()));

    final list = await repo.list();

    expect(list.map((e) => (e.key, e.completed)), [
      ('pack:1', false),
      ('pack:2', true),
      ('pack:3', false),
      ('imported:$first', false),
      ('imported:$second', true),
    ]);
  });

  test('LES-01 repositório abre a lição do pacote e a importada com as palavras em ordem', () async {
    final db = openDb();
    final id = await insertImported(db, 'Do PDF', [
      (1, '電車', 'でんしゃ', 'trem'),
      (0, '駅', 'えき', 'estação'),
      (2, '切符', 'きっぷ', 'bilhete'),
    ]);
    final repo = LessonRepository(db, LessonPack.parse(testPack()));

    final pack = await repo.load('pack:2');
    expect(pack.title, 'Lição 2 - Números');
    expect(pack.words.map((w) => (w.writing, w.kana, w.translation)), [
      ('一', 'いち', 'um'),
      ('二', 'に', 'dois'),
      ('三', 'さん', 'três'),
    ]);

    final imported = await repo.load('imported:$id');
    expect(imported.title, 'Do PDF');
    expect(imported.words.map((w) => (w.writing, w.kana, w.translation)), [
      ('駅', 'えき', 'estação'),
      ('電車', 'でんしゃ', 'trem'),
      ('切符', 'きっぷ', 'bilhete'),
    ]);

    await expectLater(repo.load('pack:4'), throwsArgumentError);
    await expectLater(repo.load('pack:0'), throwsArgumentError);
    await expectLater(repo.load('imported:${id + 1}'), throwsArgumentError);
    await expectLater(repo.load('outra'), throwsArgumentError);
  });

  test('LES-04 pacote é lido do texto, com lições e fontes', () {
    final pack = LessonPack.parse(testPack());

    expect(pack.lessons.map((l) => (l.title, l.words.length)), [
      ('Lição 1 - Cumprimentos', 2),
      ('Lição 2 - Números', 3),
      ('Lição 3 - Tempo', 1),
    ]);
    expect(pack.sources.map((s) => (s.name, s.license, s.site)), [
      ('JMdict', 'CC BY-SA 4.0', 'https://www.edrdg.org'),
      ('Tatoeba', 'CC BY 2.0 FR', 'https://tatoeba.org'),
    ]);
  });
}
