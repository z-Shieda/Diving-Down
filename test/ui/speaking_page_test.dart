import 'dart:async';
import 'dart:math';

import 'package:diving_down/data/database.dart' hide StudyDays;
import 'package:diving_down/domain/card_service.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/review_service.dart';
import 'package:diving_down/domain/speech/hearer.dart';
import 'package:diving_down/domain/speech/speaking_round.dart';
import 'package:diving_down/domain/stats/study_days.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/ui/hearer_scope.dart';
import 'package:diving_down/ui/settings_page.dart';
import 'package:diving_down/ui/speaking_page.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart' hide Card;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_hearer.dart';
import '../support/fake_speaker.dart';
import 'app_harness.dart';
import 'listening_decks_test.dart' show openRound;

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
  TargetPlatform platform = TargetPlatform.android,
  StudyDays? studyDays,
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
          studyDays: studyDays ?? StudyDays(openDb()),
          platform: platform,
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

final mic = find.byKey(const Key('speak-mic'));

/// Toca em "Próxima", rolando até ela.
Future<void> tapNext(WidgetTester tester) async {
  final next = find.widgetWithText(FilledButton, 'Próxima');
  await tester.ensureVisible(next);
  await tester.pumpAndSettle();
  await tester.tap(next);
  await tester.pumpAndSettle();
}

/// Texto do resultado da palavra [front] na tela final.
String? resultOf(WidgetTester tester, String front) => tester
    .widget<Text>(find.descendant(
      of: find.widgetWithText(ListTile, front),
      matching: find.byWidgetPredicate((w) => w is Text && w.data != front),
    ))
    .data;

void main() {
  // Sem `studyDays`, `pumpSpeaking` abre um banco à parte do deck.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('SEQ-02 fala grava só o dia', (tester) async {
    final db = openDb();
    final (deck, cards) = await japaneseDeck(db, tenWords);
    final days = StudyDays(db, now: () => DateTime(2026, 11, 23, 10));
    await pumpSpeaking(tester, deck, cards, FakeHearer([const Heard(['せんせい'])]), studyDays: days);
    expect(await days.days(), isEmpty);

    await tester.tap(mic);
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(await days.days(), {DateTime(2026, 11, 23)});
    // A % não vai para o banco: nenhuma revisão, e o dia é a única coisa gravada.
    expect(await db.select(db.reviews).get(), isEmpty);
    expect([for (final row in await db.select(db.studyDays).get()) row.day], [DateTime(2026, 11, 23)]);
  });

  testWidgets('T08 falha de reconhecimento não grava o dia', (tester) async {
    final db = openDb();
    final (deck, cards) = await japaneseDeck(db, tenWords);
    final days = StudyDays(db, now: () => DateTime(2026, 11, 23, 10));
    await pumpSpeaking(tester, deck, cards,
        FakeHearer([const HearFailure(HearFailureKind.noSpeech), const Heard([])]), studyDays: days);

    for (var i = 0; i < 2; i++) {
      await tester.tap(mic);
      await tester.pumpAndSettle();
    }

    expect(await days.days(), isEmpty);
  });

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

  testWidgets('FALA-19 nada escuta sem toque', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    final hearer = FakeHearer([const Heard(['みず'])]);
    await pumpSpeaking(tester, deck, cards, hearer, showKana: false);

    // Abrir a rodada, esperar, revelar a leitura e passar de palavra não escuta.
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(find.text('Toque para ver a leitura'));
    await tester.pumpAndSettle();
    await tapNext(tester);
    expect(find.text('Palavra 2 de 10'), findsOneWidget);
    expect(hearer.hears, 0);
    expect(find.text('Ouvindo…'), findsNothing);
    expect(find.textContaining('%'), findsNothing);

    // Só o toque no microfone escuta, uma vez.
    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(hearer.hears, 1);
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

  testWidgets('FALA-20 tela mostra não ouvi nada e não gasta tentativa', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    const silence = HearFailure(HearFailureKind.noSpeech);
    await pumpSpeaking(tester, deck, cards,
        FakeHearer([silence, silence, silence, const Heard(['せんせい'])]));

    for (var i = 0; i < 3; i++) {
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(find.text('Não ouvi nada. Tente de novo.'), findsOneWidget);
      expect(find.byKey(const Key('speak-percent')), findsNothing);
    }
    // Três silêncios não gastaram nenhuma das 3 tentativas.
    expect(tester.widget<IconButton>(mic).onPressed, isNotNull);
    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Não ouvi nada. Tente de novo.'), findsNothing);
    expect(tester.widget<IconButton>(mic).onPressed, isNotNull);
  });

  testWidgets('FALA-21 tela mostra o aviso do microfone', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    const denied = HearFailure(HearFailureKind.permissionDenied);
    for (final (platform, steps) in [
      (TargetPlatform.android, 'Configurações > Apps > Diving Down > Permissões > Microfone'),
      (TargetPlatform.windows, 'Configurações > Privacidade e segurança > Microfone'),
    ]) {
      await pumpSpeaking(tester, deck, cards, FakeHearer([denied]), platform: platform);
      await tester.tap(mic);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget, reason: '$platform');
      expect(find.text('O app precisa do microfone para ouvir você.'), findsOneWidget);
      expect(find.text(steps), findsOneWidget, reason: '$platform');

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SpeakingPage), findsOneWidget);
      expect(find.text('Palavra 1 de 10'), findsOneWidget);
      expect(tester.widget<IconButton>(mic).onPressed, isNotNull);
    }
  });

  testWidgets('FALA-22 tela mostra reconhecimento indisponível', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    const unavailable = HearFailure(HearFailureKind.unavailable);
    for (final (platform, steps) in [
      (
        TargetPlatform.android,
        'Configurações > Sistema > Idiomas e entrada > Reconhecimento de fala no dispositivo > Japonês',
      ),
      (
        TargetPlatform.windows,
        'Configurações > Hora e idioma > Idioma e região > Japonês > Opções de idioma > '
            'Reconhecimento de fala',
      ),
    ]) {
      await pumpSpeaking(tester, deck, cards, FakeHearer([unavailable]), platform: platform);
      await tester.tap(mic);
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget, reason: '$platform');
      expect(find.text('O reconhecimento de fala em japonês não está disponível neste aparelho.'),
          findsOneWidget);
      expect(find.text(steps), findsOneWidget, reason: '$platform');

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(SpeakingPage), findsOneWidget);
    }
  });

  testWidgets('LNX-20 Linux avisa que a fala não funciona', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    await pumpSpeaking(tester, deck, cards, FakeHearer([const HearFailure(HearFailureKind.unavailable)]),
        platform: TargetPlatform.linux);
    await tester.tap(mic);
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(
        find.descendant(
            of: dialog,
            matching: find.text('O reconhecimento de fala em japonês não está disponível neste aparelho.')),
        findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.text('O reconhecimento de fala ainda não funciona no Linux.')),
        findsOneWidget);
  });

  testWidgets('LNX-21 rodada segue na mesma palavra depois do aviso', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    await pumpSpeaking(tester, deck, cards, FakeHearer([const HearFailure(HearFailureKind.unavailable)]),
        platform: TargetPlatform.linux);
    await tester.tap(mic);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SpeakingPage), findsOneWidget);
    expect(find.text('Palavra 1 de 10'), findsOneWidget);
    expect(find.text('先生'), findsOneWidget);
    expect(tester.widget<IconButton>(mic).onPressed, isNotNull);
  });

  testWidgets('LNX-22 aviso do Linux não marca o dia', (tester) async {
    final db = openDb();
    final (deck, cards) = await japaneseDeck(db, tenWords);
    final days = StudyDays(db, now: () => DateTime(2026, 11, 23, 10));
    await pumpSpeaking(tester, deck, cards, FakeHearer([const HearFailure(HearFailureKind.unavailable)]),
        platform: TargetPlatform.linux, studyDays: days);
    await tester.tap(mic);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(await days.days(), isEmpty);
    expect(await db.select(db.studyDays).get(), isEmpty);
  });

  testWidgets('FALA-23 tela avisa o reconhecimento online', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    const online = 'Usando o reconhecimento online: precisa de internet.';

    await pumpSpeaking(tester, deck, cards, FakeHearer()..onlineOnly = true);
    expect(find.text(online), findsOneWidget);

    await pumpSpeaking(tester, deck, cards, FakeHearer());
    expect(find.text(online), findsNothing);
  });

  testWidgets('FALA-24 tela mostra sem internet e não gasta tentativa', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    const offline = HearFailure(HearFailureKind.noInternet);
    await pumpSpeaking(tester, deck, cards, FakeHearer([offline]));

    for (var i = 0; i < 3; i++) {
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(
        find.text('Sem internet. O reconhecimento de japonês deste aparelho precisa de conexão.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('speak-percent')), findsNothing);
    }
    expect(tester.widget<IconButton>(mic).onPressed, isNotNull);
  });

  testWidgets('FALA-25 sair da rodada para de ouvir', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    final hearer = FakeHearer()..pending = Completer<HearResult>();
    SharedPreferences.setMockInitialValues({});
    final reading = ReadingSettings(await SharedPreferences.getInstance());
    await tester.pumpWidget(SpeechScope(
      speaker: FakeSpeaker(),
      child: HearerScope(
        hearer: hearer,
        child: MaterialApp(
          locale: const Locale('pt'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => SpeakingPage(
                  deck: deck,
                  round: SpeakingRound.start(cards, random: KeepOrder()),
                  reading: reading,
                  studyDays: StudyDays(openDb()),
                ),
              )),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();

    await tester.tap(mic);
    await tester.pump();
    expect(find.text('Ouvindo…'), findsOneWidget);
    expect(hearer.stops, 0);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SpeakingPage), findsNothing);
    expect(hearer.stops, 1);
  });

  testWidgets('FALA-15 próxima mostra a palavra seguinte', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), tenWords);
    await pumpSpeaking(tester, deck, cards, FakeHearer([const Heard(['みず'])]));

    // Sem tentativa.
    await tapNext(tester);
    expect(find.text('Palavra 2 de 10'), findsOneWidget);
    expect(find.text('水'), findsOneWidget);
    expect(find.text('先生'), findsNothing);

    // Com tentativa: a % fica para trás.
    await tester.tap(mic);
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    await tapNext(tester);
    expect(find.text('Palavra 3 de 10'), findsOneWidget);
    expect(find.text('火'), findsOneWidget);
    expect(find.text('水'), findsNothing);
    expect(find.byKey(const Key('speak-percent')), findsNothing);
    expect(find.byKey(const Key('speak-best')), findsNothing);
  });

  testWidgets('FALA-16 resultado mostra cada palavra e a média', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), [
      ('あいうえおかきくけこ', 'dez kana', null),
      ('水', 'água', 'みず'),
      ('先生', 'professor', 'せんせい'),
    ]);
    await pumpSpeaking(tester, deck, cards, FakeHearer([
      const Heard(['あいうえおかきくけさ']),
      const Heard(['せんせ']),
    ]));

    await tester.tap(mic); // 90
    await tester.pumpAndSettle();
    await tapNext(tester);
    await tapNext(tester); // 水 pulada
    await tester.tap(mic); // 75
    await tester.pumpAndSettle();
    await tapNext(tester);

    expect(find.text('Resultado'), findsOneWidget);
    expect(resultOf(tester, 'あいうえおかきくけこ'), '90%');
    expect(resultOf(tester, '水'), '—');
    expect(resultOf(tester, '先生'), '75%');
    expect(find.text('Média'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('speak-average'))).data, '83%');
  });

  testWidgets('FALA-17 resultado sem média quando tudo foi pulado', (tester) async {
    final (deck, cards) = await japaneseDeck(openDb(), [
      ('水', 'água', 'みず'),
      ('先生', 'professor', 'せんせい'),
    ]);
    await pumpSpeaking(tester, deck, cards, FakeHearer());

    await tapNext(tester);
    await tapNext(tester);

    expect(find.text('Resultado'), findsOneWidget);
    expect(resultOf(tester, '水'), '—');
    expect(resultOf(tester, '先生'), '—');
    expect(tester.widget<Text>(find.byKey(const Key('speak-average'))).data, '—');
  });

  testWidgets('FALA-18 rodada não grava nada', (tester) async {
    final db = openDb();
    final (deck, cards) = await japaneseDeck(db, [
      ('先生', 'professor', 'せんせい'),
      ('水', 'água', 'みず'),
      ('火', 'fogo', 'ひ'),
    ]);
    for (final card in cards) {
      await ReviewService(db).record(card.id, Grade.good);
    }
    final reviewsBefore = await db.select(db.reviews).get();
    final cardsBefore = await db.select(db.cards).get();
    final decksBefore = await db.select(db.decks).get();

    await pumpApp(tester, db, hearer: FakeHearer([const Heard(['せんせい'])]));
    await openRound(tester, deck.name, 'Rodada de fala');
    for (var i = 0; i < 3; i++) {
      await tester.tap(mic);
      await tester.pumpAndSettle();
      await tapNext(tester);
    }
    expect(find.text('Resultado'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Concluir'));
    await tester.pumpAndSettle();
    expect(find.byType(SpeakingPage), findsNothing);

    expect(await db.select(db.reviews).get(), reviewsBefore);
    expect(await db.select(db.cards).get(), cardsBefore);
    expect(await db.select(db.decks).get(), decksBefore);
  });
}
