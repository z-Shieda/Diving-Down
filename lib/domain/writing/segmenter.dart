import '../lessons/romaji.dart';
import 'kanji_dictionary.dart';
import 'word_dictionary.dart';

/// Uma palavra do palavra por palavra (FRASE-03).
class WordPiece {
  const WordPiece({
    required this.surface,
    required this.dictionaryForm,
    required this.kana,
    required this.romaji,
    required this.meaning,
    required this.meaningIsEnglish,
  });

  /// O trecho como está na frase ("して").
  final String surface;

  /// A palavra achada no dicionário ("する"); igual a [surface] quando não está conjugada (FRASE-06).
  final String dictionaryForm;

  /// Leitura do trecho em kana. Para um kanji solto, as leituras on e kun separadas por "、";
  /// vazio para um kana solto, que mostra só o romaji (FRASE-07).
  final String kana;
  final String romaji;

  /// O português das lições, o inglês do JMdict ou o significado do kanji solto; vazio para kana solto.
  final String meaning;

  /// O significado é inglês: a tela marca "(inglês)" (FRASE-05).
  final bool meaningIsEnglish;
}

/// Uma regra de conjugação: o trecho termina em [ending] e a forma do dicionário termina em [dictEnding].
/// [reading] e [dictReading] são o mesmo em kana, quando o fim tem kanji (来ます, 行った).
class _Rule {
  const _Rule(this.ending, this.dictEnding, {this.emptyStem = false, String? reading, String? dictReading})
      : reading = reading ?? ending,
        dictReading = dictReading ?? dictEnding;

  final String ending;
  final String dictEnding;
  final String reading;
  final String dictReading;

  /// A regra vale sem nada antes do fim (します, きた).
  final bool emptyStem;
}

/// Separa a frase em palavras, sem rede (FRASE-03 a FRASE-07, FRASE-15): a partir de cada posição,
/// a maior sequência que é palavra do dicionário, direto ou pela forma do dicionário de uma conjugação;
/// sem palavra, o caractere sozinho.
class Segmenter {
  Segmenter(this.words, this.kanji);

  final WordDictionary words;
  final KanjiDictionary kanji;

  /// O maior número de caracteres que uma conjugação acrescenta à palavra (ませんでした).
  static const _longestEnding = 6;

  List<WordPiece> split(String sentence) {
    final chars = [for (final r in sentence.runes) String.fromCharCode(r)];
    final pieces = <WordPiece>[];
    var i = 0;
    while (i < chars.length) {
      WordPiece? found;
      var length = chars.length - i;
      final limit = words.longestWriting + _longestEnding;
      if (length > limit) length = limit;
      for (; length > 0 && found == null; length--) {
        found = _word(chars.sublist(i, i + length).join());
        if (found != null) i += length;
      }
      if (found == null) {
        found = _single(chars[i]);
        i++;
      }
      pieces.add(found);
    }
    return pieces;
  }

  /// [surface] como palavra do dicionário, direto ou desconjugada; nula quando não é.
  WordPiece? _word(String surface) {
    final direct = words.lookup(surface);
    if (direct != null) return _piece(surface, direct, direct.kana);
    // Um fim pode vir de mais de uma forma do dicionário (分かった: 分かる ou 分かつ). Vale a primeira
    // palavra das lições; sem nenhuma, a primeira regra, e entre os godan る vem antes de つ e う.
    WordPiece? first;
    for (final rule in _rules) {
      if (!surface.endsWith(rule.ending)) continue;
      final stem = surface.substring(0, surface.length - rule.ending.length);
      if (stem.isEmpty && !rule.emptyStem) continue;
      final entry = words.lookup(stem + rule.dictEnding);
      if (entry == null) continue;
      final reading = entry.kana.endsWith(rule.dictReading)
          ? entry.kana.substring(0, entry.kana.length - rule.dictReading.length) + rule.reading
          : entry.kana;
      final piece = _piece(surface, entry, reading);
      if (!entry.meaningIsEnglish) return piece;
      first ??= piece;
    }
    return first;
  }

  WordPiece _piece(String surface, WordEntry entry, String reading) => WordPiece(
        surface: surface,
        dictionaryForm: entry.writing,
        kana: reading,
        romaji: Romaji.fromKana(reading),
        meaning: entry.meaning,
        meaningIsEnglish: entry.meaningIsEnglish,
      );

  /// O caractere sem palavra: dados do kanji, só romaji do kana, nada para o resto (FRASE-07).
  WordPiece _single(String char) {
    final info = kanji.lookup(char);
    if (info == null) {
      return WordPiece(
          surface: char, dictionaryForm: char, kana: '', romaji: '', meaning: '', meaningIsEnglish: false);
    }
    if (info.isKana) {
      return WordPiece(
          surface: char, dictionaryForm: char, kana: '', romaji: info.romaji, meaning: '', meaningIsEnglish: false);
    }
    final english = info.meaningPt.isEmpty;
    return WordPiece(
      surface: char,
      dictionaryForm: char,
      kana: [...info.onKana, ...info.kunKana].join('、'),
      romaji: [...info.onRomaji, ...info.kunRomaji].join(', '),
      meaning: english ? info.meaningEn : info.meaningPt,
      meaningIsEnglish: english,
    );
  }

  static const _masu = ['ます', 'ました', 'ません', 'ませんでした', 'ましょう'];
  static const _nai = ['ない', 'なかった', 'なくて'];

  /// Verbos godan: fim do dicionário, forma -i (masu), forma -a (nai) e forma -te.
  static const _godan = [
    // る antes de つ e う: って e った de 分かる não viram 分かつ.
    ('る', 'り', 'ら', 'って'),
    ('う', 'い', 'わ', 'って'),
    ('く', 'き', 'か', 'いて'),
    ('ぐ', 'ぎ', 'が', 'いで'),
    ('す', 'し', 'さ', 'して'),
    ('つ', 'ち', 'た', 'って'),
    ('ぬ', 'に', 'な', 'んで'),
    ('ぶ', 'び', 'ば', 'んで'),
    ('む', 'み', 'ま', 'んで'),
  ];

  /// -te e -ta da forma -te: って → った, いで → いだ.
  static String _ta(String te) => te.substring(0, te.length - 1) + (te.endsWith('で') ? 'だ' : 'た');

  static final List<_Rule> _rules = [
    // する e 来る, também sozinhos (します, きた) e depois de um substantivo (愛します → 愛する).
    for (final m in _masu) _Rule('し$m', 'する', emptyStem: true),
    for (final n in _nai) _Rule('し$n', 'する', emptyStem: true),
    for (final t in ['して', 'した']) _Rule(t, 'する', emptyStem: true),
    // 来る em kana: o dicionário só tem a escrita 来る, de leitura くる.
    _Rule('くる', '来る', emptyStem: true, reading: 'くる', dictReading: 'くる'),
    for (final m in _masu) _Rule('き$m', '来る', emptyStem: true, reading: 'き$m', dictReading: 'くる'),
    for (final n in _nai) _Rule('こ$n', '来る', emptyStem: true, reading: 'こ$n', dictReading: 'くる'),
    for (final t in ['きて', 'きた']) _Rule(t, '来る', emptyStem: true, reading: t, dictReading: 'くる'),
    for (final m in _masu) _Rule('来$m', '来る', emptyStem: true, reading: 'き$m', dictReading: 'くる'),
    for (final n in _nai) _Rule('来$n', '来る', emptyStem: true, reading: 'こ$n', dictReading: 'くる'),
    for (final t in ['て', 'た']) _Rule('来$t', '来る', emptyStem: true, reading: 'き$t', dictReading: 'くる'),
    // 行く: -te é って, não いて.
    for (final t in ['って', 'った']) _Rule('行$t', '行く', emptyStem: true, reading: 'い$t', dictReading: 'いく'),
    // Adjetivos -i.
    for (final e in ['くなかった', 'くない', 'かった', 'くて', 'く']) _Rule(e, 'い'),
    // Ichidan.
    for (final m in _masu) _Rule(m, 'る'),
    for (final n in _nai) _Rule(n, 'る'),
    for (final t in ['て', 'た']) _Rule(t, 'る'),
    // Godan.
    for (final (u, i, a, te) in _godan) ...[
      for (final m in _masu) _Rule('$i$m', u),
      for (final n in _nai) _Rule('$a$n', u),
      _Rule(te, u),
      _Rule(_ta(te), u),
    ],
  ];
}
