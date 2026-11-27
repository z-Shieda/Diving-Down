import 'dart:convert';

import '../deck_service.dart';
import 'sync_file.dart';

/// Troca de `uuid` de um item local pelo do remoto na primeira sincronização (FIRST-01..03).
/// [entity] é `deck`, `card`, `lesson` ou `review`.
class SyncRemap extends SyncItem {
  const SyncRemap({required this.entity, required this.from, required this.to});

  final String entity;
  final String from;
  final String to;

  @override
  Map<String, Object?> toJson() => {'entity': entity, 'from': from, 'to': to};
}

/// O documento final e o que muda no banco local para chegar a ele. As mudanças valem sobre
/// o local depois dos [remaps].
class MergeResult {
  const MergeResult({
    required this.document,
    this.remaps = const [],
    this.deckUpserts = const [],
    this.deckDeletes = const [],
    this.cardUpserts = const [],
    this.cardDeletes = const [],
    this.lessonUpserts = const [],
    this.reviewInserts = const [],
    this.kanaInserts = const [],
    this.completedUpserts = const [],
    this.sentenceUpserts = const [],
    this.sentenceDeletes = const [],
    this.studyDayInserts = const [],
    this.otherWriting,
    this.lastLesson,
    this.tombstoneUpserts = const [],
    this.tombstoneDeletes = const [],
  });

  final SyncDocument document;
  final List<SyncRemap> remaps;
  final List<SyncDeck> deckUpserts;

  /// `uuid` dos decks locais que somem (com cartões e revisões).
  final List<String> deckDeletes;
  final List<SyncCard> cardUpserts;

  /// `uuid` dos cartões locais que somem (com as revisões), inclusive os de deck que some.
  final List<String> cardDeletes;
  final List<SyncLesson> lessonUpserts;
  final List<SyncReview> reviewInserts;
  final List<SyncKanaAttempt> kanaInserts;
  final List<SyncCompletedLesson> completedUpserts;
  final List<SyncSentence> sentenceUpserts;

  /// Frases locais que somem, com a data que tinham no local.
  final List<SyncSentence> sentenceDeletes;
  final List<String> studyDayInserts;

  /// Linhas da escrita dos outros aparelhos, inteiras; nulo quando não mudou.
  final List<SyncWriting>? otherWriting;

  /// Nula quando não mudou.
  final SyncLastLesson? lastLesson;
  final List<SyncTombstone> tombstoneUpserts;
  final List<SyncTombstone> tombstoneDeletes;

  bool get hasChanges =>
      remaps.isNotEmpty ||
      deckUpserts.isNotEmpty ||
      deckDeletes.isNotEmpty ||
      cardUpserts.isNotEmpty ||
      cardDeletes.isNotEmpty ||
      lessonUpserts.isNotEmpty ||
      reviewInserts.isNotEmpty ||
      kanaInserts.isNotEmpty ||
      completedUpserts.isNotEmpty ||
      sentenceUpserts.isNotEmpty ||
      sentenceDeletes.isNotEmpty ||
      studyDayInserts.isNotEmpty ||
      otherWriting != null ||
      lastLesson != null ||
      tombstoneUpserts.isNotEmpty ||
      tombstoneDeletes.isNotEmpty;
}

/// Junção do local com o remoto (design, "Junção"). Função pura: não lê relógio nem banco.
class SyncMerge {
  const SyncMerge._();

  static MergeResult merge(
    SyncDocument local,
    SyncDocument? remote, {
    required String deviceId,
    required bool firstSync,
  }) {
    final r = remote ?? SyncDocument(writtenBy: deviceId);
    const remaps = <SyncRemap>[];
    final l = local;

    // Regra 2: marcas, união.
    final marks = _mergeMarks(l.tombstones, r.tombstones);
    final deckMarks = {for (final t in marks) if (t.entity == 'deck') t.uuid};
    final cardMarks = {for (final t in marks) if (t.entity == 'card') t.uuid};

    // Regra 3: versão inteira mais recente; apagar vence editar.
    final decksByUuid = _newest(l.decks, r.decks, (d) => d.uuid, (d) => (d.updatedAt, d.updatedBy))
      ..removeWhere((uuid, _) => deckMarks.contains(uuid));
    final allCards = [...l.cards, ...r.cards];
    final cardsByUuid = _newest(l.cards, r.cards, (c) => c.uuid, (c) => (c.updatedAt, c.updatedBy))
      ..removeWhere((uuid, c) => cardMarks.contains(uuid) || !decksByUuid.containsKey(c.deck));
    final lessons = _newest(l.lessons, r.lessons, (x) => x.uuid, (x) => (x.updatedAt, x.updatedBy));

    // Regra 4: revisões e quiz de kana, união; revisão de cartão que sumiu some (MRG-05).
    final reviews = _union(l.reviews, r.reviews, (v) => v.uuid)..removeWhere((_, v) => !cardsByUuid.containsKey(v.card));
    final kana = _union(l.kanaAttempts, r.kanaAttempts, (k) => k.uuid);

    // Regra 5: lições concluídas, a data mais antiga.
    final completed = <String, SyncCompletedLesson>{};
    for (final c in [...l.completedLessons, ...r.completedLessons]) {
      final seen = completed[c.lessonKey];
      if (seen == null || c.at.isBefore(seen.at)) completed[c.lessonKey] = c;
    }

    // Regra 10: nome repetido.
    final decks = _renameRepeated(decksByUuid.values.toList());

    // Regra 11: marca de cartão de deck também marcado sai do arquivo.
    final cardDeck = {for (final c in allCards) c.uuid: c.deck};
    marks.removeWhere((t) => t.entity == 'card' && deckMarks.contains(cardDeck[t.uuid]));

    final doc = SyncDocument(
      writtenBy: deviceId,
      decks: decks,
      cards: cardsByUuid.values.toList(),
      reviews: reviews.values.toList(),
      lessons: lessons.values.toList(),
      completedLessons: completed.values.toList(),
      writing: l.writing,
      sentences: l.sentences,
      studyDays: l.studyDays,
      kanaAttempts: kana.values.toList(),
      lastLesson: l.lastLesson,
      tombstones: marks,
    );
    return _changes(l, doc, remaps, deviceId);
  }

  /// O que muda do local [l] até o documento [doc].
  static MergeResult _changes(SyncDocument l, SyncDocument doc, List<SyncRemap> remaps, String deviceId) {
    List<T> upserts<T extends SyncItem>(List<T> next, List<T> before, String Function(T) id) {
      final old = {for (final x in before) id(x): x};
      return [for (final x in next) if (old[id(x)] != x) x];
    }

    List<String> gone<T>(List<T> before, List<T> next, String Function(T) id) {
      final kept = {for (final x in next) id(x)};
      return [for (final x in before) if (!kept.contains(id(x))) id(x)];
    }

    String markId(SyncTombstone t) => '${t.entity}\u0000${t.uuid}';
    final keptMarks = {for (final t in doc.tombstones) markId(t)};

    return MergeResult(
      document: doc,
      remaps: remaps,
      deckUpserts: upserts(doc.decks, l.decks, (d) => d.uuid),
      deckDeletes: gone(l.decks, doc.decks, (d) => d.uuid),
      cardUpserts: upserts(doc.cards, l.cards, (c) => c.uuid),
      cardDeletes: gone(l.cards, doc.cards, (c) => c.uuid),
      lessonUpserts: upserts(doc.lessons, l.lessons, (x) => x.uuid),
      reviewInserts: _added(doc.reviews, l.reviews, (v) => v.uuid),
      kanaInserts: _added(doc.kanaAttempts, l.kanaAttempts, (k) => k.uuid),
      completedUpserts: upserts(doc.completedLessons, l.completedLessons, (c) => c.lessonKey),
      sentenceUpserts: upserts(doc.sentences, l.sentences, (s) => s.text),
      sentenceDeletes: [
        for (final s in l.sentences)
          if (!doc.sentences.any((d) => d.text == s.text)) s,
      ],
      studyDayInserts: [for (final d in doc.studyDays) if (!l.studyDays.contains(d)) d],
      otherWriting: _sameWriting(l.writing, doc.writing, deviceId) ? null : [
        for (final w in doc.writing) if (w.device != deviceId) w,
      ],
      lastLesson: doc.lastLesson != null && doc.lastLesson != l.lastLesson ? doc.lastLesson : null,
      tombstoneUpserts: upserts(doc.tombstones, l.tombstones, markId),
      tombstoneDeletes: [for (final t in l.tombstones) if (!keptMarks.contains(markId(t))) t],
    );
  }

  static bool _sameWriting(List<SyncWriting> a, List<SyncWriting> b, String deviceId) {
    String key(SyncWriting w) => jsonEncode(w.toJson());
    final x = {for (final w in a) if (w.device != deviceId) key(w)};
    final y = {for (final w in b) if (w.device != deviceId) key(w)};
    return x.length == y.length && x.containsAll(y);
  }

  static List<T> _added<T>(List<T> next, List<T> before, String Function(T) id) {
    final old = {for (final x in before) id(x)};
    return [for (final x in next) if (!old.contains(id(x))) x];
  }

  /// Marcas: deck e cartão ficam com a mais antiga (design, regra 2).
  // SPEC_DEVIATION: a marca de Frase fica com a mais recente, não com a mais antiga.
  // Reason: uma Frase pode ser salva de novo e apagada de novo (T05); com a marca antiga, a
  // cópia salva entre as duas vezes voltaria (salva_em > marca), contra o último apagar.
  static List<SyncTombstone> _mergeMarks(List<SyncTombstone> a, List<SyncTombstone> b) {
    final out = <String, SyncTombstone>{};
    for (final t in [...a, ...b]) {
      final key = '${t.entity}\u0000${t.uuid}';
      final seen = out[key];
      final keep = seen == null || (t.entity == 'frase' ? t.at > seen.at : t.at < seen.at);
      if (keep) out[key] = t;
    }
    return out.values.toList();
  }

  /// Por identidade, a versão com maior (`alterado_em`, `alterado_por`); empate completo
  /// decide pelo conteúdo, para os dois aparelhos escolherem a mesma.
  static Map<String, T> _newest<T extends SyncItem>(
      List<T> a, List<T> b, String Function(T) id, (int, String) Function(T) stamp) {
    final out = <String, T>{};
    for (final x in [...a, ...b]) {
      final seen = out[id(x)];
      if (seen == null || _compare(x, seen, stamp) > 0) out[id(x)] = x;
    }
    return out;
  }

  static int _compare<T extends SyncItem>(T x, T y, (int, String) Function(T) stamp) {
    final (xa, xb) = stamp(x);
    final (ya, yb) = stamp(y);
    if (xa != ya) return xa.compareTo(ya);
    if (xb != yb) return xb.compareTo(yb);
    return jsonEncode(x.toJson()).compareTo(jsonEncode(y.toJson()));
  }

  /// União por identidade; com o mesmo id fica a primeira (local).
  static Map<String, T> _union<T>(List<T> a, List<T> b, String Function(T) id) {
    final out = <String, T>{};
    for (final x in [...a, ...b]) {
      out.putIfAbsent(id(x), () => x);
    }
    return out;
  }

  /// ERR-07: decks diferentes com o mesmo nome (DECK-04): o de `criado_em` mais recente
  /// (empate: maior `uuid`) ganha " (cópia)", com `alterado_em` = o maior do grupo + 1.
  static List<SyncDeck> _renameRepeated(List<SyncDeck> decks) {
    final groups = <String, List<SyncDeck>>{};
    for (final d in decks) {
      groups.putIfAbsent(DeckService.normalizeName(d.name), () => []).add(d);
    }
    final taken = groups.keys.toSet();
    final renamed = <String, SyncDeck>{};
    for (final key in groups.keys.toList()..sort()) {
      final group = groups[key]!;
      if (group.length < 2) continue;
      group.sort((a, b) {
        final byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.uuid.compareTo(b.uuid);
      });
      final stamp = group.map((d) => d.updatedAt).reduce((a, b) => a > b ? a : b) + 1;
      for (final d in group.skip(1)) {
        final name = _freeName(d.name.trim(), taken);
        taken.add(DeckService.normalizeName(name));
        renamed[d.uuid] = d.copyWith(name: name, updatedAt: stamp);
      }
    }
    return [for (final d in decks) renamed[d.uuid] ?? d];
  }

  /// A regra de `ImportService.freeNameBy` (EXP-04/EXP-05), síncrona: `nome (cópia)`,
  /// `nome (cópia 2)`…
  static String _freeName(String name, Set<String> taken) {
    bool used(String n) => taken.contains(DeckService.normalizeName(n));
    var candidate = '$name (cópia)';
    for (var n = 2; used(candidate); n++) {
      candidate = '$name (cópia $n)';
    }
    return candidate;
  }
}
