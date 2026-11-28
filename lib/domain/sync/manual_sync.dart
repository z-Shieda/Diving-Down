import 'dart:convert';

import '../../data/database.dart';
import 'sync_backup.dart';
import 'sync_file.dart';
import 'sync_merge.dart';
import 'sync_store.dart';

/// Limite do arquivo de sincronização (ERR-10): acima disso não é lido.
const syncFileMaxBytes = 50 * 1024 * 1024;

/// Por que um arquivo não foi lido (só o tipo; nada do conteúdo).
enum SyncError {
  /// Arquivo inválido ou grande demais (ERR-04, ERR-10).
  damaged,

  /// Gerado por uma versão mais nova do app (ERR-03).
  newerVersion,
}

/// Como terminou a leitura de um arquivo.
class SyncOutcome {
  const SyncOutcome({this.error, this.changed = false});

  final SyncError? error;

  /// O banco mudou (SYNC-05).
  final bool changed;

  bool get ok => error == null;
}

/// Sincronização manual: o usuário gera o arquivo num aparelho, leva ao outro (pela pasta do
/// Google Drive, do OneDrive, por cabo...) e lê lá. Ler junta o arquivo com os dados do aparelho
/// pelas regras da junção; nada é perdido dos dois lados.
class ManualSync {
  ManualSync(this._db, {this.backup, DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;

  /// Backup do ERR-09, antes de aplicar.
  final SyncBackup? backup;
  final DateTime Function() _now;

  /// Tudo o que sincroniza, no formato aberto do arquivo (SYNC-01).
  Future<String> exportFile() async {
    final store = SyncStore(_db);
    final text = SyncFile.encode(await store.readSnapshot());
    await store.write('lastExportAt', '${_now().millisecondsSinceEpoch}');
    return text;
  }

  /// Junta o arquivo [bytes] com o banco (SYNC-02). Erro: o banco fica como estava.
  Future<SyncOutcome> importFile(List<int> bytes) async {
    final store = SyncStore(_db);
    final SyncDocument remote;
    try {
      // ERR-10: acima de 50 MB nem lê.
      if (bytes.length > syncFileMaxBytes) throw SyncFileError.damaged;
      remote = SyncFile.parse(utf8.decode(bytes));
    } on SyncFileError catch (e) {
      return SyncOutcome(error: e == SyncFileError.newerVersion ? SyncError.newerVersion : SyncError.damaged);
    } on FormatException {
      // Bytes que não são UTF-8.
      return const SyncOutcome(error: SyncError.damaged);
    }
    // Sempre como primeira junção: itens iguais criados nos dois aparelhos viram um só (FIRST-01..03).
    final result = SyncMerge.merge(
      await store.readSnapshot(),
      remote,
      deviceId: await _db.deviceId(),
      firstSync: true,
    );
    await backup?.beforeApply(result);
    final changed = await store.apply(result);
    await store.write('lastImportAt', '${_now().millisecondsSinceEpoch}');
    return SyncOutcome(changed: changed);
  }
}
