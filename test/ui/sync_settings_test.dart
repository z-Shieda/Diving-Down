import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/sync/cloud_auth.dart';
import 'package:diving_down/domain/sync/cloud_file.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_cloud_auth.dart';
import '../support/fake_cloud_file.dart';
import 'app_harness.dart';

void main() {
  setUp(resetPrefs);

  late AppDatabase db;
  late FakeCloudAuth auth;
  late FakeCloudFile cloud;
  late SyncController controller;

  Future<void> pumpSettings(WidgetTester tester, {List<String> clouds = const ['google'], Locale? locale}) async {
    db = openDb();
    auth = FakeCloudAuth();
    cloud = FakeCloudFile();
    controller = SyncController(db, SyncService(db, clouds: [CloudConnection(auth, cloud)]), auths: [auth]);
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(MaterialApp(
      locale: locale ?? const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SettingsPage(
        locale: LocaleController(prefs, const Locale('pt')),
        theme: ThemeController(prefs),
        reading: ReadingSettings(prefs),
        platform: TargetPlatform.linux,
        sync: controller,
        syncClouds: clouds,
      ),
    ));
    await tester.pumpAndSettle();
  }

  /// Já conectado neste aparelho (como ao reabrir o app).
  Future<void> connected(WidgetTester tester) async {
    await tester.runAsync(() async {
      await SyncStore(db).write('cloud', 'google');
      auth.signedIn();
      await controller.restore();
    });
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  /// Toca e deixa o banco terminar (drift roda fora do relógio falso).
  Future<void> tapAndWait(WidgetTester tester, String text, {Finder? finder}) async {
    final target = finder ?? find.text(text);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets('CONN-07 desconectado oferece só as nuvens disponíveis', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Sincronização'), findsOneWidget);
    expect(find.text('Conectar ao Google Drive'), findsOneWidget);
    expect(find.textContaining('OneDrive'), findsNothing);
    expect(find.text('Sincronizar agora'), findsNothing);
    expect(find.text('Desconectar'), findsNothing);

    // Sem os IDs do Google no build: nenhuma nuvem, e o aviso no lugar do botão.
    await pumpSettings(tester, clouds: const []);
    expect(find.text('Conectar ao Google Drive'), findsNothing);
    expect(find.text('O Google Drive não está disponível nesta versão do app.'), findsOneWidget);
  });

  testWidgets('CONN-01 conectar abre o login do Google', (tester) async {
    await pumpSettings(tester);
    expect(auth.signIns, 0);

    await tapAndWait(tester, 'Conectar ao Google Drive');

    expect(auth.signIns, 1);
  });

  testWidgets('CONN-02 login ok mostra a conta e sincroniza', (tester) async {
    await pumpSettings(tester);
    await tester.runAsync(() => DeckService(db).create('Japonês N5', DeckLanguage.ja));

    await tapAndWait(tester, 'Conectar ao Google Drive');

    expect(find.text('Conectado ao Google Drive como estudante@gmail.com'), findsOneWidget);
    expect(find.text('Sincronizar agora'), findsOneWidget);
    expect(cloud.calls, contains('create'), reason: 'a primeira sincronização cria o arquivo');
    expect(cloud.document.decks.map((d) => d.name), ['Japonês N5']);
    expect(await tester.runAsync(() => SyncStore(db).read('cloud')), 'google');
  });

  testWidgets('CONN-03 login cancelado mostra o aviso e não muda dados', (tester) async {
    await pumpSettings(tester);
    await tester.runAsync(() => DeckService(db).create('Japonês N5', DeckLanguage.ja));
    auth.signInError = const AuthCancelled();

    await tapAndWait(tester, 'Conectar ao Google Drive');

    expect(find.text('Não foi possível conectar ao Google Drive.'), findsOneWidget);
    expect(find.text('Conectar ao Google Drive'), findsOneWidget, reason: 'continua desconectado');
    expect(find.textContaining('Conectado ao Google Drive como'), findsNothing);
    expect(cloud.calls, isEmpty);
    expect(await tester.runAsync(() => SyncStore(db).read('cloud')), isNull);
    expect((await tester.runAsync(() => DeckService(db).list()))!.map((d) => d.name), ['Japonês N5']);

    // Login que falha (configuração, rede) mostra o mesmo aviso.
    auth.signInError = const AuthFailed();
    await tapAndWait(tester, 'Conectar ao Google Drive');
    expect(find.text('Não foi possível conectar ao Google Drive.'), findsOneWidget);
    expect(cloud.calls, isEmpty);
  });

  testWidgets('SYNC-03 sincronizar agora mostra Sincronizado.', (tester) async {
    await pumpSettings(tester);
    await connected(tester);
    expect(find.text('Sincronizado.'), findsNothing);

    await tapAndWait(tester, 'Sincronizar agora');

    expect(find.text('Sincronizado.'), findsOneWidget);
    expect(cloud.calls, contains('create'));
  });

  testWidgets('SYNC-04 última sincronização com data e hora local', (tester) async {
    await pumpSettings(tester);
    final at = DateTime(2026, 11, 27, 14, 5);
    await tester.runAsync(() => SyncStore(db).write('lastSyncAt', '${at.millisecondsSinceEpoch}'));
    await connected(tester);

    expect(find.text('Última sincronização: 27/11/2026 14:05'), findsOneWidget);

    // Depois de sincronizar, a hora nova aparece.
    await tapAndWait(tester, 'Sincronizar agora');
    expect(find.text('Última sincronização: 27/11/2026 14:05'), findsNothing);
    expect(find.textContaining('Última sincronização: '), findsOneWidget);
  });

  testWidgets('SYNC-04 última sincronização em inglês', (tester) async {
    await pumpSettings(tester, locale: const Locale('en'));
    final at = DateTime(2026, 11, 27, 14, 5);
    await tester.runAsync(() => SyncStore(db).write('lastSyncAt', '${at.millisecondsSinceEpoch}'));
    await connected(tester);

    expect(find.text('Last sync: 11/27/2026 14:05'), findsOneWidget);
    expect(find.text('Connected to Google Drive as estudante@gmail.com'), findsOneWidget);
  });

  testWidgets('CONN-04 desconectar pede confirmação e mantém os dados', (tester) async {
    await pumpSettings(tester);
    await tester.runAsync(() => DeckService(db).create('Japonês N5', DeckLanguage.ja));
    await connected(tester);

    await tap(tester, 'Desconectar');
    expect(find.text('Desconectar do Google Drive?'), findsOneWidget);
    await tap(tester, 'Cancelar');
    expect(find.text('Conectado ao Google Drive como estudante@gmail.com'), findsOneWidget);
    expect(auth.signOuts, 0);

    await tap(tester, 'Desconectar');
    // O botão de confirmar do diálogo.
    await tapAndWait(tester, 'Desconectar', finder: find.widgetWithText(TextButton, 'Desconectar'));

    expect(auth.signOuts, 1);
    expect(find.text('Conectar ao Google Drive'), findsOneWidget);
    expect(find.textContaining('Conectado ao Google Drive como'), findsNothing);
    expect((await tester.runAsync(() => DeckService(db).list()))!.map((d) => d.name), ['Japonês N5']);
  });

  testWidgets('CONN-06 tela pede para entrar de novo', (tester) async {
    await pumpSettings(tester);
    await connected(tester);
    auth.tokenError = const AuthExpired();

    await tapAndWait(tester, 'Sincronizar agora');

    expect(find.text('Entre de novo no Google Drive.'), findsOneWidget);
    expect(find.text('Sincronizar agora'), findsNothing);
    expect(find.text('Conectar ao Google Drive'), findsOneWidget);
    expect(cloud.calls, isEmpty);
  });

  testWidgets('ERR-01 tela mostra sem conexão', (tester) async {
    await pumpSettings(tester);
    await connected(tester);
    cloud.fail['stat'] = const CloudError(CloudErrorKind.offline);

    await tapAndWait(tester, 'Sincronizar agora');

    expect(find.text('Sem conexão. Tenta de novo na próxima vez.'), findsOneWidget);
    expect(find.text('Sincronizado.'), findsNothing);
  });

  testWidgets('ERR-09 tela mostra a data do backup', (tester) async {
    await pumpSettings(tester);
    final at = DateTime(2026, 11, 26, 9, 30);
    await tester.runAsync(() => SyncStore(db).write('lastBackupAt', '${at.millisecondsSinceEpoch}'));
    await connected(tester);

    expect(find.text('Backup salvo antes de sincronizar: 26/11/2026 09:30'), findsOneWidget);
  });
}
