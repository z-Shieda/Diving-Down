import 'dart:async';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/sync/cloud_auth.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_cloud_auth.dart';
import '../../support/fake_cloud_file.dart';

/// Serviço que só termina cada rodada quando o teste libera, e conta as sobrepostas.
class _GatedService extends Fake implements SyncService {
  final gates = <Completer<void>>[];
  var runs = 0;
  var active = 0;
  var maxActive = 0;

  @override
  Future<SyncOutcome> syncOnce() async {
    runs++;
    active++;
    if (active > maxActive) maxActive = active;
    final gate = Completer<void>();
    gates.add(gate);
    await gate.future;
    active--;
    return const SyncOutcome();
  }
}

void main() {
  late AppDatabase db;
  late FakeCloudFile cloud;
  late FakeCloudAuth auth;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cloud = FakeCloudFile();
    auth = FakeCloudAuth();
  });
  tearDown(() => db.close());

  SyncController controller({SyncService? service}) => SyncController(
        db,
        service ?? SyncService(db, clouds: [CloudConnection(auth, cloud)]),
        auths: [auth],
      );

  test('SYNC-07 pedidos durante a execução não sobrepõem', () async {
    final service = _GatedService();
    await SyncStore(db).write('cloud', 'google');
    auth.signedIn();
    final c = controller(service: service);
    await c.restore();

    final first = c.request();
    await pumpEventQueue();
    expect(c.status, SyncStatus.running);
    // Três pedidos durante a execução.
    final later = [c.request(), c.request(), c.request()];
    var done = 0;
    for (final f in [first, ...later]) {
      f.then((_) => done++);
    }
    service.gates.last.complete();
    await pumpEventQueue();
    expect(service.runs, 2);
    expect(done, 0, reason: 'os pedidos esperam a rodada extra');
    service.gates.last.complete();
    await pumpEventQueue();

    expect(service.runs, 2);
    expect(service.maxActive, 1);
    expect(done, 4);
    expect(c.status, SyncStatus.idle);
  });

  test('CONN-04 desconectar mantém dados e arquivo', () async {
    final c = controller();
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    expect(await c.connect('google'), isTrue);
    final file = cloud.ids.single;
    final text = cloud.text(file);

    await c.disconnect();

    expect(c.status, SyncStatus.disconnected);
    expect(c.account, isNull);
    expect(auth.signOuts, 1);
    expect((await db.select(db.decks).get()).map((d) => d.name), ['Japonês N5']);
    expect(cloud.ids, [file]);
    expect(cloud.text(file), text);
    expect(cloud.calls.where((x) => x.startsWith('delete')), isEmpty);
    expect(await SyncStore(db).read('cloud'), isNull);
    // Desconectado, os gatilhos não sincronizam mais.
    cloud.calls.clear();
    await DeckService(db).create('Kanji', DeckLanguage.ja);
    await c.request();
    expect(cloud.calls, isEmpty);
  });

  test('CONN-05 reabrir continua conectado', () async {
    expect(await controller().connect('google'), isTrue);
    expect(auth.signIns, 1);

    // O app fecha e abre: outro controlador sobre o mesmo banco e a mesma sessão guardada.
    final reopened = controller();
    await reopened.restore();

    expect(reopened.status, SyncStatus.idle);
    expect(reopened.cloud, 'google');
    expect(reopened.account, 'estudante@gmail.com');
    expect(reopened.lastSyncAt, isNotNull);
    expect(auth.signIns, 1);
    await reopened.request();
    expect(cloud.calls.where((x) => x == 'stat'), isNotEmpty);
  });

  test('CONN-02 conectar grava a nuvem e faz a primeira sincronização', () async {
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    final c = controller();

    expect(await c.connect('google'), isTrue);

    expect(c.status, SyncStatus.idle);
    expect(c.account, 'estudante@gmail.com');
    expect(await SyncStore(db).read('cloud'), 'google');
    expect(cloud.document.decks.single.name, 'Japonês N5');
    expect(c.lastSyncAt, isNotNull);
  });

  test('CONN-03 login cancelado não conecta nem muda dados', () async {
    await DeckService(db).create('Japonês N5', DeckLanguage.ja);
    for (final error in [const AuthCancelled(), const AuthFailed()]) {
      auth.signInError = error;
      final c = controller();

      expect(await c.connect('google'), isFalse);

      expect(c.status, SyncStatus.disconnected);
      expect(await SyncStore(db).read('cloud'), isNull);
      expect(cloud.calls, isEmpty);
      expect((await db.select(db.decks).get()).length, 1);
    }
  });

  test('CONN-06 depois do acesso recusado não sincroniza até um novo login', () async {
    final c = controller();
    expect(await c.connect('google'), isTrue);
    auth.tokenError = const AuthExpired();

    await c.request();

    expect(c.status, SyncStatus.needsLogin);
    cloud.calls.clear();
    await c.request();
    expect(cloud.calls, isEmpty);
    // Novo login volta a sincronizar.
    auth.tokenError = null;
    expect(await c.connect('google'), isTrue);
    expect(c.status, SyncStatus.idle);
    expect(cloud.calls, contains('stat'));
  });

  test('SYNC-05 dataRevision sobe só quando a sincronização muda dados', () async {
    final c = controller();
    expect(await c.connect('google'), isTrue);
    final before = c.dataRevision;
    await c.request();
    expect(c.dataRevision, before);

    // Outro aparelho traz um deck.
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    await SyncStore(other).write('cloud', 'google');
    await DeckService(other).create('Kanji', DeckLanguage.ja);
    await SyncService(other, clouds: [CloudConnection(FakeCloudAuth().signedIn(), cloud)]).syncOnce();

    await c.request();
    expect(c.dataRevision, before + 1);
  });
}
