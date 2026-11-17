import '../../data/database.dart';
import '../catalog/catalog.dart';
import '../lessons/romaji.dart';

/// A % de uma tentativa de fala (FALA-09).
class PronunciationScore {
  PronunciationScore._();

  /// Forma de comparar (FALA-09): katakana de meia largura e ASCII de largura
  /// total como o NFKC deixa (ｶﾞ → ガ, ＡＢＣ → ABC), katakana → hiragana, sem
  /// espaços e pontuação. O ー fica.
  static String normalize(String s) {
    final out = <int>[];
    for (final r in s.runes) {
      if (r >= 0xFF01 && r <= 0xFF5E) {
        out.add(r - 0xFEE0);
      } else if (r == 0xFF9E || r == 0xFF9F) {
        _addMark(out, voiced: r == 0xFF9E);
      } else if (r >= 0xFF61 && r <= 0xFF9D) {
        out.add(_halfwidth[r - 0xFF61]);
      } else {
        out.add(r);
      }
    }
    return Romaji.toHiragana(String.fromCharCodes(out)).replaceAll(_ignored, '');
  }

  /// Textos certos de um cartão (FALA-10): a frente, a leitura quando não está
  /// em branco e, num kanji do catálogo, cada on em hiragana e cada kun.
  static List<String> targetsFor(Card card, KanjiEntry? kanji) => [
        card.front,
        if (card.reading != null && card.reading!.trim().isNotEmpty) card.reading!,
        if (kanji != null) ...kanji.on.map(Romaji.toHiragana),
        if (kanji != null) ...kanji.kun,
      ];

  /// A maior `round(100 × (1 − d / n))` entre cada alternativa ouvida e cada
  /// alvo, normalizados; `d` é a distância de Levenshtein e `n` o maior
  /// comprimento. Par com um lado vazio vale 0 (FALA-09).
  static int score(List<String> heard, List<String> targets) {
    var best = 0;
    for (final h in heard.map(normalize)) {
      for (final t in targets.map(normalize)) {
        if (h.isEmpty || t.isEmpty) continue;
        final a = h.runes.toList();
        final b = t.runes.toList();
        final n = a.length > b.length ? a.length : b.length;
        final pct = (100 * (1 - _levenshtein(a, b) / n)).round();
        if (pct > best) best = pct;
      }
    }
    return best;
  }

  static int _levenshtein(List<int> a, List<int> b) {
    var prev = List<int>.generate(b.length + 1, (j) => j);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost].reduce((x, y) => x < y ? x : y);
      }
      prev = cur;
    }
    return prev[b.length];
  }

  /// ﾞ e ﾟ juntam com o kana anterior quando a forma composta existe; senão
  /// ficam como a marca combinante, como no NFKC.
  static void _addMark(List<int> out, {required bool voiced}) {
    final last = out.isEmpty ? null : out.last;
    if (voiced && last != null && _voiced.containsKey(last)) {
      out[out.length - 1] = _voiced[last]!;
    } else if (!voiced && last != null && _semiVoiced.contains(last)) {
      out[out.length - 1] = last + 2;
    } else {
      out.add(voiced ? 0x3099 : 0x309A);
    }
  }

  /// Espaços, pontuação ASCII, pontuação japonesa (、。「」〜…) e ・.
  static final _ignored = RegExp(r'[\s!-/:-@\[-\x60{-~‐-‧　-〄〈-〟・]');

  /// Katakana com dakuten: カ..ト e ハ..ホ somam 1; ウ → ヴ; ワ → ヷ.
  static final Map<int, int> _voiced = {
    for (final k in const [
      0x30AB, 0x30AD, 0x30AF, 0x30B1, 0x30B3, 0x30B5, 0x30B7, 0x30B9, 0x30BB, 0x30BD, //
      0x30BF, 0x30C1, 0x30C4, 0x30C6, 0x30C8, 0x30CF, 0x30D2, 0x30D5, 0x30D8, 0x30DB,
    ])
      k: k + 1,
    0x30A6: 0x30F4,
    0x30EF: 0x30F7,
  };

  /// ハ..ホ com handakuten somam 2.
  static const _semiVoiced = {0x30CF, 0x30D2, 0x30D5, 0x30D8, 0x30DB};

  /// U+FF61 a U+FF9D na forma do NFKC.
  static const _halfwidth = [
    0x3002, 0x300C, 0x300D, 0x3001, 0x30FB, 0x30F2, 0x30A1, 0x30A3, 0x30A5, 0x30A7,
    0x30A9, 0x30E3, 0x30E5, 0x30E7, 0x30C3, 0x30FC, 0x30A2, 0x30A4, 0x30A6, 0x30A8,
    0x30AA, 0x30AB, 0x30AD, 0x30AF, 0x30B1, 0x30B3, 0x30B5, 0x30B7, 0x30B9, 0x30BB,
    0x30BD, 0x30BF, 0x30C1, 0x30C4, 0x30C6, 0x30C8, 0x30CA, 0x30CB, 0x30CC, 0x30CD,
    0x30CE, 0x30CF, 0x30D2, 0x30D5, 0x30D8, 0x30DB, 0x30DE, 0x30DF, 0x30E0, 0x30E1,
    0x30E2, 0x30E4, 0x30E6, 0x30E8, 0x30E9, 0x30EA, 0x30EB, 0x30EC, 0x30ED, 0x30EF,
    0x30F3,
  ];
}
