import 'dart:io';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/sync/cloud_auth.dart';
import 'package:diving_down/domain/sync/cloud_file.dart';
import 'package:diving_down/domain/sync/sync_backup.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_cloud_auth.dart';
import '../../support/fake_cloud_file.dart';
import 'sync_device.dart';
import 'sync_fixtures.dart';

void main() {
  late FakeCloudFile cloud;
  late TestDevice a;

  setUp(() async {
    cloud = FakeCloudFile();
    a = await TestDevice(cloud).connected();
  });
  tearDown(() => a.close());

  /// Um deck com um cartão revisado neste aparelho.
  Future<Deck> study(TestDevice d, String name) async {
    final deck = await DeckService(d.db).create(name, DeckLanguage.ja);
    final card = await CardService(d.db).add(deck.id, '今日', 'hoje', 'きょう');
    await ReviewService(d.db).record(card.id, Grade.good);
    return deck;
  }

  /// Um arquivo de outro aparelho com o deck [name].
  String otherFile(String name, {String uuid = 'remoto-1'}) =>
      SyncFile.encode(SyncDocument(writtenBy: 'outro', decks: [deck(uuid, name, by: 'outro')]));

  test('FIRST-04 cria o arquivo com os dados do aparelho', () async {
    await study(a, 'Japonês N5');

    final outcome = await a.sync();

    expect(outcome.ok, isTrue);
    expect(cloud.calls.where((c) => c == 'create').length, 1);
    final doc = cloud.document;
    expect(doc.decks.single.name, 'Japonês N5');
    expect(doc.cards.single.front, '今日');
    expect(doc.reviews.length, 1);
    expect(doc.writtenBy, await a.db.deviceId());
    expect(await a.store.read('lastFileId'), cloud.ids.single);
    expect(await a.store.read('lastVersion'), '${cloud.version(cloud.ids.single)}');
    expect(await a.store.read('lastSyncAt'), isNotNull);
  });

  test('MRG-08 sincronizar de novo sem mudanças não grava na nuvem', () async {
    await study(a, 'Japonês N5');
    await a.sync();
    final before = await a.dump();
    cloud.calls.clear();

    final outcome = await a.sync();

    expect(outcome.ok, isTrue);
    expect(outcome.changed, isFalse);
    // A version não mudou: nem baixa, nem envia.
    expect(cloud.calls, ['stat']);
    expect(await a.dump(), before);
  });

  test('ERR-01 sem conexão mantém os dados e avisa', () async {
    await study(a, 'Japonês N5');
    final id = cloud.put(otherFile('Kanji'));
    final before = await a.dump();
    for (final op in ['stat', 'download']) {
      cloud.fail[op] = const CloudError(CloudErrorKind.offline);

      final outcome = await a.sync();

      expect(outcome.error, SyncError.offline, reason: op);
      expect(await a.dump(), before, reason: op);
      expect(await a.store.read('lastError'), 'offline');
      cloud.fail.clear();
    }
    // Erro qualquer da rede também é "sem conexão".
    cloud.fail['stat'] = const SocketException('sem rede');
    expect((await a.sync()).error, SyncError.offline);
    expect(cloud.text(id), otherFile('Kanji'));
    cloud.fail.clear();
    // A rede cai no envio, depois de baixar e juntar: o banco fica como estava (todas as tabelas).
    final tables = await a.tables();
    cloud.fail['update'] = const CloudError(CloudErrorKind.offline);
    expect((await a.sync()).error, SyncError.offline, reason: 'update');
    expect(await a.tables(), tables, reason: 'update');
    expect(cloud.text(id), otherFile('Kanji'));
    expect(await a.store.read('lastError'), 'offline');
    cloud.fail.clear();
    // Com conexão de volta, sincroniza e limpa o erro.
    expect((await a.sync()).ok, isTrue);
    expect(await a.store.read('lastError'), isNull);
    expect((await a.db.select(a.db.decks).get()).map((d) => d.name).toSet(), {'Kanji', 'Japonês N5'});

    // Primeira vez, sem arquivo na nuvem: a rede cai no `create` e o banco fica como estava.
    final empty = FakeCloudFile();
    final c = await TestDevice(empty).connected();
    addTearDown(c.close);
    await study(c, 'Escrita');
    final cTables = await c.tables();
    empty.fail['create'] = const CloudError(CloudErrorKind.offline);
    expect((await c.sync()).error, SyncError.offline, reason: 'create');
    expect(await c.tables(), cTables, reason: 'create');
    expect(empty.ids, isEmpty);
    expect(await c.store.read('lastError'), 'offline');
  });

  test('ERR-03 versão nova do arquivo pede atualizar o app', () async {
    await study(a, 'Japonês N5');
    final newer = '{"tipo":"sincronizacao","versao_formato":2,"decks":[]}';
    final id = cloud.put(newer);
    final before = await a.dump();

    final outcome = await a.sync();

    expect(outcome.error, SyncError.newerVersion);
    expect(await a.dump(), before);
    expect(cloud.text(id), newer);
    expect(cloud.calls.where((c) => c.startsWith('update') || c == 'create'), isEmpty);
    expect(await a.store.read('lastError'), 'newerVersion');
  });

  test('ERR-04 arquivo danificado não muda nada', () async {
    await study(a, 'Japonês N5');
    final before = await a.dump();
    for (final bad in ['{"tipo": "sincronizacao"', '{"tipo":"sincronizacao","versao_formato":1}']) {
      final id = cloud.put(bad);

      final outcome = await a.sync();

      expect(outcome.error, SyncError.damaged);
      expect(await a.dump(), before);
      expect(cloud.text(id), bad);
      expect(await a.store.read('lastError'), 'damaged');
      await cloud.delete(id);
    }
  });

  test('ERR-05 arquivo mudou antes de gravar e nada se perde', () async {
    final id = cloud.put(otherFile('Kanji'));
    await study(a, 'Japonês N5');
    // Entre a leitura e a gravação daqui, outro aparelho grava o deck "Escrita".
    final b = await TestDevice(cloud).connected();
    addTearDown(b.close);
    await study(b, 'Escrita');
    cloud.afterDownload = () async => expect((await b.sync()).ok, isTrue);

    final outcome = await a.sync();

    expect(outcome.ok, isTrue);
    expect(cloud.ids, [id]);
    expect(cloud.document.decks.map((d) => d.name).toSet(), {'Kanji', 'Japonês N5', 'Escrita'});
    expect((await a.db.select(a.db.decks).get()).map((d) => d.name).toSet(), {'Kanji', 'Japonês N5', 'Escrita'});
  });

  test('ERR-05 arquivo que muda a cada leitura para na quarta vez com erro de conexão', () async {
    final id = cloud.put(otherFile('Kanji'));
    await study(a, 'Japonês N5');
    var changes = 0;
    Future<void> another() async {
      changes++;
      cloud.overwrite(id, otherFile('Kanji'));
      cloud.afterDownload = another;
    }
    cloud.afterDownload = another;

    final outcome = await a.sync();

    expect(outcome.error, SyncError.offline);
    expect(changes, SyncService.maxPasses);
    expect(cloud.calls.where((c) => c.startsWith('update')), isEmpty);
  });

  test('ERR-06 Drive sem espaço avisa e mantém os dados', () async {
    final id = cloud.put(otherFile('Kanji'));
    await study(a, 'Japonês N5');
    cloud.fail['update'] = const CloudError(CloudErrorKind.noSpace);
    final tables = await a.tables();

    final outcome = await a.sync();

    expect(outcome.error, SyncError.noSpace);
    expect(await a.store.read('lastError'), 'noSpace');
    // O envio falhou: o banco e a nuvem ficam como estavam.
    expect(await a.tables(), tables);
    expect((await a.db.select(a.db.decks).get()).map((d) => d.name).toSet(), {'Japonês N5'});
    expect(cloud.text(id), otherFile('Kanji'));
  });

  test('ERR-10 arquivo acima de 50 MB não é baixado', () async {
    await study(a, 'Japonês N5');
    final id = cloud.put(otherFile('Kanji'));
    cloud.sizes[id] = syncFileMaxBytes + 1;
    final before = await a.dump();

    final outcome = await a.sync();

    expect(outcome.error, SyncError.damaged);
    expect(cloud.calls.where((c) => c.startsWith('download')), isEmpty);
    expect(await a.dump(), before);
    expect(cloud.text(id), otherFile('Kanji'));
  });

  test('CONN-06 acesso recusado pede novo login e não sincroniza', () async {
    await study(a, 'Japonês N5');
    a.auth.tokenError = const AuthExpired();

    final outcome = await a.sync();

    expect(outcome.error, SyncError.needsLogin);
    expect(cloud.calls, isEmpty);
    expect(cloud.ids, isEmpty);
    expect(await a.store.read('lastError'), 'needsLogin');
    // Recusado pela nuvem mesmo depois de renovar o token: o mesmo aviso.
    a.auth.tokenError = null;
    cloud.fail['stat'] = const CloudError(CloudErrorKind.unauthorized);
    expect((await a.sync()).error, SyncError.needsLogin);
    expect(cloud.ids, isEmpty);
  });

  test('CONN-08 sincroniza só com a nuvem conectada', () async {
    await study(a, 'Japonês N5');
    final other = FakeCloudFile();
    final service = SyncService(a.db, clouds: [
      CloudConnection(FakeCloudAuth(cloud: 'onedrive').signedIn(), other),
      CloudConnection(a.auth, cloud),
    ]);

    expect((await service.syncOnce()).ok, isTrue);

    expect(cloud.document.decks.single.name, 'Japonês N5');
    expect(other.calls, isEmpty);
    // Sem nuvem conectada, nada acontece em nenhuma.
    await a.store.write('cloud', null);
    cloud.calls.clear();
    expect((await service.syncOnce()).ran, isFalse);
    expect(cloud.calls, isEmpty);
    expect(other.calls, isEmpty);
  });

  test('SYNC-08 dois arquivos com o mesmo nome viram um', () async {
    final older = cloud.put(otherFile('Kanji', uuid: 'r1'), createdTime: DateTime.utc(2026, 11, 1));
    final newer = cloud.put(otherFile('Escrita', uuid: 'r2'), createdTime: DateTime.utc(2026, 11, 2));
    await study(a, 'Japonês N5');

    expect((await a.sync()).ok, isTrue);

    expect(cloud.ids, [older]);
    expect(cloud.calls, contains('delete:$newer'));
    expect(cloud.document.decks.map((d) => d.name).toSet(), {'Kanji', 'Escrita', 'Japonês N5'});
  });

  test('ERR-09 a sincronização grava o backup antes de apagar muito', () async {
    final deckHere = await study(a, 'Japonês N5');
    await a.sync();
    // Outro aparelho apaga o deck inteiro.
    final doc = cloud.document;
    cloud.overwrite(cloud.ids.single, SyncFile.encode(SyncDocument(
      writtenBy: 'outro',
      tombstones: [...doc.tombstones, mark('deck', deckHere.uuid, 1)],
    )));

    expect((await a.sync()).ok, isTrue);

    expect(await a.db.select(a.db.decks).get(), isEmpty);
    final saved = Directory('${a.backupDir.path}/${SyncBackup.folder}').listSync(recursive: true).whereType<File>().toList();
    expect(saved.map((f) => f.uri.pathSegments.last), ['Japonês N5.json']);
    expect(await a.store.read('lastBackupAt'), isNotNull);
  });

  test('ERR-01 erro guardado sem token nem conteúdo', () async {
    const secret = 'CONTEUDO-SECRETO-DO-ARQUIVO';
    await study(a, 'Japonês N5');
    Future<void> check(String expected) async {
      final rows = await a.db.select(a.db.syncState).get();
      for (final r in rows) {
        expect(r.value.contains(a.auth.token), isFalse, reason: r.key);
        expect(r.value.contains(secret), isFalse, reason: r.key);
        expect(r.key.contains(secret), isFalse);
      }
      expect(await a.store.read('lastError'), expected);
    }

    final id = cloud.put('{"tipo":"sincronizacao","versao_formato":1,"decks":"$secret"}');
    await a.sync();
    await check('damaged');
    cloud.overwrite(id, '{"tipo":"sincronizacao","versao_formato":9,"segredo":"$secret"}');
    await a.sync();
    await check('newerVersion');
    cloud.overwrite(id, otherFile(secret));
    cloud.fail['update'] = const CloudError(CloudErrorKind.noSpace);
    await a.sync();
    await check('noSpace');
    cloud.fail['stat'] = SocketException('falhou com ${a.auth.token} e $secret');
    await a.sync();
    await check('offline');
    cloud.fail.clear();
    a.auth.tokenError = Exception('recusado: ${a.auth.token}');
    await a.sync();
    await check('offline');
    a.auth.tokenError = const AuthExpired();
    await a.sync();
    await check('needsLogin');
  });
}
