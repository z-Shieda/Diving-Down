import 'dart:convert';

import '../domain/writing/translator.dart';
import 'http.dart';

/// Tradução ja→pt pelo Google Tradutor (`translate_a/single`, client gtx) (FRASE-08).
///
/// A resposta traz os trechos traduzidos em `resposta[0]`; a tradução é o 1º campo de cada
/// trecho, juntos. Erro HTTP, corpo inválido ou [timeout] sem resposta lançam
/// [TranslationException] (EDGE-04).
class GoogleTranslator implements Translator {
  GoogleTranslator(this._get, {this.timeout = const Duration(seconds: 10)});

  final HttpGet _get;
  final Duration timeout;

  static Uri urlFor(String ja) => Uri.https('translate.googleapis.com', '/translate_a/single', {
        'client': 'gtx',
        'sl': 'ja',
        'tl': 'pt',
        'dt': 't',
        'q': ja,
      });

  @override
  Future<String> translate(String ja) async {
    final HttpResult response;
    try {
      response = await _get(urlFor(ja)).timeout(timeout);
    } on Object catch (e) {
      throw TranslationException('$e');
    }
    if (response.status != 200) throw TranslationException('HTTP ${response.status}');
    return parse(response.body);
  }

  static String parse(String body) {
    try {
      final chunks = (jsonDecode(body) as List)[0] as List;
      final text = [for (final c in chunks) (c as List)[0] as String? ?? ''].join();
      if (text.isNotEmpty) return text;
    } on Object {
      // Corpo inválido: cai no erro abaixo.
    }
    throw const TranslationException('resposta inválida');
  }
}
