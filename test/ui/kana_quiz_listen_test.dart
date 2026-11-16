import 'package:diving_down/domain/kana/kana_chart.dart';
import 'package:diving_down/ui/kana_quiz_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'kana_quiz_page_test.dart' show aRow, aRowBoth, choose, openQuiz, prompt, tapContinue;

const listenNormal = Key('listen-normal');
const listenSlow = Key('listen-slow');

/// O FakeSpeaker que o harness entregou ao app.
FakeSpeaker speakerOf(WidgetTester tester) =>
    SpeechScope.of(tester.element(find.byType(KanaQuizPage))) as FakeSpeaker;

Future<void> tapListen(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

/// O kana da pergunta de あ行 na tela, seja qual for o sentido.
String kanaOfPrompt(String p) => aRow.containsKey(p) ? p : aRowBoth[p]!;

void main() {
  setUp(resetPrefs);

  testWidgets('VOZ-22 quiz sem resposta sem botões', (tester) async {
    await openQuiz(tester);

    expect(find.byKey(const ValueKey('kana-quiz-prompt')), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
    expect(speakerOf(tester).calls, isEmpty);
  });

  testWidgets('VOZ-21 quiz respondido fala a pergunta', (tester) async {
    await openQuiz(tester);
    final speaker = speakerOf(tester);

    // Duas perguntas: os botões somem com "Continuar" e voltam com a resposta.
    final spoken = <String>[];
    for (var i = 0; i < 2; i++) {
      final p = prompt(tester);
      await choose(tester, aRowBoth[p]!);
      await tapListen(tester, listenNormal);
      await tapListen(tester, listenSlow);
      spoken.add(kanaOfPrompt(p));
      await tapContinue(tester);
      expect(find.byKey(listenNormal), findsNothing, reason: 'pergunta ${i + 2} sem resposta');
    }
    expect(speaker.calls.map((c) => (c.text, c.slow)), [
      for (final kana in spoken) ...[(kana, false), (kana, true)],
    ]);
  });

  testWidgets('VOZ-21 quiz de っ fala a palavra da pergunta', (tester) async {
    const words = {'きって': 'kitte', 'がっこう': 'gakkou', 'ざっし': 'zasshi', 'いっぱい': 'ippai'};
    final both = {...words, for (final e in words.entries) e.value: e.key};
    await openQuiz(tester, rowIds: {KanaChart.extraRowId});

    final p = prompt(tester);
    final word = words.containsKey(p) ? p : both[p]!;
    // Resposta errada: os botões aparecem do mesmo jeito.
    final wrong = (words.containsKey(p) ? words.values : words.keys).firstWhere((o) => o != both[p]);
    await choose(tester, wrong);
    await tapListen(tester, listenNormal);

    expect(speakerOf(tester).calls.map((c) => (c.text, c.slow)), [(word, false)]);
  });
}
