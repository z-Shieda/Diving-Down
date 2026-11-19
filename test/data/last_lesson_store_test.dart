import 'package:diving_down/data/database.dart';
import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('LOBBY-31 entrar na lição grava a última aberta', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Vazio: nenhuma lição aberta ainda.
    expect(LastLessonStore(prefs).key, isNull);

    // Gravar.
    await LastLessonStore(prefs).remember('pack:2');
    expect(LastLessonStore(prefs).key, 'pack:2');

    // Substituir a anterior.
    final store = LastLessonStore(prefs);
    await store.remember('imported:7');
    expect(store.key, 'imported:7');
    expect(LastLessonStore(prefs).key, 'imported:7');
  });

  test('LOBBY-35 última lição fora da exportação', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await LastLessonStore(prefs).remember('imported:42');

    // Fica no aparelho, na chave lastOpenedLesson do SharedPreferences.
    expect(prefs.getString('lastOpenedLesson'), 'imported:42');

    // O arquivo de exportação não leva a chave nem a lição.
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    await CardService(db).add(deck.id, 'ありがとう', 'obrigado', 'arigatou');
    final file = await ExportService(db).exportDeck(deck.id);
    expect(file, isNot(contains('lastOpenedLesson')));
    expect(file, isNot(contains('imported:42')));
  });
}
