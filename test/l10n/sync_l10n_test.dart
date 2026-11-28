import 'dart:ui';

import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/l10n/sync_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ERR-08 textos da sincronização em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor.
    List<(String, String)> texts(AppLocalizations l) => [
          ('syncTitle', l.syncTitle),
          ('syncConnectGoogle', l.syncConnectGoogle),
          ('syncConnecting', l.syncConnecting),
          ('syncConnectedAs', l.syncConnectedAs('estudante@gmail.com')),
          ('syncNow', l.syncNow),
          ('syncRunning', l.syncRunning),
          ('syncDone', l.syncDone),
          ('syncLast', l.syncLast('27/11/2026 14:05')),
          ('syncDisconnect', l.syncDisconnect),
          ('syncDisconnectTitle', l.syncDisconnectTitle),
          ('syncDisconnectBody', l.syncDisconnectBody),
          ('syncConnectFailed', l.syncConnectFailed),
          ('syncNeedsLogin', l.syncNeedsLogin),
          ('syncUnavailable', l.syncUnavailable),
          ('syncBackupSaved', l.syncBackupSaved('27/11/2026 14:05')),
          for (final e in SyncError.values) ('error.${e.name}', syncErrorMessage(l, e)),
        ];

    expect(texts(pt), [
      ('syncTitle', 'Sincronização'),
      ('syncConnectGoogle', 'Conectar ao Google Drive'),
      ('syncConnecting', 'Abrindo o login do Google…'),
      ('syncConnectedAs', 'Conectado ao Google Drive como estudante@gmail.com'),
      ('syncNow', 'Sincronizar agora'),
      ('syncRunning', 'Sincronizando…'),
      ('syncDone', 'Sincronizado.'),
      ('syncLast', 'Última sincronização: 27/11/2026 14:05'),
      ('syncDisconnect', 'Desconectar'),
      ('syncDisconnectTitle', 'Desconectar do Google Drive?'),
      ('syncDisconnectBody', 'O app para de sincronizar. Os dados deste aparelho e o arquivo na nuvem continuam.'),
      ('syncConnectFailed', 'Não foi possível conectar ao Google Drive.'),
      ('syncNeedsLogin', 'Entre de novo no Google Drive.'),
      ('syncUnavailable', 'O Google Drive não está disponível nesta versão do app.'),
      ('syncBackupSaved', 'Backup salvo antes de sincronizar: 27/11/2026 14:05'),
      ('error.offline', 'Sem conexão. Tenta de novo na próxima vez.'),
      ('error.noSpace', 'Seu Google Drive está sem espaço.'),
      ('error.damaged', 'O arquivo na nuvem está danificado.'),
      ('error.newerVersion', 'O arquivo na nuvem é de uma versão mais nova do app. Atualize o app.'),
      ('error.needsLogin', 'Entre de novo no Google Drive.'),
    ]);

    expect(texts(en), [
      ('syncTitle', 'Sync'),
      ('syncConnectGoogle', 'Connect to Google Drive'),
      ('syncConnecting', 'Opening Google sign-in…'),
      ('syncConnectedAs', 'Connected to Google Drive as estudante@gmail.com'),
      ('syncNow', 'Sync now'),
      ('syncRunning', 'Syncing…'),
      ('syncDone', 'Synced.'),
      ('syncLast', 'Last sync: 27/11/2026 14:05'),
      ('syncDisconnect', 'Disconnect'),
      ('syncDisconnectTitle', 'Disconnect from Google Drive?'),
      ('syncDisconnectBody', 'The app stops syncing. The data on this device and the file in the cloud stay.'),
      ('syncConnectFailed', 'Could not connect to Google Drive.'),
      ('syncNeedsLogin', 'Sign in to Google Drive again.'),
      ('syncUnavailable', 'Google Drive is not available in this build of the app.'),
      ('syncBackupSaved', 'Backup saved before syncing: 27/11/2026 14:05'),
      ('error.offline', 'No connection. Will try again next time.'),
      ('error.noSpace', 'Your Google Drive is out of space.'),
      ('error.damaged', 'The file in the cloud is damaged.'),
      ('error.newerVersion', 'The file in the cloud is from a newer version of the app. Update the app.'),
      ('error.needsLogin', 'Sign in to Google Drive again.'),
    ]);
  });
}
