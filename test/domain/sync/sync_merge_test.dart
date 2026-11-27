import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_merge.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_fixtures.dart';

MergeResult merge(SyncDocument local, SyncDocument? remote, {bool firstSync = false}) =>
    SyncMerge.merge(local, remote, deviceId: 'a', firstSync: firstSync);

void main() {
  test('MRG-01 revisões dos dois aparelhos sem perda nem duplicata', () {
    final d = deck('d1', 'Japonês');
    final c = card('c1', 'd1', '今日');
    final local = SyncDocument(writtenBy: 'a', decks: [d], cards: [c], reviews: [review('r1', 'c1'), review('r2', 'c1')]);
    final remote = SyncDocument(writtenBy: 'b', decks: [d], cards: [c], reviews: [review('r2', 'c1'), review('r3', 'c1')]);

    final result = merge(local, remote);

    expect(result.document.reviews.map((r) => r.uuid).toList()..sort(), ['r1', 'r2', 'r3']);
    expect(result.reviewInserts.map((r) => r.uuid), ['r3']);
    // O outro aparelho recebe a que só este tinha.
    final other = SyncMerge.merge(remote, result.document, deviceId: 'b', firstSync: false);
    expect(other.reviewInserts.map((r) => r.uuid), ['r1']);
    expect(other.document.reviews.length, 3);
  });

  test('MRG-03 edição mais recente vence inteira', () {
    final d = deck('d1', 'Japonês');
    // Aqui mudou só o verso; lá, depois, mudou só a frente: fica a versão de lá inteira.
    final mine = card('c1', 'd1', '今日', back: 'hoje!', at: 2000, by: 'a');
    final theirs = card('c1', 'd1', '今日は', back: 'hoje', at: 3000, by: 'b');

    final result = merge(SyncDocument(writtenBy: 'a', decks: [d], cards: [mine]),
        SyncDocument(writtenBy: 'b', decks: [d], cards: [theirs]));

    expect(result.document.cards.single, theirs);
    expect(result.cardUpserts, [theirs]);

    // A deste aparelho é a mais nova: nada muda aqui.
    final kept = merge(SyncDocument(writtenBy: 'a', decks: [d], cards: [theirs]),
        SyncDocument(writtenBy: 'b', decks: [d], cards: [mine]));
    expect(kept.document.cards.single, theirs);
    expect(kept.cardUpserts, isEmpty);

    // Mesmo alterado_em: vence o maior alterado_por, nos dois aparelhos.
    final renamedHere = deck('d1', 'Japonês A', at: 5000, by: 'a');
    final renamedThere = deck('d1', 'Japonês B', at: 5000, by: 'b');
    final here = merge(SyncDocument(writtenBy: 'a', decks: [renamedHere]), SyncDocument(writtenBy: 'b', decks: [renamedThere]));
    final there = SyncMerge.merge(SyncDocument(writtenBy: 'b', decks: [renamedThere]),
        SyncDocument(writtenBy: 'a', decks: [renamedHere]), deviceId: 'b', firstSync: false);
    expect(here.document.decks.single.name, 'Japonês B');
    expect(there.document.decks.single.name, 'Japonês B');
  });

  test('MRG-04 apagar vence editar', () {
    final d = deck('d1', 'Japonês');
    // Editado aqui depois da marca de lá: mesmo assim some.
    final edited = card('c1', 'd1', '今日', at: 9000);
    final local = SyncDocument(writtenBy: 'a', decks: [d], cards: [edited, card('c2', 'd1', '水')], reviews: [review('r1', 'c1')]);
    final remote = SyncDocument(writtenBy: 'b', decks: [d], cards: [card('c2', 'd1', '水')], tombstones: [mark('card', 'c1', 5000)]);

    final result = merge(local, remote);

    expect(result.document.cards.map((c) => c.uuid), ['c2']);
    expect(result.document.reviews, isEmpty);
    expect(result.cardDeletes, ['c1']);
    expect(result.document.tombstones, [mark('card', 'c1', 5000)]);
    expect(result.tombstoneUpserts, [mark('card', 'c1', 5000)]);

    // Deck apagado lá e renomeado aqui depois também some.
    final renamed = merge(SyncDocument(writtenBy: 'a', decks: [deck('d1', 'Novo nome', at: 9000)]),
        SyncDocument(writtenBy: 'b', tombstones: [mark('deck', 'd1', 5000)]));
    expect(renamed.document.decks, isEmpty);
    expect(renamed.deckDeletes, ['d1']);
  });

  test('MRG-05 apagar deck leva cartões e revisões', () {
    final d = deck('d1', 'Japonês');
    // c2 foi criado aqui depois de o outro aparelho apagar o deck; c1 tinha marca própria.
    final local = SyncDocument(
      writtenBy: 'a',
      decks: [d, deck('d2', 'Outro')],
      cards: [card('c1', 'd1', '今日'), card('c2', 'd1', '水', at: 9000), card('c3', 'd2', '火')],
      reviews: [review('r1', 'c1'), review('r2', 'c2'), review('r3', 'c3')],
      tombstones: [mark('card', 'c1', 4000)],
    );
    final remote = SyncDocument(writtenBy: 'b', decks: [deck('d2', 'Outro')], cards: [card('c3', 'd2', '火')],
        tombstones: [mark('deck', 'd1', 5000)]);

    final result = merge(local, remote);

    expect(result.document.decks.map((x) => x.uuid), ['d2']);
    expect(result.document.cards.map((x) => x.uuid), ['c3']);
    expect(result.document.reviews.map((x) => x.uuid), ['r3']);
    expect(result.deckDeletes, ['d1']);
    expect(result.cardDeletes..sort(), ['c1', 'c2']);
    // A marca do deck cobre os cartões: a do c1 sai do arquivo (compactação).
    expect(result.document.tombstones, [mark('deck', 'd1', 5000)]);
    expect(result.tombstoneDeletes, [mark('card', 'c1', 4000)]);
  });

  test('MRG-06 item criado num aparelho aparece no outro', () {
    final newDeck = deck('d9', 'Kanji', by: 'b');
    final newCard = card('c9', 'd9', '日', by: 'b');
    final newLesson = lesson('l9', 'Lição do Claude', [('今日', 'きょう', 'hoje')], by: 'b');
    final local = SyncDocument(writtenBy: 'a', decks: [deck('d1', 'Japonês')]);
    final remote = SyncDocument(writtenBy: 'b', decks: [deck('d1', 'Japonês'), newDeck], cards: [newCard],
        reviews: [review('r9', 'c9')], lessons: [newLesson]);

    final result = merge(local, remote);

    expect(result.deckUpserts, [newDeck]);
    expect(result.cardUpserts, [newCard]);
    expect(result.lessonUpserts, [newLesson]);
    expect(result.reviewInserts.map((r) => r.uuid), ['r9']);
    expect(result.deckDeletes, isEmpty);
    // E o que só este aparelho tem vai para o arquivo.
    final back = merge(SyncDocument(writtenBy: 'a', decks: [deck('d1', 'Japonês'), deck('d5', 'Só aqui')]), remote);
    expect(back.document.decks.map((d) => d.uuid).toSet(), {'d1', 'd5', 'd9'});
  });

  test('MRG-07 lição concluída nos dois', () {
    final local = SyncDocument(writtenBy: 'a', completedLessons: [
      SyncCompletedLesson(lessonKey: 'pack:1', at: DateTime.utc(2026, 11, 5)),
      SyncCompletedLesson(lessonKey: 'pack:2', at: DateTime.utc(2026, 11, 9)),
    ]);
    final remote = SyncDocument(writtenBy: 'b', completedLessons: [
      SyncCompletedLesson(lessonKey: 'pack:2', at: DateTime.utc(2026, 11, 7)),
      SyncCompletedLesson(lessonKey: 'imported:l9', at: DateTime.utc(2026, 11, 8)),
    ]);

    final result = merge(local, remote);

    expect({for (final c in result.document.completedLessons) c.lessonKey: c.at}, {
      'pack:1': DateTime.utc(2026, 11, 5),
      'pack:2': DateTime.utc(2026, 11, 7),
      'imported:l9': DateTime.utc(2026, 11, 8),
    });
    expect(result.completedUpserts.map((c) => c.lessonKey).toSet(), {'pack:2', 'imported:l9'});
  });

  test('MRG-08 juntar de novo não muda nada', () {
    final local = SyncDocument(
      writtenBy: 'a',
      decks: [deck('d1', 'Japonês'), deck('d2', 'Kanji', created: 2)],
      cards: [card('c1', 'd1', '今日', at: 2000)],
      reviews: [review('r1', 'c1')],
      completedLessons: [SyncCompletedLesson(lessonKey: 'pack:1', at: DateTime.utc(2026, 11, 5))],
      tombstones: [mark('card', 'c7', 10)],
    );
    final remote = SyncDocument(
      writtenBy: 'b',
      decks: [deck('d1', 'Japonês'), deck('d3', 'kanji', created: 3)],
      cards: [card('c1', 'd1', '今日は', at: 3000), card('c2', 'd1', '水')],
      reviews: [review('r2', 'c2')],
      lessons: [lesson('l1', 'Lição', [('日', 'ひ', 'sol')])],
      tombstones: [mark('deck', 'd8', 20)],
    );

    final first = merge(local, remote);
    expect(first.hasChanges, isTrue);

    final again = merge(first.document, first.document);
    expect(again.hasChanges, isFalse);
    expect(text(again.document), text(first.document));
    // Com o remoto de antes também não muda: o resultado já contém tudo dele.
    final withOld = merge(first.document, remote);
    expect(withOld.hasChanges, isFalse);
    expect(text(withOld.document), text(first.document));
  });

  test('ERR-07 nome repetido ganha cópia', () {
    final older = deck('d1', 'Kanji', created: 1, at: 1000);
    final newer = deck('d2', ' kanji ', created: 5, at: 4000, by: 'b');
    final result = merge(SyncDocument(writtenBy: 'a', decks: [older]), SyncDocument(writtenBy: 'b', decks: [newer]));

    final names = {for (final d in result.document.decks) d.uuid: d.name};
    expect(names, {'d1': 'Kanji', 'd2': 'kanji (cópia)'});
    final copy = result.document.decks.firstWhere((d) => d.uuid == 'd2');
    expect(copy.updatedAt, 4001);
    expect(result.deckUpserts, [copy]);

    // Já existe "Kanji (cópia)": o terceiro vira "(cópia 2)"; empate de data, maior uuid.
    final three = merge(
      SyncDocument(writtenBy: 'a', decks: [deck('d1', 'Kanji', created: 1), deck('d4', 'Kanji (cópia)', created: 1)]),
      SyncDocument(writtenBy: 'b', decks: [deck('d3', 'Kanji', created: 1, at: 7000)]),
    );
    expect({for (final d in three.document.decks) d.uuid: d.name},
        {'d1': 'Kanji', 'd3': 'Kanji (cópia 2)', 'd4': 'Kanji (cópia)'});
    // O outro aparelho chega aos mesmos nomes.
    final other = SyncMerge.merge(SyncDocument(writtenBy: 'b', decks: [newer]), result.document, deviceId: 'b', firstSync: false);
    expect(text(other.document).replaceAll('"gravado_por":"b"', '"gravado_por":"a"'), text(result.document));
  });
}
