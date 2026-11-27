import 'dart:io';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/sync/sync_backup.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_service.dart';
import 'package:diving_down/domain/sync/sync_store.dart';
import 'package:drift/native.dart';

import '../../support/fake_cloud_auth.dart';
import '../../support/fake_cloud_file.dart';

/// Um aparelho de teste: banco em memória, login falso já conectado e o serviço ligado a [cloud].
class TestDevice {
  TestDevice(this.cloud, {DateTime Function()? now})
      : db = AppDatabase(NativeDatabase.memory()),
        auth = FakeCloudAuth().signedIn(),
        backupDir = Directory.systemTemp.createTempSync('dd_sync_') {
    store = SyncStore(db);
    service = SyncService(db,
        clouds: [CloudConnection(auth, cloud)], backup: SyncBackup(db, () async => backupDir), now: now);
  }

  final FakeCloudFile cloud;
  final AppDatabase db;
  final FakeCloudAuth auth;
  final Directory backupDir;
  late final SyncStore store;
  late final SyncService service;

  /// Grava `cloud = google`, como o `connect` do controlador.
  Future<TestDevice> connected() async {
    await store.write('cloud', 'google');
    return this;
  }

  Future<SyncOutcome> sync() => service.syncOnce();

  /// O banco inteiro como texto, para comparar antes e depois.
  Future<String> dump() async => SyncFile.encode(await store.readSnapshot());

  Future<void> close() async {
    await db.close();
    backupDir.deleteSync(recursive: true);
  }
}
