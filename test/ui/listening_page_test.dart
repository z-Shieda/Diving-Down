import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/speech/listening_round.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/listening_page.dart';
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
}) async {
  final round = ListeningRound.start(cards, due, random: _KeepOrder());
  await tester.pumpWidget(SpeechScope(
    speaker: speaker,
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ListeningPage(
        deck: deck,
        round: round,
        reviews: ReviewService(db),
        firstSpoken: firstSpoken,
        platform: TargetPlatform.android,
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return round;
}

void main() {
  testWidgets('OUVIR-03 fala a palavra uma vez sem mostrar a escrita', (tester) async {
    final db = openDb();
    final (deck, cards) = await _deck(db);
    final speaker = FakeSpeaker();

    // A 1ª palavra ainda não falada: a página fala uma vez ao entrar.
    await _pump(tester, db, deck, cards, speaker: speaker, firstSpoken: false);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('せんせい', false)]);
    expect(find.text('先生'), findsNothing);
    expect(find.text('せんせい'), findsNothing);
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
}
