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

  @override
  String get importNotJson => 'the file is not JSON';

  @override
  String get importNotObject => 'the file is not a JSON object';

  @override
  String importUnknownVersion(String detail) {
    return 'unknown format version: $detail';
  }

  @override
  String get importMissingDeck => 'the deck is missing';

  @override
  String get importMissingName => 'the deck has no name';

  @override
  String importUnknownLanguage(String detail) {
    return 'unknown language: $detail';
  }

  @override
  String get importMissingCards => 'the card list is missing';

  @override
  String importInvalidCard(String detail) {
    return 'card $detail is invalid';
  }

  @override
  String importCardFieldsEmpty(String detail) {
    return 'card $detail has no front or back';
  }

  @override
  String importInvalidReading(String detail) {
    return 'card $detail has an invalid reading';
  }

  @override
  String get importMissingReviews => 'the review list is missing';

  @override
  String importInvalidReview(String detail) {
    return 'review $detail is invalid';
  }

  @override
  String importReviewCardMissing(String detail) {
    return 'review $detail points to a card that does not exist';
  }

  @override
  String importReviewResultMissing(String detail) {
    return 'review $detail has no result';
  }

  @override
  String importReviewDateInvalid(String detail) {
    return 'review $detail has an invalid date';
  }

  @override
  String importReviewAnswerUnknown(String detail) {
    return 'review $detail has an unknown answer';
  }

  @override
  String importReviewPracticeInvalid(String detail) {
    return 'review $detail has an invalid practice mark';
  }

  @override
  String importInvalidNewCardsLimit(String detail) {
    return 'invalid new card limit: $detail';
  }

  @override
  String get gradeAgain => 'Wrong';

  @override
  String get gradeHard => 'Hard';

  @override
  String get gradeGood => 'Good';

  @override
  String get gradeEasy => 'Easy';

  @override
  String get nothingToReviewToday => 'Nothing to review today';

  @override
  String get reviewEverything => 'Review everything anyway';

  @override
  String dueToday(int count) {
    return '$count for today';
  }

  @override
  String get errorNewCardsLimitInvalid =>
      'The limit must be a number from 0 to 999.';

  @override
  String get newCardsPerDay => 'New cards per day';

  @override
  String get newCardsLimitTitle => 'New card limit';

  @override
  String get interfaceTheme => 'Theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get importApkgNotZip => 'the file is not an Anki package';

  @override
  String get importApkgNoDatabase => 'the package has no Anki database';

  @override
  String get importApkgCorrupted => 'the Anki database is corrupted';

  @override
  String get importApkgBadCompression =>
      'the Anki database could not be decompressed';

  @override
  String importApkgUnknownVersion(String detail) {
    return 'unknown Anki version: $detail';
  }

  @override
  String get importApkgNoCards => 'no cards to import';

  @override
  String get errorAnkiFieldsMissing => 'Choose the Front and Back fields.';

  @override
  String get errorCatalogAlreadyAdded => 'This deck has already been added.';

  @override
  String get ankiImportTitle => 'Import from Anki';

  @override
  String get ankiFieldNone => 'None';

  @override
  String get ankiImportConfirm => 'Import cards';

  @override
  String get ankiImporting => 'Importing…';

  @override
  String get ankiImportFailed => 'Could not import. No data was changed.';

  @override
  String ankiImportResult(int cards, int decks, int ignored) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards cards',
      one: '1 card',
    );
    String _temp1 = intl.Intl.pluralLogic(
      decks,
      locale: localeName,
      other: '$decks decks',
      one: '1 deck',
    );
    return 'Imported: $_temp0 in $_temp1. Ignored: $ignored.';
  }

  @override
  String get importLessonNotLesson => 'the file is not a lesson';

  @override
  String get importLessonMissingTitle => 'the lesson has no title';

  @override
  String get importLessonMissingWords => 'the lesson has no words';

  @override
  String importLessonInvalidWord(String detail) {
    return 'word $detail is invalid';
  }

  @override
  String importLessonWordFieldsEmpty(String detail) {
    return 'word $detail has no writing, kana or translation';
  }

  @override
  String get lessonsTitle => 'Lessons';

  @override
  String lessonWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get lessonCompleted => 'Completed';

  @override
  String lessonProgress(int current, int total) {
    return 'Word $current of $total';
  }

  @override
  String get lessonNext => 'Next';

  @override
  String get lessonTapToReveal => 'Tap to show the reading';

  @override
  String get exerciseTitle => 'Exercise';

  @override
  String get exerciseQuestion => 'What is the translation?';

  @override
  String get exerciseContinue => 'Continue';

  @override
  String exerciseScore(int correct, int wrong) {
    return 'Correct: $correct, Wrong: $wrong';
  }

  @override
  String get exerciseLessonDone => 'Lesson completed';

  @override
  String get exerciseBackToLessons => 'Back to lessons';

  @override
  String get settingsReading => 'Reading';

  @override
  String get settingsShowRomaji => 'Show romaji';

  @override
  String get settingsShowKana => 'Show kana';

  @override
  String get settingsCredits => 'Credits';

  @override
  String get creditsIntro =>
      'The lesson content comes from these open sources.';

  @override
  String creditsLicense(String license) {
    return 'License: $license';
  }

  @override
  String get generateLesson => 'Generate lesson with Claude';

  @override
  String get generateFromPdf => 'From a PDF';

  @override
  String get generateFromTheme => 'About a topic';

  @override
  String get generateFromProgress => 'From my progress';

  @override
  String get generatePromptCopied =>
      'Prompt copied. Paste it into Claude and attach your material.';

  @override
  String get generateClaudeFailed =>
      'Could not open Claude. The prompt is copied.';

  @override
  String lessonImported(String title) {
    return 'Lesson imported: $title';
  }

  @override
  String get catalogTitle => 'Ready-made content';

  @override
  String get catalogHiraganaName => 'Hiragana';

  @override
  String get catalogHiraganaDescription =>
      'Learn to read the 104 hiragana sounds.';

  @override
  String get catalogKatakanaName => 'Katakana';

  @override
  String get catalogKatakanaDescription =>
      'Learn to read the 104 katakana sounds.';

  @override
  String get catalogKanjiName => 'Basic kanji';

  @override
  String get catalogKanjiDescription =>
      'The 100 most used kanji, with meaning, readings and an example.';

  @override
  String catalogCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$_temp0';
  }

  @override
  String get catalogAdd => 'Add';

  @override
  String get catalogAlreadyAdded => 'Already added';

  @override
  String catalogDeckAdded(String name) {
    return 'Deck added: $name';
  }

  @override
  String get catalogAddFailed => 'Could not add the deck.';

  @override
  String get errorKanaQuizNoRows => 'Select at least one row.';

  @override
  String get kanaTitle => 'Kana';

  @override
  String get kanaSourceCombined => 'Combined';

  @override
  String get kanaSourceReview => 'Review';

  @override
  String get kanaQuiz => 'Quiz';

  @override
  String get kanaGroupAll => 'Overall';

  @override
  String get kanaGroupBasic => 'Basic';

  @override
  String get kanaGroupVoiced => 'With ゛ and ゜';

  @override
  String get kanaGroupCombo => 'Combinations';

  @override
  String get kanaGroupExtra => 'Extras';

  @override
  String get kanaStatusNew => 'New';

  @override
  String get kanaStatusLearning => 'Learning';

  @override
  String get kanaStatusLearned => 'Learned';

  @override
  String kanaProgressCounts(int learned, int learning, int total) {
    return '$learned learned · $learning learning · of $total';
  }

  @override
  String kanaDeckMissing(String name) {
    return 'The $name deck has not been added yet';
  }

  @override
  String get kanaAddDeck => 'Add deck';

  @override
  String get kanaReviewDeck => 'Review deck';

  @override
  String get kanaSignDoubleConsonant => 'Doubles the next consonant';

  @override
  String get kanaSignLongVowel => 'Lengthens the previous vowel';

  @override
  String get kanaExamples => 'Examples';

  @override
  String get kanaQuizSetupTitle => 'Choose what to practice';

  @override
  String get kanaQuizSelectGroup => 'Select the whole group';

  @override
  String get kanaQuizStart => 'Start';

  @override
  String kanaQuizProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get kanaQuizCorrect => 'Correct!';

  @override
  String get kanaQuizWrong => 'Wrong';

  @override
  String get kanaQuizContinue => 'Continue';

  @override
  String kanaQuizScore(int correct, int total) {
    return 'You got $correct of $total right';
  }

  @override
  String get kanaQuizMistakes => 'Missed';

  @override
  String get kanaQuizPlayAgain => 'Play again';

  @override
  String get kanaQuizBack => 'Back';

  @override
  String get listen => 'Listen';

  @override
  String get listenSlow => 'Listen slowly';

  @override
  String get speechNoVoiceTitle =>
      'The Japanese voice is not installed on this device.';

  @override
  String get speechStepsAndroid =>
      'Settings > System > Languages & input > Text-to-speech output > engine ⚙ > Install voice data > Japanese';

  @override
  String get speechStepsWindows =>
      'Settings > Time & language > Speech > Manage voices > Add voices > Japanese';

  @override
  String get speechStepsLinux =>
      'Install the voice in a terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001';

  @override
  String get speak => 'Speak';

  @override
  String get speakNoEligible =>
      'Review some cards with Japanese in this deck before practicing speaking.';

  @override
  String speakWordCounter(int current, int total) {
    return 'Word $current of $total';
  }

  @override
  String get speakMicrophone => 'Microphone';

  @override
  String get speakListening => 'Listening…';

  @override
  String get speakHeard => 'Heard:';

  @override
  String speakBest(int percent) {
    return 'Best: $percent%';
  }

  @override
  String get speakNoSpeech => 'I didn\'t hear anything. Try again.';

  @override
  String get speakMicTitle => 'The app needs the microphone to hear you.';

  @override
  String get speakMicStepsAndroid =>
      'Settings > Apps > Diving Down > Permissions > Microphone';

  @override
  String get speakMicStepsWindows =>
      'Settings > Privacy & security > Microphone';

  @override
  String get speakMicStepsLinux =>
      'Speech recognition does not work on Linux yet.';

  @override
  String get speakUnavailableTitle =>
      'Japanese speech recognition is not available on this device.';

  @override
  String get speakRecognizerStepsAndroid =>
      'Settings > System > Languages & input > On-device speech recognition > Japanese';

  @override
  String get speakRecognizerStepsWindows =>
      'Settings > Time & language > Language & region > Japanese > Language options > Speech recognition';

  @override
  String get speakRecognizerStepsLinux =>
      'Speech recognition does not work on Linux yet.';

  @override
  String get speakOnline => 'Using online recognition: needs internet.';

  @override
  String get speakNoInternet =>
      'No internet. This device needs a connection to recognize Japanese.';

  @override
  String get speakNext => 'Next';

  @override
  String get speakResult => 'Result';

  @override
  String get speakAverage => 'Average';

  @override
  String get navHome => 'Home';

  @override
  String get navDecks => 'Decks';

  @override
  String get lobbyToday => 'Today';

  @override
  String lobbyCardsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cards',
      one: 'card',
    );
    return '$_temp0';
  }

  @override
  String get lobbySeeAll => 'See all';

  @override
  String get lobbyUpToDate => 'up to date';

  @override
  String get lobbyActivities => 'Activities';

  @override
  String get lobbyKanaQuiz => 'Kana quiz';

  @override
  String get lobbySpeakingRound => 'Speaking round';

  @override
  String get lobbyContinue => 'Continue';

  @override
  String get lobbyKanjiOfDay => 'Kanji of the day';

  @override
  String get lobbyKanjiMeaning => 'Meaning';

  @override
  String get lobbyKanjiReading => 'Reading';

  @override
  String get lobbyKanjiExample => 'Example word';

  @override
  String get lobbyWelcome => 'Welcome! Where would you like to start?';

  @override
  String get lobbyReviewNextDeck => 'Review the next deck';

  @override
  String lobbyNextDeck(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards',
      one: '1 card',
    );
    return '$name: $_temp0 for today';
  }

  @override
  String get lobbyBackToHome => 'Back to home';

  @override
  String get lobbyChooseDeck => 'Choose the deck';

  @override
  String get lobbyNoJapaneseDeck =>
      'Create or import a Japanese deck to use the speaking round.';

  @override
  String lobbyDate(String weekday, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Monday',
      '2': 'Tuesday',
      '3': 'Wednesday',
      '4': 'Thursday',
      '5': 'Friday',
      '6': 'Saturday',
      'other': 'Sunday',
    });
    return '$_temp0, $dateString';
  }

  @override
  String get writingTitle => 'Write';

  @override
  String get writingUndoStroke => 'Undo stroke';

  @override
  String get writingClear => 'Clear';

  @override
  String get writingOfflineNotice => 'No internet: offline recognition.';

  @override
  String get writingHideTranslations => 'Hide translations';

  @override
  String get writingTapToReveal => 'Tap to reveal';

  @override
  String get writingReadings => 'Kana readings';

  @override
  String get writingRomaji => 'Romaji readings';

  @override
  String get writingMeaning => 'Meaning';

  @override
  String get writingMeaningEnglish => 'Meaning (English)';

  @override
  String get writingNoData =>
      'No reading or meaning in the app for this kanji.';

  @override
  String get writingStrokeOrder => 'Stroke order';

  @override
  String get writingBackspace => 'Delete';

  @override
  String get writingClearSentence => 'Clear sentence';

  @override
  String get writingTranslate => 'Translate sentence';

  @override
  String get writingOpenTranslator => 'Open in Google Translate';

  @override
  String get writingTranslateFailed =>
      'Could not translate now. Check the internet.';

  @override
  String get writingOpenTranslatorFailed => 'Could not open the translator.';

  @override
  String get writingEnglishTag => '(English)';

  @override
  String get writingReplay => 'Replay';

  @override
  String get writingPrevious => 'Previous';

  @override
  String get writingNext => 'Next';

  @override
  String writingStrokeStep(int shown, int total) {
    return '$shown of $total';
  }

  @override
  String get writingPractice => 'Practice';

  @override
  String writingOutOfOrder(int n) {
    return 'Out of order: that is stroke $n.';
  }

  @override
  String get writingReversed => 'Reversed direction.';

  @override
  String get writingTryAgain => 'Try again.';

  @override
  String get writingDone => 'Done!';

  @override
  String writingPracticeErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'No mistakes',
    );
    return '$_temp0';
  }

  @override
  String get writingPracticeAgain => 'Practice again';

  @override
  String get writingHistory => 'History';

  @override
  String get writingHistoryKanji => 'Written kanji';

  @override
  String get writingHistorySentences => 'Sentences';

  @override
  String get writingHistorySearch => 'Search';

  @override
  String get writingAddToDeck => 'Add to deck';

  @override
  String writingAddedToDeck(int count) {
    return '$count kanji added to the Kanji escritos deck.';
  }

  @override
  String get writingHistoryEmpty => 'No kanji written yet.';

  @override
  String get writingHistoryNotFound => 'Nothing found.';

  @override
  String get writingSentencesEmpty => 'No sentences yet.';

  @override
  String writingHistoryCount(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return '$_temp0 · $date';
  }

  @override
  String get listenRound => 'Listening round';

  @override
  String get lobbyListen => 'Listen';

  @override
  String listenWordOf(int current, int total) {
    return 'Word $current of $total';
  }

  @override
  String get listenAgain => 'Listen again';

  @override
  String listenScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get listenWrongWords => 'Wrong words';

  @override
  String get listenNoEligible => 'This deck has no words to listen to.';

  @override
  String get listenNeedMeanings =>
      'This deck needs at least 2 different meanings.';

  @override
  String get lobbyNoJapaneseDeckListen =>
      'Create or import a Japanese deck to use the listening round.';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Best: $_temp0';
  }

  @override
  String get streakKeep => 'Study today to keep your streak';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsAllDecks => 'All decks';

  @override
  String get statsLast30Days => 'Last 30 days';

  @override
  String statsAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count answers',
      one: '1 answer',
    );
    return '$_temp0';
  }

  @override
  String statsAccuracy(String value) {
    return 'Accuracy: $value';
  }

  @override
  String get statsCardStates => 'Card states';

  @override
  String get statsNew => 'New';

  @override
  String get statsLearning => 'Learning';

  @override
  String get statsMature => 'Mature';

  @override
  String get statsNext7Days => 'Next 7 days';

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderTime => 'Time';

  @override
  String get reminderDenied =>
      'No notification permission. Allow it in Android settings.';

  @override
  String get reminderNotificationBody =>
      'You haven\'t studied Japanese today yet.';

  @override
  String get typeRound => 'Typing round';

  @override
  String get deckActivities => 'Activities';

  @override
  String get lobbyType => 'Type';

  @override
  String get typeHint => 'Type the reading';

  @override
  String get typeCheck => 'Check';

  @override
  String get typeDontKnow => 'I don\'t know';

  @override
  String typeYouTyped(String typed) {
    return 'You typed: $typed';
  }

  @override
  String typeReadings(String readings) {
    return 'Reading: $readings';
  }

  @override
  String typeMeaning(String meaning) {
    return 'Meaning: $meaning';
  }

  @override
  String get typeNoEligible => 'This deck has no reviewed kanji words to type.';

  @override
  String get lobbyNoJapaneseDeckType =>
      'Create or import a Japanese deck to use the typing round.';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncConnectGoogle => 'Connect to Google Drive';

  @override
  String get syncConnecting => 'Opening Google sign-in…';

  @override
  String syncConnectedAs(String email) {
    return 'Connected to Google Drive as $email';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String get syncDone => 'Synced.';

  @override
  String syncLast(String when) {
    return 'Last sync: $when';
  }

  @override
  String get syncDisconnect => 'Disconnect';

  @override
  String get syncDisconnectTitle => 'Disconnect from Google Drive?';

  @override
  String get syncDisconnectBody =>
      'The app stops syncing. The data on this device and the file in the cloud stay.';

  @override
  String get syncConnectFailed => 'Could not connect to Google Drive.';

  @override
  String get syncNeedsLogin => 'Sign in to Google Drive again.';

  @override
  String get syncUnavailable =>
      'Google Drive is not available in this build of the app.';

  @override
  String get syncErrorOffline => 'No connection. Will try again next time.';

  @override
  String get syncErrorNewerVersion =>
      'The file in the cloud is from a newer version of the app. Update the app.';

  @override
  String get syncErrorDamaged => 'The file in the cloud is damaged.';

  @override
  String get syncErrorNoSpace => 'Your Google Drive is out of space.';

  @override
  String syncBackupSaved(String when) {
    return 'Backup saved before syncing: $when';
  }
}
