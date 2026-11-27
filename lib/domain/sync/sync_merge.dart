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
    // Regra 1: na primeira sincronização, itens iguais aos do remoto passam a usar o uuid dele.
    final remaps = firstSync ? _firstSyncRemaps(local, r) : const <SyncRemap>[];
    final l = _applyRemaps(local, remaps);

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

    // Regra 6 (DATA-01): a linha deste aparelho vem sempre do local; a dos outros, de quem
    // tiver mais vezes (cada aparelho só escreve a própria, então nada conta duas vezes).
    final writing = <String, SyncWriting>{
      for (final w in l.writing)
        if (w.device == deviceId) '${w.kanji}\u0000${w.device}': w,
    };
    for (final w in [...l.writing, ...r.writing]) {
      if (w.device == deviceId) continue;
      final key = '${w.kanji}\u0000${w.device}';
      final seen = writing[key];
      if (seen == null || w.count > seen.count || (w.count == seen.count && w.lastAt.isAfter(seen.lastAt))) {
        writing[key] = w;
      }
    }

    // Regra 7 (DATA-02): Frase salva antes da marca some; as que ficam, por texto, com a menor
    // `salva_em`. Salva de novo depois de apagada (`salva_em` > marca) volta.
    final sentenceMarks = {for (final t in marks) if (t.entity == 'frase') t.uuid: t.at};
    final sentences = <String, SyncSentence>{};
    for (final x in [...l.sentences, ...r.sentences]) {
      final markAt = sentenceMarks[x.text];
      if (markAt != null && x.savedAt.millisecondsSinceEpoch <= markAt) continue;
      final seen = sentences[x.text];
      if (seen == null || x.savedAt.isBefore(seen.savedAt)) sentences[x.text] = x;
    }

    // Regra 8 (DATA-03): dias estudados, união.
    final days = {...l.studyDays, ...r.studyDays}.toList()..sort();

    // Regra 9 (DATA-05): última lição de maior `em`.
    var last = l.lastLesson;
    final theirs = r.lastLesson;
    if (theirs != null &&
        (last == null || theirs.at > last.at || (theirs.at == last.at && theirs.lessonKey.compareTo(last.lessonKey) > 0))) {
      last = theirs;
    }

    final doc = SyncDocument(
      writtenBy: deviceId,
      decks: decks,
      cards: cardsByUuid.values.toList(),
      reviews: reviews.values.toList(),
      lessons: lessons.values.toList(),
      completedLessons: completed.values.toList(),
      writing: writing.values.toList(),
      sentences: sentences.values.toList(),
      studyDays: days,
      kanaAttempts: kana.values.toList(),
      lastLesson: last,
      tombstones: marks,
    );
    return _changes(l, doc, remaps, deviceId);
  }

  /// Regra 1 (FIRST-01..03): só itens locais cujo `uuid` o remoto não tem nem marcou.
  static List<SyncRemap> _firstSyncRemaps(SyncDocument l, SyncDocument r) {
    final remaps = <SyncRemap>[];
    Set<String> marked(String entity) => {for (final t in r.tombstones) if (t.entity == entity) t.uuid};

    // FIRST-01: deck com o mesmo nome normalizado e idioma.
    final remoteDecks = {for (final d in r.decks) d.uuid};
    final localDecks = {for (final d in l.decks) d.uuid};
    final deckMarks = marked('deck');
    final freeRemote = [for (final d in r.decks) if (!localDecks.contains(d.uuid)) d];
    // Decks já com o mesmo uuid (catálogo, lições) também juntam os cartões iguais.
    final pairs = {for (final d in l.decks) if (remoteDecks.contains(d.uuid)) d.uuid: d.uuid};
    for (final d in [...l.decks]..sort((a, b) => a.uuid.compareTo(b.uuid))) {
      if (remoteDecks.contains(d.uuid) || deckMarks.contains(d.uuid)) continue;
      final key = DeckService.normalizeName(d.name);
      final match = freeRemote
          .where((x) => x.language == d.language && DeckService.normalizeName(x.name) == key)
          .firstOrNull;
      if (match == null) continue;
      freeRemote.remove(match);
      pairs[d.uuid] = match.uuid;
      remaps.add(SyncRemap(entity: 'deck', from: d.uuid, to: match.uuid));
    }

    // FIRST-02: nesses decks, cartão com frente, verso e leitura iguais, com as revisões.
    final remoteCards = {for (final c in r.cards) c.uuid};
    final localCards = {for (final c in l.cards) c.uuid};
    final cardMarks = marked('card');
    final remoteReviews = {for (final v in r.reviews) v.uuid};
    final localReviews = {for (final v in l.reviews) v.uuid};
    for (final MapEntry(key: mine, value: theirs) in pairs.entries) {
      final free = [
        for (final c in r.cards)
          if (c.deck == theirs && !localCards.contains(c.uuid)) c,
      ]..sort((a, b) => a.uuid.compareTo(b.uuid));
      final candidates = [
        for (final c in l.cards)
          if (c.deck == mine && !remoteCards.contains(c.uuid) && !cardMarks.contains(c.uuid)) c,
      ]..sort((a, b) => a.uuid.compareTo(b.uuid));
      for (final c in candidates) {
        final match = free.where((x) => x.front == c.front && x.back == c.back && x.reading == c.reading).firstOrNull;
        if (match == null) continue;
        free.remove(match);
        remaps.add(SyncRemap(entity: 'card', from: c.uuid, to: match.uuid));
        // A mesma revisão importada nos dois (mesmo exportado): data ao segundo, resposta e treino.
        final theirReviews = [
          for (final v in r.reviews)
            if (v.card == match.uuid && !localReviews.contains(v.uuid)) v,
        ]
          ..sort((a, b) => a.uuid.compareTo(b.uuid));
        final myReviews = [
          for (final v in l.reviews)
            if (v.card == c.uuid && !remoteReviews.contains(v.uuid)) v,
        ]..sort((a, b) => a.uuid.compareTo(b.uuid));
        for (final v in myReviews) {
          final same = theirReviews
              .where((x) => x.at == v.at && x.grade == v.grade && x.practice == v.practice)
              .firstOrNull;
          if (same == null) continue;
          theirReviews.remove(same);
          remaps.add(SyncRemap(entity: 'review', from: v.uuid, to: same.uuid));
        }
      }
    }

    // FIRST-03: lição importada com o mesmo título normalizado e as mesmas palavras na ordem.
    final remoteLessons = {for (final x in r.lessons) x.uuid};
    final localLessons = {for (final x in l.lessons) x.uuid};
    final freeLessons = [for (final x in r.lessons) if (!localLessons.contains(x.uuid)) x];
    for (final x in [...l.lessons]..sort((a, b) => a.uuid.compareTo(b.uuid))) {
      if (remoteLessons.contains(x.uuid)) continue;
      final key = DeckService.normalizeName(x.title);
      final words = jsonEncode([for (final w in x.words) w.toJson()]);
      final match = freeLessons
          .where((y) =>
              DeckService.normalizeName(y.title) == key && jsonEncode([for (final w in y.words) w.toJson()]) == words)
          .firstOrNull;
      if (match == null) continue;
      freeLessons.remove(match);
      remaps.add(SyncRemap(entity: 'lesson', from: x.uuid, to: match.uuid));
    }
    return remaps;
  }

  /// O local com os `uuid` trocados; a chave `imported:` acompanha a lição.
  static SyncDocument _applyRemaps(SyncDocument l, List<SyncRemap> remaps) {
    if (remaps.isEmpty) return l;
    Map<String, String> of(String entity) => {for (final m in remaps) if (m.entity == entity) m.from: m.to};
    final decks = of('deck'), cards = of('card'), reviews = of('review'), lessons = of('lesson');
    String key(String k) {
      final m = RegExp(r'^imported:(.+)$').firstMatch(k);
      final to = m == null ? null : lessons[m[1]!];
      return to == null ? k : 'imported:$to';
    }

    final completed = <String, SyncCompletedLesson>{};
    for (final c in l.completedLessons) {
      final moved = SyncCompletedLesson(lessonKey: key(c.lessonKey), at: c.at);
      final seen = completed[moved.lessonKey];
      if (seen == null || moved.at.isBefore(seen.at)) completed[moved.lessonKey] = moved;
    }
    final last = l.lastLesson;
    return SyncDocument(
      writtenBy: l.writtenBy,
      decks: [for (final d in l.decks) d.copyWith(uuid: decks[d.uuid])],
      cards: [for (final c in l.cards) c.copyWith(uuid: cards[c.uuid], deck: decks[c.deck])],
      reviews: [for (final v in l.reviews) v.copyWith(uuid: reviews[v.uuid], card: cards[v.card])],
      lessons: [for (final x in l.lessons) x.copyWith(uuid: lessons[x.uuid])],
      completedLessons: completed.values.toList(),
      writing: l.writing,
      sentences: l.sentences,
      studyDays: l.studyDays,
      kanaAttempts: l.kanaAttempts,
      lastLesson: last == null ? null : SyncLastLesson(lessonKey: key(last.lessonKey), at: last.at),
      tombstones: l.tombstones,
    );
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
