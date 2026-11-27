import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:diving_down/domain/sync/sync_merge.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late WritingHistoryService history;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    history = WritingHistoryService(db, KanjiDictionary.parse('{"kanji": {}}'));
  });
  tearDown(() => db.close());

  /// Grava no banco as linhas da escrita e os dias que a junção trouxe, como a sincronização faz.
  Future<void> applyFromCloud(MergeResult r) async {
    for (final w in r.otherWriting ?? const <SyncWriting>[]) {
      await db.into(db.otherWrittenKanji).insert(OtherWrittenKanjiCompanion.insert(
          kanji: w.kanji, deviceId: w.device, count: w.count, lastWrittenAt: w.lastAt));
    }
    for (final d in r.studyDayInserts) {
      final [y, m, day] = d.split('-').map(int.parse).toList();
      await StudyDays(db).mark(DateTime(y, m, day));
    }
  }

  test('DATA-01 escrita soma os aparelhos sem contar duas vezes', () async {
    final here = await db.deviceId();
    await history.recordCandidate('日', DateTime(2026, 11, 20, 9));
    await history.recordCandidate('日本', DateTime(2026, 11, 20, 10));
    // O arquivo traz 日 uma vez no outro aparelho, mais tarde, e uma cópia velha da linha daqui.
    final remote = SyncDocument(writtenBy: 'outro', writing: [
      SyncWriting(kanji: '日', device: 'outro', count: 1, lastAt: DateTime(2026, 11, 21, 8)),
      SyncWriting(kanji: '日', device: here, count: 2, lastAt: DateTime(2026, 11, 20, 10)),
    ]);
    final local = SyncDocument(writtenBy: here, writing: [
      for (final r in await db.select(db.writtenKanji).get())
        SyncWriting(kanji: r.kanji, device: here, count: r.count, lastAt: r.lastWrittenAt),
    ]);
    await applyFromCloud(SyncMerge.merge(local, remote, deviceId: here, firstSync: false));

    final entries = {for (final e in await history.list()) e.kanji: (e.count, e.lastWrittenAt)};

    expect(entries, {
      '日': (3, DateTime(2026, 11, 21, 8)),
      '本': (1, DateTime(2026, 11, 20, 10)),
    });
    // A mais recente vem primeiro, e a busca continua valendo.
    expect((await history.list()).map((e) => e.kanji), ['日', '本']);
    expect((await history.list(query: '本')).single.count, 1);
    // A linha deste aparelho continua só com o que foi escrito aqui.
    expect((await db.select(db.writtenKanji).get()).firstWhere((r) => r.kanji == '日').count, 2);
  });

  test('DATA-03 sequência com os dias dos dois aparelhos', () async {
    final today = DateTime(2026, 11, 22, 21);
    final here = await db.deviceId();
    // Hoje só aqui; ontem só no outro aparelho.
    await history.recordCandidate('日', today);
    final remote = SyncDocument(writtenBy: 'outro', studyDays: const ['2026-11-21']);
    final local = SyncDocument(writtenBy: here, studyDays: const ['2026-11-22']);
    expect((await StudyDays(db, now: () => today).streak()).current, 1);

    await applyFromCloud(SyncMerge.merge(local, remote, deviceId: here, firstSync: false));

    final streak = await StudyDays(db, now: () => today).streak();
    expect(streak.current, 2);
    expect(streak.best, 2);
  });
}
