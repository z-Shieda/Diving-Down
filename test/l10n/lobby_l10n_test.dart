import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  test('LOBBY-09 textos do lobby em português e inglês', () async {
    await initializeDateFormatting();
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));
    final wednesday = DateTime(2026, 11, 18);

    // (chave, português, inglês), valor a valor.
    final texts = <(String, String, String)>[
      ('navHome', pt.navHome, en.navHome),
      ('navDecks', pt.navDecks, en.navDecks),
      ('kanaTitle', pt.kanaTitle, en.kanaTitle),
      ('lessonsTitle', pt.lessonsTitle, en.lessonsTitle),
      ('lobbyToday', pt.lobbyToday, en.lobbyToday),
      ('review', pt.review, en.review),
      ('nothingToReviewToday', pt.nothingToReviewToday, en.nothingToReviewToday),
      ('lobbyCardsWord(1)', pt.lobbyCardsWord(1), en.lobbyCardsWord(1)),
      ('lobbyCardsWord(23)', pt.lobbyCardsWord(23), en.lobbyCardsWord(23)),
      ('decksTitle', pt.decksTitle, en.decksTitle),
      ('lobbySeeAll', pt.lobbySeeAll, en.lobbySeeAll),
      ('lobbyUpToDate', pt.lobbyUpToDate, en.lobbyUpToDate),
      ('lobbyActivities', pt.lobbyActivities, en.lobbyActivities),
      ('lobbyKanaQuiz', pt.lobbyKanaQuiz, en.lobbyKanaQuiz),
      ('lobbySpeakingRound', pt.lobbySpeakingRound, en.lobbySpeakingRound),
      ('lobbyContinue', pt.lobbyContinue, en.lobbyContinue),
      ('lobbyKanjiOfDay', pt.lobbyKanjiOfDay, en.lobbyKanjiOfDay),
      ('lobbyWelcome', pt.lobbyWelcome, en.lobbyWelcome),
      ('catalogTitle', pt.catalogTitle, en.catalogTitle),
      ('ankiImportTitle', pt.ankiImportTitle, en.ankiImportTitle),
      ('createDeck', pt.createDeck, en.createDeck),
      ('lobbyReviewNextDeck', pt.lobbyReviewNextDeck, en.lobbyReviewNextDeck),
      ('lobbyNextDeck(1)', pt.lobbyNextDeck('Hiragana', 1), en.lobbyNextDeck('Hiragana', 1)),
      ('lobbyNextDeck(8)', pt.lobbyNextDeck('Hiragana', 8), en.lobbyNextDeck('Hiragana', 8)),
      ('lobbyBackToHome', pt.lobbyBackToHome, en.lobbyBackToHome),
      ('lobbyChooseDeck', pt.lobbyChooseDeck, en.lobbyChooseDeck),
      ('lobbyNoJapaneseDeck', pt.lobbyNoJapaneseDeck, en.lobbyNoJapaneseDeck),
      ('settings', pt.settings, en.settings),
      ('lobbyDate', pt.lobbyDate('${wednesday.weekday}', wednesday), en.lobbyDate('${wednesday.weekday}', wednesday)),
    ];

    expect([for (final t in texts) (t.$1, t.$2)], [
      ('navHome', 'Início'),
      ('navDecks', 'Decks'),
      ('kanaTitle', 'Kana'),
      ('lessonsTitle', 'Lições'),
      ('lobbyToday', 'Hoje'),
      ('review', 'Revisar'),
      ('nothingToReviewToday', 'Nada para revisar hoje'),
      ('lobbyCardsWord(1)', 'cartão'),
      ('lobbyCardsWord(23)', 'cartões'),
      ('decksTitle', 'Meus decks'),
      ('lobbySeeAll', 'Ver todos'),
      ('lobbyUpToDate', 'em dia'),
      ('lobbyActivities', 'Atividades'),
      ('lobbyKanaQuiz', 'Quiz de kana'),
      ('lobbySpeakingRound', 'Rodada de fala'),
      ('lobbyContinue', 'Continuar'),
      ('lobbyKanjiOfDay', 'Kanji do dia'),
      ('lobbyWelcome', 'Boas-vindas! Por onde você quer começar?'),
      ('catalogTitle', 'Conteúdo pronto'),
      ('ankiImportTitle', 'Importar do Anki'),
      ('createDeck', 'Criar deck'),
      ('lobbyReviewNextDeck', 'Revisar o próximo deck'),
      ('lobbyNextDeck(1)', 'Hiragana: 1 cartão para hoje'),
      ('lobbyNextDeck(8)', 'Hiragana: 8 cartões para hoje'),
      ('lobbyBackToHome', 'Voltar ao início'),
      ('lobbyChooseDeck', 'Escolha o deck'),
      ('lobbyNoJapaneseDeck', 'Crie ou importe um deck em japonês para usar a rodada de fala.'),
      ('settings', 'Configurações'),
      ('lobbyDate', 'Quarta, 18 de novembro'),
    ]);
    expect([for (final t in texts) (t.$1, t.$3)], [
      ('navHome', 'Home'),
      ('navDecks', 'Decks'),
      ('kanaTitle', 'Kana'),
      ('lessonsTitle', 'Lessons'),
      ('lobbyToday', 'Today'),
      ('review', 'Review'),
      ('nothingToReviewToday', 'Nothing to review today'),
      ('lobbyCardsWord(1)', 'card'),
      ('lobbyCardsWord(23)', 'cards'),
      ('decksTitle', 'My decks'),
      ('lobbySeeAll', 'See all'),
      ('lobbyUpToDate', 'up to date'),
      ('lobbyActivities', 'Activities'),
      ('lobbyKanaQuiz', 'Kana quiz'),
      ('lobbySpeakingRound', 'Speaking round'),
      ('lobbyContinue', 'Continue'),
      ('lobbyKanjiOfDay', 'Kanji of the day'),
      ('lobbyWelcome', 'Welcome! Where would you like to start?'),
      ('catalogTitle', 'Ready-made content'),
      ('ankiImportTitle', 'Import from Anki'),
      ('createDeck', 'Create deck'),
      ('lobbyReviewNextDeck', 'Review the next deck'),
      ('lobbyNextDeck(1)', 'Hiragana: 1 card for today'),
      ('lobbyNextDeck(8)', 'Hiragana: 8 cards for today'),
      ('lobbyBackToHome', 'Back to home'),
      ('lobbyChooseDeck', 'Choose the deck'),
      ('lobbyNoJapaneseDeck', 'Create or import a Japanese deck to use the speaking round.'),
      ('settings', 'Settings'),
      ('lobbyDate', 'Wednesday, November 18'),
    ]);
  });
}
