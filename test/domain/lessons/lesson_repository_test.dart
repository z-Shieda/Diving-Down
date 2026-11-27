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
/// Devolve o uuid da lição: a chave é `imported:<uuid>` desde a 004.
Future<String> insertImported(AppDatabase db, String title, List<(int, String, String, String)> words) async {
  final lesson = await db.into(db.lessons).insertReturning(LessonsCompanion.insert(
        title: title,
        language: 'ja',
        createdAt: createdAt,
      ));
  final id = lesson.id;
  for (final (position, writing, kana, translation) in words) {
    await db.into(db.lessonWords).insert(LessonWordsCompanion.insert(
          lessonId: id,
          position: position,
          writing: writing,
          kana: kana,
          translation: translation,
        ));
  }
  return lesson.uuid;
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
    await expectLater(repo.load('imported:${newUuid()}'), throwsArgumentError);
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

  /// Segundo pacote de teste: 2 lições e as fontes JMdict (repetida) e KANJIDIC.
  String secondPack() => jsonEncode({
        'pacote': 'teste 2',
        'fontes': [
          {'nome': 'KANJIDIC', 'licenca': 'CC BY-SA 4.0', 'site': 'https://www.edrdg.org/kanjidic'},
          {'nome': 'JMdict', 'licenca': 'outra', 'site': 'https://outro.example'},
        ],
        'licoes': [
          lessonJson('Lição 31 - Casa', [('家', 'いえ', 'casa'), ('窓', 'まど', 'janela')]),
          lessonJson('Lição 32 - Cores', [('赤', 'あか', 'vermelho'), ('青', 'あお', 'azul')]),
        ],
      });

  /// Primeiro pacote com 2 lições (as duas primeiras do pacote de teste).
  LessonPack firstPack() {
    final p = LessonPack.parse(testPack());
    return LessonPack(lessons: p.lessons.take(2).toList(), sources: p.sources);
  }

  test('PACK2-01 pacotes somados ficam em sequência e as importadas no fim', () async {
    final db = openDb();
    final imported = await insertImported(db, 'Do PDF', [(0, '駅', 'えき', 'estação')]);
    final repo = LessonRepository(db, LessonPack.combine([firstPack(), LessonPack.parse(secondPack())]));

    final list = await repo.list();

    expect(list.map((e) => (e.key, e.title, e.wordCount)), [
      ('pack:1', 'Lição 1 - Cumprimentos', 2),
      ('pack:2', 'Lição 2 - Números', 3),
      ('pack:3', 'Lição 31 - Casa', 2),
      ('pack:4', 'Lição 32 - Cores', 2),
      ('imported:$imported', 'Do PDF', 1),
    ]);
    final third = await repo.load('pack:3');
    expect(third.words.map((w) => (w.writing, w.kana, w.translation)), [('家', 'いえ', 'casa'), ('窓', 'まど', 'janela')]);
  });

  test('PACK2-05 lições concluídas de 1 a 30 continuam concluídas', () async {
    final db = openDb();
    await complete(db, 'pack:1');
    await complete(db, 'pack:2');
    final before = await LessonRepository(db, firstPack()).list();
    expect(before.map((e) => (e.key, e.completed)), [('pack:1', true), ('pack:2', true)]);

    final repo = LessonRepository(db, LessonPack.combine([firstPack(), LessonPack.parse(secondPack())]));

    expect((await repo.list()).map((e) => (e.key, e.title, e.completed)), [
      ('pack:1', 'Lição 1 - Cumprimentos', true),
      ('pack:2', 'Lição 2 - Números', true),
      ('pack:3', 'Lição 31 - Casa', false),
      ('pack:4', 'Lição 32 - Cores', false),
    ]);
  });

  test('PACK2-01 fontes somadas aparecem uma vez por nome, na ordem', () {
    final pack = LessonPack.combine([firstPack(), LessonPack.parse(secondPack())]);

    expect(pack.sources.map((s) => (s.name, s.license, s.site)), [
      ('JMdict', 'CC BY-SA 4.0', 'https://www.edrdg.org'),
      ('Tatoeba', 'CC BY 2.0 FR', 'https://tatoeba.org'),
      ('KANJIDIC', 'CC BY-SA 4.0', 'https://www.edrdg.org/kanjidic'),
    ]);
  });
}
