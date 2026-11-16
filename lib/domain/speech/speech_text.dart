import '../../data/database.dart';
import '../catalog/catalog.dart';
import '../lessons/romaji.dart';

/// O texto que a voz fala em cada lugar, ou `null` quando não há botão de ouvir.
class SpeechText {
  SpeechText._();

  /// Texto falado de um cartão. `null` se o deck não é `ja` (VOZ-08) ou se o
  /// texto não tem kana nem kanji (VOZ-09). Kanji do catálogo: [forKanji]
  /// (VOZ-06). Senão a leitura, quando não vazia, ou a frente (VOZ-05).
  static String? forCard({
    required DeckLanguage language,
    required String front,
    String? reading,
    KanjiEntry? kanji,
  }) {
    if (language != DeckLanguage.ja) return null;
    if (kanji != null) return forKanji(kanji);
    // Leitura só com espaços conta como sem leitura: o import e o cadastro gravam ' '.
    final text = reading != null && reading.trim().isNotEmpty ? reading : front;
    return hasJapanese(text) ? text : null;
  }

  /// On em hiragana, depois kun, depois o kana do exemplo (VOZ-06):
  /// 日 → `にち、じつ。ひ、か。きょう`. Sem kun, esse trecho some.
  static String forKanji(KanjiEntry k) => [
        k.on.map(Romaji.toHiragana).join('、'),
        if (k.kun.isNotEmpty) k.kun.join('、'),
        k.example.kana,
      ].join('。');

  /// Tem hiragana, katakana (inclusive de meia largura, comum em decks Anki) ou kanji.
  static bool hasJapanese(String s) =>
      RegExp('[぀-ヿｦ-ﾟ㐀-䶿一-鿿豈-﫿]').hasMatch(s);

  /// Falso para っ, ッ pequeno e ー, que não têm som próprio (VOZ-20).
  static bool kanaHasSound(String kana) => !const {'っ', 'ッ', 'ー'}.contains(kana);
}
