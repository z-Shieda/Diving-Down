import 'dart:async';
import 'dart:math';

import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/speech/hearer.dart';
import 'package:diving_down/domain/speech/speaking_round.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/hearer_scope.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_hearer.dart';
import '../support/fake_speaker.dart';
import 'app_harness.dart';

/// `shuffle` com este [Random] mantém a ordem: cada troca é da posição com ela mesma.
class KeepOrder implements Random {
  @override
  int nextInt(int max) => max - 1;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

/// Deck `ja` com os cartões (frente, verso, leitura), na ordem dada.
Future<(Deck, List<Card>)> japaneseDeck(
  AppDatabase db,
  List<(String, String, String?)> cards,
) async {
  final deck = await DeckService(db).create('Japonês N5', DeckLanguage.ja);
  final added = <Card>[];
  for (final (front, back, reading) in cards) {
    added.add(await CardService(db).add(deck.id, front, back, reading));
  }
  return (deck, added);
}

/// 先生 e mais nove palavras, sempre nesta ordem.
const tenWords = [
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

/// Abre a rodada dos [cards] na ordem dada, com o [hearer].
Future<void> pumpSpeaking(
  WidgetTester tester,
  Deck deck,
  List<Card> cards,
  FakeHearer hearer, {
  bool showKana = true,
  FakeSpeaker? speaker,
}) async {
  SharedPreferences.setMockInitialValues({'reading_show_kana': showKana});
  final reading = ReadingSettings(await SharedPreferences.getInstance());
  await tester.pumpWidget(SpeechScope(
    speaker: speaker ?? FakeSpeaker(),
    child: HearerScope(
      hearer: hearer,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SpeakingPage(
          deck: deck,
          round: SpeakingRound.start(cards, random: KeepOrder()),
          reading: reading,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

final mic = find.byKey(const Key('speak-mic'));

void main() {
  testWidgets('FALA-06 palavra mostra frente leitura e contador sem o verso', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);

    await pumpSpeaking(tester, deck, cards, FakeHearer());
    expect(find.text('先生'), findsOneWidget);
    expect(find.text('せんせい'), findsOneWidget);
    expect(find.text('sensei'), findsOneWidget);
    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    expect(find.text('professor'), findsNothing);

    // Com "Mostrar kana" desligado, a leitura fica escondida até o toque.
    await pumpSpeaking(tester, deck, cards, FakeHearer(), showKana: false);
    expect(find.text('先生'), findsOneWidget);
    expect(find.text('せんせい'), findsNothing);
    expect(find.text('sensei'), findsNothing);
    expect(find.text('Toque para ver a leitura'), findsOneWidget);
    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    expect(find.text('professor'), findsNothing);

    await tester.tap(find.text('Toque para ver a leitura'));
    await tester.pumpAndSettle();
    expect(find.text('せんせい'), findsOneWidget);
    expect(find.text('professor'), findsNothing);
  });

  testWidgets('FALA-07 microfone mostra Ouvindo até o fim', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    final hearer = FakeHearer();
    final pending = Completer<HearResult>();
    hearer.pending = pending;
    await pumpSpeaking(tester, deck, cards, hearer);
    expect(find.text('Ouvindo…'), findsNothing);

    await tester.tap(mic);
    await tester.pump();
    expect(hearer.hears, 1);
    expect(find.text('Ouvindo…'), findsOneWidget);

    pending.complete(const Heard(['せんせい']));
    await tester.pumpAndSettle();
    expect(find.text('Ouvindo…'), findsNothing);
  });

  testWidgets('FALA-08 tentativa mostra porcentagem texto ouvido e botões de ouvir', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    await pumpSpeaking(tester, deck, cards, FakeHearer([const Heard(['せんせい'])]));
    expect(find.byKey(const Key('listen-normal')), findsNothing);

    await tester.tap(mic);
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Ouvido:'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('speak-heard'))).data, 'せんせい');
    expect(find.byKey(const Key('listen-normal')), findsOneWidget);
    expect(find.byKey(const Key('listen-slow')), findsOneWidget);
  });

  testWidgets('FALA-11 cor da porcentagem por faixa', (tester) async {
    expect(speakGreen, const Color(0xFF388E3C));
    expect(speakAmber, const Color(0xFFB26A00));
    expect(speakRed, const Color(0xFFE53935));
    expect([for (final p in [100, 80, 79, 50, 49, 0]) speakPercentColor(p)],
        [speakGreen, speakGreen, speakAmber, speakAmber, speakRed, speakRed]);

    // Na tela: せんせい dá 100 (verde); ねこ dá 0 (vermelho).
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    await pumpSpeaking(tester, deck, cards,
        FakeHearer([const Heard(['せんせい']), const Heard(['ねこ'])]));
    Color? shown() => tester.widget<Text>(find.byKey(const Key('speak-percent'))).style?.color;

    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(shown(), speakGreen);

    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(find.text('0%'), findsOneWidget);
    expect(shown(), speakRed);
  });

  testWidgets('FALA-13 microfone desativado depois da terceira tentativa', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    final hearer = FakeHearer([const Heard(['ねこ'])]);
    await pumpSpeaking(tester, deck, cards, hearer);
    bool micEnabled() => tester.widget<IconButton>(mic).onPressed != null;

    for (var i = 0; i < 2; i++) {
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(micEnabled(), isTrue, reason: 'tentativa ${i + 1}');
    }
    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(micEnabled(), isFalse);

    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(hearer.hears, 3);
  });

  testWidgets('FALA-14 tela mostra a melhor porcentagem da palavra', (tester) async {
    // Alvo de 10 kana: 4, 9 e 6 iguais dão 40, 90 e 60.
    final (deck, cards) = await japaneseDeck(openDb(), [('あいうえおかきくけこ', 'dez kana', null)]);
    await pumpSpeaking(tester, deck, cards, FakeHearer([
      const Heard(['あいうえさしすせそた']),
      const Heard(['あいうえおかきくけさ']),
      const Heard(['あいうえおかさしすせ']),
    ]));

    final expected = [('40%', 'Melhor: 40%'), ('90%', 'Melhor: 90%'), ('60%', 'Melhor: 90%')];
    for (final (attempt, best) in expected) {
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(find.text(attempt), findsOneWidget);
      expect(find.text(best), findsOneWidget);
    }
  });
}
