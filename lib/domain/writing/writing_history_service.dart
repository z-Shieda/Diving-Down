import 'package:drift/drift.dart';

import '../../data/database.dart' hide StudyDays;
import '../lessons/romaji.dart';
import '../stats/study_days.dart';
import 'kanji_dictionary.dart';

/// Um kanji do histórico como a lista mostra (HIST-02).
class WrittenKanjiEntry {
  const WrittenKanjiEntry({
    required this.kanji,
    required this.count,
    required this.lastWrittenAt,
    required this.info,
  });

  final String kanji;
  final int count;
  final DateTime lastWrittenAt;

  /// Leituras e significado; nulo para kanji fora do conjunto do app (INFO-07).
  final KanjiInfo? info;

  /// O significado em português, ou o inglês quando o KANJIDIC2 não tem português; vazio fora do conjunto.
  String get meaning => info == null ? '' : (info!.meaningPt.isEmpty ? info!.meaningEn : info!.meaningPt);

  bool get meaningIsEnglish => info != null && info!.meaningPt.isEmpty;
}

/// O histórico da escrita: kanji tocados nos candidatos e frases montadas (HIST-01 a HIST-03,
/// FRASE-10, FRASE-12).
class WritingHistoryService {
  WritingHistoryService(this._db, this._kanji);

  final AppDatabase _db;
  final KanjiDictionary _kanji;

  /// O usuário tocou o candidato [text]: cada kanji dele (uma vez por toque) ganha +1 e a data [at];
  /// kana e outros sinais ficam de fora (HIST-01). Com kanji, o dia conta como estudado (SEQ-01).
  Future<void> recordCandidate(String text, DateTime at) => _db.transaction(() async {
        final kanji = {
          for (final r in text.runes)
            if (isKanji(r)) String.fromCharCode(r),
        };
        for (final k in kanji) {
          final row = await (_db.select(_db.writtenKanji)..where((w) => w.kanji.equals(k))).getSingleOrNull();
          if (row == null) {
            await _db.into(_db.writtenKanji).insert(WrittenKanjiCompanion.insert(kanji: k, count: 1, lastWrittenAt: at));
          } else {
            await (_db.update(_db.writtenKanji)..where((w) => w.kanji.equals(k)))
                .write(WrittenKanjiCompanion(count: Value(row.count + 1), lastWrittenAt: Value(at)));
          }
        }
        if (kanji.isNotEmpty) await StudyDays(_db).mark(at);
      });

  /// Cada kanji uma vez, do mais recente para o mais antigo (HIST-02); com [query], só os que têm o texto
  /// no caractere, nas leituras em kana ou romaji ou no significado, sem maiúsculas e acentos (HIST-03).
  /// A contagem soma este aparelho e os outros (`OtherWrittenKanji`), e a data é a mais recente (DATA-01).
  Future<List<WrittenKanjiEntry>> list({String query = ''}) async {
    final totals = <String, (int, DateTime)>{};
    void add(String kanji, int count, DateTime at) {
      final seen = totals[kanji];
      totals[kanji] = seen == null ? (count, at) : (seen.$1 + count, at.isAfter(seen.$2) ? at : seen.$2);
    }

    for (final r in await _db.select(_db.writtenKanji).get()) {
      add(r.kanji, r.count, r.lastWrittenAt);
    }
    for (final r in await _db.select(_db.otherWrittenKanji).get()) {
      add(r.kanji, r.count, r.lastWrittenAt);
    }
    final entries = [
      for (final MapEntry(key: kanji, value: (count, at)) in totals.entries)
        WrittenKanjiEntry(kanji: kanji, count: count, lastWrittenAt: at, info: _kanji.lookup(kanji)),
    ]..sort((a, b) {
        final byDate = b.lastWrittenAt.compareTo(a.lastWrittenAt);
        return byDate != 0 ? byDate : a.kanji.compareTo(b.kanji);
      });
    final q = _fold(query.trim());
    if (q.isEmpty) return entries;
    return [for (final e in entries) if (_searchText(e).contains(q)) e];
  }

  /// Guarda a frase com a data [at]; o mesmo texto só atualiza a data (FRASE-10). Frase vazia não entra.
  /// O dia conta como estudado (SEQ-01).
  Future<void> saveSentence(String sentence, DateTime at) async {
    final body = sentence.trim();
    if (body.isEmpty) return;
    await _db.transaction(() async {
      await _db.into(_db.writtenSentences).insert(
            WrittenSentencesCompanion.insert(body: body, savedAt: at),
            onConflict: DoUpdate(
              (_) => WrittenSentencesCompanion(savedAt: Value(at)),
              target: [_db.writtenSentences.body],
            ),
          );
      await StudyDays(_db).mark(at);
    });
  }

  /// Apaga a frase [sentence] e grava a marca com a data [at] (DATA-02): a Frase usa o texto
  /// como identidade entre aparelhos.
  Future<void> deleteSentence(String sentence, DateTime at) => _db.transaction(() async {
        final body = sentence.trim();
        final removed = await (_db.delete(_db.writtenSentences)..where((s) => s.body.equals(body))).go();
        // A Frase pode voltar e ser apagada de novo: a marca passa à data desta vez, senão a
        // junção a traria de volta (`salva_em` > marca antiga).
        if (removed > 0) {
          await _db.into(_db.tombstones).insertOnConflictUpdate(
              TombstonesCompanion.insert(entity: 'frase', uuid: body, deletedAt: at.millisecondsSinceEpoch));
        }
      });

  /// As frases da mais recente para a mais antiga (FRASE-12).
  Future<List<WrittenSentence>> sentences() => (_db.select(_db.writtenSentences)
        ..orderBy([
          (s) => OrderingTerm.desc(s.savedAt),
          (s) => OrderingTerm.desc(s.id),
        ]))
      .get();

  /// Kanji CJK (com extensões e compatibilidade); kana, 々 e sinais não são.
  static bool isKanji(int r) =>
      (r >= 0x3400 && r <= 0x4DBF) ||
      (r >= 0x4E00 && r <= 0x9FFF) ||
      (r >= 0xF900 && r <= 0xFAFF) ||
      (r >= 0x20000 && r <= 0x323AF);

  /// Tudo o que a busca olha de um kanji, já sem maiúsculas, acentos e marcas de leitura.
  static String _searchText(WrittenKanjiEntry e) {
    final info = e.info;
    final parts = [
      e.kanji,
      if (info != null) ...[
        ...info.onKana,
        ...info.kunKana,
        ...info.onRomaji,
        ...info.kunRomaji,
        e.meaning,
      ],
    ];
    return [for (final p in parts) _fold(p.replaceAll(RegExp(r'[()\-.]'), ''))].join('\n');
  }

  /// Minúsculas, sem acentos e com katakana em hiragana, para "ニチ" achar "にち".
  static String _fold(String s) =>
      Romaji.toHiragana(s.toLowerCase()).split('').map((c) => _plain[c] ?? c).join();

  static const _plain = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ç': 'c', 'ñ': 'n',
  };
}
