import 'package:diving_down/data/database.dart' show DeckLanguage, Grade;
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_merge.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_fixtures.dart';

MergeResult first(SyncDocument local, SyncDocument remote, {bool firstSync = true}) =>
    SyncMerge.merge(local, remote, deviceId: 'a', firstSync: firstSync);

void main() {
  test('FIRST-01 decks com mesmo nome e idioma viram um', () {
    final local = SyncDocument(writtenBy: 'a', decks: [deck('la', 'Japonês N5'), deck('lb', 'Inglês', language: DeckLanguage.en)],
        cards: [card('c1', 'la', '水')]);
    final remote = SyncDocument(writtenBy: 'b', decks: [
      deck('ra', ' japonês n5 ', by: 'b'),
      // Mesmo nome, outro idioma: não junta (ERR-07 dá a cópia).
      deck('rb', 'Inglês', language: DeckLanguage.pt, by: 'b', created: 9),
    ]);

    final result = first(local, remote);

    expect(result.remaps, [const SyncRemap(entity: 'deck', from: 'la', to: 'ra')]);
    expect(result.document.decks.map((d) => d.uuid).toSet(), {'ra', 'lb', 'rb'});
    expect(result.document.decks.where((d) => DeckLanguage.ja == d.language).length, 1);
    expect(result.document.cards.single.deck, 'ra');
    expect({for (final d in result.document.decks) d.uuid: d.name}['rb'], 'Inglês (cópia)');
  });

  test('FIRST-01 fora da primeira sincronização decks com o mesmo nome não se juntam', () {
    final local = SyncDocument(writtenBy: 'a', decks: [deck('la', 'Japonês N5')], cards: [card('c1', 'la', '水')]);
    final remote = SyncDocument(writtenBy: 'b', decks: [deck('ra', 'Japonês N5', created: 4, by: 'b')],
        cards: [card('c2', 'ra', '水')]);

    final result = first(local, remote, firstSync: false);

    expect(result.remaps, isEmpty);
    expect({for (final d in result.document.decks) d.uuid: d.name}, {'la': 'Japonês N5', 'ra': 'Japonês N5 (cópia)'});
    expect(result.document.cards.length, 2);
  });

  test('FIRST-02 cartões iguais viram um com as revisões', () {
    final at = DateTime.utc(2026, 11, 2, 8, 15, 30);
    // O mesmo exportado importado nos dois: a revisão r1 daqui é a r2 de lá.
    final local = SyncDocument(writtenBy: 'a', decks: [deck('la', 'Japonês')], cards: [
      card('lc1', 'la', '今日', back: 'hoje', reading: 'きょう'),
      card('lc2', 'la', '水', back: 'água', reading: 'みず'),
    ], reviews: [
      review('r1', 'lc1', at: at),
      review('r4', 'lc1', grade: Grade.again, at: DateTime.utc(2026, 11, 10)),
      review('r5', 'lc2', at: at),
    ]);
    final remote = SyncDocument(writtenBy: 'b', decks: [deck('ra', 'Japonês', by: 'b')], cards: [
      card('rc1', 'ra', '今日', back: 'hoje', reading: 'きょう', by: 'b'),
      // Leitura diferente: outro cartão.
      card('rc2', 'ra', '水', back: 'água', reading: 'すい', by: 'b'),
    ], reviews: [
      review('r2', 'rc1', at: at),
      review('r3', 'rc1', grade: Grade.easy, at: DateTime.utc(2026, 11, 11)),
    ]);

    final result = first(local, remote);

    expect(result.remaps, containsAll([
      const SyncRemap(entity: 'card', from: 'lc1', to: 'rc1'),
      const SyncRemap(entity: 'review', from: 'r1', to: 'r2'),
    ]));
    expect(result.document.cards.map((c) => c.uuid).toSet(), {'rc1', 'lc2', 'rc2'});
    final reviewsOf = {
      for (final c in result.document.cards) c.uuid: {for (final v in result.document.reviews) if (v.card == c.uuid) v.uuid},
    };
    expect(reviewsOf, {'rc1': {'r2', 'r3', 'r4'}, 'lc2': {'r5'}, 'rc2': <String>{}});
    // Juntar de novo não duplica nem troca mais nada.
    final again = SyncMerge.merge(result.document, result.document, deviceId: 'a', firstSync: true);
    expect(again.hasChanges, isFalse);
  });

  test('FIRST-02 decks que já têm o mesmo uuid também juntam cartões iguais', () {
    // Deck do catálogo (uuid v5 igual) cujos cartões saíram da migração com v4 diferentes.
    final local = SyncDocument(writtenBy: 'a', decks: [deck('cat', 'Hiragana')],
        cards: [card('l1', 'cat', 'あ', back: 'a')], reviews: [review('r1', 'l1')]);
    final remote = SyncDocument(writtenBy: 'b', decks: [deck('cat', 'Hiragana')],
        cards: [card('r1c', 'cat', 'あ', back: 'a', by: 'b')], reviews: [review('r9', 'r1c', at: DateTime.utc(2026, 11, 20))]);

    final result = first(local, remote);

    expect(result.document.cards.map((c) => c.uuid), ['r1c']);
    expect(result.document.reviews.map((v) => v.uuid).toSet(), {'r1', 'r9'});
    expect(result.document.reviews.every((v) => v.card == 'r1c'), isTrue);
  });

  test('FIRST-03 lições importadas iguais viram uma', () {
    final words = [('今日', 'きょう', 'hoje'), ('水', 'みず', 'água')];
    final local = SyncDocument(
      writtenBy: 'a',
      lessons: [lesson('l1', 'Lição do Claude', words), lesson('l2', 'Outra', words)],
      completedLessons: [SyncCompletedLesson(lessonKey: 'imported:l1', at: DateTime.utc(2026, 11, 5))],
      lastLesson: const SyncLastLesson(lessonKey: 'imported:l1', at: 9000),
    );
    final remote = SyncDocument(writtenBy: 'b', lessons: [
      lesson('r1', ' lição do claude', words, by: 'b'),
      // Mesmo título, palavras em outra ordem: não junta.
      lesson('r2', 'Outra', words.reversed.toList(), by: 'b'),
    ]);

    final result = first(local, remote);

    expect(result.remaps, [const SyncRemap(entity: 'lesson', from: 'l1', to: 'r1')]);
    expect(result.document.lessons.map((x) => x.uuid).toSet(), {'r1', 'l2', 'r2'});
    expect(result.document.completedLessons.single.lessonKey, 'imported:r1');
    expect(result.document.lastLesson?.lessonKey, 'imported:r1');
  });
}
