import 'dart:convert';

import '../../data/database.dart';
import 'cloud_auth.dart';
import 'cloud_file.dart';
import 'sync_backup.dart';
import 'sync_file.dart';
import 'sync_merge.dart';
import 'sync_store.dart';

/// Tipos de erro guardados em `SyncState.lastError` (só o nome; segurança, item 9).
enum SyncError {
  /// ERR-01.
  offline,

  /// ERR-06.
  noSpace,

  /// ERR-04, ERR-10.
  damaged,

  /// ERR-03.
  newerVersion,

  /// CONN-06.
  needsLogin,
}

/// Como terminou uma rodada.
class SyncOutcome {
  const SyncOutcome({this.error, this.changed = false, this.ran = true});

  /// Nenhuma nuvem conectada: nada foi feito.
  static const notConnected = SyncOutcome(ran: false);

  final SyncError? error;

  /// O banco mudou (SYNC-05).
  final bool changed;
  final bool ran;

  bool get ok => ran && error == null;
}

/// Uma nuvem do app: o login e o arquivo dela.
class CloudConnection {
  const CloudConnection(this.auth, this.file);

  final CloudAuth auth;
  final CloudFile file;
}

/// Uma rodada de sincronização (design, "Serviço").
class SyncService {
  SyncService(this._db, {required this.clouds, this.backup, DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Leituras do arquivo por rodada: a primeira e mais 3 quando a `version` mudou antes de
  /// gravar (ERR-05); na quarta mudança, erro de conexão.
  static const maxPasses = 4;

  final AppDatabase _db;
  /// As nuvens do app; só a de `SyncState.cloud` é usada.
  final List<CloudConnection> clouds;

  /// Backup do ERR-09, antes de aplicar.
  final SyncBackup? backup;
  final DateTime Function() _now;

  /// Sincroniza com a nuvem de `SyncState.cloud`, só com ela (CONN-08).
  Future<SyncOutcome> syncOnce() async {
    final store = SyncStore(_db);
    final name = await store.read('cloud');
    final cloud = clouds.where((c) => c.auth.cloud == name).firstOrNull;
    if (cloud == null) return SyncOutcome.notConnected;
    var changed = false;
    SyncError error;
    try {
      await cloud.auth.accessToken();
      for (var pass = 0; pass < maxPasses; pass++) {
        final stats = _ordered(await cloud.file.stat());
        // ERR-10: acima de 50 MB nem baixa.
        if (stats.any((s) => s.size > syncFileMaxBytes)) throw SyncFileError.damaged;
        final primary = stats.firstOrNull;
        final lastFileId = await store.read('lastFileId');
        final lastVersion = int.tryParse(await store.read('lastVersion') ?? '');
        final unchanged =
            primary != null && stats.length == 1 && primary.id == lastFileId && primary.version == lastVersion;

        // A nuvem não mudou desde a última rodada: o banco já contém a junção.
        SyncDocument? remote;
        if (!unchanged) {
          for (final s in stats) {
            final doc = SyncFile.parse(utf8.decode(await cloud.file.download(s.id)));
            // Dois arquivos com o mesmo nome (criados ao mesmo tempo): os conteúdos se juntam.
            remote = remote == null ? doc : SyncMerge.merge(remote, doc, deviceId: '', firstSync: true).document;
          }
        }
        final result = SyncMerge.merge(
          await store.readSnapshot(),
          remote,
          deviceId: await _db.deviceId(),
          firstSync: primary != null && primary.id != lastFileId,
        );
        final bytes = utf8.encode(SyncFile.encode(result.document));
        final hash = _hash(bytes);
        if (unchanged && hash == await store.read('lastUploadHash')) {
          // Nada a enviar: aplica direto.
          changed = await _apply(store, result) || changed;
          await _done(store, primary.id, primary.version, hash);
          return SyncOutcome(changed: changed);
        }
        // ERR-05: outro aparelho gravou depois da leitura? Lê e junta de novo.
        final now = _ordered(await cloud.file.stat());
        final moved = now.length != stats.length ||
            (primary != null && (now.first.id != primary.id || now.first.version != primary.version));
        if (moved) continue;
        final written = primary == null ? await cloud.file.create(bytes) : await cloud.file.update(primary.id, bytes);
        for (final extra in stats.skip(1)) {
          await cloud.file.delete(extra.id);
        }
        // ERR-01: a junção só entra no banco depois que o envio deu certo. Se o `apply` falhar
        // aqui, `lastVersion` não muda e a rodada seguinte baixa, junta e aplica de novo (MRG-08).
        changed = await _apply(store, result) || changed;
        await _done(store, written.id, written.version, hash);
        return SyncOutcome(changed: changed);
      }
      error = SyncError.offline;
    } on AuthExpired {
      error = SyncError.needsLogin;
    } on CloudError catch (e) {
      error = switch (e.kind) {
        CloudErrorKind.noSpace => SyncError.noSpace,
        CloudErrorKind.unauthorized => SyncError.needsLogin,
        CloudErrorKind.offline => SyncError.offline,
      };
    } on SyncFileError catch (e) {
      error = e == SyncFileError.newerVersion ? SyncError.newerVersion : SyncError.damaged;
    } on FormatException {
      // Bytes que não são UTF-8.
      error = SyncError.damaged;
    } on Exception {
      error = SyncError.offline;
    }
    await store.write('lastError', error.name);
    return SyncOutcome(error: error, changed: changed);
  }

  /// Backup do ERR-09 e a junção no banco, numa transação (ERR-02).
  Future<bool> _apply(SyncStore store, MergeResult result) async {
    await backup?.beforeApply(result);
    return store.apply(result);
  }

  Future<void> _done(SyncStore store, String fileId, int version, String hash) async {
    await store.write('lastFileId', fileId);
    await store.write('lastVersion', '$version');
    await store.write('lastUploadHash', hash);
    await store.write('lastSyncAt', '${_now().millisecondsSinceEpoch}');
    await store.write('lastError', null);
  }

  /// O mais antigo primeiro: é nele que se grava.
  static List<CloudStat> _ordered(List<CloudStat> stats) => [...stats]..sort((a, b) {
        final byDate = a.createdTime.compareTo(b.createdTime);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });

  /// FNV-1a de 64 bits: basta para saber se o documento mudou desde o último envio.
  static String _hash(List<int> bytes) {
    var h = 0xcbf29ce484222325;
    for (final b in bytes) {
      h = (h ^ b) * 0x100000001b3;
    }
    return h.toUnsigned(64).toRadixString(16);
  }
}
