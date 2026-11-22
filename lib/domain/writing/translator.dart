/// Traduz uma frase de japonês para português (FRASE-08).
abstract class Translator {
  /// A tradução; lança [TranslationException] quando não consegue (EDGE-04).
  Future<String> translate(String ja);
}

class TranslationException implements Exception {
  const TranslationException(this.message);

  final String message;

  @override
  String toString() => 'TranslationException: $message';
}

/// O Google Tradutor (app ou navegador) com a frase, de japonês para português (FRASE-16).
Uri externalTranslateUri(String ja) => Uri.https('translate.google.com', '/', {
      'sl': 'ja',
      'tl': 'pt',
      'op': 'translate',
      'text': ja,
    });
