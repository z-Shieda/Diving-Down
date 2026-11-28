import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/sync/manual_sync.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/writing_history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/sync/sync_device.dart';
import '../support/writing_fakes.dart';
import 'app_harness.dart';

void main() {
  setUp(resetPrefs);

  late AppDatabase db;
  late SharedFolder folder;
  late SyncController controller;
  late TestDevice other;

  /// Este aparelho e outro que salva o arquivo dele na pasta compartilhada.
  SyncController setUpDevices() {
    db = openDb();
    folder = SharedFolder();
    controller = SyncController(db, ManualSync(db));
    other = TestDevice(folder);
    addTearDown(other.close);
    return controller;
  }

  /// Deixa o banco terminar (drift roda fora do relógio falso); as telas recarregam depois.
  Future<void> settle(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 50 && (i < 10 || !done()); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  /// Lê aqui o arquivo do outro aparelho, com a tela aberta.
  Future<void> syncHere(WidgetTester tester) async {
    final before = controller.dataRevision;
    await tester.runAsync(() => controller.importFile(folder.file!));
    await settle(tester, () => controller.dataRevision != before);
  }

  testWidgets('SYNC-05 tela aberta mostra o deck vindo do arquivo', (tester) async {
    final sync = setUpDevices();
    await pumpApp(tester, db, sync: sync);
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
    final sync = setUpDevices();
    tester.view.physicalSize = const Size(800, 1000) * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
    final kit = FakeWritingKit();
    await pumpApp(tester, db, sync: sync, loadWriting: kit.load, startTab: HomeTab.writing);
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
