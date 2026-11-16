import 'package:diving_down/ui/kana_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'kana_board_test.dart' show inSheet, openKatakana, tapKana;
import 'kana_page_test.dart' show openKanaPage;

const listenNormal = Key('listen-normal');
const listenSlow = Key('listen-slow');

/// Um botão de ouvir dentro do detalhe aberto.
Finder inDetail(Key key) => find.descendant(of: find.byType(BottomSheet), matching: find.byKey(key));

/// O FakeSpeaker que o harness entregou ao app.
FakeSpeaker speakerOf(WidgetTester tester) =>
    SpeechScope.of(tester.element(find.byType(KanaPage))) as FakeSpeaker;

Future<void> tapListen(WidgetTester tester, Key key) async {
  await tester.tap(inDetail(key));
  await tester.pumpAndSettle();
}

Future<void> closeDetail(WidgetTester tester) async {
  await tester.tapAt(const Offset(10, 10));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('VOZ-19 detalhe do kana fala o kana', (tester) async {
    await openKanaPage(tester, openDb());
    final speaker = speakerOf(tester);

    await tapKana(tester, 'あ');
    expect(inSheet('あ'), findsOneWidget);
    await tapListen(tester, listenNormal);
    await tapListen(tester, listenSlow);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('あ', false), ('あ', true)]);

    await closeDetail(tester);
    await openKatakana(tester);
    await tapKana(tester, 'ファ');
    expect(inSheet('ファ'), findsOneWidget);
    await tapListen(tester, listenNormal);
    expect(speaker.calls.last.text, 'ファ');
    expect(speaker.calls.last.slow, isFalse);
    expect(speaker.calls, hasLength(3));
  });

  testWidgets('VOZ-19 detalhe de dakuten e combinação fala o kana', (tester) async {
    await openKanaPage(tester, openDb());
    final speaker = speakerOf(tester);

    for (final kana in ['が', 'きゃ']) {
      await tapKana(tester, kana);
      await tapListen(tester, listenNormal);
      expect(speaker.calls.last.text, kana);
      await closeDetail(tester);
    }
    expect(speaker.calls, hasLength(2));
  });

  testWidgets('VOZ-20 sinais sem som não têm botões', (tester) async {
    await openKanaPage(tester, openDb());

    await tapKana(tester, 'っ');
    expect(inSheet('っ'), findsOneWidget);
    expect(find.byKey(listenNormal), findsNothing);
    expect(find.byKey(listenSlow), findsNothing);
    await closeDetail(tester);

    await openKatakana(tester);
    for (final kana in ['ッ', 'ー']) {
      await tapKana(tester, kana);
      expect(inSheet(kana), findsOneWidget, reason: kana);
      expect(find.byKey(listenNormal), findsNothing, reason: kana);
      expect(find.byKey(listenSlow), findsNothing, reason: kana);
      await closeDetail(tester);
    }
    expect(speakerOf(tester).calls, isEmpty);
  });
}
