import 'dart:math';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/speech/listening_round.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/listening_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';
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

/// Dez palavras (frente, verso, leitura), sempre nesta ordem.
const _words = [
  ('先生', 'professor', 'せんせい'),
  ('水', 'água', 'みず'),
  ('火', 'fogo', 'ひ'),
  ('木', 'árvore', 'き'),
  ('山', 'montanha', 'やま'),
  ('川', 'rio', 'かわ'),
  ('猫', 'gato', 'ねこ'),
  ('犬', 'cachorro', 'いぬ'),
  ('本', 'livro', 'ほん'),
  ('車', 'carro', 'くるま'),
];

const _title = 'A voz em japonês não está instalada neste aparelho.';
const _android = 'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
    '⚙ do mecanismo > Instalar dados de voz > Japonês';

final _again = find.byKey(const Key('listen-again'));
final _slower = find.byKey(const Key('listen-slower'));

/// Deck `ja` com as [words] na ordem dada.
Future<(Deck, List<Card>)> _deck(AppDatabase db, [List<(String, String, String?)> words = _words]) async {
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  final cards = <Card>[];
  for (final (front, back, reading) in words) {
    cards.add(await CardService(db).add(deck.id, front, back, reading));
  }
  return (deck, cards);
}

/// Abre a rodada dos [cards] na ordem dada; [due] são os ids na data.
Future<ListeningRound> _pump(
  WidgetTester tester,
  AppDatabase db,
  Deck deck,
  List<Card> cards, {
  required FakeSpeaker speaker,
  Set<int> due = const {},
  bool firstSpoken = true,
  bool pushed = false,
  StudyDays? studyDays,
}) async {
  final round = ListeningRound.start(cards, due, random: _KeepOrder());
  final page = ListeningPage(
    deck: deck,
    round: round,
    reviews: ReviewService(db),
    studyDays: studyDays ?? StudyDays(db),
    firstSpoken: firstSpoken,
    platform: TargetPlatform.android,
  );
  await tester.pumpWidget(SpeechScope(
    speaker: speaker,
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Com [pushed], a rodada abre por cima de outra tela e dá para voltar.
      home: pushed
          ? Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
                  child: const Text('abrir'),
                ),
              ),
            )
          : page,
    ),
  ));
  await tester.pumpAndSettle();
  if (pushed) {
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }
  return round;
}

/// O botão da opção [option].
Finder _option(String option) => find.widgetWithText(OutlinedButton, option);

/// A cor do texto do botão da opção [option]; `null` sem marca.
Color? _color(WidgetTester tester, String option) =>
    tester.widget<OutlinedButton>(_option(option)).style?.foregroundColor?.resolve({});

/// A cor da borda do botão da opção [option]; `null` sem marca.
Color? _border(WidgetTester tester, String option) =>
    tester.widget<OutlinedButton>(_option(option)).style?.side?.resolve({})?.color;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _continue = find.byKey(const Key('listen-continue'));

String _shown(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

/// As revisões gravadas: (cartão, nota, treino).
Future<List<(int, Grade, bool)>> _reviews(AppDatabase db) async => [
      for (final r in await db.select(db.reviews).get()) (r.cardId, r.grade, r.isPractice),
    ];

void main() {
  testWidgets('SEQ-03 ouvir fora da data grava o dia sem revisão', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final days = StudyDays(db, now: () => DateTime(2026, 11, 23, 10));
    // Nenhum cartão na data: todos são treino.
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker(), studyDays: days);
    expect(await days.days(), isEmpty);

    await _tap(tester, _option('professor'));

    expect(await days.days(), {DateTime(2026, 11, 23)});
    expect(await _reviews(db), isEmpty);
  });

  testWidgets('T09 resposta errada e na data também grava o dia', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final days = StudyDays(db, now: () => DateTime(2026, 11, 23, 10));
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker(), due: {cards[0].id}, studyDays: days);

    await _tap(tester, _option('água'));

    // A revisão usa o relógio real; o dia gravado pela rodada fica em `study_days`.
    expect([for (final row in await db.select(db.studyDays).get()) row.day], [DateTime(2026, 11, 23)]);
    expect(await _reviews(db), [(cards[0].id, Grade.again, false)]);
  });

  testWidgets('OUVIR-03 fala a palavra uma vez sem mostrar a escrita', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker();

    // A 1ª palavra ainda não falada: a página fala uma vez ao entrar.
    await _pump(tester, db, deck, cards, speaker: speaker, firstSpoken: false);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('せんせい', false)]);
    expect(find.text('先生'), findsNothing);
    expect(find.text('せんせい'), findsNothing);

    // Ao entrar na 2ª palavra, uma fala dela, ainda sem a escrita.
    await _tap(tester, _option('professor'));
    await _tap(tester, _continue);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('せんせい', false), ('みず', false)]);
    expect(find.text('水'), findsNothing);
    expect(find.text('みず'), findsNothing);
  });

  testWidgets('OUVIR-03 regra: a 1ª palavra já falada pelo lançador não repete', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker();

    await _pump(tester, db, deck, cards, speaker: speaker);
    expect(speaker.calls, isEmpty);
    expect(find.text('先生'), findsNothing);
  });

  testWidgets('OUVIR-04 mostra Palavra N de T', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker());

    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    expect(find.text('Palavra 2 de 10'), findsNothing);

    await _tap(tester, _option('professor'));
    await _tap(tester, _continue);
    expect(find.text('Palavra 2 de 10'), findsOneWidget);
    expect(find.text('Palavra 1 de 10'), findsNothing);
  });

  testWidgets('OUVIR-05 Ouvir de novo sem limite', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker();
    await _pump(tester, db, deck, cards, speaker: speaker);

    expect(find.descendant(of: _again, matching: find.text('Ouvir de novo')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(_again);
      await tester.pumpAndSettle();
    }

    expect(speaker.calls.map((c) => (c.text, c.slow)),
        [('せんせい', false), ('せんせい', false), ('せんせい', false)]);
    expect(find.text('先生'), findsNothing);
  });

  testWidgets('OUVIR-06 Ouvir devagar fala lento', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker();
    await _pump(tester, db, deck, cards, speaker: speaker);

    expect(find.descendant(of: _slower, matching: find.text('Ouvir devagar')), findsOneWidget);
    await tester.tap(_slower);
    await tester.pumpAndSettle();

    expect(speaker.calls.map((c) => (c.text, c.slow)), [('せんせい', true)]);
  });

  testWidgets('OUVIR-05 voz falha no meio mostra o aviso e a rodada segue', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker()..result = SpeakResult.failed;
    await _pump(tester, db, deck, cards, speaker: speaker);

    await tester.tap(_again);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
        findsOneWidget);
    expect(find.text(_android), findsOneWidget);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Palavra 1 de 10'), findsOneWidget);

    speaker.result = SpeakResult.spoken;
    await tester.tap(_slower);
    await tester.pumpAndSettle();
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('せんせい', false), ('せんせい', true)]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('OUVIR-07 regra: as opções aparecem como botões', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker());

    for (final option in ['professor', 'água', 'fogo', 'árvore']) {
      expect(find.widgetWithText(OutlinedButton, option), findsOneWidget);
    }
    expect(find.byType(OutlinedButton), findsNWidgets(4));
  });

  testWidgets('OUVIR-08 certa em verde e revela a palavra', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker());
    expect(find.byKey(const Key('listen-front')), findsNothing);
    expect(_color(tester, 'professor'), isNull);

    await _tap(tester, _option('professor'));

    expect(_color(tester, 'professor'), speakGreen);
    expect(_border(tester, 'professor'), speakGreen);
    for (final other in ['água', 'fogo', 'árvore']) {
      expect(_color(tester, other), isNull);
    }
    expect(_shown(tester, 'listen-front'), '先生');
    expect(_shown(tester, 'listen-reading'), 'せんせい');
    expect(_shown(tester, 'listen-back'), 'professor');
  });

  testWidgets('OUVIR-09 errada em vermelho e certa em verde', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker());

    await _tap(tester, _option('fogo'));

    expect(_color(tester, 'fogo'), speakRed);
    expect(_border(tester, 'fogo'), speakRed);
    expect(_color(tester, 'professor'), speakGreen);
    expect(_color(tester, 'água'), isNull);
    expect(_color(tester, 'árvore'), isNull);
    expect(_shown(tester, 'listen-front'), '先生');
    expect(_shown(tester, 'listen-reading'), 'せんせい');
    expect(_shown(tester, 'listen-back'), 'professor');
  });

  testWidgets('OUVIR-10 ignora outro toque depois de responder', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker(), due: {cards[0].id});

    await _tap(tester, _option('fogo'));
    await _tap(tester, _option('professor'));
    await _tap(tester, _option('água'));

    expect(_color(tester, 'fogo'), speakRed);
    expect(_color(tester, 'professor'), speakGreen);
    expect(_color(tester, 'água'), isNull);
    expect(await _reviews(db), [(cards[0].id, Grade.again, false)]);
  });

  testWidgets('OUVIR-11 Continuar vai para a próxima', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker());
    expect(_continue, findsNothing);

    await _tap(tester, _option('professor'));
    expect(find.descendant(of: _continue, matching: find.text('Continuar')), findsOneWidget);
    await _tap(tester, _continue);

    expect(find.text('Palavra 2 de 10'), findsOneWidget);
    expect(find.byKey(const Key('listen-front')), findsNothing);
    expect(_continue, findsNothing);
    // As opções da 2ª palavra, sem marca.
    for (final option in ['água', 'professor', 'fogo', 'árvore']) {
      expect(_option(option), findsOneWidget);
      expect(_color(tester, option), isNull);
    }
  });

  testWidgets('OUVIR-13 acerto na data grava Bom', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker(), due: {cards[0].id});

    await _tap(tester, _option('professor'));

    expect(await _reviews(db), [(cards[0].id, Grade.good, false)]);
  });

  testWidgets('OUVIR-14 erro na data grava De novo', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    await _pump(tester, db, deck, cards, speaker: FakeSpeaker(), due: {cards[0].id});

    await _tap(tester, _option('água'));

    expect(await _reviews(db), [(cards[0].id, Grade.again, false)]);
  });

  testWidgets('OUVIR-15 fora da data não grava revisão', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    // Só o 2º cartão está na data: ele vem primeiro; o 1º e o 3º são treino.
    final round =
        await _pump(tester, db, deck, cards, speaker: FakeSpeaker(), due: {cards[1].id});
    expect(round.cards.first.id, cards[1].id);

    await _tap(tester, _option('água'));
    await _tap(tester, _continue);
    // Fora da data, um certo e um errado.
    await _tap(tester, _option('professor'));
    await _tap(tester, _continue);
    await _tap(tester, _option('água'));

    expect(await _reviews(db), [(cards[1].id, Grade.good, false)]);
  });

  testWidgets('OUVIR-16 sair mantém só as respondidas', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker();
    await _pump(tester, db, deck, cards,
        speaker: speaker, due: {for (final c in cards) c.id}, pushed: true);

    await _tap(tester, _option('professor'));
    await _tap(tester, _continue);
    await _tap(tester, _option('fogo'));
    await _tap(tester, _continue);
    expect(find.text('Palavra 3 de 10'), findsOneWidget);
    expect(speaker.owner, isNotNull);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(ListeningPage), findsNothing);
    expect(await _reviews(db), [
      (cards[0].id, Grade.good, false),
      (cards[1].id, Grade.again, false),
    ]);
    // Sair para a fala da rodada.
    expect(speaker.owner, isNull);
  });

  testWidgets('OUVIR-12 resultado com acertos e erradas', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db, _words.take(3).toList());
    final speaker = FakeSpeaker();
    await _pump(tester, db, deck, cards, speaker: speaker);
    expect(find.text('Palavra 1 de 3'), findsOneWidget);

    await _tap(tester, _option('professor'));
    await _tap(tester, _continue);
    await _tap(tester, _option('professor')); // errada: a certa é "água"
    await _tap(tester, _continue);
    await _tap(tester, _option('fogo'));
    await _tap(tester, _continue);

    expect(find.text('2 de 3 acertos'), findsOneWidget);
    expect(find.text('Palavras erradas'), findsOneWidget);
    final wrong = find.byKey(ValueKey('listen-wrong-${cards[1].id}'));
    expect(find.descendant(of: wrong, matching: find.text('水')), findsOneWidget);
    expect(find.descendant(of: wrong, matching: find.text('água')), findsOneWidget);
    expect(find.byType(ListTile), findsOneWidget);
    expect(find.text('先生'), findsNothing);
    expect(find.text('火'), findsNothing);
    // O fim não fala nada além das palavras 2 e 3.
    expect(speaker.calls.map((c) => c.text), ['みず', 'ひ']);
  });
}
