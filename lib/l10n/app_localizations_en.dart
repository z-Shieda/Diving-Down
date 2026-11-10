// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Diving Down';

  @override
  String get decksTitle => 'My decks';

  @override
  String get noDecksYet => 'No decks yet';

  @override
  String get createDeck => 'Create deck';

  @override
  String get deckName => 'Name';

  @override
  String get deckLanguage => 'Language';

  @override
  String get languageJa => 'Japanese';

  @override
  String get languageEn => 'English';

  @override
  String get languagePt => 'Portuguese';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get rename => 'Rename';

  @override
  String get renameDeck => 'Rename deck';

  @override
  String deleteDeckQuestion(String name) {
    return 'Delete the deck \"$name\" with its cards and reviews?';
  }

  @override
  String get errorDeckNameEmpty => 'The deck needs a name.';

  @override
  String get errorDeckLanguageMissing => 'Choose the deck\'s language.';

  @override
  String get errorDeckNameTaken => 'A deck with this name already exists.';

  @override
  String get errorCardFieldsEmpty => 'Front and back are required.';

  @override
  String get errorDeckEmpty => 'This deck has no cards.';

  @override
  String errorInvalidFile(String reason) {
    return 'Invalid file: $reason';
  }

  @override
  String get settings => 'Settings';

  @override
  String get interfaceLanguage => 'Interface language';

  @override
  String get settingsPortuguese => 'Português';

  @override
  String get settingsEnglish => 'English';

  @override
  String get noCardsYet => 'No cards yet';

  @override
  String get addCard => 'Add card';

  @override
  String get editCard => 'Edit card';

  @override
  String get cardFront => 'Front';

  @override
  String get cardBack => 'Back';

  @override
  String get cardReading => 'Reading';

  @override
  String get deleteCardQuestion => 'Delete this card and its reviews?';

  @override
  String get review => 'Review';

  @override
  String get showBack => 'Show back';

  @override
  String get answerCorrect => 'Got it';

  @override
  String get answerWrong => 'Missed it';

  @override
  String get sessionFinished => 'Session finished';

  @override
  String score(int correct, int wrong) {
    return 'Correct: $correct, Wrong: $wrong';
  }

  @override
  String get done => 'Done';

  @override
  String get exportDeck => 'Export';

  @override
  String get importDeck => 'Import';

  @override
  String get deckExported => 'Deck exported.';

  @override
  String deckImported(String name) {
    return 'Deck imported: $name';
  }
}
