/// Romaji para hiragana no estilo do teclado japonês (DIG-05, DIG-08).
///
/// Cada sílaba completa vira hiragana; o que ainda não forma sílaba fica como
/// digitado (em minúsculas). Hepburn e Kunrei valem; `nn` e `n'` = ん; `n`
/// antes de consoante que não seja `y` ou de espaço = ん; consoante dobrada
/// (menos `n`) e `t` antes de `ch` = っ; `-` = ー; `x`/`l` + vogal,
/// `ya/yu/yo`, `tsu/tu`, `wa`, `ka/ke` = kana pequeno. Kana e outros
/// caracteres passam sem mudança.
class RomajiKana {
  RomajiKana._();

  static String convert(String text) {
    final s = text.toLowerCase();
    final out = StringBuffer();
    var i = 0;
    while (i < s.length) {
      final c = s[i];
      final next = i + 1 < s.length ? s[i + 1] : '';
      if (c == '-') {
        out.write('ー');
        i++;
        continue;
      }
      if (!_isLetter(c)) {
        out.write(c);
        i++;
        continue;
      }
      if (c == 'n') {
        if (next == 'n' || next == "'") {
          out.write('ん');
          i += 2;
          continue;
        }
        if ((_isLetter(next) && !_vowels.contains(next) && next != 'y') || _isSpace(next)) {
          out.write('ん');
          i++;
          continue;
        }
      }
      if ((next == c && !_vowels.contains(c)) || (c == 't' && s.startsWith('ch', i + 1))) {
        out.write('っ');
        i++;
        continue;
      }
      var matched = false;
      for (var len = _longest; len >= 1; len--) {
        if (i + len > s.length) continue;
        final kana = _table[s.substring(i, i + len)];
        if (kana != null) {
          out.write(kana);
          i += len;
          matched = true;
          break;
        }
      }
      if (!matched) {
        out.write(c);
        i++;
      }
    }
    return out.toString();
  }

  /// [convert] e um `n` sozinho no fim vira ん, como o teclado ao confirmar (DIG-08).
  static String finish(String text) {
    final kana = convert(text);
    return kana.endsWith('n') ? '${kana.substring(0, kana.length - 1)}ん' : kana;
  }

  static bool _isLetter(String c) => c.isNotEmpty && RegExp('[a-z]').hasMatch(c);

  static bool _isSpace(String c) => c.isNotEmpty && RegExp(r'\s').hasMatch(c);

  static const _vowels = {'a', 'i', 'u', 'e', 'o'};

  static const _longest = 4;

  static const _table = {
    'a': 'あ', 'i': 'い', 'u': 'う', 'e': 'え', 'o': 'お',
    'ka': 'か', 'ki': 'き', 'ku': 'く', 'ke': 'け', 'ko': 'こ',
    'kya': 'きゃ', 'kyu': 'きゅ', 'kyo': 'きょ',
    'sa': 'さ', 'shi': 'し', 'si': 'し', 'su': 'す', 'se': 'せ', 'so': 'そ',
    'sha': 'しゃ', 'shu': 'しゅ', 'sho': 'しょ', 'she': 'しぇ',
    'sya': 'しゃ', 'syu': 'しゅ', 'syo': 'しょ', 'sye': 'しぇ',
    'ta': 'た', 'chi': 'ち', 'ti': 'ち', 'tsu': 'つ', 'tu': 'つ', 'te': 'て', 'to': 'と',
    'cha': 'ちゃ', 'chu': 'ちゅ', 'cho': 'ちょ', 'che': 'ちぇ',
    'tya': 'ちゃ', 'tyu': 'ちゅ', 'tyo': 'ちょ', 'tye': 'ちぇ',
    'tsa': 'つぁ', 'tsi': 'つぃ', 'tse': 'つぇ', 'tso': 'つぉ',
    'thi': 'てぃ', 'twu': 'とぅ',
    'na': 'な', 'ni': 'に', 'nu': 'ぬ', 'ne': 'ね', 'no': 'の',
    'nya': 'にゃ', 'nyu': 'にゅ', 'nyo': 'にょ',
    'ha': 'は', 'hi': 'ひ', 'fu': 'ふ', 'hu': 'ふ', 'he': 'へ', 'ho': 'ほ',
    'hya': 'ひゃ', 'hyu': 'ひゅ', 'hyo': 'ひょ',
    'fa': 'ふぁ', 'fi': 'ふぃ', 'fe': 'ふぇ', 'fo': 'ふぉ',
    'ma': 'ま', 'mi': 'み', 'mu': 'む', 'me': 'め', 'mo': 'も',
    'mya': 'みゃ', 'myu': 'みゅ', 'myo': 'みょ',
    'ya': 'や', 'yu': 'ゆ', 'yo': 'よ', 'ye': 'いぇ',
    'ra': 'ら', 'ri': 'り', 'ru': 'る', 're': 'れ', 'ro': 'ろ',
    'rya': 'りゃ', 'ryu': 'りゅ', 'ryo': 'りょ',
    'wa': 'わ', 'wi': 'うぃ', 'we': 'うぇ', 'wo': 'を', 'who': 'うぉ',
    'ga': 'が', 'gi': 'ぎ', 'gu': 'ぐ', 'ge': 'げ', 'go': 'ご',
    'gya': 'ぎゃ', 'gyu': 'ぎゅ', 'gyo': 'ぎょ',
    'za': 'ざ', 'ji': 'じ', 'zi': 'じ', 'zu': 'ず', 'ze': 'ぜ', 'zo': 'ぞ',
    'ja': 'じゃ', 'ju': 'じゅ', 'jo': 'じょ', 'je': 'じぇ',
    'jya': 'じゃ', 'jyu': 'じゅ', 'jyo': 'じょ',
    'zya': 'じゃ', 'zyu': 'じゅ', 'zyo': 'じょ',
    'da': 'だ', 'di': 'ぢ', 'du': 'づ', 'de': 'で', 'do': 'ど',
    'dya': 'ぢゃ', 'dyu': 'ぢゅ', 'dyo': 'ぢょ',
    'dhi': 'でぃ', 'dwu': 'どぅ',
    'ba': 'ば', 'bi': 'び', 'bu': 'ぶ', 'be': 'べ', 'bo': 'ぼ',
    'bya': 'びゃ', 'byu': 'びゅ', 'byo': 'びょ',
    'pa': 'ぱ', 'pi': 'ぴ', 'pu': 'ぷ', 'pe': 'ぺ', 'po': 'ぽ',
    'pya': 'ぴゃ', 'pyu': 'ぴゅ', 'pyo': 'ぴょ',
    'va': 'ゔぁ', 'vi': 'ゔぃ', 'vu': 'ゔ', 've': 'ゔぇ', 'vo': 'ゔぉ',
    'xa': 'ぁ', 'xi': 'ぃ', 'xu': 'ぅ', 'xe': 'ぇ', 'xo': 'ぉ',
    'la': 'ぁ', 'li': 'ぃ', 'lu': 'ぅ', 'le': 'ぇ', 'lo': 'ぉ',
    'xya': 'ゃ', 'xyu': 'ゅ', 'xyo': 'ょ', 'lya': 'ゃ', 'lyu': 'ゅ', 'lyo': 'ょ',
    'xtsu': 'っ', 'ltsu': 'っ', 'xtu': 'っ', 'ltu': 'っ',
    'xwa': 'ゎ', 'lwa': 'ゎ', 'xka': 'ゕ', 'xke': 'ゖ',
  };
}
