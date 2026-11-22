import 'dart:async';

import 'package:diving_down/domain/writing/recognizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('REC-13 candidatos só com kanji e kana', () {
    // Lista no estilo da resposta do Google: símbolos, latim, números e repetidos no meio.
    final out = CandidateFilter.apply([
      '一', 'ー', '-', '—', '勉強', '・', '1', 'A', '一', 'べんきょう', '勉強!', '人々', 'コーヒー', '𠮟', '日',
    ]);
    // "ー" sozinho sai (spec, Assumptions, Candidatos online); コーヒー, com ー no meio, fica.
    expect(out, ['一', '勉強', 'べんきょう', '人々', 'コーヒー']);

    expect(CandidateFilter.apply(['。', '、', '〆', '゛', '', 'ｱ', 'カ', '𠮟', 'ゞ']), ['カ', '𠮟']);
    // Texto feito só de marcas (alongamento e repetição) não é kanji nem kana.
    expect(CandidateFilter.apply(['ー', 'ゝ', 'ゞ', 'ヽ', 'ヾ', '々', 'ーー', '々々', 'ゝ々']), isEmpty);
    expect(CandidateFilter.apply(['ラーメン', 'いすゞ', '時々']), ['ラーメン', 'いすゞ', '時々']);
    expect(CandidateFilter.apply(const []), isEmpty);
  });

  test('REC-14 resposta antiga é ignorada', () async {
    final gate = RecognitionGate();
    final first = Completer<List<String>>();
    final second = Completer<List<String>>();

    final old = gate.run(() => first.future);
    final latest = gate.run(() => second.future);

    // A resposta do traço novo chega antes; a do traço anterior chega depois.
    second.complete(['日']);
    expect(await latest, ['日']);
    first.complete(['口']);
    expect(await old, isNull);

    // Limpar o quadro também descarta o pedido em andamento.
    final third = Completer<List<String>>();
    final pending = gate.run(() => third.future);
    gate.cancel();
    third.complete(['目']);
    expect(await pending, isNull);

    // Um pedido sozinho vale.
    expect(await gate.run(() async => ['月']), ['月']);
  });
}
