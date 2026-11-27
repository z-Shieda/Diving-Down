import 'package:flutter/foundation.dart';

import '../../data/database.dart';
import 'cloud_auth.dart';
import 'sync_service.dart';
import 'sync_store.dart';

enum SyncStatus { disconnected, idle, running, needsLogin }

/// Estado da sincronização para a tela e porta de entrada dos gatilhos (design, "Controle").
class SyncController extends ChangeNotifier {
  SyncController(this._db, this._service, {required this.auths});

  final AppDatabase _db;
  final SyncService _service;
  /// O login de cada nuvem do app.
  final List<CloudAuth> auths;

  SyncStatus _status = SyncStatus.disconnected;
  String? _cloud;
  String? _account;
  DateTime? _lastSyncAt;
  DateTime? _lastBackupAt;
  SyncError? _lastError;
  var _dataRevision = 0;
  Future<void>? _running;
  var _again = false;

  SyncStatus get status => _status;

  /// A nuvem conectada (`google`), ou nula.
  String? get cloud => _cloud;

  /// E-mail da conta conectada.
  String? get account => _account;
  DateTime? get lastSyncAt => _lastSyncAt;
  DateTime? get lastBackupAt => _lastBackupAt;
  SyncError? get lastError => _lastError;

  /// Sobe quando uma sincronização muda dados do banco; as telas recarregam (SYNC-05).
  int get dataRevision => _dataRevision;

  bool get connected => _status != SyncStatus.disconnected;

  SyncStore get _store => SyncStore(_db);

  CloudAuth? _auth(String? cloud) => auths.where((a) => a.cloud == cloud).firstOrNull;

  /// Ao abrir o app: continua conectado sem login (CONN-05). Não sincroniza; quem abre pede.
  Future<void> restore() async {
    final cloud = await _store.read('cloud');
    final auth = _auth(cloud);
    await _readState();
    if (auth == null) {
      _set(SyncStatus.disconnected, cloud: null, account: null);
      return;
    }
    final account = await auth.restore();
    _set(account == null ? SyncStatus.needsLogin : SyncStatus.idle, cloud: cloud, account: account?.email);
  }

  /// Abre o login de [cloud] (CONN-01). Sucesso: grava a nuvem e faz a primeira sincronização
  /// (CONN-02). Cancelado ou falhou: continua como estava, sem mudar dados (CONN-03), e devolve false.
  Future<bool> connect(String cloud) async {
    final auth = _auth(cloud);
    if (auth == null) return false;
    final CloudAccount account;
    try {
      account = await auth.signIn();
    } on AuthCancelled {
      return false;
    } on AuthFailed {
      return false;
    }
    // Conectar de novo (ou outra nuvem) conta como primeira sincronização.
    for (final key in ['lastFileId', 'lastVersion', 'lastUploadHash', 'lastError']) {
      await _store.write(key, null);
    }
    await _store.write('cloud', cloud);
    _lastError = null;
    _set(SyncStatus.idle, cloud: cloud, account: account.email);
    await request();
    return true;
  }

  /// Para de sincronizar; os dados do aparelho e o arquivo da nuvem ficam (CONN-04).
  Future<void> disconnect() async {
    await _running;
    await _auth(_cloud)?.signOut();
    for (final key in ['cloud', 'lastFileId', 'lastVersion', 'lastUploadHash', 'lastError']) {
      await _store.write(key, null);
    }
    _lastError = null;
    _set(SyncStatus.disconnected, cloud: null, account: null);
  }

  /// Pede uma sincronização (SYNC-07): se nenhuma roda, roda; se uma roda, marca "mais uma" e
  /// devolve o mesmo Future, que termina depois dessa outra. Nunca roda duas ao mesmo tempo.
  Future<void> request() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    if (_status != SyncStatus.idle) return Future.value();
    return _running = _loop();
  }

  Future<void> _loop() async {
    try {
      do {
        _again = false;
        _set(SyncStatus.running);
        final outcome = await _service.syncOnce();
        if (outcome.changed) _dataRevision++;
        _lastError = outcome.error;
        await _readState();
        _set(outcome.error == SyncError.needsLogin ? SyncStatus.needsLogin : SyncStatus.idle);
      } while (_again && _status == SyncStatus.idle);
    } finally {
      _running = null;
    }
  }

  Future<void> _readState() async {
    DateTime? at(String? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(int.parse(ms));
    _lastSyncAt = at(await _store.read('lastSyncAt'));
    _lastBackupAt = at(await _store.read('lastBackupAt'));
    final error = await _store.read('lastError');
    _lastError = SyncError.values.where((e) => e.name == error).firstOrNull;
  }

  static const _keep = Object();

  void _set(SyncStatus status, {Object? cloud = _keep, Object? account = _keep}) {
    _status = status;
    if (cloud != _keep) _cloud = cloud as String?;
    if (account != _keep) _account = account as String?;
    notifyListeners();
  }
}
