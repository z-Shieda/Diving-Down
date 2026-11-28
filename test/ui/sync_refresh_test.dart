import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:diving_down/ui/app_sync.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/writing_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/sync/sync_device.dart';
import '../support/fake_cloud_auth.dart';
import '../support/fake_cloud_file.dart';
import '../support/writing_fakes.dart';
import 'app_harness.dart';

void main() {
  setUp(resetPrefs);

  late AppDatabase db;
  late FakeCloudFile cloud;
  late SyncController controller;
  late TestDevice other;

  /// Este aparelho conectado; o outro aparelho grava no mesmo arquivo.
  Future<AppSync> setUpDevices(WidgetTester tester) async {
    db = openDb();
    cloud = FakeCloudFile();
    final auth = FakeCloudAuth()..signedIn();
    await SyncStore(db).write('cloud', 'google');
    controller = SyncController(db, SyncService(db, clouds: [CloudConnection(auth, cloud)]), auths: [auth]);
    other = TestDevice(cloud);
    addTearDown(other.close);
    await other.connected();
    return AppSync(controller: controller, auth: auth, clouds: const ['google']);
  }

  /// Deixa o banco e a nuvem falsa terminarem (drift roda fora do relógio falso).
  Future<void> settle(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 50 && !done(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  /// Sincroniza este aparelho com a tela aberta, como um gatilho faria.
  Future<void> syncHere(WidgetTester tester) async {
    final before = controller.dataRevision;
    controller.request();
    await settle(tester, () => controller.dataRevision != before && controller.status == SyncStatus.idle);
  }

  testWidgets('SYNC-05 tela aberta mostra o deck vindo da nuvem', (tester) async {
    final sync = await setUpDevices(tester);
    await pumpApp(tester, db, sync: sync);
    // A sincronização da abertura cria o arquivo.
    await settle(tester, () => cloud.ids.isNotEmpty && controller.status == SyncStatus.idle);
    expect(find.text('Vindo do outro aparelho'), findsNothing);

    await tester.runAsync(() async {
      await DeckService(other.db).create('Vindo do outro aparelho', DeckLanguage.ja);
      await other.sync();
    });
    await syncHere(tester);

    // A lista de Decks aberta mostra o deck sem reabrir a tela.
    expect(find.widgetWithText(ListTile, 'Vindo do outro aparelho'), findsOneWidget);
  });

  testWidgets('SYNC-05 histórico aberto mostra a escrita do outro aparelho', (tester) async {
    final sync = await setUpDevices(tester);
    tester.view.physicalSize = const Size(800, 1000) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final kit = FakeWritingKit();
    await pumpApp(tester, db, sync: sync, loadWriting: kit.load, startTab: HomeTab.writing);
    await settle(tester, () => cloud.ids.isNotEmpty && controller.status == SyncStatus.idle);
    await tester.runAsync(() => WritingHistoryService(db, kit.kit.kanji).recordCandidate('日', DateTime(2026, 11, 22, 9)));
    await tester.tap(find.byTooltip('Histórico'));
    await settle(tester, () => find.byKey(const ValueKey('history-日')).evaluate().isNotEmpty);
    expect(find.byType(WritingHistoryPage), findsOneWidget);
    String subtitle() =>
        (tester.widget<ListTile>(find.byKey(const ValueKey('history-日'))).subtitle! as Text).data!;
    expect(subtitle(), startsWith('1 vez · '));

    await tester.runAsync(() async {
      final h = WritingHistoryService(other.db, kit.kit.kanji);
      await h.recordCandidate('日', DateTime(2026, 11, 23, 9));
      await h.recordCandidate('日', DateTime(2026, 11, 23, 10));
      await other.sync();
    });
    await syncHere(tester);

    // 1 aqui + 2 no outro aparelho, sem fechar o histórico.
    expect(subtitle(), startsWith('3 vezes · '));
  });
}
