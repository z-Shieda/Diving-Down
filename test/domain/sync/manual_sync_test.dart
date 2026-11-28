import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/sync/manual_sync.dart';
import 'package:diving_down/domain/sync/sync_backup.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_device.dart';
import 'sync_fixtures.dart';

void main() {
  late TestDevice a;

  setUp(() => a = TestDevice(SharedFolder(), now: () => DateTime(2026, 11, 28, 10)));
  tearDown(() => a.close());

  /// Um deck com um cartão revisado neste aparelho.
  Future<Deck> study(TestDevice d, String name) async {
    final deck = await DeckService(d.db).create(name, DeckLanguage.ja);
    final card = await CardService(d.db).add(deck.id, '今日', 'hoje', 'きょう');
    await ReviewService(d.db).record(card.id, Grade.good);
    return deck;
  }

  test('SYNC-01 gerar devolve o estudo do aparelho no formato aberto e guarda a data', () async {
    await study(a, 'Japonês N5');

    final doc = SyncFile.parse(await a.service.exportFile());

    expect(doc.decks.map((d) => d.name), ['Japonês N5']);
    expect(doc.cards.single.front, '今日');
    expect(doc.reviews, hasLength(1));
    expect(await a.store.read('lastExportAt'), '${DateTime(2026, 11, 28, 10).millisecondsSinceEpoch}');
  });

  test('FIRST-04 aparelho sem dados traz tudo do arquivo', () async {
    final other = TestDevice(SharedFolder());
    addTearDown(other.close);
    await study(other, 'Japonês N5');

    final outcome = await a.service.importFile(utf8.encode(await other.service.exportFile()));

    expect(outcome.ok, isTrue);
    expect(outcome.changed, isTrue);
    expect(await a.dump(), isNot(isEmpty));
    expect((await a.db.select(a.db.reviews).get()), hasLength(1));
    expect(await a.store.read('lastImportAt'), isNotNull);
  });

  test('MRG-08 ler o mesmo arquivo de novo não muda nada', () async {
    final other = TestDevice(SharedFolder());
    addTearDown(other.close);
    await study(other, 'Japonês N5');
    final bytes = utf8.encode(await other.service.exportFile());
    await a.service.importFile(bytes);
    final before = await a.tables();

    final again = await a.service.importFile(bytes);

    expect(again.ok, isTrue);
    expect(again.changed, isFalse);
    expect(await a.tables(), before);
  });

  test('ERR-03 versão nova do arquivo pede atualizar o app', () async {
    await study(a, 'Japonês N5');
    final before = await a.dump();

    final outcome = await a.service.importFile(utf8.encode('{"tipo":"sincronizacao","versao_formato":2,"decks":[]}'));

    expect(outcome.error, SyncError.newerVersion);
    expect(await a.dump(), before);
  });

  test('ERR-04 arquivo inválido não muda nada', () async {
    await study(a, 'Japonês N5');
    final before = await a.dump();
    final bad = [
      utf8.encode('{"tipo": "sincronizacao"'),
      utf8.encode('{"tipo":"sincronizacao","versao_formato":1}'),
      // Um deck exportado (001) não é arquivo de sincronização.
      utf8.encode('{"versao_formato":2,"deck":{"nome":"x"}}'),
      // Bytes que não são UTF-8.
      [0xff, 0xfe, 0x00],
    ];
    for (final bytes in bad) {
      final outcome = await a.service.importFile(bytes);

      expect(outcome.error, SyncError.damaged);
      expect(await a.dump(), before);
    }
    expect(await a.store.read('lastImportAt'), isNull);
  });

  test('ERR-10 arquivo acima de 50 MB não é lido', () async {
    await study(a, 'Japonês N5');
    final before = await a.dump();

    final outcome = await a.service.importFile(List.filled(syncFileMaxBytes + 1, 0x20));

    expect(outcome.error, SyncError.damaged);
    expect(await a.dump(), before);
  });

  test('ERR-09 ler grava o backup antes de apagar muito', () async {
    final deckHere = await study(a, 'Japonês N5');
    // Outro aparelho apagou o deck inteiro.
    final file = SyncFile.encode(SyncDocument(writtenBy: 'outro', tombstones: [mark('deck', deckHere.uuid, 1)]));

    expect((await a.service.importFile(utf8.encode(file))).ok, isTrue);

    expect(await a.db.select(a.db.decks).get(), isEmpty);
    final saved = Directory('${a.backupDir.path}/${SyncBackup.folder}').listSync(recursive: true).whereType<File>().toList();
    expect(saved.map((f) => f.uri.pathSegments.last), ['Japonês N5.json']);
    expect(await a.store.read('lastBackupAt'), isNotNull);
  });
}
