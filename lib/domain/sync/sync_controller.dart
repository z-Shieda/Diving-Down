import 'package:flutter/foundation.dart';

import '../../data/database.dart';
import 'manual_sync.dart';
import 'sync_store.dart';

/// Estado da sincronização manual para a tela de Configurações e as telas de dados.
class SyncController extends ChangeNotifier {
  SyncController(this._db, this._sync);

  final AppDatabase _db;
  final ManualSync _sync;

  DateTime? _lastExportAt;
  DateTime? _lastImportAt;
  DateTime? _lastBackupAt;
  var _dataRevision = 0;
  var _busy = false;

  DateTime? get lastExportAt => _lastExportAt;
  DateTime? get lastImportAt => _lastImportAt;
  DateTime? get lastBackupAt => _lastBackupAt;

  /// Gerando ou lendo um arquivo.
  bool get busy => _busy;

  /// Sobe quando a leitura de um arquivo muda dados do banco; as telas recarregam (SYNC-05).
  int get dataRevision => _dataRevision;

  SyncStore get _store => SyncStore(_db);

  /// Lê as datas guardadas, para a tela.
  Future<void> restore() async {
    await _readState();
    notifyListeners();
  }

  /// O conteúdo do arquivo de sincronização deste aparelho.
  Future<String> exportFile() => _run(() async {
        final text = await _sync.exportFile();
        await _readState();
        return text;
      });

  /// Junta o arquivo escolhido com os dados deste aparelho.
  Future<SyncOutcome> importFile(List<int> bytes) => _run(() async {
        final outcome = await _sync.importFile(bytes);
        if (outcome.changed) _dataRevision++;
        await _readState();
        return outcome;
      });

  Future<T> _run<T>(Future<T> Function() action) async {
    _busy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> _readState() async {
    DateTime? at(String? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(int.parse(ms));
    _lastExportAt = at(await _store.read('lastExportAt'));
    _lastImportAt = at(await _store.read('lastImportAt'));
    _lastBackupAt = at(await _store.read('lastBackupAt'));
  }
}
