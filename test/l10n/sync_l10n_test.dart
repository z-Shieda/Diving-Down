import 'dart:ui';

import 'package:diving_down/domain/sync/manual_sync.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/l10n/sync_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ERR-08 textos da sincronização em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, texto), valor a valor.
    List<(String, String)> texts(AppLocalizations l) => [
          ('syncTitle', l.syncTitle),
          ('syncHelp', l.syncHelp),
          ('syncExport', l.syncExport),
          ('syncImport', l.syncImport),
          ('syncExported', l.syncExported),
          ('syncImported', l.syncImported),
          ('syncImportedNothing', l.syncImportedNothing),
          ('syncRunning', l.syncRunning),
          ('syncLastExport', l.syncLastExport('27/11/2026 14:05')),
          ('syncLastImport', l.syncLastImport('27/11/2026 14:05')),
          ('syncBackupSaved', l.syncBackupSaved('27/11/2026 14:05')),
          for (final e in SyncError.values) ('error.${e.name}', syncErrorMessage(l, e)),
        ];

    expect(texts(pt), [
      ('syncTitle', 'Sincronização'),
      ('syncHelp', 'Para levar o progresso a outro aparelho: gere o arquivo aqui e salve numa pasta que chegue até ele (a do Google Drive ou do OneDrive, por exemplo). No outro aparelho, leia o arquivo. Ler junta os dados dos dois; nada se perde.'),
      ('syncExport', 'Gerar arquivo de sincronização'),
      ('syncImport', 'Ler arquivo de sincronização'),
      ('syncExported', 'Arquivo de sincronização salvo.'),
      ('syncImported', 'Arquivo lido. Os dados foram juntados.'),
      ('syncImportedNothing', 'Arquivo lido. Este aparelho já estava em dia.'),
      ('syncRunning', 'Sincronizando…'),
      ('syncLastExport', 'Último arquivo gerado: 27/11/2026 14:05'),
      ('syncLastImport', 'Último arquivo lido: 27/11/2026 14:05'),
      ('syncBackupSaved', 'Backup salvo antes de sincronizar: 27/11/2026 14:05'),
      ('error.damaged', 'Este arquivo não é um arquivo de sincronização válido.'),
      ('error.newerVersion', 'O arquivo é de uma versão mais nova do app. Atualize o app.'),
    ]);

    expect(texts(en), [
      ('syncTitle', 'Sync'),
      ('syncHelp', 'To take your progress to another device: create the file here and save it to a folder that reaches it (your Google Drive or OneDrive folder, for example). On the other device, read the file. Reading merges the data of both; nothing is lost.'),
      ('syncExport', 'Create sync file'),
      ('syncImport', 'Read sync file'),
      ('syncExported', 'Sync file saved.'),
      ('syncImported', 'File read. The data was merged.'),
      ('syncImportedNothing', 'File read. This device was already up to date.'),
      ('syncRunning', 'Syncing…'),
      ('syncLastExport', 'Last file created: 27/11/2026 14:05'),
      ('syncLastImport', 'Last file read: 27/11/2026 14:05'),
      ('syncBackupSaved', 'Backup saved before syncing: 27/11/2026 14:05'),
      ('error.damaged', 'This is not a valid sync file.'),
      ('error.newerVersion', 'The file is from a newer version of the app. Update the app.'),
    ]);
  });
}
