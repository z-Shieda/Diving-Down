import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/deck_actions.dart';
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

const _title = 'A voz em japonês não está instalada neste aparelho.';
const _android = 'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > '
    '⚙ do mecanismo > Instalar dados de voz > Japonês';

/// Deck `ja` com os cartões (frente, verso, leitura, revisado), na ordem dada.
Future<Deck> _deck(AppDatabase db, List<(String, String, String?, bool)> cards) async {
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  for (final (front, back, reading, reviewed) in cards) {
    final card = await CardService(db).add(deck.id, front, back, reading);
    if (reviewed) await ReviewService(db).record(card.id, Grade.good);
  }
  return deck;
}

/// Uma tela com o botão "Rodada de ouvir" que chama [startListening] no [deck].
Future<void> _pumpButton(WidgetTester tester, AppDatabase db, Deck deck, FakeSpeaker speaker) async {
  await tester.pumpWidget(SpeechScope(
    speaker: speaker,
    child: MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => startListening(context, deck,
                db: db, random: _KeepOrder(), platform: TargetPlatform.android),
            child: const Text('Rodada de ouvir'),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Rodada de ouvir'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(resetPrefs);

  testWidgets('EDGE-01 deck sem palavras para ouvir', (tester) async {
    final db = openDb();
    // Com japonês mas nunca revisado; revisado mas só com romaji.
    final deck = await _deck(db, [
      ('先生', 'professor', 'せんせい', false),
      ('sensei', 'mestre', null, true),
    ]);
    final speaker = FakeSpeaker();
    await _pumpButton(tester, db, deck, speaker);

    expect(find.text('Este deck não tem palavras para ouvir.'), findsOneWidget);
    expect(find.byType(ListeningPage), findsNothing);
    expect(speaker.calls, isEmpty);
  });

  testWidgets('EDGE-03 deck com um só significado', (tester) async {
    final db = openDb();
    final deck = await _deck(db, [
      ('先生', 'professor', 'せんせい', true),
      ('教師', 'professor', 'きょうし', true),
      ('水', 'água', 'みず', false),
    ]);
    final speaker = FakeSpeaker();
    await _pumpButton(tester, db, deck, speaker);

    expect(find.text('Este deck precisa de pelo menos 2 significados diferentes.'), findsOneWidget);
    expect(find.byType(ListeningPage), findsNothing);
    expect(speaker.calls, isEmpty);
  });

  testWidgets('EDGE-04 sem voz japonesa não abre', (tester) async {
    final db = openDb();
    final deck = await _deck(db, [
      ('先生', 'professor', 'せんせい', true),
      ('水', 'água', 'みず', true),
    ]);
    final speaker = FakeSpeaker()..result = SpeakResult.noJapaneseVoice;
    await _pumpButton(tester, db, deck, speaker);

    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
        findsOneWidget);
    expect(find.text(_android), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(ListeningPage), findsNothing);
    expect(find.text('Rodada de ouvir'), findsOneWidget);
  });

  testWidgets('OUVIR-01 lançador abre a rodada com a 1ª palavra falada uma vez', (tester) async {
    final db = openDb();
    final deck = await _deck(db, [
      ('先生', 'professor', 'せんせい', true),
      ('水', 'água', 'みず', true),
      ('火', 'fogo', 'ひ', true),
      ('木', 'árvore', 'き', true),
      ('山', 'montanha', 'やま', false),
    ]);
    final speaker = FakeSpeaker();
    await _pumpButton(tester, db, deck, speaker);

    expect(find.byType(ListeningPage), findsOneWidget);
    expect(find.text('Palavra 1 de 4'), findsOneWidget);
    expect(speaker.calls.map((c) => (c.text, c.slow)), [('せんせい', false)]);
    expect(find.text('先生'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('EDGE-04 falha da voz na 1ª palavra mostra o aviso', (tester) async {
    final db = openDb();
    final deck = await _deck(db, [
      ('先生', 'professor', 'せんせい', true),
      ('水', 'água', 'みず', true),
    ]);
    final speaker = FakeSpeaker();
    await _pumpButton(tester, db, deck, speaker);
    expect(find.byType(ListeningPage), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    // A 1ª palavra começou (`spoken`) e o mecanismo informa erro depois.
    speaker.reportFailure();
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AlertDialog), matching: find.text(_title)),
        findsOneWidget);
    expect(find.text(_android), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // A rodada segue: dá para responder a palavra.
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Palavra 1 de 2'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(ListeningPage), matching: find.text('professor')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('listen-continue')), findsOneWidget);
    expect(find.text('先生'), findsOneWidget);
  });
}
