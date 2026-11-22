import 'dart:async';
import 'dart:io';

import 'package:diving_down/data/google_translator.dart';
import 'package:diving_down/data/http.dart';
import 'package:diving_down/domain/writing/translator.dart';
import 'package:flutter_test/flutter_test.dart';

/// Respostas reais do Google Tradutor gravadas em 2026-11-22.
String fixture(String name) => File('test/data/fixtures/google_translate_$name.json').readAsStringSync();

void main() {
  test('FRASE-08 traduzir mostra a tradução no app', () async {
    Uri? asked;
    final translator = GoogleTranslator((url) async {
      asked = url;
      return HttpResult(200, fixture('one'));
    });

    expect(await translator.translate('私は日本語を勉強します。'), 'Eu estudo japonês.');
    expect(asked!.scheme, 'https');
    expect(asked!.host, 'translate.googleapis.com');
    expect(asked!.path, '/translate_a/single');
    expect(asked!.queryParameters, {'client': 'gtx', 'sl': 'ja', 'tl': 'pt', 'dt': 't', 'q': '私は日本語を勉強します。'});

    expect(
      await GoogleTranslator((url) async => HttpResult(200, fixture('long')))
          .translate('私は毎朝コーヒーを飲みます。それから駅まで歩いて、電車で会社に行きます。週末は友達と映画を見ます。'),
      'Tomo café todas as manhãs. Depois vou até a estação e pego o trem para o trabalho. '
      'Nos fins de semana, assisto filmes com meus amigos.',
    );

    // Vários trechos (forma da resposta real, montada à mão) são juntados na ordem.
    const chunks = '[[["Está quente hoje. ","今日は暑いです。",null,null,3],["Beba água.","水を飲みます。",null,null,3]],null,"ja"]';
    expect(await GoogleTranslator((url) async => const HttpResult(200, chunks)).translate('今日は暑いです。水を飲みます。'),
        'Está quente hoje. Beba água.');
  });

  test('FRASE-16 abrir no Google Tradutor com a frase', () {
    const sentence = '猫 & 犬は好き?';
    final uri = externalTranslateUri(sentence);
    expect(uri.scheme, 'https');
    expect(uri.host, 'translate.google.com');
    expect(uri.queryParameters, {'sl': 'ja', 'tl': 'pt', 'op': 'translate', 'text': sentence});
    expect(Uri.parse(uri.toString()).queryParameters['text'], sentence);
  });

  testWidgets('EDGE-04 tradução falha avisa e mantém a frase', (tester) async {
    expect(GoogleTranslator((url) async => const HttpResult(200, '')).timeout, const Duration(seconds: 10));

    // Erro HTTP, sem rede e corpo inválido lançam TranslationException.
    for (final get in <HttpGet>[
      (url) async => HttpResult(429, fixture('one')),
      (url) => Future.error(const SocketException('sem rede')),
      (url) async => const HttpResult(200, '<html></html>'),
      (url) async => const HttpResult(200, '[[],null,"ja"]'),
    ]) {
      await expectLater(GoogleTranslator(get).translate('日本'), throwsA(isA<TranslationException>()));
    }

    // Sem resposta: até 10 s espera; aos 10 s lança.
    Object? error;
    var done = false;
    GoogleTranslator((url) => Completer<HttpResult>().future).translate('日本').then((_) {
      done = true;
    }, onError: (Object e) {
      error = e;
    });
    await tester.pump(const Duration(milliseconds: 9900));
    expect(error, isNull);
    expect(done, isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    expect(error, isA<TranslationException>());
  });
}
