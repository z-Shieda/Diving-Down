import 'dart:io';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/import_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/sync/sync_backup.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_merge.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_fixtures.dart';

void main() {
  late AppDatabase db;
  late Directory base;
  late SyncStore store;
  var clock = DateTime(2026, 11, 27, 10, 15, 30);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = SyncStore(db);
    base = Directory.systemTemp.createTempSync('dd_backup_');
    clock = DateTime(2026, 11, 27, 10, 15, 30);
  });
  tearDown(() async {
    await db.close();
    base.deleteSync(recursive: true);
  });

  SyncBackup backup() => SyncBackup(db, () async => base, now: () => clock);

  Directory root() => Directory('${base.path}/${SyncBackup.folder}');

  List<String> folders() => root().existsSync()
      ? ([for (final e in root().listSync()) if (e is Directory) e.uri.pathSegments.where((s) => s.isNotEmpty).last]..sort())
      : const [];

  /// Deck com [n] cartões, cada um com uma revisão.
  Future<(Deck, List<Card>)> deckWith(String name, int n) async {
    final deck = await DeckService(db).create(name, DeckLanguage.ja);
    final cards = <Card>[];
    for (var i = 0; i < n; i++) {
      final c = await CardService(db).add(deck.id, 'frente $i', 'verso $i', null);
      await ReviewService(db).record(c.id, Grade.good);
      cards.add(c);
    }
    return (deck, cards);
  }

  Future<MergeResult> withMarks(List<SyncTombstone> marks) async => SyncMerge.merge(
      await store.readSnapshot(), SyncDocument(writtenBy: 'outro', tombstones: marks),
      deviceId: await db.deviceId(), firstSync: false);

  test('ERR-09 backup antes de apagar muito', () async {
    final (_, cards) = await deckWith('Japonês N5', 5);
    // O arquivo da nuvem apaga 2 de 5 cartões (40%).
    final result = await withMarks([mark('card', cards[0].uuid, 1), mark('card', cards[1].uuid, 1)]);

    expect(await backup().beforeApply(result), isTrue);

    final file = File('${root().path}/2026-11-27_10-15-30/Japonês N5.json');
    expect(file.existsSync(), isTrue);
    // O backup existe antes do apagamento e continua depois.
    await store.apply(result);
    expect((await db.select(db.cards).get()).length, 3);
    expect(file.existsSync(), isTrue);
    expect(await store.read('lastBackupAt'), '${clock.millisecondsSinceEpoch}');

    // Restaurar = Importar o arquivo: volta com os 5 cartões e as revisões.
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final restored = await ImportService(other).importDeck(await file.readAsString());
    expect(restored.name, 'Japonês N5');
    expect((await other.select(other.cards).get()).map((c) => c.front).toSet(), {for (var i = 0; i < 5; i++) 'frente $i'});
    expect((await other.select(other.reviews).get()).length, 5);
  });

  test('ERR-09 deck apagado inteiro também grava backup', () async {
    final (deck, _) = await deckWith('Kanji', 2);
    await deckWith('Fica', 2);

    expect(await backup().beforeApply(await withMarks([mark('deck', deck.uuid, 1)])), isTrue);

    expect(root().listSync().whereType<Directory>().single.listSync().map((f) => f.uri.pathSegments.last), ['Kanji.json']);
  });

  test('ERR-09 até 20% dos cartões não grava backup', () async {
    final (_, cards) = await deckWith('Japonês N5', 5);

    expect(await backup().beforeApply(await withMarks([mark('card', cards[0].uuid, 1)])), isFalse);

    expect(root().existsSync(), isFalse);
    expect(await store.read('lastBackupAt'), isNull);
  });

  test('ERR-09 ficam as 3 pastas mais novas', () async {
    final (_, cards) = await deckWith('Japonês N5', 2);
    final result = await withMarks([mark('card', cards[0].uuid, 1)]);
    final stamps = <String>[];
    for (var i = 0; i < 4; i++) {
      clock = DateTime(2026, 11, 20 + i, 9);
      stamps.add('2026-11-${20 + i}_09-00-00');
      expect(await backup().beforeApply(result), isTrue);
    }

    expect(folders(), stamps.skip(1).toList());
  });
}
