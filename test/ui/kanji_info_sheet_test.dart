import 'package:diving_down/ui/kanji_info_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
import '../support/writing_fakes.dart';
import 'app_harness.dart';
import 'home_shell_test.dart' show onBoth;
import 'writing_page_test.dart';

const cover = 'Toque para ver';

/// Escreve um traço e toca o candidato [text], deixando a tradução aberta.
Future<void> chooseAndOpen(WidgetTester tester, TargetPlatform platform, String text) async {
  await strokeAt(tester, platform);
  await openCandidate(tester, text);
  expect(find.byType(KanjiInfoSheet), findsOneWidget);
}

Finder inSheet(Finder f) => find.descendant(of: find.byType(KanjiInfoSheet), matching: f);

/// O caractere grande da tradução aberta.
String shownCharacter(WidgetTester tester) =>
    tester.widget<Text>(inSheet(find.byKey(const ValueKey('info-character')))).data!;

/// Toca "Esconder traduções" na barra da aba.
Future<void> toggleHide(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Esconder traduções'));
  await tester.pumpAndSettle();
}

const sunTexts = ['ニチ、ジツ', 'ひ、-び、-か', 'nichi, jitsu', 'hi, -bi, -ka', 'dia; sol; Japão'];

void main() {
  setUp(resetPrefs);

  testWidgets('INFO-01 tradução mostra leituras romaji e significado', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit());
      await chooseAndOpen(tester, platform, '日');

      expect(shownCharacter(tester), '日');
      for (final text in sunTexts) {
        expect(inSheet(find.text(text)), findsOneWidget, reason: text);
      }
      expect(inSheet(find.text('Significado')), findsOneWidget);
      expect(inSheet(find.text(cover)), findsNothing);
    });
  });

  testWidgets('INFO-03 sem português mostra o inglês', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => ['丑']));
      await chooseAndOpen(tester, platform, '丑');

      expect(inSheet(find.text('sign of the ox or cow; 1-3AM; second sign of Chinese zodiac')), findsOneWidget);
      expect(inSheet(find.text('Significado (inglês)')), findsOneWidget);
      expect(inSheet(find.textContaining('tradução do app')), findsNothing);
      expect(inSheet(find.text('チュウ')), findsOneWidget);
      expect(inSheet(find.text('うし')), findsOneWidget);
    });
  });

  testWidgets('INFO-04 kana mostra kana e romaji', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => ['あ', 'シ']));
      await chooseAndOpen(tester, platform, 'あ');

      expect(shownCharacter(tester), 'あ');
      expect(inSheet(find.text('a')), findsOneWidget);
      expect(inSheet(find.text('Leituras em kana')), findsNothing);
      expect(inSheet(find.text('Significado')), findsNothing);
      await closeSheet(tester);

      await chooseAndOpen(tester, platform, 'シ');
      expect(shownCharacter(tester), 'シ');
      expect(inSheet(find.text('shi')), findsOneWidget);
    });
  });

  testWidgets('INFO-05 ouvir fala a primeira leitura', (tester) async {
    await onBoth(tester, (platform, db) async {
      final speaker = FakeSpeaker();
      await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => ['日', '一']), speaker: speaker);
      await chooseAndOpen(tester, platform, '日');

      await tester.tap(inSheet(find.byTooltip('Ouvir')));
      await tester.pumpAndSettle();
      expect(speaker.calls.map((c) => c.text), ['ニチ']);
      expect(speaker.calls.single.slow, isFalse);

      await closeSheet(tester);
      await chooseAndOpen(tester, platform, '一');
      await tester.tap(inSheet(find.byTooltip('Ouvir')));
      await tester.pumpAndSettle();
      expect(speaker.calls.last.text, 'イチ');
    });
  });

  testWidgets('INFO-07 kanji fora do conjunto avisa sem dados', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => ['日', '龘']));
      // Um kanji do conjunto tem a ordem dos traços.
      await chooseAndOpen(tester, platform, '日');
      expect(inSheet(find.text('Ordem dos traços')), findsOneWidget);
      await closeSheet(tester);

      await chooseAndOpen(tester, platform, '龘');

      expect(shownCharacter(tester), '龘');
      expect(inSheet(find.text('Sem leitura e significado no app para este kanji.')), findsOneWidget);
      expect(inSheet(find.text('Ordem dos traços')), findsNothing);
      expect(inSheet(find.text('Leituras em kana')), findsNothing);
      expect(inSheet(find.byTooltip('Ouvir')), findsNothing);
    });
  });

  testWidgets('HIDE-01 esconder cobre três blocos', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit());
      await toggleHide(tester);
      await chooseAndOpen(tester, platform, '日');

      expect(shownCharacter(tester), '日');
      expect(inSheet(find.text(cover)), findsNWidgets(3));
      for (final text in sunTexts) {
        expect(inSheet(find.text(text)), findsNothing, reason: text);
      }
    });
  });

  testWidgets('HIDE-02 tocar bloco revela só ele', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit());
      await toggleHide(tester);
      await chooseAndOpen(tester, platform, '日');

      // O segundo bloco é o do romaji.
      await tester.tap(inSheet(find.text(cover)).at(1));
      await tester.pumpAndSettle();

      expect(inSheet(find.text('nichi, jitsu')), findsOneWidget);
      expect(inSheet(find.text('hi, -bi, -ka')), findsOneWidget);
      expect(inSheet(find.text(cover)), findsNWidgets(2));
      expect(inSheet(find.text('ニチ、ジツ')), findsNothing);
      expect(inSheet(find.text('dia; sol; Japão')), findsNothing);
    });
  });

  testWidgets('HIDE-03 outro caractere volta coberto', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => ['日', '月', '勉強']));
      await toggleHide(tester);
      await chooseAndOpen(tester, platform, '日');
      await tester.tap(inSheet(find.text(cover)).first);
      await tester.pumpAndSettle();
      expect(inSheet(find.text(cover)), findsNWidgets(2));
      await closeSheet(tester);

      // Outro candidato.
      await chooseAndOpen(tester, platform, '月');
      expect(shownCharacter(tester), '月');
      expect(inSheet(find.text(cover)), findsNWidgets(3));
      await closeSheet(tester);

      // Outro kanji do mesmo candidato.
      await chooseAndOpen(tester, platform, '勉強');
      await tester.tap(inSheet(find.text(cover)).last);
      await tester.pumpAndSettle();
      expect(inSheet(find.text(cover)), findsNWidgets(2));
      await tester.tap(inSheet(find.widgetWithText(ChoiceChip, '強')));
      await tester.pumpAndSettle();
      expect(shownCharacter(tester), '強');
      expect(inSheet(find.text(cover)), findsNWidgets(3));
    });
  });

  testWidgets('HIDE-06 desligar mostra tudo', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit());
      await toggleHide(tester);
      await chooseAndOpen(tester, platform, '日');
      expect(inSheet(find.text(cover)), findsNWidgets(3));
      await closeSheet(tester);

      await toggleHide(tester);
      await chooseAndOpen(tester, platform, '日');

      expect(inSheet(find.text(cover)), findsNothing);
      for (final text in sunTexts) {
        expect(inSheet(find.text(text)), findsOneWidget, reason: text);
      }
    });
  });

  testWidgets('REC-15 candidato de vários kanji abre o primeiro', (tester) async {
    await onBoth(tester, (platform, db) async {
      await pumpWriting(tester, db, FakeWritingKit(candidates: (_) => ['勉強', 'お茶']));
      await chooseAndOpen(tester, platform, '勉強');

      expect(shownCharacter(tester), '勉');
      expect(inSheet(find.widgetWithText(ChoiceChip, '勉')), findsOneWidget);
      expect(inSheet(find.widgetWithText(ChoiceChip, '強')), findsOneWidget);

      await tester.tap(inSheet(find.widgetWithText(ChoiceChip, '強')));
      await tester.pumpAndSettle();
      expect(shownCharacter(tester), '強');
      final strong = WritingData.load().kanji.lookup('強')!;
      expect(inSheet(find.text(strong.onKana.join('、'))), findsOneWidget);
      await closeSheet(tester);

      // Com kana na frente, abre no primeiro kanji.
      await chooseAndOpen(tester, platform, 'お茶');
      expect(shownCharacter(tester), '茶');
    });
  });
}
