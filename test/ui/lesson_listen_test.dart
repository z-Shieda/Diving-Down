import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/lesson_page.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'lesson_page_test.dart' show lesson, tapNext;

const listenNormal = Key('listen-normal');
const listenSlow = Key('listen-slow');

/// Abre a lição de `lesson_page_test.dart` com o [speaker] no escopo.
Future<void> pumpLesson(WidgetTester tester, FakeSpeaker speaker) async {
  final reading = ReadingSettings(await SharedPreferences.getInstance());
  await tester.pumpWidget(SpeechScope(
    speaker: speaker,
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: LessonPage(lesson: lesson, reading: reading, onStartExercise: () {}),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> tapListen(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('VOZ-16 lição fala o kana da palavra', (tester) async {
    final speaker = FakeSpeaker();
    await pumpLesson(tester, speaker);

    // Primeira palavra: 今日, kana きょう.
    expect(find.text('今日'), findsOneWidget);
    await tapListen(tester, listenNormal);
    await tapListen(tester, listenSlow);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('きょう', false), ('きょう', true)]);

    // Segunda palavra: ありがとう.
    await tapNext(tester);
    expect(find.text('ありがとう'), findsOneWidget);
    await tapListen(tester, listenNormal);
    expect(speaker.calls.last.text, 'ありがとう');
    expect(speaker.calls.last.slow, isFalse);
    expect(speaker.calls, hasLength(3));
  });

  testWidgets('VOZ-16 lição em 360 dp com os botões sem estouro', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final speaker = FakeSpeaker();
    await pumpLesson(tester, speaker);

    expect(tester.takeException(), isNull);
    await tapListen(tester, listenNormal);
    expect(speaker.calls.single.text, 'きょう');
  });
}
