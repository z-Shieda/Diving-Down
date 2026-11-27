import 'package:shared_preferences/shared_preferences.dart';

import 'database.dart';

/// A última lição aberta (LOBBY-31), fora da exportação (LOBBY-35). Desde a 004 fica em
/// [SyncState] (`lastLesson`, `lastLessonAt` em ms) para ir com a sincronização (DATA-05).
class LastLessonStore {
  LastLessonStore(this._db, this._prefs, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Onde a lição ficava até o schema 7.
  static const _oldKey = 'lastOpenedLesson';

  final AppDatabase _db;
  final SharedPreferences _prefs;
  final DateTime Function() _now;

  /// Chave da lição (`pack:<n>` ou `imported:<uuid>`); nula se nenhuma foi aberta.
  Future<String?> key() async {
    final row = await _row('lastLesson');
    if (row != null) return row.value;
    return _copyOld();
  }

  /// Grava [lessonKey] com a hora de agora.
  Future<void> remember(String lessonKey) => _db.transaction(() async {
        await _put('lastLesson', lessonKey);
        await _put('lastLessonAt', '${_now().millisecondsSinceEpoch}');
        await _prefs.remove(_oldKey);
      });

  // SPEC_DEVIATION: o design pede a cópia na migração 7 → 8; ela acontece aqui, na primeira
  // leitura. Reason: a migração do drift não alcança o SharedPreferences.
  /// Copia a lição das preferências (até o schema 7) para o banco, com `lastLessonAt` 0 (sem
  /// data, perde para a de qualquer aparelho), trocando `imported:<id>` por `imported:<uuid>`.
  Future<String?> _copyOld() async {
    var old = _prefs.getString(_oldKey);
    if (old == null) return null;
    final imported = RegExp(r'^imported:(\d+)$').firstMatch(old);
    if (imported != null) {
      final lesson = await (_db.select(_db.lessons)..where((l) => l.id.equals(int.parse(imported.group(1)!))))
          .getSingleOrNull();
      if (lesson != null) old = 'imported:${lesson.uuid}';
    }
    await _db.transaction(() async {
      await _put('lastLesson', old!);
      await _put('lastLessonAt', '0');
    });
    await _prefs.remove(_oldKey);
    return old;
  }

  Future<SyncStateRow?> _row(String key) =>
      (_db.select(_db.syncState)..where((s) => s.key.equals(key))).getSingleOrNull();

  Future<void> _put(String key, String value) =>
      _db.into(_db.syncState).insertOnConflictUpdate(SyncStateCompanion.insert(key: key, value: value));
}
