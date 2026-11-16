import 'package:diving_down/ui/exercise_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'exercise_page_test.dart' show choose, openExercise, shownWord, tapContinue, translationOf, words;

const listenNormal = Key('listen-normal');
const listenSlow = Key('listen-slow');

final kanaOf = {for (final w in words) w.writing: w.kana};

/// O FakeSpeaker que o harness entregou ao app.
FakeSpeaker speakerOf(WidgetTester tester) =>
    SpeechScope.of(tester.element(find.byType(ExercisePage))) as FakeSpeaker;

Future<void> tapListen(WidgetTester tester, Key key) async {
  await tester.ensureVisible(find.byKey(key));
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('VOZ-18 exercício sem resposta sem botões', (tester) async {
    await openExercise(tester, openDb());

    expect(find.byType(ExercisePage), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
    expect(speakerOf(tester).calls, isEmpty);
  });

  testWidgets('VOZ-17 exercício respondido fala o kana', (tester) async {
    await openExercise(tester, openDb());
    final word = shownWord(tester);
    await choose(tester, translationOf[word]!);

    await tapListen(tester, listenNormal);
    await tapListen(tester, listenSlow);
    expect(speakerOf(tester).calls.map((c) => (c.text, c.slow)), [(kanaOf[word], false), (kanaOf[word], true)]);
  });

  testWidgets('VOZ-18 depois de Continuar a pergunta nova não tem botões', (tester) async {
    await openExercise(tester, openDb());
    final first = shownWord(tester);
    await choose(tester, translationOf[first]!);
    expect(find.byKey(listenNormal), findsOneWidget);

    await tapContinue(tester);
    final second = shownWord(tester);
    expect(second, isNot(first));
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);

    // Respondida a nova, os botões falam o kana dela.
    await choose(tester, translationOf[second]!);
    await tapListen(tester, listenNormal);
    expect(speakerOf(tester).calls.single.text, kanaOf[second]);
  });
}
