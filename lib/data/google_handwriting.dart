import 'dart:convert';

import '../domain/writing/recognizer.dart';
import '../domain/writing/stroke_library.dart';
import 'http.dart';

/// Reconhecimento de escrita do Google (inputtools), em japonês (REC-10, REC-11).
///
/// Manda os traços (x, y, t) e a área de escrita; a resposta é
/// `["SUCCESS", [[id, [candidatos...], ...]]]`. Erro HTTP, outro status ou corpo inválido
/// lançam [HandwritingException]; quem chama usa o offline (REC-12).
class GoogleHandwriting implements HandwritingRecognizer {
  GoogleHandwriting(this._post);

  final HttpPost _post;

  static final url = Uri.parse('https://inputtools.google.com/request?ime=handwriting&app=mobilesearch&cs=1&oe=UTF-8');

  @override
  Future<List<String>> recognize(Ink ink) async {
    final response = await _post(url, jsonEncode(requestBody(ink)));
    if (response.status != 200) throw HandwritingException('HTTP ${response.status}');
    return parse(response.body);
  }

  static Map<String, Object?> requestBody(Ink ink) => {
        'options': 'enable_pre_space',
        'requests': [
          {
            'writing_guide': {'writing_area_width': ink.width.round(), 'writing_area_height': ink.height.round()},
            'ink': [
              for (final s in ink.strokes)
                [
                  [for (final p in s.points) p.x.round()],
                  [for (final p in s.points) p.y.round()],
                  [for (final p in s.points) p.t],
                ],
            ],
            'language': 'ja',
          },
        ],
      };

  static List<String> parse(String body) {
    try {
      final json = jsonDecode(body);
      if (json is List && json.length >= 2 && json[0] == 'SUCCESS') {
        final candidates = ((json[1] as List)[0] as List)[1] as List;
        return [for (final c in candidates) c as String];
      }
    } on Object {
      // Corpo inválido: cai no erro abaixo.
    }
    throw HandwritingException('resposta inválida: ${body.length > 80 ? body.substring(0, 80) : body}');
  }
}

class HandwritingException implements Exception {
  const HandwritingException(this.message);

  final String message;

  @override
  String toString() => 'HandwritingException: $message';
}
