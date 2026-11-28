import 'package:diving_down/data/google_auth_android.dart';
import 'package:diving_down/data/google_auth_desktop.dart';
import 'package:diving_down/data/google_ids.dart';
import 'package:diving_down/data/last_lesson_store.dart';
import 'package:diving_down/ui/app.dart';
import 'package:diving_down/ui/app_sync.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_hearer.dart';
import '../support/fake_notifier.dart';
import '../support/fake_speaker.dart';
import '../support/navigation.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show on;

const _ids = GoogleIds(desktopClientId: 'id-pc', desktopClientSecret: 'segredo-pc', webClientId: 'id-web');

void main() {
  setUp(resetPrefs);

  Future<void> pumpOn(WidgetTester tester, {AppSync? sync}) async {
    final db = openDb();
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(DivingDownApp(
      db: db,
      locale: LocaleController(prefs, const Locale('pt', 'BR')),
      theme: ThemeController(prefs),
      reading: ReadingSettings(prefs),
      writing: WritingSettings(prefs),
      lastLesson: LastLessonStore(db, prefs),
      reminder: ReminderSettings(prefs),
      notifier: FakeNotifier(),
      speaker: FakeSpeaker(),
      hearer: FakeHearer(),
      sync: sync ?? AppSync.forPlatform(db, defaultTargetPlatform, ids: _ids),
    ));
    await tester.pumpAndSettle();
    await openSettings(tester);
    await tester.scrollUntilVisible(find.text('Sincronização'), 100, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }

  testWidgets('CONN-09 conexão no Android, Windows e Linux', (tester) async {
    for (final (platform, type) in [
      (TargetPlatform.android, GoogleAuthAndroid),
      (TargetPlatform.windows, GoogleAuthDesktop),
      (TargetPlatform.linux, GoogleAuthDesktop),
    ]) {
      await on(platform, () async {
        final sync = AppSync.forPlatform(openDb(), platform, ids: _ids);
        expect(sync.auth.runtimeType, type, reason: '$platform');
        expect(sync.auth.cloud, 'google');
        expect(sync.clouds, ['google'], reason: '$platform');
        // Só o PC tem "Cancelar" (espera o navegador).
        expect(sync.cancelConnect != null, platform != TargetPlatform.android, reason: '$platform');

        await pumpOn(tester);
        expect(find.text('Conectar ao Google Drive'), findsOneWidget, reason: '$platform');
        await tester.pumpWidget(const SizedBox());
      });
    }
  });

  testWidgets('CONN-07 app sem os IDs mostra o Google Drive indisponível', (tester) async {
    await on(TargetPlatform.linux, () async {
      await pumpOn(tester, sync: AppSync.forPlatform(openDb(), TargetPlatform.linux));
      expect(find.text('Conectar ao Google Drive'), findsNothing);
      expect(find.text('O Google Drive não está disponível nesta versão do app.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  });
}
