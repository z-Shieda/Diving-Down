import 'package:diving_down/ui/kana_board.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';
import 'kana_page_test.dart' show openKanaPage, quizAnswers;
import 'theme_test.dart' show backgroundOf, expectDarkBackground;

/// Um texto dentro do quadro (as barras repetem os nomes dos grupos).
Finder inBoard(String text) => find.descendant(of: find.byType(KanaBoard), matching: find.text(text));

/// Um texto dentro do detalhe aberto ao tocar no kana.
Finder inSheet(String text) => find.descendant(of: find.byType(BottomSheet), matching: find.text(text));

/// As células do quadro.
Finder get cells => find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('kana-cell:'));

/// Rola até a célula de [kana] e toca nela.
Future<void> tapKana(WidgetTester tester, String kana) async {
  final cell = find.byKey(ValueKey('kana-cell:$kana'));
  await tester.ensureVisible(cell);
  await tester.pumpAndSettle();
  await tester.tap(cell);
  await tester.pumpAndSettle();
}

Future<void> openKatakana(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Katakana')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('BOARD-01 quadro na tela mostra grupos na ordem', (tester) async {
    await openKanaPage(tester, openDb());

    double top(Finder f) => tester.getTopLeft(f).dy;
    final headings = ['Básicos', 'Com ゛ e ゜', 'Combinações', 'Extras'];
    final firsts = ['あ', 'が', 'きゃ', 'っ'];
    final lasts = ['ん', 'ぽ', 'ぴょ', 'っ'];
    for (var i = 0; i < headings.length; i++) {
      expect(inBoard(headings[i]), findsOneWidget, reason: headings[i]);
      expect(top(inBoard(headings[i])), lessThan(top(inBoard(firsts[i]))), reason: headings[i]);
      expect(top(inBoard(firsts[i])), lessThanOrEqualTo(top(inBoard(lasts[i]))), reason: headings[i]);
      if (i + 1 < headings.length) {
        expect(top(inBoard(lasts[i])), lessThan(top(inBoard(headings[i + 1]))), reason: headings[i]);
      }
    }
    expect(cells, findsNWidgets(105));
    // Ordem do quadro da 005 dentro da linha: あ い う え お.
    final xs = [for (final k in ['あ', 'い', 'う', 'え', 'お']) tester.getTopLeft(inBoard(k)).dx];
    expect(xs, orderedEquals([...xs]..sort()));

    await openKatakana(tester);
    expect(cells, findsNWidgets(127));
    expect(top(inBoard('Extras')), lessThan(top(inBoard('ッ'))));
    expect(top(inBoard('ー')), lessThanOrEqualTo(top(inBoard('ファ'))));
  });

  testWidgets('BOARD-02 cores dos estados e rótulo de acessibilidade', (tester) async {
    final semantics = tester.ensureSemantics();
    final db = openDb();
    await quizAnswers(tester, db, 'あ', [true, true, true]); // Aprendido
    await quizAnswers(tester, db, 'い', [true]); // Aprendendo
    await openKanaPage(tester, db);

    expect(find.bySemanticsLabel('あ, a, Aprendido'), findsOneWidget);
    expect(find.bySemanticsLabel('い, i, Aprendendo'), findsOneWidget);
    expect(find.bySemanticsLabel('う, u, Novo'), findsOneWidget);
    final learned = backgroundOf(tester, inBoard('あ'));
    final learning = backgroundOf(tester, inBoard('い'));
    final fresh = backgroundOf(tester, inBoard('う'));
    expect({learned, learning, fresh}, hasLength(3));
    // Mesmo estado, mesma cor.
    expect(backgroundOf(tester, inBoard('え')), fresh);
    semantics.dispose();
  });

  testWidgets('BOARD-03 tocar no kana mostra romaji e estado', (tester) async {
    final db = openDb();
    await quizAnswers(tester, db, 'し', [true]);
    await openKanaPage(tester, db);

    await tapKana(tester, 'し');

    expect(inSheet('し'), findsOneWidget);
    expect(inSheet('shi'), findsOneWidget);
    expect(inSheet('Aprendendo'), findsOneWidget);
  });

  testWidgets('BOARD-03 katakana estendido mostra o romaji da tabela', (tester) async {
    await openKanaPage(tester, openDb());
    await openKatakana(tester);

    await tapKana(tester, 'ティ');

    expect(inSheet('ティ'), findsOneWidget);
    expect(inSheet('ti'), findsOneWidget);
    expect(inSheet('Novo'), findsOneWidget);
  });

  testWidgets('BOARD-04 sinal mostra explicação e palavras', (tester) async {
    await openKanaPage(tester, openDb());
    await openKatakana(tester);

    await tapKana(tester, 'ー');

    expect(inSheet('Alonga a vogal anterior'), findsOneWidget);
    for (final (kana, romaji) in [('コーヒー', 'koohii'), ('ケーキ', 'keeki'), ('ルール', 'ruuru'), ('スーパー', 'suupaa')]) {
      expect(inSheet(kana), findsOneWidget, reason: kana);
      expect(inSheet(romaji), findsOneWidget, reason: romaji);
    }
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text('Hiragana')));
    await tester.pumpAndSettle();
    await tapKana(tester, 'っ');
    expect(inSheet('Dobra a consoante seguinte'), findsOneWidget);
    for (final (kana, romaji) in [('きって', 'kitte'), ('がっこう', 'gakkou'), ('ざっし', 'zasshi'), ('いっぱい', 'ippai')]) {
      expect(inSheet(kana), findsOneWidget, reason: kana);
      expect(inSheet(romaji), findsOneWidget, reason: romaji);
    }
  });

  testWidgets('BOARD-05 quadro em 360 dp sem rolagem horizontal', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openKanaPage(tester, openDb());

    for (final tab in ['Hiragana', 'Katakana']) {
      await tester.tap(find.descendant(of: find.byType(TabBar), matching: find.text(tab)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
      expect(Theme.of(tester.element(find.byType(KanaBoard))).brightness, Brightness.dark);
      expectDarkBackground(tester, inBoard('Básicos'), 'tela de kana');
      for (final cell in cells.evaluate()) {
        final rect = tester.getRect(find.byWidget(cell.widget));
        expect(rect.left, greaterThanOrEqualTo(0), reason: '$tab ${cell.widget.key}');
        expect(rect.right, lessThanOrEqualTo(360), reason: '$tab ${cell.widget.key}');
      }
      // Só rolagem vertical na tela.
      for (final s in tester.widgetList<Scrollable>(find.byType(Scrollable))) {
        expect(axisDirectionToAxis(s.axisDirection), Axis.vertical, reason: tab);
      }
      // Rola até o fim do quadro, na vertical.
      await tester.ensureVisible(inBoard(tab == 'Hiragana' ? 'っ' : 'フュ'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: tab);
      expect(tester.getRect(inBoard(tab == 'Hiragana' ? 'っ' : 'フュ')).bottom, lessThanOrEqualTo(640));
    }
  });
}
