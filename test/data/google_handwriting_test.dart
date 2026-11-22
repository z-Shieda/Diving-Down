import 'dart:convert';
import 'dart:io';

import 'package:diving_down/data/google_handwriting.dart';
import 'package:diving_down/data/http.dart';
import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:flutter_test/flutter_test.dart';

/// Respostas reais do Google gravadas em 2026-11-22 (traços do KanjiVG de 日 e de 勉強).
String fixture(String name) => File('test/data/fixtures/google_handwriting_$name.json').readAsStringSync();

/// HTTP falso: guarda o pedido e devolve a resposta gravada.
class FakePost {
  FakePost(this.result);

  final HttpResult result;
  Uri? url;
  Map<String, Object?>? body;

  Future<HttpResult> call(Uri url, String jsonBody) async {
    this.url = url;
    body = jsonDecode(jsonBody) as Map<String, Object?>;
    return result;
  }
}

void main() {
  test('REC-10 online pede candidatos ao Google em japonês', () async {
    final post = FakePost(HttpResult(200, fixture('nichi')));
    const ink = Ink([
      Stroke([InkPoint(10, 20, t: 0), InkPoint(10.4, 80.6, t: 16)]),
      Stroke([InkPoint(55, 55, t: 400)]),
    ], width: 320, height: 240);

    final out = await GoogleHandwriting(post.call).recognize(ink);

    expect(out, ['日', '曰', '月', '日日', '日ー', '曰日', '曰ー', '月日']);
    expect(post.url!.host, 'inputtools.google.com');
    expect(post.url!.path, '/request');
    expect(post.url!.queryParameters['ime'], 'handwriting');
    final request = (post.body!['requests'] as List).single as Map<String, Object?>;
    expect(request['language'], 'ja');
    expect(request['writing_guide'], {'writing_area_width': 320, 'writing_area_height': 240});
    expect(request['ink'], [
      [
        [10, 10],
        [20, 81],
        [0, 16],
      ],
      [
        [55],
        [55],
        [400],
      ],
    ]);

    // Erro HTTP, status que não é SUCCESS e corpo inválido não viram candidatos.
    for (final bad in [
      HttpResult(500, fixture('nichi')),
      HttpResult(200, fixture('failed')),
      const HttpResult(200, '<html>erro</html>'),
      const HttpResult(200, '["SUCCESS"]'),
    ]) {
      await expectLater(GoogleHandwriting(FakePost(bad).call).recognize(ink), throwsA(isA<HandwritingException>()));
    }
  });

  test('REC-11 online aceita palavra inteira', () async {
    final post = FakePost(HttpResult(200, fixture('benkyou')));
    final out = await GoogleHandwriting(post.call).recognize(const Ink([
      Stroke([InkPoint(10, 20)]),
    ], width: 218));
    expect(out.first, '勉強');
    expect(out, ['勉強', '勉強」', '勉強烈', '勉強出', '勉弘']);
  });
}
