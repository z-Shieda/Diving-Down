import 'dart:convert';
import 'dart:typed_data';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/sync/manual_sync.dart';
import 'package:diving_down/domain/sync/sync_controller.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/decks_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sync/sync_device.dart';
import 'app_harness.dart';

/// O seletor do sistema: guarda o que foi salvo e devolve [toOpen] ao abrir.
class FakeSyncFiles implements DeckFiles {
  DeckFile? toOpen;
  String? savedName;
  String? savedContents;
  bool cancelSave = false;

  @override
  Future<DeckFile?> open() async => toOpen;

  @override
  Future<bool> save(String fileName, String contents) async {
    if (cancelSave) return false;
    savedName = fileName;
    savedContents = contents;
    return true;
  }
}

void main() {
  setUp(resetPrefs);

  late AppDatabase db;
  late FakeSyncFiles files;

  Future<void> pumpSettings(WidgetTester tester, {Locale? locale}) async {
    db = openDb();
    files = FakeSyncFiles();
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
        sync: SyncController(db, ManualSync(db)),
        files: files,
      ),
    ));
    await tester.pumpAndSettle();
  }

  /// Toca e deixa o banco terminar (drift roda fora do relógio falso).
  Future<void> tapAndWait(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  String message(WidgetTester tester) =>
      (tester.widget<ListTile>(find.byKey(const ValueKey('sync-message'))).title! as Text).data!;

  testWidgets('SYNC-01 gerar salva o arquivo com o nome fixo e o conteúdo do aparelho', (tester) async {
    await pumpSettings(tester);
    await tester.runAsync(() => DeckService(db).create('Japonês N5', DeckLanguage.ja));

    expect(find.text('Sincronização'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const ValueKey('sync-export')));

    expect(files.savedName, syncFileName);
    final doc = SyncFile.parse(files.savedContents!);
    expect(doc.decks.map((d) => d.name), ['Japonês N5']);
    expect(message(tester), 'Arquivo de sincronização salvo.');
    expect(find.textContaining('Último arquivo gerado: '), findsOneWidget);
  });

  testWidgets('SYNC-01 cancelar o salvar não mostra mensagem', (tester) async {
    await pumpSettings(tester);
    files.cancelSave = true;
    await tapAndWait(tester, find.byKey(const ValueKey('sync-export')));

    expect(find.byKey(const ValueKey('sync-message')), findsNothing);
  });

  testWidgets('SYNC-02 ler junta o arquivo do outro aparelho', (tester) async {
    await pumpSettings(tester);
    final other = TestDevice(SharedFolder());
    addTearDown(other.close);
    final text = await tester.runAsync(() async {
      await DeckService(other.db).create('Do celular', DeckLanguage.ja);
      return other.service.exportFile();
    });
    files.toOpen = DeckFile(syncFileName, Uint8List.fromList(utf8.encode(text!)));

    await tapAndWait(tester, find.byKey(const ValueKey('sync-import')));

    expect(message(tester), 'Arquivo lido. Os dados foram juntados.');
    final decks = await tester.runAsync(() => DeckService(db).list());
    expect(decks!.map((d) => d.name), ['Do celular']);
    expect(find.textContaining('Último arquivo lido: '), findsOneWidget);

    // O mesmo arquivo de novo: nada muda.
    await tapAndWait(tester, find.byKey(const ValueKey('sync-import')));
    expect(message(tester), 'Arquivo lido. Este aparelho já estava em dia.');
  });

  testWidgets('ERR-04 arquivo que não é de sincronização não muda nada', (tester) async {
    await pumpSettings(tester);
    files.toOpen = DeckFile('deck.json', Uint8List.fromList(utf8.encode('{"versao_formato": 2, "deck": {}}')));

    await tapAndWait(tester, find.byKey(const ValueKey('sync-import')));

    expect(message(tester), 'Este arquivo não é um arquivo de sincronização válido.');
    expect(await tester.runAsync(() => DeckService(db).list()), isEmpty);
  });

  testWidgets('ERR-08 seção em inglês', (tester) async {
    await pumpSettings(tester, locale: const Locale('en'));

    expect(find.text('Sync'), findsOneWidget);
    expect(find.text('Create sync file'), findsOneWidget);
    expect(find.text('Read sync file'), findsOneWidget);
  });
}
