import 'package:drift/drift.dart';

import '../../data/database.dart';
import 'sync_file.dart';
import 'sync_merge.dart';

/// Lê o banco como [SyncDocument] e aplica uma [MergeResult] numa transação (ERR-02).
class SyncStore {
  SyncStore(this._db, {this.onStep});

  final AppDatabase _db;

  /// Só para testes: chamado entre os passos de [apply]; lançar desfaz tudo.
  final Future<void> Function(String step)? onStep;

  /// Valor de [key] em `SyncState`, ou nulo.
  Future<String?> read(String key) async =>
      (await (_db.select(_db.syncState)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  /// Grava [value] em [key]; nulo apaga a chave.
  Future<void> write(String key, String? value) async {
    if (value == null) {
      await (_db.delete(_db.syncState)..where((s) => s.key.equals(key))).go();
    } else {
      await _db.into(_db.syncState).insertOnConflictUpdate(SyncStateCompanion.insert(key: key, value: value));
    }
  }

  /// Tudo o que sincroniza, lido numa transação.
  Future<SyncDocument> readSnapshot() async {
    final device = await _db.deviceId();
    return _db.transaction(() async {
      final decks = await _db.select(_db.decks).get();
      final deckUuid = {for (final d in decks) d.id: d.uuid};
      final cards = await _db.select(_db.cards).get();
      final cardUuid = {for (final c in cards) c.id: c.uuid};
      final lessons = await _db.select(_db.lessons).get();
      final words = await (_db.select(_db.lessonWords)..orderBy([(w) => OrderingTerm(expression: w.position)])).get();
      final lastKey = await read('lastLesson');
      final lastAt = await read('lastLessonAt');
      return SyncDocument(
        writtenBy: device,
        decks: [
          for (final d in decks)
            SyncDeck(
              uuid: d.uuid,
              name: d.name,
              language: d.language,
              newCardsPerDay: d.newCardsPerDay,
              catalogId: d.catalogId,
              createdAt: syncDate(d.createdAt),
              updatedAt: d.updatedAt,
              updatedBy: d.updatedBy,
            ),
        ],
        cards: [
          for (final c in cards)
            SyncCard(
              uuid: c.uuid,
              deck: deckUuid[c.deckId]!,
              front: c.front,
              back: c.back,
              reading: c.reading,
              createdAt: syncDate(c.createdAt),
              updatedAt: c.updatedAt,
              updatedBy: c.updatedBy,
            ),
        ],
        reviews: [
          for (final r in await _db.select(_db.reviews).get())
            SyncReview(uuid: r.uuid, card: cardUuid[r.cardId]!, grade: r.grade, practice: r.isPractice, at: syncDate(r.reviewedAt)),
        ],
        lessons: [
          for (final l in lessons)
            SyncLesson(
              uuid: l.uuid,
              title: l.title,
              language: l.language,
              createdAt: syncDate(l.createdAt),
              updatedAt: l.updatedAt,
              updatedBy: l.updatedBy,
              words: [
                for (final w in words)
                  if (w.lessonId == l.id)
                    SyncLessonWord(
                      writing: w.writing,
                      kana: w.kana,
                      translation: w.translation,
                      example: w.example,
                      exampleTranslation: w.exampleTranslation,
                    ),
              ],
            ),
        ],
        completedLessons: [
          for (final c in await _db.select(_db.completedLessons).get())
            SyncCompletedLesson(lessonKey: c.lessonKey, at: syncDate(c.completedAt)),
        ],
        writing: [
          for (final w in await _db.select(_db.writtenKanji).get())
            SyncWriting(kanji: w.kanji, device: device, count: w.count, lastAt: syncDate(w.lastWrittenAt)),
          for (final w in await _db.select(_db.otherWrittenKanji).get())
            SyncWriting(kanji: w.kanji, device: w.deviceId, count: w.count, lastAt: syncDate(w.lastWrittenAt)),
        ],
        sentences: [
          for (final s in await _db.select(_db.writtenSentences).get()) SyncSentence(text: s.body, savedAt: syncDate(s.savedAt)),
        ],
        studyDays: [for (final d in await _db.select(_db.studyDays).get()) syncDay(d.day)],
        kanaAttempts: [
          for (final k in await _db.select(_db.kanaQuizAttempts).get())
            SyncKanaAttempt(uuid: k.uuid, kana: k.kana, correct: k.correct, at: syncDate(k.answeredAt)),
        ],
        lastLesson: lastKey == null ? null : SyncLastLesson(lessonKey: lastKey, at: int.tryParse(lastAt ?? '') ?? 0),
        tombstones: [
          for (final t in await _db.select(_db.tombstones).get()) SyncTombstone(entity: t.entity, uuid: t.uuid, at: t.deletedAt),
        ],
      );
    });
  }

  /// Aplica [r] numa transação só; cada mudança confere o estado atual da linha, porque a
  /// usuário pode ter estudado ou editado depois de [readSnapshot] (SYNC-06). Devolve se
  /// alguma linha mudou.
  Future<bool> apply(MergeResult r) => _db.transaction(() async {
        var changed = 0;
        Future<void> step(String name) async => await onStep?.call(name);

        for (final m in r.remaps) {
          changed += await _remap(m);
        }
        await step('remaps');

        for (final uuid in r.deckDeletes) {
          final deck = await _deck(uuid);
          if (deck == null) continue;
          final cardIds = _db.selectOnly(_db.cards)
            ..addColumns([_db.cards.id])
            ..where(_db.cards.deckId.equals(deck.id));
          await (_db.delete(_db.reviews)..where((x) => x.cardId.isInQuery(cardIds))).go();
          await (_db.delete(_db.cards)..where((c) => c.deckId.equals(deck.id))).go();
          changed += await (_db.delete(_db.decks)..where((d) => d.id.equals(deck.id))).go();
        }
        for (final uuid in r.cardDeletes) {
          final card = await _card(uuid);
          if (card == null) continue;
          await (_db.delete(_db.reviews)..where((x) => x.cardId.equals(card.id))).go();
          changed += await (_db.delete(_db.cards)..where((c) => c.id.equals(card.id))).go();
        }
        for (final s in r.sentenceDeletes) {
          // Salva de novo durante a sincronização (data maior que a lida): fica.
          changed += await (_db.delete(_db.writtenSentences)
                ..where((x) => x.body.equals(s.text) & x.savedAt.isSmallerOrEqualValue(s.savedAt)))
              .go();
        }
        for (final t in r.tombstoneUpserts) {
          await _db.into(_db.tombstones).insertOnConflictUpdate(
              TombstonesCompanion.insert(entity: t.entity, uuid: t.uuid, deletedAt: t.at));
          changed++;
        }
        for (final t in r.tombstoneDeletes) {
          changed += await (_db.delete(_db.tombstones)
                ..where((x) => x.entity.equals(t.entity) & x.uuid.equals(t.uuid) & x.deletedAt.equals(t.at)))
              .go();
        }
        await step('deletes');

        for (final d in r.deckUpserts) {
          final row = await _deck(d.uuid);
          final companion = DecksCompanion(
            name: Value(d.name),
            language: Value(d.language),
            newCardsPerDay: Value(d.newCardsPerDay),
            catalogId: Value(d.catalogId),
            createdAt: Value(d.createdAt),
            updatedAt: Value(d.updatedAt),
            updatedBy: Value(d.updatedBy),
          );
          if (row == null) {
            if (await _marked('deck', d.uuid)) continue;
            await _db.into(_db.decks).insert(companion.copyWith(uuid: Value(d.uuid)));
            changed++;
          } else if (_newer(d.updatedAt, d.updatedBy, row.updatedAt, row.updatedBy)) {
            changed += await (_db.update(_db.decks)..where((x) => x.id.equals(row.id))).write(companion);
          }
        }
        for (final c in r.cardUpserts) {
          final deck = await _deck(c.deck);
          if (deck == null) continue;
          final row = await _card(c.uuid);
          final companion = CardsCompanion(
            deckId: Value(deck.id),
            front: Value(c.front),
            back: Value(c.back),
            reading: Value(c.reading),
            createdAt: Value(c.createdAt),
            updatedAt: Value(c.updatedAt),
            updatedBy: Value(c.updatedBy),
          );
          if (row == null) {
            if (await _marked('card', c.uuid)) continue;
            await _db.into(_db.cards).insert(companion.copyWith(uuid: Value(c.uuid)));
            changed++;
          } else if (_newer(c.updatedAt, c.updatedBy, row.updatedAt, row.updatedBy)) {
            changed += await (_db.update(_db.cards)..where((x) => x.id.equals(row.id))).write(companion);
          }
        }
        for (final l in r.lessonUpserts) {
          final row = await (_db.select(_db.lessons)..where((x) => x.uuid.equals(l.uuid))).getSingleOrNull();
          final companion = LessonsCompanion(
            title: Value(l.title),
            language: Value(l.language),
            createdAt: Value(l.createdAt),
            updatedAt: Value(l.updatedAt),
            updatedBy: Value(l.updatedBy),
          );
          final int id;
          if (row == null) {
            id = await _db.into(_db.lessons).insert(companion.copyWith(uuid: Value(l.uuid)));
          } else if (_newer(l.updatedAt, l.updatedBy, row.updatedAt, row.updatedBy)) {
            id = row.id;
            await (_db.update(_db.lessons)..where((x) => x.id.equals(id))).write(companion);
            await (_db.delete(_db.lessonWords)..where((w) => w.lessonId.equals(id))).go();
          } else {
            continue;
          }
          for (var i = 0; i < l.words.length; i++) {
            final w = l.words[i];
            await _db.into(_db.lessonWords).insert(LessonWordsCompanion.insert(
                  lessonId: id,
                  position: i,
                  writing: w.writing,
                  kana: w.kana,
                  translation: w.translation,
                  example: Value(w.example),
                  exampleTranslation: Value(w.exampleTranslation),
                ));
          }
          changed++;
        }
        await step('upserts');

        for (final v in r.reviewInserts) {
          final card = await _card(v.card);
          if (card == null) continue;
          changed += await _insertIgnoring(_db.reviews, ReviewsCompanion.insert(
            cardId: card.id,
            grade: v.grade,
            isPractice: Value(v.practice),
            reviewedAt: v.at,
            uuid: Value(v.uuid),
          ));
        }
        for (final k in r.kanaInserts) {
          changed += await _insertIgnoring(_db.kanaQuizAttempts, KanaQuizAttemptsCompanion.insert(
            kana: k.kana,
            correct: k.correct,
            answeredAt: k.at,
            uuid: Value(k.uuid),
          ));
        }
        for (final c in r.completedUpserts) {
          final row = await (_db.select(_db.completedLessons)..where((x) => x.lessonKey.equals(c.lessonKey)))
              .getSingleOrNull();
          if (row == null) {
            await _db.into(_db.completedLessons).insert(
                CompletedLessonsCompanion.insert(lessonKey: c.lessonKey, completedAt: c.at));
            changed++;
          } else if (c.at.isBefore(row.completedAt)) {
            changed += await (_db.update(_db.completedLessons)..where((x) => x.lessonKey.equals(c.lessonKey)))
                .write(CompletedLessonsCompanion(completedAt: Value(c.at)));
          }
        }
        for (final s in r.sentenceUpserts) {
          final mark = await (_db.select(_db.tombstones)
                ..where((t) => t.entity.equals('frase') & t.uuid.equals(s.text)))
              .getSingleOrNull();
          if (mark != null && s.savedAt.millisecondsSinceEpoch <= mark.deletedAt) continue;
          await _db.into(_db.writtenSentences).insert(
                WrittenSentencesCompanion.insert(body: s.text, savedAt: s.savedAt),
                onConflict: DoUpdate(
                  (_) => WrittenSentencesCompanion(savedAt: Value(s.savedAt)),
                  target: [_db.writtenSentences.body],
                ),
              );
          changed++;
        }
        for (final day in r.studyDayInserts) {
          final [y, m, d] = day.split('-').map(int.parse).toList();
          changed += await _insertIgnoring(_db.studyDays, StudyDaysCompanion.insert(day: DateTime(y, m, d)));
        }
        final other = r.otherWriting;
        if (other != null) {
          await _db.delete(_db.otherWrittenKanji).go();
          for (final w in other) {
            await _db.into(_db.otherWrittenKanji).insert(OtherWrittenKanjiCompanion.insert(
                kanji: w.kanji, deviceId: w.device, count: w.count, lastWrittenAt: w.lastAt));
          }
          changed++;
        }
        final last = r.lastLesson;
        if (last != null && last.at > (int.tryParse(await read('lastLessonAt') ?? '') ?? -1)) {
          await write('lastLesson', last.lessonKey);
          await write('lastLessonAt', '${last.at}');
          changed++;
        }
        await step('end');
        return changed > 0;
      });

  /// Troca o `uuid` de um item local pelo do remoto; a lição leva a chave `imported:` junto.
  Future<int> _remap(SyncRemap m) async {
    final table = switch (m.entity) {
      'deck' => 'decks',
      'card' => 'cards',
      'review' => 'reviews',
      'lesson' => 'lessons',
      _ => throw ArgumentError(m.entity),
    };
    final updated = await _db.customUpdate(
      'UPDATE $table SET uuid = ? WHERE uuid = ? AND NOT EXISTS (SELECT 1 FROM $table WHERE uuid = ?)',
      variables: [Variable.withString(m.to), Variable.withString(m.from), Variable.withString(m.to)],
      updates: {_db.decks, _db.cards, _db.reviews, _db.lessons},
    );
    if (m.entity == 'lesson' && updated > 0) {
      final from = 'imported:${m.from}', to = 'imported:${m.to}';
      await _db.customUpdate('UPDATE OR IGNORE completed_lessons SET lesson_key = ? WHERE lesson_key = ?',
          variables: [Variable.withString(to), Variable.withString(from)], updates: {_db.completedLessons});
      await (_db.delete(_db.completedLessons)..where((c) => c.lessonKey.equals(from))).go();
      if (await read('lastLesson') == from) await write('lastLesson', to);
    }
    return updated;
  }

  /// Insere se a linha ainda não existe; devolve 1 se entrou.
  Future<int> _insertIgnoring<T extends Table, D>(TableInfo<T, D> table, Insertable<D> row) async {
    await _db.into(table).insert(row, mode: InsertMode.insertOrIgnore);
    return (await _db.customSelect('SELECT changes() AS n').getSingle()).read<int>('n');
  }

  Future<Deck?> _deck(String uuid) => (_db.select(_db.decks)..where((d) => d.uuid.equals(uuid))).getSingleOrNull();

  Future<Card?> _card(String uuid) => (_db.select(_db.cards)..where((c) => c.uuid.equals(uuid))).getSingleOrNull();

  Future<bool> _marked(String entity, String uuid) async =>
      await (_db.select(_db.tombstones)..where((t) => t.entity.equals(entity) & t.uuid.equals(uuid))).getSingleOrNull() !=
      null;

  /// A mesma ordem da junção: maior `updatedAt`, depois maior `updatedBy`.
  static bool _newer(int at, String by, int rowAt, String rowBy) => at > rowAt || (at == rowAt && by.compareTo(rowBy) > 0);
}
