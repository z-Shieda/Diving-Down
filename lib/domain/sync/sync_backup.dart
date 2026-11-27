import 'dart:io';

import '../../data/database.dart';
import '../export_service.dart';
import 'sync_merge.dart';
import 'sync_store.dart';

/// Backup do ERR-09: antes de uma junção que apaga um deck inteiro ou mais de 20% dos cartões
/// de um deck, grava o exportado (001) de cada deck afetado em
/// `<suporte do app>/backups_sincronizacao/<data>/`. Ficam as [keep] pastas mais novas.
class SyncBackup {
  SyncBackup(this._db, this._baseDir, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  static const folder = 'backups_sincronizacao';
  static const keep = 3;

  final AppDatabase _db;

  /// A pasta de suporte do app (nos testes, uma pasta temporária).
  final Future<Directory> Function() _baseDir;
  final DateTime Function() _now;

  /// Grava o backup se [r] passa do limite; devolve se gravou. Grava `lastBackupAt` (ms).
  Future<bool> beforeApply(MergeResult r) async {
    final affected = <Deck>{};
    final deleted = r.deckDeletes.toSet();
    for (final uuid in deleted) {
      final deck = await (_db.select(_db.decks)..where((d) => d.uuid.equals(uuid))).getSingleOrNull();
      if (deck != null) affected.add(deck);
    }
    final lost = <int, int>{};
    if (r.cardDeletes.isNotEmpty) {
      final cards = await (_db.select(_db.cards)..where((c) => c.uuid.isIn(r.cardDeletes))).get();
      for (final c in cards) {
        lost[c.deckId] = (lost[c.deckId] ?? 0) + 1;
      }
    }
    for (final MapEntry(key: deckId, value: count) in lost.entries) {
      final deck = await (_db.select(_db.decks)..where((d) => d.id.equals(deckId))).getSingle();
      if (deleted.contains(deck.uuid)) continue;
      final total = await (_db.select(_db.cards)..where((c) => c.deckId.equals(deckId))).get();
      // Mais de 20%: 1 de 5 não passa; 2 de 5 passa.
      if (count * 5 > total.length) affected.add(deck);
    }
    if (affected.isEmpty) return false;

    final now = _now();
    final root = Directory('${(await _baseDir()).path}${Platform.pathSeparator}$folder');
    var dir = Directory('${root.path}${Platform.pathSeparator}${_stamp(now)}');
    for (var n = 2; await dir.exists(); n++) {
      dir = Directory('${root.path}${Platform.pathSeparator}${_stamp(now)}-$n');
    }
    await dir.create(recursive: true);
    final used = <String>{};
    for (final deck in affected.toList()..sort((a, b) => a.name.compareTo(b.name))) {
      var name = _safe(deck.name);
      for (var n = 2; !used.add(name.toLowerCase()); n++) {
        name = '${_safe(deck.name)} ($n)';
      }
      await File('${dir.path}${Platform.pathSeparator}$name.json').writeAsString(await ExportService(_db).exportDeck(deck.id));
    }

    final folders = [for (final e in root.listSync()) if (e is Directory) e]
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final old in folders.take(folders.length > keep ? folders.length - keep : 0)) {
      await old.delete(recursive: true);
    }
    await SyncStore(_db).write('lastBackupAt', '${now.millisecondsSinceEpoch}');
    return true;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// Data local que ordena como texto: `2026-11-27_10-15-30`.
  static String _stamp(DateTime d) =>
      '${d.year}-${_two(d.month)}-${_two(d.day)}_${_two(d.hour)}-${_two(d.minute)}-${_two(d.second)}';

  /// Nome de arquivo sem os caracteres que o Windows recusa.
  static String _safe(String name) {
    final s = name.replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1f]'), '_').trim();
    return s.isEmpty ? 'deck' : s;
  }
}
