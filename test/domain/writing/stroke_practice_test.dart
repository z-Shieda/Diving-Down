import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:diving_down/domain/writing/stroke_practice.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A biblioteca real de traços, lida do asset como o app lê.
Future<StrokeLibrary> loadLibrary() async =>
    StrokeLibrary.parse(await rootBundle.load('assets/writing/strokes_v1.bin'));

/// O traço do modelo escrito à mão por cima: deslocado, com menos pontos, como um dedo faria.
Stroke hand(Stroke model, {double dx = 3, double dy = -2}) {
  final pts = model.points;
  return Stroke([
    for (var i = 0; i < pts.length; i += 2) InkPoint(pts[i].x + dx, pts[i].y + dy),
    InkPoint(pts.last.x + dx, pts.last.y + dy),
  ]);
}

/// O mesmo traço escrito do fim para o começo.
Stroke backwards(Stroke s) => Stroke(s.points.reversed.toList());

/// Uma diagonal que não casa com nenhum traço de 十.
const diagonal = Stroke([InkPoint(10, 10), InkPoint(50, 50), InkPoint(100, 100)]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ORD-03 próximo e anterior com contagem', () async {
    final tree = (await loadLibrary()).strokesOf('木')!;
    expect(tree, hasLength(4));

    // A animação estava no traço 2 quando o usuário tocou Próximo: mostra até o 3, "3 de 4".
    final stepper = StrokeStepper(tree.length, shown: 2)..next();
    expect(stepper.shown, 3);
    expect(stepper.total, 4);
    stepper.next();
    expect(stepper.shown, 4);
    stepper.next();
    expect(stepper.shown, 4, reason: 'no último traço, Próximo fica nele');
    stepper
      ..previous()
      ..previous();
    expect(stepper.shown, 2);
    stepper
      ..previous()
      ..previous();
    expect(stepper.shown, 1, reason: 'no primeiro traço, Anterior fica nele');
    // Sem posição da animação (já terminou), parte de todos os traços.
    expect((StrokeStepper(4)..previous()).shown, 3);
  });

  test('ORD-05 traço certo é pintado', () async {
    final ten = (await loadLibrary()).strokesOf('十')!;
    final session = PracticeSession(ten);
    expect(session.painted, 0);

    final first = session.judge(hand(ten[0]));
    expect(first.result, PracticeResult.correct);
    expect(session.painted, 1, reason: 'o traço 1 fica pintado e o 2 passa a ser esperado');
    expect(session.done, isFalse);
    expect(session.errors, 0);

    expect(session.judge(hand(ten[1], dx: -4, dy: 3)).result, PracticeResult.correct);
    expect(session.painted, 2);
  });

  test('ORD-06 traço fora da ordem avisa o número', () async {
    final ten = (await loadLibrary()).strokesOf('十')!;
    final session = PracticeSession(ten);

    // Independent Test: o vertical (traço 2) escrito primeiro.
    final verdict = session.judge(hand(ten[1]));
    expect(verdict.result, PracticeResult.outOfOrder);
    expect(verdict.strokeNumber, 2);
    expect(session.painted, 0, reason: 'o traço escrito é apagado; o 1 continua esperado');
    expect(session.errors, 1);

    // Em 喜 os traços 1 e 3 são horizontais paralelos e próximos: o 3 escrito primeiro casa também
    // com o 1, mas fica mais perto do 3.
    final library = await loadLibrary();
    final joy = library.strokesOf('喜')!;
    final joySession = PracticeSession(joy);
    final third = joySession.judge(hand(joy[2]));
    expect(third.result, PracticeResult.outOfOrder);
    expect(third.strokeNumber, 3);
    expect(joySession.painted, 0);

    // Em todo o conjunto: cada traço posterior escrito primeiro avisa o próprio número, e os traços
    // do modelo escritos em ordem são todos certos.
    final wrong = <String>[];
    for (final char in library.characters) {
      final strokes = library.strokesOf(char)!;
      final inOrder = PracticeSession(strokes);
      for (var i = 0; i < strokes.length; i++) {
        if (inOrder.judge(strokes[i]).result != PracticeResult.correct) wrong.add('$char ${i + 1} em ordem');
        if (i == 0) continue;
        final v = PracticeSession(strokes).judge(strokes[i]);
        if (v.result != PracticeResult.outOfOrder || v.strokeNumber != i + 1) wrong.add('$char ${i + 1} primeiro');
      }
    }
    expect(wrong, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('ORD-07 sentido invertido avisa', () async {
    final ten = (await loadLibrary()).strokesOf('十')!;
    final session = PracticeSession(ten);

    // O horizontal da direita para a esquerda.
    final verdict = session.judge(backwards(hand(ten[0])));
    expect(verdict.result, PracticeResult.reversed);
    expect(session.painted, 0);
    expect(session.errors, 1);

    // O traço 1 de ぅ é um risco curto: invertido, avisa como o traço longo.
    final library = await loadLibrary();
    final small = library.strokesOf('ぅ')!;
    final shortSession = PracticeSession(small);
    expect(shortSession.judge(backwards(hand(small[0]))).result, PracticeResult.reversed);
    expect(shortSession.painted, 0);
    expect(shortSession.judge(hand(small[0])).result, PracticeResult.correct);

    // Em todo o conjunto: cada traço do modelo escrito ao contrário avisa o sentido, e escrito
    // como o modelo nunca vira "invertido".
    final wrong = <String>[];
    for (final char in library.characters) {
      final strokes = library.strokesOf(char)!;
      final forward = PracticeSession(strokes);
      for (var i = 0; i < strokes.length; i++) {
        final reversed = PracticeSession(strokes);
        for (var j = 0; j < i; j++) {
          reversed.judge(strokes[j]);
        }
        if (reversed.judge(backwards(strokes[i])).result != PracticeResult.reversed) wrong.add('$char ${i + 1} invertido');
        if (forward.judge(strokes[i]).result == PracticeResult.reversed) wrong.add('$char ${i + 1} certo');
      }
    }
    expect(wrong, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('ORD-08 traço sem casar pede de novo', () async {
    final ten = (await loadLibrary()).strokesOf('十')!;
    final session = PracticeSession(ten);

    expect(session.judge(diagonal).result, PracticeResult.retry);
    // Um toque longe de qualquer traço também não casa.
    expect(session.judge(const Stroke([InkPoint(5, 100)])).result, PracticeResult.retry);
    expect(session.painted, 0);
    expect(session.errors, 2);
  });

  test('ORD-09 fim da prática mostra Pronto e erros', () async {
    final ten = (await loadLibrary()).strokesOf('十')!;
    final session = PracticeSession(ten);

    session.judge(hand(ten[1])); // fora da ordem
    session.judge(diagonal); // sem casar
    session.judge(hand(ten[0]));
    expect(session.done, isFalse);
    session.judge(backwards(hand(ten[1]))); // invertido
    session.judge(hand(ten[1]));
    expect(session.done, isTrue);
    expect(session.errors, 3);

    // Praticar de novo: do primeiro traço, sem erros.
    session.restart();
    expect(session.done, isFalse);
    expect(session.painted, 0);
    expect(session.errors, 0);
    session.judge(hand(ten[0]));
    session.judge(hand(ten[1]));
    expect(session.done, isTrue);
    expect(session.errors, 0);
  });
}
