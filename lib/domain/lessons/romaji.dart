/// Kana para romaji no estilo de digitação do teclado japonês (READ-05).
///
/// `っ` dobra a primeira letra da sílaba seguinte, `ん` vira "n" ("n'" antes de
/// vogal, y ou な行, como se digita: こんにちは = "kon'nichiha"), vogais longas ficam escritas ("ou", "ei") e o `ー` do katakana
/// repete a vogal anterior. O que não é kana passa sem mudança.
class Romaji {
  Romaji._();

  /// Verdadeiro quando [text] tem só hiragana, katakana e `ー` (READ-06).
  static bool isKana(String text) => RegExp(r'^[ぁ-ゟァ-ヿ]+$').hasMatch(text);

  static String fromKana(String kana) {
    final chars = toHiragana(kana).split('');
    final syllables = <String>[];
    for (var i = 0; i < chars.length; i++) {
      final pair = i + 1 < chars.length ? chars[i] + chars[i + 1] : null;
      if (pair != null && _digraphs.containsKey(pair)) {
        syllables.add(pair);
        i++;
      } else {
        syllables.add(chars[i]);
      }
    }

    final out = StringBuffer();
    for (var i = 0; i < syllables.length; i++) {
      final s = syllables[i];
      final next = i + 1 < syllables.length ? _plain(syllables[i + 1]) : '';
      if (s == 'っ') {
        final first = next.isEmpty ? '' : next[0];
        out.write(first.isEmpty || _vowels.contains(first) || !_isLatin(first) ? 'xtsu' : first);
      } else if (s == 'ん') {
        out.write(next.isNotEmpty && (_vowels.contains(next[0]) || next[0] == 'y' || next[0] == 'n')
            ? "n'"
            : 'n');
      } else if (s == 'ー') {
        final written = out.toString();
        final last = written.isEmpty ? '' : written[written.length - 1];
        out.write(_vowels.contains(last) ? last : 'ー');
      } else {
        out.write(_plain(s));
      }
    }
    return out.toString();
  }

  /// Romaji de uma sílaba sem olhar as vizinhas.
  static String _plain(String s) => _digraphs[s] ?? _single[s] ?? s;

  static bool _isLatin(String c) => RegExp('[a-z]').hasMatch(c);

  static const _vowels = {'a', 'i', 'u', 'e', 'o'};

  /// Katakana (ァ a ヶ) vira hiragana; o resto fica (VOZ-06: ニチ → にち).
  static String toHiragana(String s) => String.fromCharCodes(s.runes.map(
        (r) => r >= 0x30A1 && r <= 0x30F6 ? r - 0x60 : r,
      ));

  static const _single = {
    'あ': 'a', 'い': 'i', 'う': 'u', 'え': 'e', 'お': 'o',
    'か': 'ka', 'き': 'ki', 'く': 'ku', 'け': 'ke', 'こ': 'ko',
    'さ': 'sa', 'し': 'shi', 'す': 'su', 'せ': 'se', 'そ': 'so',
    'た': 'ta', 'ち': 'chi', 'つ': 'tsu', 'て': 'te', 'と': 'to',
    'な': 'na', 'に': 'ni', 'ぬ': 'nu', 'ね': 'ne', 'の': 'no',
    'は': 'ha', 'ひ': 'hi', 'ふ': 'fu', 'へ': 'he', 'ほ': 'ho',
    'ま': 'ma', 'み': 'mi', 'む': 'mu', 'め': 'me', 'も': 'mo',
    'や': 'ya', 'ゆ': 'yu', 'よ': 'yo',
    'ら': 'ra', 'り': 'ri', 'る': 'ru', 'れ': 're', 'ろ': 'ro',
    'わ': 'wa', 'ゐ': 'wi', 'ゑ': 'we', 'を': 'wo',
    'が': 'ga', 'ぎ': 'gi', 'ぐ': 'gu', 'げ': 'ge', 'ご': 'go',
    'ざ': 'za', 'じ': 'ji', 'ず': 'zu', 'ぜ': 'ze', 'ぞ': 'zo',
    'だ': 'da', 'ぢ': 'di', 'づ': 'du', 'で': 'de', 'ど': 'do',
    'ば': 'ba', 'び': 'bi', 'ぶ': 'bu', 'べ': 'be', 'ぼ': 'bo',
    'ぱ': 'pa', 'ぴ': 'pi', 'ぷ': 'pu', 'ぺ': 'pe', 'ぽ': 'po',
    'ゔ': 'vu',
    // Pequenos sozinhos: como se digitam.
    'ぁ': 'xa', 'ぃ': 'xi', 'ぅ': 'xu', 'ぇ': 'xe', 'ぉ': 'xo',
    'ゃ': 'xya', 'ゅ': 'xyu', 'ょ': 'xyo', 'ゎ': 'xwa', 'ゕ': 'xka', 'ゖ': 'xke',
  };

  static const _digraphs = {
    'きゃ': 'kya', 'きゅ': 'kyu', 'きょ': 'kyo',
    'しゃ': 'sha', 'しゅ': 'shu', 'しょ': 'sho', 'しぇ': 'she',
    'ちゃ': 'cha', 'ちゅ': 'chu', 'ちょ': 'cho', 'ちぇ': 'che',
    'にゃ': 'nya', 'にゅ': 'nyu', 'にょ': 'nyo',
    'ひゃ': 'hya', 'ひゅ': 'hyu', 'ひょ': 'hyo',
    'みゃ': 'mya', 'みゅ': 'myu', 'みょ': 'myo',
    'りゃ': 'rya', 'りゅ': 'ryu', 'りょ': 'ryo',
    'ぎゃ': 'gya', 'ぎゅ': 'gyu', 'ぎょ': 'gyo',
    'じゃ': 'ja', 'じゅ': 'ju', 'じょ': 'jo', 'じぇ': 'je',
    'ぢゃ': 'dya', 'ぢゅ': 'dyu', 'ぢょ': 'dyo',
    'びゃ': 'bya', 'びゅ': 'byu', 'びょ': 'byo',
    'ぴゃ': 'pya', 'ぴゅ': 'pyu', 'ぴょ': 'pyo',
    'ふぁ': 'fa', 'ふぃ': 'fi', 'ふぇ': 'fe', 'ふぉ': 'fo',
    'てぃ': 'thi', 'でぃ': 'dhi', 'とぅ': 'twu', 'どぅ': 'dwu',
    'うぃ': 'wi', 'うぇ': 'we', 'うぉ': 'who',
    'ゔぁ': 'va', 'ゔぃ': 'vi', 'ゔぇ': 've', 'ゔぉ': 'vo',
    'つぁ': 'tsa', 'つぃ': 'tsi', 'つぇ': 'tse', 'つぉ': 'tso',
    'いぇ': 'ye',
  };
}
