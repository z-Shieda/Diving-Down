import 'dart:math';

import '../../data/database.dart';
import '../rule_error.dart';
import 'kana_chart.dart';

/// Sentido da pergunta (QUIZ-04).
enum KanaQuizDirection { kanaToRomaji, romajiToKana }

/// Uma pergunta do quiz. [options] tem 4 textos e a certa está em [correctIndex].
class KanaQuestion {
  const KanaQuestion({
    required this.item,
    required this.direction,
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });

  /// O kana que a resposta conta (para っ, ッ e ー, o sinal da palavra).
  final KanaItem item;
  final KanaQuizDirection direction;
  final String prompt;
  final List<String> options;
  final int correctIndex;
}

/// Montagem da rodada (QUIZ-03 a QUIZ-06).
abstract final class KanaQuiz {
  static const questionCount = 10;
  static const optionCount = 4;

  /// Exatamente 10 perguntas com kana das linhas [rowIds] de [chart], repetindo
  /// quando há menos de 10. Nenhuma linha: [RuleCode.kanaQuizNoRows].
  static List<KanaQuestion> build(KanaChart chart, Set<String> rowIds, Random random) {
    final pool = [for (final r in chart.rows) if (rowIds.contains(r.id)) ...r.items];
    if (pool.isEmpty) throw const RuleError(RuleCode.kanaQuizNoRows);

    final picked = <KanaItem>[];
    while (picked.length < questionCount) {
      picked.addAll(List.of(pool)..shuffle(random));
    }
    return [for (final item in picked.take(questionCount)) _question(chart, item, random)];
  }

  static KanaQuestion _question(KanaChart chart, KanaItem item, Random random) {
    final direction = random.nextBool() ? KanaQuizDirection.kanaToRomaji : KanaQuizDirection.romajiToKana;

    // Pares (kana, romaji) do mesmo alfabeto: kana comuns ou palavras dos sinais.
    final (String, String) answer;
    final List<(String, String)> others;
    if (item.sign == null) {
      answer = (item.kana, item.romaji);
      others = [for (final i in chart.items) if (i.sign == null) (i.kana, i.romaji)];
    } else {
      final word = item.words[random.nextInt(item.words.length)];
      answer = (word.kana, word.romaji);
      others = [
        for (final i in chart.items)
          for (final w in i.words) (w.kana, w.romaji),
      ];
    }

    final options = [answer];
    for (final candidate in others..shuffle(random)) {
      if (options.length == optionCount) break;
      if (options.any((o) => o.$1 == candidate.$1 || o.$2 == candidate.$2)) continue;
      options.add(candidate);
    }
    options.shuffle(random);

    final toRomaji = direction == KanaQuizDirection.kanaToRomaji;
    return KanaQuestion(
      item: item,
      direction: direction,
      prompt: toRomaji ? answer.$1 : answer.$2,
      options: [for (final o in options) toRomaji ? o.$2 : o.$1],
      correctIndex: options.indexOf(answer),
    );
  }
}

/// Grava as respostas do quiz, só na tabela do quiz (QUIZ-07, QUIZ-10).
class KanaQuizService {
  KanaQuizService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  Future<void> record(String kana, bool correct) => _db
      .into(_db.kanaQuizAttempts)
      .insert(KanaQuizAttemptsCompanion.insert(kana: kana, correct: correct, answeredAt: _now()));
}
