import 'dart:convert';

import '../lessons/romaji.dart';

/// O que a tradução de um caractere mostra (INFO-01 a INFO-04).
class KanjiInfo {
  const KanjiInfo({
    required this.character,
    required this.isKana,
    this.onKana = const [],
    this.onRomaji = const [],
    this.kunKana = const [],
    this.kunRomaji = const [],
    this.meaningPt = '',
    this.meaningEn = '',
    this.romaji = '',
    required this.firstReading,
  });

  final String character;

  /// Hiragana ou katakana: só o kana e o romaji (INFO-04).
  final bool isKana;

  /// Leituras on em katakana e em romaji, na ordem do KANJIDIC2.
  final List<String> onKana;
  final List<String> onRomaji;

  /// Leituras kun com o okurigana entre parênteses ("ひと(つ)", "hito(tsu)"); o hífen fica.
  final List<String> kunKana;
  final List<String> kunRomaji;

  /// Significados em português do KANJIDIC2, separados por "; "; vazio quando ele não tem (INFO-03).
  final String meaningPt;

  /// Significados em inglês do KANJIDIC2, separados por "; ".
  final String meaningEn;

  /// Romaji do kana; vazio para kanji.
  final String romaji;

  /// A primeira leitura, para o botão de ouvir (INFO-05): a 1ª on, senão a 1ª kun sem marcas; o kana.
  final String firstReading;
}

/// Leituras e significados dos kanji do conjunto, de `assets/writing/kanji_v1.json`.
class KanjiDictionary {
  KanjiDictionary._(this._kanji);

  final Map<String, Map<String, Object?>> _kanji;

  static KanjiDictionary parse(String json) {
    final root = jsonDecode(json) as Map<String, Object?>;
    return KanjiDictionary._((root['kanji'] as Map<String, Object?>).cast<String, Map<String, Object?>>());
  }

  /// A tradução de [char]; nulo para um kanji fora do conjunto ou texto que não é um caractere (INFO-07).
  KanjiInfo? lookup(String char) {
    if (char.runes.length != 1) return null;
    if (Romaji.isKana(char) && char != 'ー') {
      return KanjiInfo(character: char, isKana: true, romaji: Romaji.fromKana(char), firstReading: char);
    }
    final entry = _kanji[char];
    if (entry == null) return null;
    List<String> list(String key) => (entry[key] as List<Object?>).cast<String>();
    final on = list('on');
    final kun = list('kun');
    final first = on.isNotEmpty ? on.first : (kun.isNotEmpty ? kun.first.replaceAll(RegExp(r'[.\-]'), '') : char);
    return KanjiInfo(
      character: char,
      isKana: false,
      onKana: on,
      onRomaji: [for (final r in on) Romaji.fromKana(r)],
      kunKana: [for (final r in kun) _okurigana(r, (s) => s)],
      kunRomaji: [for (final r in kun) _okurigana(r, Romaji.fromKana)],
      meaningPt: list('pt').join('; '),
      meaningEn: list('en').join('; '),
      firstReading: first,
    );
  }

  /// `ひと.つ` vira "ひと(つ)" (e "hito(tsu)" com [convert] = romaji); sem ponto, só converte (INFO-02).
  static String _okurigana(String reading, String Function(String) convert) {
    final dot = reading.indexOf('.');
    if (dot < 0) return convert(reading);
    return '${convert(reading.substring(0, dot))}(${convert(reading.substring(dot + 1))})';
  }
}
