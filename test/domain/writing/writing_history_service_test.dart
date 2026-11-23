import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:diving_down/domain/writing/writing_history_service.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final t1 = DateTime(2026, 11, 22, 9, 0, 0);
final t2 = DateTime(2026, 11, 22, 9, 5, 30);
final t3 = DateTime(2026, 11, 22, 10, 12, 0);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late WritingHistoryService history;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    history = WritingHistoryService(
        db, KanjiDictionary.parse(await rootBundle.loadString('assets/writing/kanji_v1.json')));
  });
  tearDown(() => db.close());

  Future<List<(String, int, DateTime)>> stored() async {
    final rows = await db.select(db.writtenKanji).get();
    return [for (final r in rows) (r.kanji, r.count, r.lastWrittenAt)]..sort((a, b) => a.$1.compareTo(b.$1));
  }

  test('T10 escrever o mesmo kanji em dois dias deixa os dois dias', () async {
    await history.recordCandidate('日', DateTime(2026, 11, 20, 9));
    await history.recordCandidate('日', DateTime(2026, 11, 22, 21));

    // `writtenKanji` guarda só o último dia; `study_days` guarda os dois.
    expect(await StudyDays(db).days(), {DateTime(2026, 11, 20), DateTime(2026, 11, 22)});
  });

  test('T10 frase salva e candidato só de kana', () async {
    await history.recordCandidate('ひらがな', DateTime(2026, 11, 19, 9));
    expect(await StudyDays(db).days(), isEmpty);

    await history.saveSentence('日本', DateTime(2026, 11, 21, 9));
    await history.saveSentence('日本', DateTime(2026, 11, 23, 9));
    expect(await StudyDays(db).days(), {DateTime(2026, 11, 21), DateTime(2026, 11, 23)});
  });

  test('HIST-01 candidato grava ou soma kanji no histórico', () async {
    // Candidato com dois kanji: cada um entra com contagem 1 e a data.
    await history.recordCandidate('日本', t1);
    expect(await stored(), [('日', 1, t1), ('本', 1, t1)]..sort((a, b) => a.$1.compareTo(b.$1)));

    // Tocar de novo um kanji que já está lá: soma 1 e atualiza a data; o outro fica como estava.
    await history.recordCandidate('日', t2);
    expect(await stored(), [('日', 2, t2), ('本', 1, t1)]..sort((a, b) => a.$1.compareTo(b.$1)));

    // Kana não entra; do candidato misto só entra o kanji.
    await history.recordCandidate('ひらがな', t3);
    await history.recordCandidate('カ', t3);
    await history.recordCandidate('食べる', t3);
    final rows = await stored();
    expect(rows.map((r) => r.$1), unorderedEquals(['日', '本', '食']));
    expect(rows.firstWhere((r) => r.$1 == '食'), ('食', 1, t3));

    // Kanji fora do BMP (𠮟) e kanji fora do conjunto do app (龘, vindo do online) também entram.
    await history.recordCandidate('𠮟', t3);
    await history.recordCandidate('龘', t3);
    expect((await stored()).map((r) => r.$1), containsAll(['𠮟', '龘']));
  });

  test('HIST-02 histórico lista do mais recente', () async {
    await history.recordCandidate('水', t1);
    await history.recordCandidate('日本', t2);
    await history.recordCandidate('水', t3);
    await history.recordCandidate('丞', t1);

    final list = await history.list();
    // Cada kanji uma vez; 水 foi o último escrito; 日 e 本 empatam em t2; 丞 é o mais antigo.
    expect(list.map((e) => e.kanji), ['水', '日', '本', '丞']);
    final water = list.first;
    expect(water.count, 2);
    expect(water.lastWrittenAt, t3);
    expect(water.meaning, 'água');
    expect(water.meaningIsEnglish, isFalse);
    expect(list[1].meaning, 'dia; sol; Japão');
    expect(list[1].count, 1);
    expect(list[1].lastWrittenAt, t2);
    // Sem português no KANJIDIC2: o inglês, marcado.
    expect(list.last.meaning, 'help');
    expect(list.last.meaningIsEnglish, isTrue);
  });

  test('HIST-03 busca por kanji kana romaji e significado', () async {
    await history.recordCandidate('日本水丞', t1);
    Future<List<String>> search(String q) async => [for (final e in await history.list(query: q)) e.kanji];

    // Caractere.
    expect(await search('水'), ['水']);
    // Leitura em kana: katakana da leitura on, em katakana ou hiragana, e kun.
    expect(await search('ニチ'), ['日']);
    expect(await search('にち'), ['日']);
    expect(await search('みず'), ['水']);
    // Leitura em romaji, sem diferença de maiúsculas.
    expect(await search('HON'), ['本']);
    expect(await search('sui'), ['水']);
    // Significado, sem acentos e sem maiúsculas.
    expect(await search('japao'), ['日']);
    expect(await search('ÁGUA'), ['水']);
    expect(await search('Help'), ['丞']);
    // Nada casa: lista vazia; busca vazia: tudo.
    expect(await search('xyz'), isEmpty);
    expect(await search('  '), hasLength(4));
  });

  test('FRASE-10 frase gravada sem duplicar', () async {
    await history.saveSentence('日本語を勉強します', t1);
    await history.saveSentence('水を飲む', t2);
    // O mesmo texto de novo: só a data muda.
    await history.saveSentence('日本語を勉強します', t3);
    // Linha vazia não entra.
    await history.saveSentence('', t3);

    final rows = await db.select(db.writtenSentences).get();
    expect(rows.map((s) => (s.body, s.savedAt)), unorderedEquals([('日本語を勉強します', t3), ('水を飲む', t2)]));
  });

  test('FRASE-12 frases da mais recente', () async {
    await history.saveSentence('一', t1);
    await history.saveSentence('二', t3);
    await history.saveSentence('三', t2);
    await history.saveSentence('一', t3.add(const Duration(minutes: 1)));

    final list = await history.sentences();
    expect(list.map((s) => (s.body, s.savedAt)), [
      ('一', t3.add(const Duration(minutes: 1))),
      ('二', t3),
      ('三', t2),
    ]);
  });
}
