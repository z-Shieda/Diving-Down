import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OUVIR-22 textos da rodada em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor. "Continuar" reaproveita
    // exerciseContinue.
    final texts = <(String, String, String)>[
      ('listenRound', pt.listenRound, en.listenRound),
      ('lobbyListen', pt.lobbyListen, en.lobbyListen),
      ('listenWordOf', pt.listenWordOf(1, 10), en.listenWordOf(1, 10)),
      ('listenAgain', pt.listenAgain, en.listenAgain),
      ('listenSlow', pt.listenSlow, en.listenSlow),
      ('exerciseContinue', pt.exerciseContinue, en.exerciseContinue),
      ('listenScore', pt.listenScore(7, 10), en.listenScore(7, 10)),
      ('listenWrongWords', pt.listenWrongWords, en.listenWrongWords),
      ('listenNoEligible', pt.listenNoEligible, en.listenNoEligible),
      ('listenNeedMeanings', pt.listenNeedMeanings, en.listenNeedMeanings),
      ('lobbyNoJapaneseDeckListen', pt.lobbyNoJapaneseDeckListen, en.lobbyNoJapaneseDeckListen),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      ('listenRound', 'Rodada de ouvir'),
      ('lobbyListen', 'Ouvir'),
      ('listenWordOf', 'Palavra 1 de 10'),
      ('listenAgain', 'Ouvir de novo'),
      ('listenSlow', 'Ouvir devagar'),
      ('exerciseContinue', 'Continuar'),
      ('listenScore', '7 de 10 acertos'),
      ('listenWrongWords', 'Palavras erradas'),
      ('listenNoEligible', 'Este deck não tem palavras para ouvir.'),
      ('listenNeedMeanings', 'Este deck precisa de pelo menos 2 significados diferentes.'),
      ('lobbyNoJapaneseDeckListen', 'Crie ou importe um deck em japonês para usar a rodada de ouvir.'),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      ('listenRound', 'Listening round'),
      ('lobbyListen', 'Listen'),
      ('listenWordOf', 'Word 1 of 10'),
      ('listenAgain', 'Listen again'),
      ('listenSlow', 'Listen slowly'),
      ('exerciseContinue', 'Continue'),
      ('listenScore', '7 of 10 correct'),
      ('listenWrongWords', 'Wrong words'),
      ('listenNoEligible', 'This deck has no words to listen to.'),
      ('listenNeedMeanings', 'This deck needs at least 2 different meanings.'),
      ('lobbyNoJapaneseDeckListen', 'Create or import a Japanese deck to use the listening round.'),
    ]);
    for (final t in texts) {
      expect(t.$2, isNot(t.$3), reason: t.$1);
    }
  });

  test('OUVIR-20 aviso sem deck japonês da rodada de ouvir em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(pt.lobbyNoJapaneseDeckListen, 'Crie ou importe um deck em japonês para usar a rodada de ouvir.');
    expect(en.lobbyNoJapaneseDeckListen, 'Create or import a Japanese deck to use the listening round.');
    // O aviso da fala continua o mesmo.
    expect(pt.lobbyNoJapaneseDeck, 'Crie ou importe um deck em japonês para usar a rodada de fala.');
  });
}
