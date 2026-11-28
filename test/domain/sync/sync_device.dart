import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/sync/manual_sync.dart';
import 'package:diving_down/domain/sync/sync_backup.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:drift/native.dart';

/// A pasta que os aparelhos compartilham (a do Google Drive ou do OneDrive, um pendrive...):
/// guarda o último arquivo de sincronização salvo nela.
class SharedFolder {
  List<int>? file;
}

/// Um aparelho de teste: banco em memória e a sincronização manual ligada a [folder].
class TestDevice {
  TestDevice(this.folder, {DateTime Function()? now})
      : db = AppDatabase(NativeDatabase.memory()),
        backupDir = Directory.systemTemp.createTempSync('dd_sync_') {
    store = SyncStore(db);
    service = ManualSync(db, backup: SyncBackup(db, () async => backupDir), now: now);
  }

  final SharedFolder folder;
  final AppDatabase db;
  final Directory backupDir;
  late final SyncStore store;
  late final ManualSync service;

  /// O que o usuário faz para pôr o aparelho em dia: lê o arquivo da pasta, se houver, e
  /// salva lá o arquivo novo deste aparelho.
  Future<SyncOutcome> sync() async {
    final existing = folder.file;
    final outcome = existing == null ? const SyncOutcome() : await service.importFile(existing);
    if (outcome.ok) folder.file = utf8.encode(await service.exportFile());
    return outcome;
  }

  /// O banco inteiro como texto, para comparar antes e depois.
  Future<String> dump() async => SyncFile.encode(await store.readSnapshot());

  /// Cada linha de cada tabela do banco, menos o `SyncState` (onde fica o `lastError`).
  Future<Map<String, List<Map<String, Object?>>>> tables() async => {
        for (final t in db.allTables)
          if (t.actualTableName != db.syncState.actualTableName)
            t.actualTableName:
                (await db.customSelect('SELECT * FROM ${t.actualTableName} ORDER BY rowid').get()).map((r) => r.data).toList(),
      };

  Future<void> close() async {
    await db.close();
    backupDir.deleteSync(recursive: true);
  }
}
