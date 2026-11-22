import 'dart:async';
import 'dart:io';

import 'package:diving_down/data/google_handwriting.dart';
import 'package:diving_down/data/http.dart';
import 'package:diving_down/domain/writing/fallback_recognizer.dart';
import 'package:diving_down/domain/writing/offline_recognizer.dart';
import 'package:diving_down/domain/writing/recognizer.dart';
import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeRecognizer implements HandwritingRecognizer {
  FakeRecognizer(this.answer);

  final Future<List<String>> Function() answer;
  int calls = 0;

  @override
  Future<List<String>> recognize(Ink ink) {
    calls++;
    return answer();
  }
}

String fixture(String name) => File('test/data/fixtures/google_handwriting_$name.json').readAsStringSync();

const ink = Ink([
  Stroke([InkPoint(20, 30), InkPoint(80, 30)]),
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('REC-12 erro ou 3 s sem resposta usa o offline com aviso', () async {
    final offline = FakeRecognizer(() async => ['一', '二', '三']);

    // Google responde: candidatos online, sem aviso, offline não é chamado.
    final ok = await FallbackRecognizer(
            GoogleHandwriting((url, body) async => HttpResult(200, fixture('nichi'))), offline)
        .recognize(ink);
    expect(ok.candidates, ['日', '曰', '月', '日日', '日ー']);
    expect(ok.offline, isFalse);
    expect(offline.calls, 0);

    // Erro HTTP, status FAILED e corpo inválido: candidatos offline com aviso.
    for (final bad in [
      HttpResult(503, fixture('nichi')),
      HttpResult(200, fixture('failed')),
      const HttpResult(200, 'xx'),
    ]) {
      final r = await FallbackRecognizer(GoogleHandwriting((url, body) async => bad), offline).recognize(ink);
      expect(r.candidates, ['一', '二', '三']);
      expect(r.offline, isTrue);
    }

    // Sem rede (exceção do HTTP): offline com aviso.
    final noNet = await FallbackRecognizer(
            GoogleHandwriting((url, body) => Future.error(const SocketException('sem rede'))), offline)
        .recognize(ink);
    expect(noNet.offline, isTrue);
    expect(noNet.candidates, ['一', '二', '三']);

    // Resposta em menos de 3 s vale; sem resposta, o offline entra aos 3 s.
    final slow = await FallbackRecognizer(
      FakeRecognizer(() => Future.delayed(const Duration(milliseconds: 2500), () => ['月'])),
      offline,
    ).recognize(ink);
    expect(slow.offline, isFalse);
    expect(slow.candidates, ['月']);

    final clock = Stopwatch()..start();
    final silent = await FallbackRecognizer(FakeRecognizer(() => Completer<List<String>>().future), offline)
        .recognize(ink);
    clock.stop();
    expect(silent.offline, isTrue);
    expect(silent.candidates, ['一', '二', '三']);
    expect(clock.elapsed, greaterThanOrEqualTo(const Duration(seconds: 3)));
    expect(clock.elapsed, lessThan(const Duration(seconds: 4)));
  });

  test('REC-06 offline só devolve caracteres do conjunto', () async {
    final library = StrokeLibrary.parse(await rootBundle.load('assets/writing/strokes_v1.bin'));
    final set = library.characters.toSet();
    final fallback = FallbackRecognizer(
      FakeRecognizer(() => Future.error(const SocketException('sem rede'))),
      IsolateOfflineRecognizer(OfflineRecognizer(library)),
    );
    for (final c in ['日', 'あ', '勉']) {
      final r = await fallback.recognize(Ink(library.strokesOf(c)!));
      expect(r.offline, isTrue);
      expect(r.candidates, hasLength(5));
      expect(r.candidates.first, c);
      expect(r.candidates.every(set.contains), isTrue, reason: '${r.candidates}');
    }
  });
}
