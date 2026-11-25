import 'dart:math';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/domain/typing/reading_answers.dart';
import 'package:diving_down/domain/typing/typing_round.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/typing_page.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import 'app_harness.dart';

/// `shuffle` com este [Random] mantém a ordem: cada troca é da posição com ela mesma.
class _KeepOrder implements Random {
  @override
  int nextInt(int max) => max - 1;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

/// Três palavras (frente, verso, leitura), sempre nesta ordem.
const _words = [
  ('今日', 'hoje', 'きょう'),
  ('日本', 'Japão', 'にほん'),
  ('先生', 'professor', 'せんせい'),
];

Future<(Deck, List<Card>)> _deck(AppDatabase db, [List<(String, String, String?)> words = _words]) async {
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  final cards = <Card>[];
  for (final (front, back, reading) in words) {
    cards.add(await CardService(db).add(deck.id, front, back, reading));
  }
  return (deck, cards);
}

/// Abre a rodada dos [cards] na ordem dada; [due] são os ids na data;
/// [kanji] dá as leituras do catálogo.
Future<TypingRound> _pump(
  WidgetTester tester,
  AppDatabase db,
  Deck deck,
  List<Card> cards, {
  Set<int> due = const {},
  Map<String, KanjiEntry> kanji = const {},
  bool pushed = false,
  StudyDays? studyDays,
}) async {
  final answers = {for (final c in cards) c.id: ReadingAnswers.forCard(reading: c.reading, kanji: kanji[c.front])};
  final round = TypingRound.start(cards, due, answers, random: _KeepOrder());
  final page = TypingPage(
    deck: deck,
    round: round,
    reviews: ReviewService(db),
    studyDays: studyDays ?? StudyDays(db),
  );
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('pt'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: pushed
        ? Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
                child: const Text('abrir'),
              ),
            ),
          )
        : page,
  ));
  await tester.pumpAndSettle();
  if (pushed) {
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }
  return round;
}

final _field = find.byKey(const Key('type-field'));
final _check = find.byKey(const Key('type-check'));
final _dontKnow = find.byKey(const Key('type-dont-know'));
final _continue = find.byKey(const Key('type-continue'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Digita [letters] uma a uma no fim do campo, como o teclado faz.
Future<void> _type(WidgetTester tester, String letters) async {
  for (final letter in letters.split('')) {
    final current = tester.widget<TextField>(_field).controller!.text;
    await tester.enterText(_field, current + letter);
    await tester.pump();
  }
}

/// Aperta Enter no teclado.
Future<void> _enter(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

String _fieldText(WidgetTester tester) => tester.widget<TextField>(_field).controller!.text;

bool _checkEnabled(WidgetTester tester) => tester.widget<FilledButton>(_check).onPressed != null;

String _shown(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

Color? _shownColor(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).style?.color;

Color? _fieldBorder(WidgetTester tester) {
  final border = tester.widget<TextField>(_field).decoration!.disabledBorder;
  return border is OutlineInputBorder ? border.borderSide.color : null;
}

/// As revisões gravadas: (cartão, nota, treino).
Future<List<(int, Grade, bool)>> _reviews(AppDatabase db) async => [
      for (final r in await db.select(db.reviews).get()) (r.cardId, r.grade, r.isPractice),
    ];

/// Os dias gravados em `study_days`.
Future<List<DateTime>> _days(AppDatabase db) async => [for (final row in await db.select(db.studyDays).get()) row.day];

const _nichi = KanjiEntry(
  kanji: '日',
  frequency: 1,
  meaning: 'dia, sol',
  on: ['ニチ', 'ジツ'],
  kun: ['ひ', '-び', '-か'],
  example: KanjiExample(writing: '今日', kana: 'きょう', translation: 'hoje'),
);

void main() {
  testWidgets('DIG-04 mostra a frente sem leitura nem significado', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards);

    expect(_shown(tester, 'type-counter'), 'Palavra 1 de 3');
    expect(_shown(tester, 'type-front'), '今日');
    expect(find.text('Rodada de digitar'), findsOneWidget);
    expect(find.textContaining('きょう'), findsNothing);
    expect(find.textContaining('hoje'), findsNothing);
    expect(find.byKey(const Key('type-readings')), findsNothing);
    expect(find.byKey(const Key('type-meaning')), findsNothing);
    expect(find.text('Digite a leitura'), findsOneWidget);
    expect(find.text('Conferir'), findsOneWidget);
    expect(find.text('Não sei'), findsOneWidget);
  });

  testWidgets('DIG-12 conferir desativado sem texto', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final round = await _pump(tester, db, deck, cards);

    expect(_checkEnabled(tester), isFalse);
    // Tocar o botão desativado e apertar Enter com o campo vazio não conferem.
    await tester.tap(_check);
    await tester.pumpAndSettle();
    await tester.showKeyboard(_field);
    await _enter(tester);
    expect(round.currentAnswer, isNull);
    expect(find.byKey(const Key('type-readings')), findsNothing);

    await _type(tester, 'k');
    expect(_checkEnabled(tester), isTrue);

    await tester.enterText(_field, '');
    await tester.pump();
    expect(_checkEnabled(tester), isFalse);

    await tester.enterText(_field, '   ');
    await tester.pump();
    expect(_checkEnabled(tester), isFalse);
  });

  testWidgets('DIG-07 conferir compara com as leituras aceitas', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db, [
      ('今日', 'hoje', 'きょう、こんにち'),
      ('日本', 'Japão', 'にほん'),
      ('先生', 'professor', 'せんせい'),
    ]);
    final round = await _pump(tester, db, deck, cards);

    // Tocar "Conferir" com a segunda leitura aceita: certo.
    await _type(tester, "kon'nichi");
    expect(_fieldText(tester), 'こんにち');
    await _tap(tester, _check);
    expect(round.currentAnswer!.correct, isTrue);
    expect(_shownColor(tester, 'type-typed'), speakGreen);
    await _tap(tester, _continue);

    // Enter com o n final sem dobrar: certo.
    await _type(tester, 'nihon');
    expect(_fieldText(tester), 'にほn');
    await _enter(tester);
    expect(round.currentAnswer!.correct, isTrue);
    expect(_shownColor(tester, 'type-typed'), speakGreen);
    await _tap(tester, _continue);

    // Enter com outra leitura: errado.
    await _type(tester, 'sensen');
    await _enter(tester);
    expect(round.currentAnswer!.correct, isFalse);
    expect(_shownColor(tester, 'type-typed'), speakRed);
  });

  testWidgets('DIG-09 resposta certa em verde com leituras', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards);

    await _type(tester, 'kyou');
    expect(_fieldText(tester), 'きょう');
    await _enter(tester);

    expect(_shown(tester, 'type-typed'), 'Você digitou: きょう');
    expect(_shownColor(tester, 'type-typed'), speakGreen);
    expect(_fieldBorder(tester), speakGreen);
    expect(_shown(tester, 'type-readings'), 'Leitura: きょう');
    expect(_shown(tester, 'type-meaning'), 'Significado: hoje');
    expect(find.text('Continuar'), findsOneWidget);
    expect(_check, findsNothing);
    expect(_dontKnow, findsNothing);
  });

  testWidgets('DIG-10 resposta errada em vermelho com o digitado', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final round = await _pump(tester, db, deck, cards);

    await _type(tester, 'kyo');
    expect(_fieldText(tester), 'きょ');
    await _tap(tester, _check);

    expect(round.currentAnswer!.correct, isFalse);
    expect(_shown(tester, 'type-typed'), 'Você digitou: きょ');
    expect(_shownColor(tester, 'type-typed'), speakRed);
    expect(_fieldBorder(tester), speakRed);
    expect(_shown(tester, 'type-readings'), 'Leitura: きょう');
    expect(_shown(tester, 'type-meaning'), 'Significado: hoje');
    expect(find.text('Continuar'), findsOneWidget);
  });

  testWidgets('DIG-11 não sei conta como erro', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final round = await _pump(tester, db, deck, cards);

    await _tap(tester, _dontKnow);

    expect(round.currentAnswer!.correct, isFalse);
    expect(find.byKey(const Key('type-typed')), findsNothing);
    expect(_shown(tester, 'type-readings'), 'Leitura: きょう');
    expect(_shown(tester, 'type-meaning'), 'Significado: hoje');
    expect(find.text('Continuar'), findsOneWidget);

    // Responder as outras certo: o resultado conta 2 de 3 e lista 今日.
    await _tap(tester, _continue);
    await _type(tester, 'nihonn');
    await _enter(tester);
    await _tap(tester, _continue);
    await _type(tester, 'sensei');
    await _enter(tester);
    await _tap(tester, _continue);
    expect(_shown(tester, 'type-score'), '2 de 3 acertos');
    expect(find.byKey(ValueKey('type-wrong-${cards[0].id}')), findsOneWidget);
  });

  testWidgets('DIG-13 continuar limpa o campo e avança', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards);

    await _type(tester, 'kyo');
    await _enter(tester);
    await _tap(tester, _continue);

    expect(_shown(tester, 'type-counter'), 'Palavra 2 de 3');
    expect(_shown(tester, 'type-front'), '日本');
    expect(_fieldText(tester), '');
    expect(find.byKey(const Key('type-readings')), findsNothing);
    expect(_checkEnabled(tester), isFalse);
    // O campo volta a aceitar texto.
    await _type(tester, 'ni');
    expect(_fieldText(tester), 'に');

    await _tap(tester, _dontKnow);
    await _tap(tester, _continue);
    expect(_shown(tester, 'type-counter'), 'Palavra 3 de 3');
    await _tap(tester, _dontKnow);

    // Depois da última, o resultado.
    await _tap(tester, _continue);
    expect(find.byKey(const Key('type-counter')), findsNothing);
    expect(_shown(tester, 'type-score'), '0 de 3 acertos');
  });

  testWidgets('T07 katakana digitado confere com a leitura em hiragana', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final round = await _pump(tester, db, deck, cards);

    await tester.enterText(_field, 'キョウ');
    await tester.pump();
    expect(_fieldText(tester), 'キョウ');
    await _enter(tester);
    expect(round.currentAnswer!.correct, isTrue);
    expect(_shownColor(tester, 'type-typed'), speakGreen);
  });
  testWidgets('DIG-16 acerto na data grava Bom', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, due: {cards[0].id});

    await _type(tester, 'kyou');
    await _enter(tester);

    expect(await _reviews(db), [(cards[0].id, Grade.good, false)]);
  });

  testWidgets('DIG-17 erro na data grava De novo', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, due: {cards[0].id, cards[1].id});

    // Errar pelo Conferir.
    await _type(tester, 'kyo');
    await _tap(tester, _check);
    expect(await _reviews(db), [(cards[0].id, Grade.again, false)]);

    // "Não sei".
    await _tap(tester, _continue);
    await _tap(tester, _dontKnow);
    expect(await _reviews(db), [(cards[0].id, Grade.again, false), (cards[1].id, Grade.again, false)]);
  });

  testWidgets('DIG-18 fora da data só grava o dia', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final days = StudyDays(db, now: () => DateTime(2026, 11, 24, 10));
    await _pump(tester, db, deck, cards, studyDays: days);
    expect(await _days(db), isEmpty);

    await _type(tester, 'kyou');
    await _enter(tester);
    expect(await _reviews(db), isEmpty);
    expect(await _days(db), [DateTime(2026, 11, 24)]);

    await _tap(tester, _continue);
    await _tap(tester, _dontKnow);
    expect(await _reviews(db), isEmpty);
    expect(await _days(db), [DateTime(2026, 11, 24)]);
  });

  testWidgets('DIG-14 resultado com acertos e erradas', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db, [
      ('今日', 'hoje', 'きょう'),
      ('日本', 'Japão', 'にほん、にっぽん'),
      ('先生', 'professor', 'せんせい'),
    ]);
    await _pump(tester, db, deck, cards);

    await _type(tester, 'kyou');
    await _enter(tester);
    await _tap(tester, _continue);
    await _type(tester, 'niho');
    await _enter(tester);
    await _tap(tester, _continue);
    await _tap(tester, _dontKnow);
    await _tap(tester, _continue);

    expect(_shown(tester, 'type-score'), '1 de 3 acertos');
    expect(find.text('Palavras erradas'), findsOneWidget);
    final wrong = find.byWidgetPredicate((w) => w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('type-wrong-'));
    expect(wrong, findsNWidgets(2));
    final nihon = find.byKey(ValueKey('type-wrong-${cards[1].id}'));
    expect(find.descendant(of: nihon, matching: find.text('日本')), findsOneWidget);
    expect(find.descendant(of: nihon, matching: find.text('にほん、にっぽん')), findsOneWidget);
    final sensei = find.byKey(ValueKey('type-wrong-${cards[2].id}'));
    expect(find.descendant(of: sensei, matching: find.text('先生')), findsOneWidget);
    expect(find.descendant(of: sensei, matching: find.text('せんせい')), findsOneWidget);
    expect(find.byKey(ValueKey('type-wrong-${cards[0].id}')), findsNothing);
  });

  testWidgets('DIG-15 sair no meio mantém as respostas', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, due: {for (final c in cards) c.id}, pushed: true);

    await _type(tester, 'kyou');
    await _enter(tester);
    await _tap(tester, _continue);
    await _tap(tester, _dontKnow);
    await _tap(tester, _continue);
    expect(_shown(tester, 'type-counter'), 'Palavra 3 de 3');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(TypingPage), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('abrir'), findsOneWidget);
    expect(await _reviews(db), [(cards[0].id, Grade.good, false), (cards[1].id, Grade.again, false)]);
  });

  testWidgets('DIG-26 várias leituras aceita qualquer uma', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db, [('日', 'dia, sol', null), ('日', 'dia, sol', null)]);
    final round = await _pump(tester, db, deck, cards, kanji: {'日': _nichi});

    // Uma leitura kun do meio da lista vale e a correção mostra todas.
    await _type(tester, 'hi');
    await _enter(tester);
    expect(round.currentAnswer!.correct, isTrue);
    expect(_shown(tester, 'type-readings'), 'Leitura: にち、じつ、ひ、び、か');

    // Uma leitura on também vale.
    await _tap(tester, _continue);
    await _type(tester, 'jitsu');
    await _enter(tester);
    expect(round.currentAnswer!.correct, isTrue);
    expect(_shown(tester, 'type-readings'), 'Leitura: にち、じつ、ひ、び、か');
  });
}
