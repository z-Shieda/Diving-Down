import 'stroke_library.dart';

/// Reconhece a tinta do quadro e devolve os textos candidatos, do mais para o menos provável.
abstract class HandwritingRecognizer {
  Future<List<String>> recognize(Ink ink);
}

/// Candidatos mostrados e se vieram do reconhecedor offline (REC-12).
class RecognitionResult {
  const RecognitionResult(this.candidates, {required this.offline});

  final List<String> candidates;
  final bool offline;
}

/// Os candidatos que a tela mostra: só textos feitos de kanji e kana, sem repetir, os 5
/// primeiros (REC-13).
class CandidateFilter {
  const CandidateFilter._();

  static const limit = 5;

  static List<String> apply(Iterable<String> candidates) {
    final out = <String>[];
    for (final c in candidates) {
      if (c.isEmpty || out.contains(c) || !c.runes.every(isKanjiOrKana) || c.runes.every(_marks.contains)) continue;
      out.add(c);
      if (out.length == limit) break;
    }
    return out;
  }

  /// Marcas de alongamento e repetição (ー, ゝ, ゞ, ヽ, ヾ, 々): só valem junto de um kanji ou kana;
  /// um candidato feito só delas sai (spec, Assumptions, "Candidatos online").
  static const _marks = {0x30FC, 0x309D, 0x309E, 0x30FD, 0x30FE, 0x3005};

  /// Kanji (CJK, extensões e compatibilidade, e 々) ou kana (hiragana, katakana com ー e as
  /// marcas de repetição). Pontuação e símbolos como ・, ゛ e 〆 ficam de fora.
  static bool isKanjiOrKana(int r) =>
      (r >= 0x3041 && r <= 0x3096) ||
      (r >= 0x309D && r <= 0x309F) ||
      (r >= 0x30A1 && r <= 0x30FA) ||
      (r >= 0x30FC && r <= 0x30FF) ||
      (r >= 0x31F0 && r <= 0x31FF) ||
      r == 0x3005 ||
      (r >= 0x3400 && r <= 0x4DBF) ||
      (r >= 0x4E00 && r <= 0x9FFF) ||
      (r >= 0xF900 && r <= 0xFAFF) ||
      (r >= 0x20000 && r <= 0x323AF);
}

/// Só a resposta do pedido mais novo vale: cada traço abre um pedido numerado, e a
/// resposta de um pedido anterior que chega depois é descartada (REC-14).
class RecognitionGate {
  int _latest = 0;

  /// Abre um pedido novo; os anteriores deixam de valer.
  int open() => ++_latest;

  /// Invalida os pedidos abertos (quadro limpo).
  void cancel() => _latest++;

  bool isLatest(int ticket) => ticket == _latest;

  /// Roda [request] e devolve a resposta, ou nulo se um pedido mais novo foi aberto antes
  /// de ela chegar.
  Future<T?> run<T>(Future<T> Function() request) async {
    final ticket = open();
    final result = await request();
    return isLatest(ticket) ? result : null;
  }
}
