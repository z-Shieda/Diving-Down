import '../catalog/catalog.dart';
import '../lessons/romaji.dart';
import 'romaji_kana.dart';

/// As leituras aceitas de um cartão na rodada de digitar, em hiragana
/// (DIG-02, DIG-07, DIG-26, DIG-27, DIG-28).
class ReadingAnswers {
  ReadingAnswers._();

  /// Kanji do catálogo: on (em hiragana) e kun. Senão, a [reading] dividida em
  /// `、 。 ・ , / ;` e espaços. Cada parte perde `.` e `-` (okurigana do
  /// KANJIDIC: `た.べる` vale `たべる`) e só entra se é kana; sem repetir, na ordem.
  static List<String> forCard({required String? reading, KanjiEntry? kanji}) {
    final parts = kanji != null ? [...kanji.on, ...kanji.kun] : (reading ?? '').split(_separators);
    final answers = <String>[];
    for (final part in parts) {
      final clean = Romaji.toHiragana(part.replaceAll(RegExp(r'[.\-]'), ''));
      if (clean.isNotEmpty && Romaji.isKana(clean) && !answers.contains(clean)) answers.add(clean);
    }
    return answers;
  }

  /// Verdadeiro quando [typed], sem espaços, convertido em kana com o `n` final
  /// como ん e em hiragana, é igual a uma das [answers] (DIG-07, DIG-08, DIG-27).
  static bool matches(String typed, List<String> answers) {
    final kana = Romaji.toHiragana(RomajiKana.finish(typed.replaceAll(RegExp(r'\s'), '')));
    return answers.any((a) => Romaji.toHiragana(a) == kana);
  }

  /// A frente tem pelo menos um kanji (DIG-02).
  static bool hasKanji(String front) => RegExp('[㐀-䶿一-鿿豈-﫿]').hasMatch(front);

  static final _separators = RegExp(r'[、。・,/;\s]+');
}
