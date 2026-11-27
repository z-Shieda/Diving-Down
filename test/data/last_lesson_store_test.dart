import 'package:diving_down/data/database.dart';
import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

AppDatabase openDb() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  return db;
}

Future<Map<String, String>> syncState(AppDatabase db) async =>
    {for (final r in await db.select(db.syncState).get()) r.key: r.value};

void main() {
  test('LOBBY-31 entrar na lição grava a última aberta', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = openDb();

    // Vazio: nenhuma lição aberta ainda.
    expect(await LastLessonStore(db, prefs).key(), isNull);

    // Gravar.
    await LastLessonStore(db, prefs).remember('pack:2');
    expect(await LastLessonStore(db, prefs).key(), 'pack:2');

    // Substituir a anterior.
    final store = LastLessonStore(db, prefs);
    await store.remember('imported:7');
    expect(await store.key(), 'imported:7');
    expect(await LastLessonStore(db, prefs).key(), 'imported:7');
  });

  test('LOBBY-35 última lição fora da exportação', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = openDb();
    await LastLessonStore(db, prefs).remember('imported:42');

    // Fica no aparelho, em SyncState (004, DATA-05); não mais no SharedPreferences.
    expect((await syncState(db))['lastLesson'], 'imported:42');
    expect(prefs.getString('lastOpenedLesson'), isNull);

    // O arquivo de exportação não leva a chave nem a lição.
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await CardService(db).add(deck.id, 'ありがとう', 'obrigado', 'arigatou');
    final file = await ExportService(db).exportDeck(deck.id);
    expect(file, isNot(contains('lastLesson')));
    expect(file, isNot(contains('lastOpenedLesson')));
    expect(file, isNot(contains('imported:42')));
  });

  test('DATA-05 abrir lição grava lastLesson e lastLessonAt no banco', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = openDb();
    final first = DateTime.utc(2026, 11, 20, 8);
    final second = DateTime.utc(2026, 11, 21, 19, 30);

    await LastLessonStore(db, prefs, now: () => first).remember('pack:3');
    expect(await syncState(db), {'lastLesson': 'pack:3', 'lastLessonAt': '${first.millisecondsSinceEpoch}'});

    await LastLessonStore(db, prefs, now: () => second).remember('pack:4');
    expect(await syncState(db), {'lastLesson': 'pack:4', 'lastLessonAt': '${second.millisecondsSinceEpoch}'});
    expect(prefs.getKeys(), isEmpty);
  });

  test('DATA-05 lição guardada nas preferências passa para o banco na primeira leitura', () async {
    SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'pack:2'});
    final prefs = await SharedPreferences.getInstance();
    final db = openDb();

    expect(await LastLessonStore(db, prefs).key(), 'pack:2');

    // Sem data conhecida: lastLessonAt 0, perde para a de qualquer aparelho.
    expect(await syncState(db), {'lastLesson': 'pack:2', 'lastLessonAt': '0'});
    expect(prefs.getString('lastOpenedLesson'), isNull);
    expect(await LastLessonStore(db, prefs).key(), 'pack:2');
  });

  test('DATA-05 lição importada guardada como imported:<id> passa a imported:<uuid>', () async {
    final db = openDb();
    final lesson = await db.into(db.lessons).insertReturning(
        LessonsCompanion.insert(title: 'Do PDF', language: 'ja', createdAt: DateTime(2026, 11, 1)));
    SharedPreferences.setMockInitialValues({'lastOpenedLesson': 'imported:${lesson.id}'});
    final prefs = await SharedPreferences.getInstance();

    expect(await LastLessonStore(db, prefs).key(), 'imported:${lesson.uuid}');
    expect((await syncState(db))['lastLesson'], 'imported:${lesson.uuid}');
  });

  test('DATA-05 o banco vale mais que uma preferência antiga que sobrou', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = openDb();
    await LastLessonStore(db, prefs).remember('pack:5');
    await prefs.setString('lastOpenedLesson', 'pack:1');

    expect(await LastLessonStore(db, prefs).key(), 'pack:5');
  });
}
