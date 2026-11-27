import 'dart:convert';

import 'package:diving_down/domain/sync/cloud_file.dart';
import 'package:diving_down/domain/sync/sync_file.dart';

class _Entry {
  _Entry(this.bytes, this.createdTime);
  List<int> bytes;
  int version = 1;
  final DateTime createdTime;
}

/// A pasta do app da nuvem, em memória. `version` sobe a cada gravação, como no Drive.
class FakeCloudFile implements CloudFile {
  final _files = <String, _Entry>{};
  var _next = 0;
  var _clock = DateTime.utc(2026, 11, 27, 12);

  /// Cada chamada, na ordem: `stat`, `download:<id>`, `create`, `update:<id>`, `delete:<id>`.
  final calls = <String>[];

  /// Falhas programadas por operação (`stat`, `download`, `create`, `update`, `delete`):
  /// a operação lança o objeto enquanto ele estiver aqui.
  final fail = <String, Object>{};

  /// Tamanho informado pelo `stat`, por id, no lugar do real (ERR-10).
  final sizes = <String, int>{};

  /// Gancho "outro aparelho grava entre a leitura e a gravação": roda uma vez, logo depois de
  /// um download, e se desarma antes de rodar (pode armar de novo).
  Future<void> Function()? afterDownload;

  /// Os ids, do mais antigo para o mais novo.
  List<String> get ids => _files.keys.toList();

  int version(String id) => _files[id]!.version;

  String text(String id) => utf8.decode(_files[id]!.bytes);

  /// O documento do único arquivo.
  SyncDocument get document => SyncFile.parse(text(_files.keys.single));

  /// Põe um arquivo direto na pasta (duplicados, arquivo danificado).
  String put(String content, {DateTime? createdTime}) {
    final id = 'file-${++_next}';
    _files[id] = _Entry(utf8.encode(content), createdTime ?? _tick());
    return id;
  }

  /// Muda o arquivo por fora (outro aparelho), subindo a `version`.
  void overwrite(String id, String content) {
    final e = _files[id]!;
    e.bytes = utf8.encode(content);
    e.version++;
  }

  DateTime _tick() => _clock = _clock.add(const Duration(seconds: 1));

  void _check(String op) {
    final error = fail[op];
    if (error != null) throw error;
  }

  @override
  Future<List<CloudStat>> stat() async {
    calls.add('stat');
    _check('stat');
    return [
      for (final MapEntry(key: id, value: e) in _files.entries)
        CloudStat(id: id, version: e.version, createdTime: e.createdTime, size: sizes[id] ?? e.bytes.length),
    ];
  }

  @override
  Future<List<int>> download(String id) async {
    calls.add('download:$id');
    _check('download');
    final e = _files[id]!;
    if ((sizes[id] ?? e.bytes.length) > syncFileMaxBytes) throw SyncFileError.damaged;
    final bytes = [...e.bytes];
    final hook = afterDownload;
    afterDownload = null;
    if (hook != null) await hook();
    return bytes;
  }

  @override
  Future<CloudVersion> create(List<int> bytes) async {
    calls.add('create');
    _check('create');
    final id = put(utf8.decode(bytes));
    return (id: id, version: _files[id]!.version);
  }

  @override
  Future<CloudVersion> update(String id, List<int> bytes) async {
    calls.add('update:$id');
    _check('update');
    final e = _files[id]!;
    e.bytes = [...bytes];
    e.version++;
    return (id: id, version: e.version);
  }

  @override
  Future<void> delete(String id) async {
    calls.add('delete:$id');
    _check('delete');
    _files.remove(id);
  }
}
