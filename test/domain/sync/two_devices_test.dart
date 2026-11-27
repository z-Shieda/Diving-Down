import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/export_service.dart';
import 'package:diving_down/domain/import_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/scheduler.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_cloud_file.dart';
import 'sync_device.dart';

/// Os Independent Tests das histórias da spec, com dois bancos e um só arquivo na nuvem.
void main() {
  late FakeCloudFile cloud;
  late TestDevice android;
  late TestDevice windows;

  setUp(() async {
    cloud = FakeCloudFile();
    android = await TestDevice(cloud).connected();
    windows = await TestDevice(cloud).connected();
  });
  tearDown(() async {
    await android.close();
    await windows.close();
  });

  Future<Card> cardNamed(TestDevice d, String front) =>
      (d.db.select(d.db.cards)..where((c) => c.front.equals(front))).getSingle();

  Future<CardSchedule> scheduleOf(TestDevice d, String front) async {
    final card = await cardNamed(d, front);
    return Scheduler.fromHistory(await (d.db.select(d.db.reviews)..where((r) => r.cardId.equals(card.id))).get());
  }

  test('SYNC-01 história: revisão no Android aparece no Windows com a mesma agenda', () async {
    final deck = await DeckService(android.db).create('Japonês N5', DeckLanguage.ja);
    final card = await CardService(android.db).add(deck.id, '今日', 'hoje', 'きょう');
    await ReviewService(android.db, now: () => DateTime(2026, 11, 20, 9)).record(card.id, Grade.good);
    expect((await android.sync()).ok, isTrue);
    await ReviewService(android.db, now: () => DateTime(2026, 11, 21, 9)).record(card.id, Grade.easy);
    expect((await android.sync()).ok, isTrue);

    // Abrir o app no Windows sincroniza e traz a mesma agenda.
    final outcome = await windows.sync();

    expect(outcome.ok, isTrue);
    expect(outcome.changed, isTrue);
    final there = await scheduleOf(windows, '今日');
    final here = await scheduleOf(android, '今日');
    expect((there.nextDate, there.state.interval, there.state.ease), (here.nextDate, here.state.interval, here.state.ease));
  });

  test('MRG-01 história: modo avião nos dois, as duas revisões e o nome mais recente', () async {
    final deck = await DeckService(android.db).create('Japonês N5', DeckLanguage.ja);
    await CardService(android.db).add(deck.id, 'A', 'a', null);
    await CardService(android.db).add(deck.id, 'B', 'b', null);
    await android.sync();
    await windows.sync();

    // Offline nos dois: Android revisa A e renomeia o deck; Windows revisa B e edita A.
    await ReviewService(android.db).record((await cardNamed(android, 'A')).id, Grade.good);
    await ReviewService(windows.db).record((await cardNamed(windows, 'B')).id, Grade.hard);
    await CardService(windows.db).update((await cardNamed(windows, 'A')).id, 'A', 'a editado', null);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final deckThere = (await windows.db.select(windows.db.decks).get()).single;
    expect(deckThere.uuid, deck.uuid);
    await DeckService(android.db).rename(deck.id, 'Japonês N5 (renomeado)');

    await android.sync();
    await windows.sync();
    await android.sync();

    for (final d in [android, windows]) {
      expect((await d.db.select(d.db.reviews).get()).length, 2);
      expect((await d.db.select(d.db.decks).get()).single.name, 'Japonês N5 (renomeado)');
      expect((await cardNamed(d, 'A')).back, 'a editado');
    }
    // Os dois bancos têm o mesmo conteúdo; só muda quem leu.
    String content(String dump) => dump.replaceFirst(RegExp(r'"gravado_por":"[^"]*"'), '');
    expect(content(await android.dump()), content(await windows.dump()));
  });

  test('DATA-01 história: 日 três vezes e sequência de dois dias nos dois', () async {
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));
    WritingHistoryService history(TestDevice d) => WritingHistoryService(d.db, KanjiDictionary.parse('{"kanji": {}}'));
    await history(android).recordCandidate('日', yesterday);
    await history(android).recordCandidate('日', yesterday);
    await history(windows).recordCandidate('日', today);

    await android.sync();
    await windows.sync();
    await android.sync();

    for (final d in [android, windows]) {
      final entry = (await history(d).list()).single;
      expect(entry.count, 3);
      expect(StudyDays.dayOf(entry.lastWrittenAt), StudyDays.dayOf(today));
      expect((await StudyDays(d.db).streak()).current, 2);
    }
  });

  test('FIRST-02 história: o mesmo exportado nos dois vira um deck com as revisões dos dois', () async {
    final source = await DeckService(android.db).create('Exportado', DeckLanguage.ja);
    for (final f in ['一', '二', '三']) {
      await CardService(android.db).add(source.id, f, 'número', null);
    }
    await ReviewService(android.db, now: () => DateTime(2026, 11, 1, 9)).record((await cardNamed(android, '一')).id, Grade.good);
    final file = await ExportService(android.db).exportDeck(source.id);
    await DeckService(android.db).delete(source.id);
    await android.db.delete(android.db.tombstones).go();
    // O mesmo arquivo importado nos dois, e cartões diferentes revisados em cada um.
    await ImportService(android.db).importDeck(file);
    await ImportService(windows.db).importDeck(file);
    await ReviewService(android.db).record((await cardNamed(android, '二')).id, Grade.good);
    await ReviewService(windows.db).record((await cardNamed(windows, '三')).id, Grade.easy);

    await android.sync();
    await windows.sync();
    await android.sync();

    for (final d in [android, windows]) {
      expect((await d.db.select(d.db.decks).get()).map((x) => x.name), ['Exportado']);
      expect((await d.db.select(d.db.cards).get()).length, 3);
      // A revisão do exportado (一) uma vez só, mais a de cada aparelho.
      expect((await d.db.select(d.db.reviews).get()).length, 3);
    }
  });
}
