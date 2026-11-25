import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DIG-24 textos da rodada de digitar em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor. "Palavra N de T", "N de T
    // acertos", "Palavras erradas" e "Continuar" reaproveitam as chaves da 011.
    final texts = <(String, String, String)>[
      ('typeRound', pt.typeRound, en.typeRound),
      ('deckActivities', pt.deckActivities, en.deckActivities),
      ('lobbyType', pt.lobbyType, en.lobbyType),
      ('typeHint', pt.typeHint, en.typeHint),
      ('typeCheck', pt.typeCheck, en.typeCheck),
      ('typeDontKnow', pt.typeDontKnow, en.typeDontKnow),
      ('typeYouTyped', pt.typeYouTyped('きょ'), en.typeYouTyped('きょ')),
      ('typeReadings', pt.typeReadings('にち、じつ'), en.typeReadings('にち、じつ')),
      ('typeMeaning', pt.typeMeaning('hoje'), en.typeMeaning('hoje')),
      ('typeNoEligible', pt.typeNoEligible, en.typeNoEligible),
      ('lobbyNoJapaneseDeckType', pt.lobbyNoJapaneseDeckType, en.lobbyNoJapaneseDeckType),
      ('listenWordOf', pt.listenWordOf(1, 10), en.listenWordOf(1, 10)),
      ('listenScore', pt.listenScore(7, 10), en.listenScore(7, 10)),
      ('listenWrongWords', pt.listenWrongWords, en.listenWrongWords),
      ('exerciseContinue', pt.exerciseContinue, en.exerciseContinue),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      ('typeRound', 'Rodada de digitar'),
      ('deckActivities', 'Atividades'),
      ('lobbyType', 'Digitar'),
      ('typeHint', 'Digite a leitura'),
      ('typeCheck', 'Conferir'),
      ('typeDontKnow', 'Não sei'),
      ('typeYouTyped', 'Você digitou: きょ'),
      ('typeReadings', 'Leitura: にち、じつ'),
      ('typeMeaning', 'Significado: hoje'),
      ('typeNoEligible', 'Este deck não tem palavras com kanji já revisadas para digitar.'),
      ('lobbyNoJapaneseDeckType', 'Crie ou importe um deck em japonês para usar a rodada de digitar.'),
      ('listenWordOf', 'Palavra 1 de 10'),
      ('listenScore', '7 de 10 acertos'),
      ('listenWrongWords', 'Palavras erradas'),
      ('exerciseContinue', 'Continuar'),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      ('typeRound', 'Typing round'),
      ('deckActivities', 'Activities'),
      ('lobbyType', 'Type'),
      ('typeHint', 'Type the reading'),
      ('typeCheck', 'Check'),
      ('typeDontKnow', "I don't know"),
      ('typeYouTyped', 'You typed: きょ'),
      ('typeReadings', 'Reading: にち、じつ'),
      ('typeMeaning', 'Meaning: hoje'),
      ('typeNoEligible', 'This deck has no reviewed kanji words to type.'),
      ('lobbyNoJapaneseDeckType', 'Create or import a Japanese deck to use the typing round.'),
      ('listenWordOf', 'Word 1 of 10'),
      ('listenScore', '7 of 10 correct'),
      ('listenWrongWords', 'Wrong words'),
      ('exerciseContinue', 'Continue'),
    ]);
    for (final t in texts) {
      expect(t.$2, isNot(t.$3), reason: t.$1);
    }
  });
}
