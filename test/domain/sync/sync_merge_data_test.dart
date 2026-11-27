import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_merge.dart';
import 'package:flutter_test/flutter_test.dart';

import 'sync_fixtures.dart';

MergeResult merge(SyncDocument local, SyncDocument? remote) =>
    SyncMerge.merge(local, remote, deviceId: 'a', firstSync: false);

SyncWriting w(String kanji, String device, int count, int day) =>
    SyncWriting(kanji: kanji, device: device, count: count, lastAt: DateTime.utc(2026, 11, day));

SyncSentence s(String text, int minute) => SyncSentence(text: text, savedAt: DateTime.utc(2026, 11, 21, 9, minute));

int ms(int minute) => DateTime.utc(2026, 11, 21, 9, minute).millisecondsSinceEpoch;

void main() {
  test('DATA-01 cada aparelho manda só a própria linha da escrita', () {
    // Aqui: 日 duas vezes neste aparelho e uma cópia velha da linha do b.
    final local = SyncDocument(writtenBy: 'a', writing: [w('日', 'a', 2, 20), w('日', 'b', 1, 10)]);
    // No arquivo: uma cópia velha (e até maior) da linha deste aparelho, e a do b atualizada.
    final remote = SyncDocument(writtenBy: 'b', writing: [w('日', 'a', 5, 1), w('日', 'b', 3, 19), w('月', 'c', 1, 18)]);

    final result = merge(local, remote);

    expect(result.document.writing.toSet(), {w('日', 'a', 2, 20), w('日', 'b', 3, 19), w('月', 'c', 1, 18)});
    // No banco só mudam as linhas dos outros aparelhos.
    expect(result.otherWriting?.toSet(), {w('日', 'b', 3, 19), w('月', 'c', 1, 18)});
    // Juntar de novo não soma nada.
    final again = merge(result.document, result.document);
    expect(again.hasChanges, isFalse);
    expect(again.document.writing.toSet(), result.document.writing.toSet());
  });

  test('DATA-02 Frases juntadas e apagadas nos dois', () {
    final local = SyncDocument(writtenBy: 'a', sentences: [s('今日', 10), s('水', 11), s('もう一度', 50)]);
    final remote = SyncDocument(
      writtenBy: 'b',
      sentences: [s('今日', 5), s('火', 12), s('もう一度', 30)],
      tombstones: [
        // 水 foi apagada lá depois de salva aqui.
        mark('frase', '水', ms(20)),
        // もう一度 foi apagada lá às 9h40 e salva de novo aqui às 9h50: volta.
        mark('frase', 'もう一度', ms(40)),
      ],
    );

    final result = merge(local, remote);

    expect(result.document.sentences.toSet(), {s('今日', 5), s('火', 12), s('もう一度', 50)});
    expect(result.sentenceDeletes, [s('水', 11)]);
    expect(result.sentenceUpserts.toSet(), {s('今日', 5), s('火', 12)});
    // O outro aparelho apaga a dele e recebe a salva de novo.
    final other = SyncMerge.merge(remote, result.document, deviceId: 'b', firstSync: false);
    expect(other.document.sentences.toSet(), result.document.sentences.toSet());
    expect(other.sentenceDeletes, isEmpty);
    expect(other.sentenceUpserts.toSet(), {s('もう一度', 50)});
    expect(merge(result.document, result.document).hasChanges, isFalse);
  });

  test('DATA-03 dias estudados dos dois aparelhos em união', () {
    final local = SyncDocument(writtenBy: 'a', studyDays: const ['2026-11-21']);
    final remote = SyncDocument(writtenBy: 'b', studyDays: const ['2026-11-20', '2026-11-21']);

    final result = merge(local, remote);

    expect(result.document.studyDays, ['2026-11-20', '2026-11-21']);
    expect(result.studyDayInserts, ['2026-11-20']);
  });

  test('DATA-04 quiz de kana dos dois sem duplicar', () {
    SyncKanaAttempt k(String id, String kana) => SyncKanaAttempt(uuid: id, kana: kana, correct: true, at: DateTime.utc(2026, 11, 13));
    final local = SyncDocument(writtenBy: 'a', kanaAttempts: [k('k1', 'あ'), k('k2', 'い')]);
    final remote = SyncDocument(writtenBy: 'b', kanaAttempts: [k('k2', 'い'), k('k3', 'う')]);

    final result = merge(local, remote);

    expect(result.document.kanaAttempts.map((x) => x.uuid).toList()..sort(), ['k1', 'k2', 'k3']);
    expect(result.kanaInserts, [k('k3', 'う')]);
  });

  test('DATA-05 Continuar com a última lição de qualquer aparelho', () {
    final mine = SyncDocument(writtenBy: 'a', lastLesson: const SyncLastLesson(lessonKey: 'pack:2', at: 1000));
    final theirs = SyncDocument(writtenBy: 'b', lastLesson: const SyncLastLesson(lessonKey: 'pack:5', at: 2000));

    final result = merge(mine, theirs);
    expect(result.document.lastLesson, const SyncLastLesson(lessonKey: 'pack:5', at: 2000));
    expect(result.lastLesson, const SyncLastLesson(lessonKey: 'pack:5', at: 2000));

    // A deste aparelho é a mais recente: fica, e nada muda aqui.
    final kept = merge(theirs.copyLastLesson('pack:7', 3000), theirs);
    expect(kept.document.lastLesson?.lessonKey, 'pack:7');
    expect(kept.lastLesson, isNull);
    // Sem lição aqui, vale a de lá.
    expect(merge(SyncDocument(writtenBy: 'a'), theirs).document.lastLesson?.lessonKey, 'pack:5');
  });
}

extension on SyncDocument {
  SyncDocument copyLastLesson(String key, int at) =>
      SyncDocument(writtenBy: 'a', lastLesson: SyncLastLesson(lessonKey: key, at: at));
}
