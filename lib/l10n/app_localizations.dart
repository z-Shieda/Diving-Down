import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Diving Down'**
  String get appTitle;

  /// No description provided for @decksTitle.
  ///
  /// In pt, this message translates to:
  /// **'Meus decks'**
  String get decksTitle;

  /// No description provided for @noDecksYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum deck ainda'**
  String get noDecksYet;

  /// No description provided for @createDeck.
  ///
  /// In pt, this message translates to:
  /// **'Criar deck'**
  String get createDeck;

  /// No description provided for @deckName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get deckName;

  /// No description provided for @deckLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get deckLanguage;

  /// No description provided for @languageJa.
  ///
  /// In pt, this message translates to:
  /// **'Japonês'**
  String get languageJa;

  /// No description provided for @languageEn.
  ///
  /// In pt, this message translates to:
  /// **'Inglês'**
  String get languageEn;

  /// No description provided for @languagePt.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get languagePt;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @rename.
  ///
  /// In pt, this message translates to:
  /// **'Renomear'**
  String get rename;

  /// No description provided for @renameDeck.
  ///
  /// In pt, this message translates to:
  /// **'Renomear deck'**
  String get renameDeck;

  /// No description provided for @deleteDeckQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Apagar o deck \"{name}\" com os cartões e revisões?'**
  String deleteDeckQuestion(String name);

  /// No description provided for @errorDeckNameEmpty.
  ///
  /// In pt, this message translates to:
  /// **'O deck precisa de um nome.'**
  String get errorDeckNameEmpty;

  /// No description provided for @errorDeckLanguageMissing.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o idioma do deck.'**
  String get errorDeckLanguageMissing;

  /// No description provided for @errorDeckNameTaken.
  ///
  /// In pt, this message translates to:
  /// **'Já existe um deck com esse nome.'**
  String get errorDeckNameTaken;

  /// No description provided for @errorCardFieldsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Frente e verso são obrigatórios.'**
  String get errorCardFieldsEmpty;

  /// No description provided for @errorDeckEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Este deck não tem cartões.'**
  String get errorDeckEmpty;

  /// No description provided for @errorInvalidFile.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo inválido: {reason}'**
  String errorInvalidFile(String reason);

  /// No description provided for @settings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// No description provided for @interfaceLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma da interface'**
  String get interfaceLanguage;

  /// No description provided for @settingsPortuguese.
  ///
  /// In pt, this message translates to:
  /// **'Português'**
  String get settingsPortuguese;

  /// No description provided for @settingsEnglish.
  ///
  /// In pt, this message translates to:
  /// **'English'**
  String get settingsEnglish;

  /// No description provided for @noCardsYet.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum cartão ainda'**
  String get noCardsYet;

  /// No description provided for @addCard.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar cartão'**
  String get addCard;

  /// No description provided for @editCard.
  ///
  /// In pt, this message translates to:
  /// **'Editar cartão'**
  String get editCard;

  /// No description provided for @cardFront.
  ///
  /// In pt, this message translates to:
  /// **'Frente'**
  String get cardFront;

  /// No description provided for @cardBack.
  ///
  /// In pt, this message translates to:
  /// **'Verso'**
  String get cardBack;

  /// No description provided for @cardReading.
  ///
  /// In pt, this message translates to:
  /// **'Leitura'**
  String get cardReading;

  /// No description provided for @deleteCardQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Apagar este cartão e as revisões dele?'**
  String get deleteCardQuestion;

  /// No description provided for @review.
  ///
  /// In pt, this message translates to:
  /// **'Revisar'**
  String get review;

  /// No description provided for @showBack.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar verso'**
  String get showBack;

  /// No description provided for @sessionFinished.
  ///
  /// In pt, this message translates to:
  /// **'Sessão encerrada'**
  String get sessionFinished;

  /// No description provided for @score.
  ///
  /// In pt, this message translates to:
  /// **'Acertos: {correct}, Erros: {wrong}'**
  String score(int correct, int wrong);

  /// No description provided for @done.
  ///
  /// In pt, this message translates to:
  /// **'Concluir'**
  String get done;

  /// No description provided for @exportDeck.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get exportDeck;

  /// No description provided for @importDeck.
  ///
  /// In pt, this message translates to:
  /// **'Importar'**
  String get importDeck;

  /// No description provided for @deckExported.
  ///
  /// In pt, this message translates to:
  /// **'Deck exportado.'**
  String get deckExported;

  /// No description provided for @deckImported.
  ///
  /// In pt, this message translates to:
  /// **'Deck importado: {name}'**
  String deckImported(String name);

  /// No description provided for @importNotJson.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo não é JSON'**
  String get importNotJson;

  /// No description provided for @importNotObject.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo não é um objeto JSON'**
  String get importNotObject;

  /// No description provided for @importUnknownVersion.
  ///
  /// In pt, this message translates to:
  /// **'versão de formato desconhecida: {detail}'**
  String importUnknownVersion(String detail);

  /// No description provided for @importMissingDeck.
  ///
  /// In pt, this message translates to:
  /// **'falta o deck'**
  String get importMissingDeck;

  /// No description provided for @importMissingName.
  ///
  /// In pt, this message translates to:
  /// **'o deck não tem nome'**
  String get importMissingName;

  /// No description provided for @importUnknownLanguage.
  ///
  /// In pt, this message translates to:
  /// **'idioma desconhecido: {detail}'**
  String importUnknownLanguage(String detail);

  /// No description provided for @importMissingCards.
  ///
  /// In pt, this message translates to:
  /// **'falta a lista de cartões'**
  String get importMissingCards;

  /// No description provided for @importInvalidCard.
  ///
  /// In pt, this message translates to:
  /// **'cartão {detail} inválido'**
  String importInvalidCard(String detail);

  /// No description provided for @importCardFieldsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'cartão {detail} sem frente ou verso'**
  String importCardFieldsEmpty(String detail);

  /// No description provided for @importInvalidReading.
  ///
  /// In pt, this message translates to:
  /// **'cartão {detail} com leitura inválida'**
  String importInvalidReading(String detail);

  /// No description provided for @importMissingReviews.
  ///
  /// In pt, this message translates to:
  /// **'falta a lista de revisões'**
  String get importMissingReviews;

  /// No description provided for @importInvalidReview.
  ///
  /// In pt, this message translates to:
  /// **'revisão {detail} inválida'**
  String importInvalidReview(String detail);

  /// No description provided for @importReviewCardMissing.
  ///
  /// In pt, this message translates to:
  /// **'revisão {detail} aponta para um cartão que não existe'**
  String importReviewCardMissing(String detail);

  /// No description provided for @importReviewResultMissing.
  ///
  /// In pt, this message translates to:
  /// **'revisão {detail} sem resultado'**
  String importReviewResultMissing(String detail);

  /// No description provided for @importReviewDateInvalid.
  ///
  /// In pt, this message translates to:
  /// **'revisão {detail} com data inválida'**
  String importReviewDateInvalid(String detail);

  /// No description provided for @importReviewAnswerUnknown.
  ///
  /// In pt, this message translates to:
  /// **'revisão {detail} com resposta desconhecida'**
  String importReviewAnswerUnknown(String detail);

  /// No description provided for @importReviewPracticeInvalid.
  ///
  /// In pt, this message translates to:
  /// **'revisão {detail} com marca de treino inválida'**
  String importReviewPracticeInvalid(String detail);

  /// No description provided for @importInvalidNewCardsLimit.
  ///
  /// In pt, this message translates to:
  /// **'limite de novos inválido: {detail}'**
  String importInvalidNewCardsLimit(String detail);

  /// No description provided for @gradeAgain.
  ///
  /// In pt, this message translates to:
  /// **'Errei'**
  String get gradeAgain;

  /// No description provided for @gradeHard.
  ///
  /// In pt, this message translates to:
  /// **'Difícil'**
  String get gradeHard;

  /// No description provided for @gradeGood.
  ///
  /// In pt, this message translates to:
  /// **'Bom'**
  String get gradeGood;

  /// No description provided for @gradeEasy.
  ///
  /// In pt, this message translates to:
  /// **'Fácil'**
  String get gradeEasy;

  /// No description provided for @nothingToReviewToday.
  ///
  /// In pt, this message translates to:
  /// **'Nada para revisar hoje'**
  String get nothingToReviewToday;

  /// No description provided for @reviewEverything.
  ///
  /// In pt, this message translates to:
  /// **'Revisar tudo mesmo assim'**
  String get reviewEverything;

  /// No description provided for @dueToday.
  ///
  /// In pt, this message translates to:
  /// **'{count} para hoje'**
  String dueToday(int count);

  /// No description provided for @errorNewCardsLimitInvalid.
  ///
  /// In pt, this message translates to:
  /// **'O limite precisa ser um número de 0 a 999.'**
  String get errorNewCardsLimitInvalid;

  /// No description provided for @newCardsPerDay.
  ///
  /// In pt, this message translates to:
  /// **'Cartões novos por dia'**
  String get newCardsPerDay;

  /// No description provided for @newCardsLimitTitle.
  ///
  /// In pt, this message translates to:
  /// **'Limite de cartões novos'**
  String get newCardsLimitTitle;

  /// No description provided for @interfaceTheme.
  ///
  /// In pt, this message translates to:
  /// **'Tema'**
  String get interfaceTheme;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @importApkgNotZip.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo não é um pacote do Anki'**
  String get importApkgNotZip;

  /// No description provided for @importApkgNoDatabase.
  ///
  /// In pt, this message translates to:
  /// **'o pacote não tem um banco do Anki'**
  String get importApkgNoDatabase;

  /// No description provided for @importApkgCorrupted.
  ///
  /// In pt, this message translates to:
  /// **'o banco do Anki está corrompido'**
  String get importApkgCorrupted;

  /// No description provided for @importApkgBadCompression.
  ///
  /// In pt, this message translates to:
  /// **'o banco do Anki não pôde ser descomprimido'**
  String get importApkgBadCompression;

  /// No description provided for @importApkgUnknownVersion.
  ///
  /// In pt, this message translates to:
  /// **'versão do Anki desconhecida: {detail}'**
  String importApkgUnknownVersion(String detail);

  /// No description provided for @importApkgNoCards.
  ///
  /// In pt, this message translates to:
  /// **'nenhum cartão para importar'**
  String get importApkgNoCards;

  /// No description provided for @errorAnkiFieldsMissing.
  ///
  /// In pt, this message translates to:
  /// **'Escolha os campos de Frente e Verso.'**
  String get errorAnkiFieldsMissing;

  /// No description provided for @errorCatalogAlreadyAdded.
  ///
  /// In pt, this message translates to:
  /// **'Este deck já foi adicionado.'**
  String get errorCatalogAlreadyAdded;

  /// No description provided for @ankiImportTitle.
  ///
  /// In pt, this message translates to:
  /// **'Importar do Anki'**
  String get ankiImportTitle;

  /// No description provided for @ankiFieldNone.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum'**
  String get ankiFieldNone;

  /// No description provided for @ankiImportConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Importar cartões'**
  String get ankiImportConfirm;

  /// No description provided for @ankiImporting.
  ///
  /// In pt, this message translates to:
  /// **'Importando…'**
  String get ankiImporting;

  /// No description provided for @ankiImportFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível importar. Nenhum dado foi alterado.'**
  String get ankiImportFailed;

  /// No description provided for @ankiImportResult.
  ///
  /// In pt, this message translates to:
  /// **'Importados: {cards, plural, =1{1 cartão} other{{cards} cartões}} em {decks, plural, =1{1 deck} other{{decks} decks}}. Ignorados: {ignored}.'**
  String ankiImportResult(int cards, int decks, int ignored);

  /// No description provided for @importLessonNotLesson.
  ///
  /// In pt, this message translates to:
  /// **'o arquivo não é uma lição'**
  String get importLessonNotLesson;

  /// No description provided for @importLessonMissingTitle.
  ///
  /// In pt, this message translates to:
  /// **'a lição não tem título'**
  String get importLessonMissingTitle;

  /// No description provided for @importLessonMissingWords.
  ///
  /// In pt, this message translates to:
  /// **'a lição não tem palavras'**
  String get importLessonMissingWords;

  /// No description provided for @importLessonInvalidWord.
  ///
  /// In pt, this message translates to:
  /// **'palavra {detail} inválida'**
  String importLessonInvalidWord(String detail);

  /// No description provided for @importLessonWordFieldsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'palavra {detail} sem escrita, kana ou tradução'**
  String importLessonWordFieldsEmpty(String detail);

  /// No description provided for @lessonsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lições'**
  String get lessonsTitle;

  /// No description provided for @lessonWordCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 palavra} other{{count} palavras}}'**
  String lessonWordCount(int count);

  /// No description provided for @lessonCompleted.
  ///
  /// In pt, this message translates to:
  /// **'Concluída'**
  String get lessonCompleted;

  /// No description provided for @lessonProgress.
  ///
  /// In pt, this message translates to:
  /// **'Palavra {current} de {total}'**
  String lessonProgress(int current, int total);

  /// No description provided for @lessonNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima'**
  String get lessonNext;

  /// No description provided for @lessonTapToReveal.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver a leitura'**
  String get lessonTapToReveal;

  /// No description provided for @exerciseTitle.
  ///
  /// In pt, this message translates to:
  /// **'Exercício'**
  String get exerciseTitle;

  /// No description provided for @exerciseQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Qual é a tradução?'**
  String get exerciseQuestion;

  /// No description provided for @exerciseContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get exerciseContinue;

  /// No description provided for @exerciseScore.
  ///
  /// In pt, this message translates to:
  /// **'Acertos: {correct}, Erros: {wrong}'**
  String exerciseScore(int correct, int wrong);

  /// No description provided for @exerciseLessonDone.
  ///
  /// In pt, this message translates to:
  /// **'Lição concluída'**
  String get exerciseLessonDone;

  /// No description provided for @exerciseBackToLessons.
  ///
  /// In pt, this message translates to:
  /// **'Voltar às lições'**
  String get exerciseBackToLessons;

  /// No description provided for @settingsReading.
  ///
  /// In pt, this message translates to:
  /// **'Leitura'**
  String get settingsReading;

  /// No description provided for @settingsShowRomaji.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar romaji'**
  String get settingsShowRomaji;

  /// No description provided for @settingsShowKana.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar kana'**
  String get settingsShowKana;

  /// No description provided for @settingsCredits.
  ///
  /// In pt, this message translates to:
  /// **'Créditos'**
  String get settingsCredits;

  /// No description provided for @creditsIntro.
  ///
  /// In pt, this message translates to:
  /// **'O conteúdo das lições vem destas fontes abertas.'**
  String get creditsIntro;

  /// No description provided for @creditsLicense.
  ///
  /// In pt, this message translates to:
  /// **'Licença: {license}'**
  String creditsLicense(String license);

  /// No description provided for @generateLesson.
  ///
  /// In pt, this message translates to:
  /// **'Gerar lição com Claude'**
  String get generateLesson;

  /// No description provided for @generateFromPdf.
  ///
  /// In pt, this message translates to:
  /// **'A partir de um PDF'**
  String get generateFromPdf;

  /// No description provided for @generateFromTheme.
  ///
  /// In pt, this message translates to:
  /// **'Sobre um tema'**
  String get generateFromTheme;

  /// No description provided for @generateFromProgress.
  ///
  /// In pt, this message translates to:
  /// **'A partir do meu progresso'**
  String get generateFromProgress;

  /// No description provided for @generatePromptCopied.
  ///
  /// In pt, this message translates to:
  /// **'Prompt copiado. Cole no Claude e anexe o seu material.'**
  String get generatePromptCopied;

  /// No description provided for @generateClaudeFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o Claude. O prompt está copiado.'**
  String get generateClaudeFailed;

  /// No description provided for @lessonImported.
  ///
  /// In pt, this message translates to:
  /// **'Lição importada: {title}'**
  String lessonImported(String title);

  /// No description provided for @catalogTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conteúdo pronto'**
  String get catalogTitle;

  /// No description provided for @catalogHiraganaName.
  ///
  /// In pt, this message translates to:
  /// **'Hiragana'**
  String get catalogHiraganaName;

  /// No description provided for @catalogHiraganaDescription.
  ///
  /// In pt, this message translates to:
  /// **'Aprenda a ler os 104 sons do hiragana.'**
  String get catalogHiraganaDescription;

  /// No description provided for @catalogKatakanaName.
  ///
  /// In pt, this message translates to:
  /// **'Katakana'**
  String get catalogKatakanaName;

  /// No description provided for @catalogKatakanaDescription.
  ///
  /// In pt, this message translates to:
  /// **'Aprenda a ler os 104 sons do katakana.'**
  String get catalogKatakanaDescription;

  /// No description provided for @catalogKanjiName.
  ///
  /// In pt, this message translates to:
  /// **'Kanji básicos'**
  String get catalogKanjiName;

  /// No description provided for @catalogKanjiDescription.
  ///
  /// In pt, this message translates to:
  /// **'Os 100 kanji mais usados, com significado, leituras e exemplo.'**
  String get catalogKanjiDescription;

  /// No description provided for @catalogCardCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 cartão} other{{count} cartões}}'**
  String catalogCardCount(int count);

  /// No description provided for @catalogAdd.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get catalogAdd;

  /// No description provided for @catalogAlreadyAdded.
  ///
  /// In pt, this message translates to:
  /// **'Já adicionado'**
  String get catalogAlreadyAdded;

  /// No description provided for @catalogDeckAdded.
  ///
  /// In pt, this message translates to:
  /// **'Deck adicionado: {name}'**
  String catalogDeckAdded(String name);

  /// No description provided for @catalogAddFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível adicionar o deck.'**
  String get catalogAddFailed;

  /// No description provided for @errorKanaQuizNoRows.
  ///
  /// In pt, this message translates to:
  /// **'Marque ao menos uma linha.'**
  String get errorKanaQuizNoRows;

  /// No description provided for @kanaTitle.
  ///
  /// In pt, this message translates to:
  /// **'Kana'**
  String get kanaTitle;

  /// No description provided for @kanaSourceCombined.
  ///
  /// In pt, this message translates to:
  /// **'Somados'**
  String get kanaSourceCombined;

  /// No description provided for @kanaSourceReview.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get kanaSourceReview;

  /// No description provided for @kanaQuiz.
  ///
  /// In pt, this message translates to:
  /// **'Quiz'**
  String get kanaQuiz;

  /// No description provided for @kanaGroupAll.
  ///
  /// In pt, this message translates to:
  /// **'Geral'**
  String get kanaGroupAll;

  /// No description provided for @kanaGroupBasic.
  ///
  /// In pt, this message translates to:
  /// **'Básicos'**
  String get kanaGroupBasic;

  /// No description provided for @kanaGroupVoiced.
  ///
  /// In pt, this message translates to:
  /// **'Com ゛ e ゜'**
  String get kanaGroupVoiced;

  /// No description provided for @kanaGroupCombo.
  ///
  /// In pt, this message translates to:
  /// **'Combinações'**
  String get kanaGroupCombo;

  /// No description provided for @kanaGroupExtra.
  ///
  /// In pt, this message translates to:
  /// **'Extras'**
  String get kanaGroupExtra;

  /// No description provided for @kanaStatusNew.
  ///
  /// In pt, this message translates to:
  /// **'Novo'**
  String get kanaStatusNew;

  /// No description provided for @kanaStatusLearning.
  ///
  /// In pt, this message translates to:
  /// **'Aprendendo'**
  String get kanaStatusLearning;

  /// No description provided for @kanaStatusLearned.
  ///
  /// In pt, this message translates to:
  /// **'Aprendido'**
  String get kanaStatusLearned;

  /// No description provided for @kanaProgressCounts.
  ///
  /// In pt, this message translates to:
  /// **'{learned} aprendidos · {learning} aprendendo · de {total}'**
  String kanaProgressCounts(int learned, int learning, int total);

  /// No description provided for @kanaDeckMissing.
  ///
  /// In pt, this message translates to:
  /// **'O deck {name} ainda não foi adicionado'**
  String kanaDeckMissing(String name);

  /// No description provided for @kanaAddDeck.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar deck'**
  String get kanaAddDeck;

  /// No description provided for @kanaReviewDeck.
  ///
  /// In pt, this message translates to:
  /// **'Revisar deck'**
  String get kanaReviewDeck;

  /// No description provided for @kanaSignDoubleConsonant.
  ///
  /// In pt, this message translates to:
  /// **'Dobra a consoante seguinte'**
  String get kanaSignDoubleConsonant;

  /// No description provided for @kanaSignLongVowel.
  ///
  /// In pt, this message translates to:
  /// **'Alonga a vogal anterior'**
  String get kanaSignLongVowel;

  /// No description provided for @kanaExamples.
  ///
  /// In pt, this message translates to:
  /// **'Exemplos'**
  String get kanaExamples;

  /// No description provided for @kanaQuizSetupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o que treinar'**
  String get kanaQuizSetupTitle;

  /// No description provided for @kanaQuizSelectGroup.
  ///
  /// In pt, this message translates to:
  /// **'Marcar todo o grupo'**
  String get kanaQuizSelectGroup;

  /// No description provided for @kanaQuizStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get kanaQuizStart;

  /// No description provided for @kanaQuizProgress.
  ///
  /// In pt, this message translates to:
  /// **'Pergunta {current} de {total}'**
  String kanaQuizProgress(int current, int total);

  /// No description provided for @kanaQuizCorrect.
  ///
  /// In pt, this message translates to:
  /// **'Certo!'**
  String get kanaQuizCorrect;

  /// No description provided for @kanaQuizWrong.
  ///
  /// In pt, this message translates to:
  /// **'Errado'**
  String get kanaQuizWrong;

  /// No description provided for @kanaQuizContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get kanaQuizContinue;

  /// No description provided for @kanaQuizScore.
  ///
  /// In pt, this message translates to:
  /// **'Acertou {correct} de {total}'**
  String kanaQuizScore(int correct, int total);

  /// No description provided for @kanaQuizMistakes.
  ///
  /// In pt, this message translates to:
  /// **'Errados'**
  String get kanaQuizMistakes;

  /// No description provided for @kanaQuizPlayAgain.
  ///
  /// In pt, this message translates to:
  /// **'Jogar de novo'**
  String get kanaQuizPlayAgain;

  /// No description provided for @kanaQuizBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get kanaQuizBack;

  /// No description provided for @listen.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir'**
  String get listen;

  /// No description provided for @listenSlow.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir devagar'**
  String get listenSlow;

  /// No description provided for @speechNoVoiceTitle.
  ///
  /// In pt, this message translates to:
  /// **'A voz em japonês não está instalada neste aparelho.'**
  String get speechNoVoiceTitle;

  /// No description provided for @speechStepsAndroid.
  ///
  /// In pt, this message translates to:
  /// **'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > ⚙ do mecanismo > Instalar dados de voz > Japonês'**
  String get speechStepsAndroid;

  /// No description provided for @speechStepsWindows.
  ///
  /// In pt, this message translates to:
  /// **'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês'**
  String get speechStepsWindows;

  /// No description provided for @speechStepsLinux.
  ///
  /// In pt, this message translates to:
  /// **'Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001'**
  String get speechStepsLinux;

  /// No description provided for @speak.
  ///
  /// In pt, this message translates to:
  /// **'Falar'**
  String get speak;

  /// No description provided for @speakNoEligible.
  ///
  /// In pt, this message translates to:
  /// **'Revise alguns cartões com japonês deste deck antes de praticar a fala.'**
  String get speakNoEligible;

  /// No description provided for @speakWordCounter.
  ///
  /// In pt, this message translates to:
  /// **'Palavra {current} de {total}'**
  String speakWordCounter(int current, int total);

  /// No description provided for @speakMicrophone.
  ///
  /// In pt, this message translates to:
  /// **'Microfone'**
  String get speakMicrophone;

  /// No description provided for @speakListening.
  ///
  /// In pt, this message translates to:
  /// **'Ouvindo…'**
  String get speakListening;

  /// No description provided for @speakHeard.
  ///
  /// In pt, this message translates to:
  /// **'Ouvido:'**
  String get speakHeard;

  /// No description provided for @speakBest.
  ///
  /// In pt, this message translates to:
  /// **'Melhor: {percent}%'**
  String speakBest(int percent);

  /// No description provided for @speakNoSpeech.
  ///
  /// In pt, this message translates to:
  /// **'Não ouvi nada. Tente de novo.'**
  String get speakNoSpeech;

  /// No description provided for @speakMicTitle.
  ///
  /// In pt, this message translates to:
  /// **'O app precisa do microfone para ouvir você.'**
  String get speakMicTitle;

  /// No description provided for @speakMicStepsAndroid.
  ///
  /// In pt, this message translates to:
  /// **'Configurações > Apps > Diving Down > Permissões > Microfone'**
  String get speakMicStepsAndroid;

  /// No description provided for @speakMicStepsWindows.
  ///
  /// In pt, this message translates to:
  /// **'Configurações > Privacidade e segurança > Microfone'**
  String get speakMicStepsWindows;

  /// No description provided for @speakMicStepsLinux.
  ///
  /// In pt, this message translates to:
  /// **'O reconhecimento de fala ainda não funciona no Linux.'**
  String get speakMicStepsLinux;

  /// No description provided for @speakUnavailableTitle.
  ///
  /// In pt, this message translates to:
  /// **'O reconhecimento de fala em japonês não está disponível neste aparelho.'**
  String get speakUnavailableTitle;

  /// No description provided for @speakRecognizerStepsAndroid.
  ///
  /// In pt, this message translates to:
  /// **'Configurações > Sistema > Idiomas e entrada > Reconhecimento de fala no dispositivo > Japonês'**
  String get speakRecognizerStepsAndroid;

  /// No description provided for @speakRecognizerStepsWindows.
  ///
  /// In pt, this message translates to:
  /// **'Configurações > Hora e idioma > Idioma e região > Japonês > Opções de idioma > Reconhecimento de fala'**
  String get speakRecognizerStepsWindows;

  /// No description provided for @speakRecognizerStepsLinux.
  ///
  /// In pt, this message translates to:
  /// **'O reconhecimento de fala ainda não funciona no Linux.'**
  String get speakRecognizerStepsLinux;

  /// No description provided for @speakOnline.
  ///
  /// In pt, this message translates to:
  /// **'Usando o reconhecimento online: precisa de internet.'**
  String get speakOnline;

  /// No description provided for @speakNoInternet.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet. O reconhecimento de japonês deste aparelho precisa de conexão.'**
  String get speakNoInternet;

  /// No description provided for @speakNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima'**
  String get speakNext;

  /// No description provided for @speakResult.
  ///
  /// In pt, this message translates to:
  /// **'Resultado'**
  String get speakResult;

  /// No description provided for @speakAverage.
  ///
  /// In pt, this message translates to:
  /// **'Média'**
  String get speakAverage;

  /// No description provided for @navHome.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get navHome;

  /// No description provided for @navDecks.
  ///
  /// In pt, this message translates to:
  /// **'Decks'**
  String get navDecks;

  /// No description provided for @lobbyToday.
  ///
  /// In pt, this message translates to:
  /// **'Hoje'**
  String get lobbyToday;

  /// No description provided for @lobbyCardsWord.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{cartão} other{cartões}}'**
  String lobbyCardsWord(int count);

  /// No description provided for @lobbySeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get lobbySeeAll;

  /// No description provided for @lobbyUpToDate.
  ///
  /// In pt, this message translates to:
  /// **'em dia'**
  String get lobbyUpToDate;

  /// No description provided for @lobbyActivities.
  ///
  /// In pt, this message translates to:
  /// **'Atividades'**
  String get lobbyActivities;

  /// No description provided for @lobbyKanaQuiz.
  ///
  /// In pt, this message translates to:
  /// **'Quiz de kana'**
  String get lobbyKanaQuiz;

  /// No description provided for @lobbySpeakingRound.
  ///
  /// In pt, this message translates to:
  /// **'Rodada de fala'**
  String get lobbySpeakingRound;

  /// No description provided for @lobbyContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get lobbyContinue;

  /// No description provided for @lobbyKanjiOfDay.
  ///
  /// In pt, this message translates to:
  /// **'Kanji do dia'**
  String get lobbyKanjiOfDay;

  /// No description provided for @lobbyKanjiMeaning.
  ///
  /// In pt, this message translates to:
  /// **'Significado'**
  String get lobbyKanjiMeaning;

  /// No description provided for @lobbyKanjiReading.
  ///
  /// In pt, this message translates to:
  /// **'Leitura'**
  String get lobbyKanjiReading;

  /// No description provided for @lobbyKanjiExample.
  ///
  /// In pt, this message translates to:
  /// **'Palavra de exemplo'**
  String get lobbyKanjiExample;

  /// No description provided for @lobbyWelcome.
  ///
  /// In pt, this message translates to:
  /// **'Boas-vindas! Por onde você quer começar?'**
  String get lobbyWelcome;

  /// No description provided for @lobbyReviewNextDeck.
  ///
  /// In pt, this message translates to:
  /// **'Revisar o próximo deck'**
  String get lobbyReviewNextDeck;

  /// No description provided for @lobbyNextDeck.
  ///
  /// In pt, this message translates to:
  /// **'{name}: {count, plural, =1{1 cartão} other{{count} cartões}} para hoje'**
  String lobbyNextDeck(String name, int count);

  /// No description provided for @lobbyBackToHome.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get lobbyBackToHome;

  /// No description provided for @lobbyChooseDeck.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o deck'**
  String get lobbyChooseDeck;

  /// No description provided for @lobbyNoJapaneseDeck.
  ///
  /// In pt, this message translates to:
  /// **'Crie ou importe um deck em japonês para usar a rodada de fala.'**
  String get lobbyNoJapaneseDeck;

  /// Data do cabeçalho no Windows (LOBBY-51). weekday é DateTime.weekday (1 = segunda).
  ///
  /// In pt, this message translates to:
  /// **'{weekday, select, 1{Segunda} 2{Terça} 3{Quarta} 4{Quinta} 5{Sexta} 6{Sábado} other{Domingo}}, {date}'**
  String lobbyDate(String weekday, DateTime date);

  /// No description provided for @writingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escrever'**
  String get writingTitle;

  /// No description provided for @writingUndoStroke.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer traço'**
  String get writingUndoStroke;

  /// No description provided for @writingClear.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get writingClear;

  /// No description provided for @writingOfflineNotice.
  ///
  /// In pt, this message translates to:
  /// **'Sem internet: reconhecimento offline.'**
  String get writingOfflineNotice;

  /// No description provided for @writingHideTranslations.
  ///
  /// In pt, this message translates to:
  /// **'Esconder traduções'**
  String get writingHideTranslations;

  /// No description provided for @writingTapToReveal.
  ///
  /// In pt, this message translates to:
  /// **'Toque para ver'**
  String get writingTapToReveal;

  /// No description provided for @writingReadings.
  ///
  /// In pt, this message translates to:
  /// **'Leituras em kana'**
  String get writingReadings;

  /// No description provided for @writingRomaji.
  ///
  /// In pt, this message translates to:
  /// **'Leituras em romaji'**
  String get writingRomaji;

  /// No description provided for @writingMeaning.
  ///
  /// In pt, this message translates to:
  /// **'Significado'**
  String get writingMeaning;

  /// No description provided for @writingMeaningEnglish.
  ///
  /// In pt, this message translates to:
  /// **'Significado (inglês)'**
  String get writingMeaningEnglish;

  /// No description provided for @writingNoData.
  ///
  /// In pt, this message translates to:
  /// **'Sem leitura e significado no app para este kanji.'**
  String get writingNoData;

  /// No description provided for @writingStrokeOrder.
  ///
  /// In pt, this message translates to:
  /// **'Ordem dos traços'**
  String get writingStrokeOrder;

  /// No description provided for @writingBackspace.
  ///
  /// In pt, this message translates to:
  /// **'Apagar'**
  String get writingBackspace;

  /// No description provided for @writingClearSentence.
  ///
  /// In pt, this message translates to:
  /// **'Limpar frase'**
  String get writingClearSentence;

  /// No description provided for @writingTranslate.
  ///
  /// In pt, this message translates to:
  /// **'Traduzir frase'**
  String get writingTranslate;

  /// No description provided for @writingOpenTranslator.
  ///
  /// In pt, this message translates to:
  /// **'Abrir no Google Tradutor'**
  String get writingOpenTranslator;

  /// No description provided for @writingTranslateFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível traduzir agora. Confira a internet.'**
  String get writingTranslateFailed;

  /// No description provided for @writingOpenTranslatorFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir o tradutor.'**
  String get writingOpenTranslatorFailed;

  /// No description provided for @writingEnglishTag.
  ///
  /// In pt, this message translates to:
  /// **'(inglês)'**
  String get writingEnglishTag;

  /// No description provided for @writingReplay.
  ///
  /// In pt, this message translates to:
  /// **'Repetir'**
  String get writingReplay;

  /// No description provided for @writingPrevious.
  ///
  /// In pt, this message translates to:
  /// **'Anterior'**
  String get writingPrevious;

  /// No description provided for @writingNext.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get writingNext;

  /// No description provided for @writingStrokeStep.
  ///
  /// In pt, this message translates to:
  /// **'{shown} de {total}'**
  String writingStrokeStep(int shown, int total);

  /// No description provided for @writingPractice.
  ///
  /// In pt, this message translates to:
  /// **'Praticar'**
  String get writingPractice;

  /// No description provided for @writingOutOfOrder.
  ///
  /// In pt, this message translates to:
  /// **'Fora da ordem: esse é o traço {n}.'**
  String writingOutOfOrder(int n);

  /// No description provided for @writingReversed.
  ///
  /// In pt, this message translates to:
  /// **'Sentido invertido.'**
  String get writingReversed;

  /// No description provided for @writingTryAgain.
  ///
  /// In pt, this message translates to:
  /// **'Tente de novo.'**
  String get writingTryAgain;

  /// No description provided for @writingDone.
  ///
  /// In pt, this message translates to:
  /// **'Pronto!'**
  String get writingDone;

  /// No description provided for @writingPracticeErrors.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Nenhum erro} =1{1 erro} other{{count} erros}}'**
  String writingPracticeErrors(int count);

  /// No description provided for @writingPracticeAgain.
  ///
  /// In pt, this message translates to:
  /// **'Praticar de novo'**
  String get writingPracticeAgain;

  /// No description provided for @writingHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get writingHistory;

  /// No description provided for @writingHistoryKanji.
  ///
  /// In pt, this message translates to:
  /// **'Kanji'**
  String get writingHistoryKanji;

  /// No description provided for @writingHistorySentences.
  ///
  /// In pt, this message translates to:
  /// **'Frases'**
  String get writingHistorySentences;

  /// No description provided for @writingHistorySearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar'**
  String get writingHistorySearch;

  /// No description provided for @writingAddToDeck.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar ao deck'**
  String get writingAddToDeck;

  /// No description provided for @writingAddedToDeck.
  ///
  /// In pt, this message translates to:
  /// **'{count} kanji adicionados ao deck Kanji escritos.'**
  String writingAddedToDeck(int count);

  /// No description provided for @writingHistoryEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum kanji escrito ainda.'**
  String get writingHistoryEmpty;

  /// No description provided for @writingHistoryNotFound.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado.'**
  String get writingHistoryNotFound;

  /// No description provided for @writingSentencesEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma frase ainda.'**
  String get writingSentencesEmpty;

  /// No description provided for @writingHistoryCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 vez} other{{count} vezes}} · {date}'**
  String writingHistoryCount(int count, String date);

  /// No description provided for @listenRound.
  ///
  /// In pt, this message translates to:
  /// **'Rodada de ouvir'**
  String get listenRound;

  /// No description provided for @lobbyListen.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir'**
  String get lobbyListen;

  /// No description provided for @listenWordOf.
  ///
  /// In pt, this message translates to:
  /// **'Palavra {current} de {total}'**
  String listenWordOf(int current, int total);

  /// No description provided for @listenAgain.
  ///
  /// In pt, this message translates to:
  /// **'Ouvir de novo'**
  String get listenAgain;

  /// No description provided for @listenScore.
  ///
  /// In pt, this message translates to:
  /// **'{correct} de {total} acertos'**
  String listenScore(int correct, int total);

  /// No description provided for @listenWrongWords.
  ///
  /// In pt, this message translates to:
  /// **'Palavras erradas'**
  String get listenWrongWords;

  /// No description provided for @listenNoEligible.
  ///
  /// In pt, this message translates to:
  /// **'Este deck não tem palavras para ouvir.'**
  String get listenNoEligible;

  /// No description provided for @listenNeedMeanings.
  ///
  /// In pt, this message translates to:
  /// **'Este deck precisa de pelo menos 2 significados diferentes.'**
  String get listenNeedMeanings;

  /// No description provided for @lobbyNoJapaneseDeckListen.
  ///
  /// In pt, this message translates to:
  /// **'Crie ou importe um deck em japonês para usar a rodada de ouvir.'**
  String get lobbyNoJapaneseDeckListen;

  /// No description provided for @streakDays.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 dias seguidos} =1{1 dia seguido} other{{count} dias seguidos}}'**
  String streakDays(int count);

  /// No description provided for @streakBest.
  ///
  /// In pt, this message translates to:
  /// **'Recorde: {count, plural, =0{0 dias} =1{1 dia} other{{count} dias}}'**
  String streakBest(int count);

  /// No description provided for @streakKeep.
  ///
  /// In pt, this message translates to:
  /// **'Estude hoje para manter a sequência'**
  String get streakKeep;

  /// No description provided for @statsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Estatísticas'**
  String get statsTitle;

  /// No description provided for @statsAllDecks.
  ///
  /// In pt, this message translates to:
  /// **'Todos os decks'**
  String get statsAllDecks;

  /// No description provided for @statsLast30Days.
  ///
  /// In pt, this message translates to:
  /// **'Últimos 30 dias'**
  String get statsLast30Days;

  /// No description provided for @statsAnswers.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{0 respostas} =1{1 resposta} other{{count} respostas}}'**
  String statsAnswers(int count);

  /// value é a porcentagem ("87%") ou "—" sem respostas.
  ///
  /// In pt, this message translates to:
  /// **'Acerto: {value}'**
  String statsAccuracy(String value);

  /// No description provided for @statsCardStates.
  ///
  /// In pt, this message translates to:
  /// **'Estado dos cartões'**
  String get statsCardStates;

  /// No description provided for @statsNew.
  ///
  /// In pt, this message translates to:
  /// **'Novos'**
  String get statsNew;

  /// No description provided for @statsLearning.
  ///
  /// In pt, this message translates to:
  /// **'Aprendendo'**
  String get statsLearning;

  /// No description provided for @statsMature.
  ///
  /// In pt, this message translates to:
  /// **'Maduros'**
  String get statsMature;

  /// No description provided for @statsNext7Days.
  ///
  /// In pt, this message translates to:
  /// **'Próximos 7 dias'**
  String get statsNext7Days;

  /// No description provided for @reminderTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lembrete diário'**
  String get reminderTitle;

  /// No description provided for @reminderTime.
  ///
  /// In pt, this message translates to:
  /// **'Horário'**
  String get reminderTime;

  /// No description provided for @reminderDenied.
  ///
  /// In pt, this message translates to:
  /// **'Sem permissão de notificação. Libere nas configurações do Android.'**
  String get reminderDenied;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In pt, this message translates to:
  /// **'Você ainda não estudou japonês hoje.'**
  String get reminderNotificationBody;

  /// No description provided for @typeRound.
  ///
  /// In pt, this message translates to:
  /// **'Rodada de digitar'**
  String get typeRound;

  /// No description provided for @deckActivities.
  ///
  /// In pt, this message translates to:
  /// **'Atividades'**
  String get deckActivities;

  /// No description provided for @lobbyType.
  ///
  /// In pt, this message translates to:
  /// **'Digitar'**
  String get lobbyType;

  /// No description provided for @typeHint.
  ///
  /// In pt, this message translates to:
  /// **'Digite a leitura'**
  String get typeHint;

  /// No description provided for @typeCheck.
  ///
  /// In pt, this message translates to:
  /// **'Conferir'**
  String get typeCheck;

  /// No description provided for @typeDontKnow.
  ///
  /// In pt, this message translates to:
  /// **'Não sei'**
  String get typeDontKnow;

  /// No description provided for @typeYouTyped.
  ///
  /// In pt, this message translates to:
  /// **'Você digitou: {typed}'**
  String typeYouTyped(String typed);

  /// No description provided for @typeReadings.
  ///
  /// In pt, this message translates to:
  /// **'Leitura: {readings}'**
  String typeReadings(String readings);

  /// No description provided for @typeMeaning.
  ///
  /// In pt, this message translates to:
  /// **'Significado: {meaning}'**
  String typeMeaning(String meaning);

  /// No description provided for @typeNoEligible.
  ///
  /// In pt, this message translates to:
  /// **'Este deck não tem palavras com kanji já revisadas para digitar.'**
  String get typeNoEligible;

  /// No description provided for @lobbyNoJapaneseDeckType.
  ///
  /// In pt, this message translates to:
  /// **'Crie ou importe um deck em japonês para usar a rodada de digitar.'**
  String get lobbyNoJapaneseDeckType;

  /// No description provided for @syncTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sincronização'**
  String get syncTitle;

  /// No description provided for @syncConnectGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Conectar ao Google Drive'**
  String get syncConnectGoogle;

  /// No description provided for @syncConnecting.
  ///
  /// In pt, this message translates to:
  /// **'Abrindo o login do Google…'**
  String get syncConnecting;

  /// No description provided for @syncConnectedAs.
  ///
  /// In pt, this message translates to:
  /// **'Conectado ao Google Drive como {email}'**
  String syncConnectedAs(String email);

  /// No description provided for @syncNow.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizar agora'**
  String get syncNow;

  /// No description provided for @syncRunning.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizando…'**
  String get syncRunning;

  /// No description provided for @syncDone.
  ///
  /// In pt, this message translates to:
  /// **'Sincronizado.'**
  String get syncDone;

  /// when é a data e a hora local.
  ///
  /// In pt, this message translates to:
  /// **'Última sincronização: {when}'**
  String syncLast(String when);

  /// No description provided for @syncDisconnect.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar'**
  String get syncDisconnect;

  /// No description provided for @syncDisconnectTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desconectar do Google Drive?'**
  String get syncDisconnectTitle;

  /// No description provided for @syncDisconnectBody.
  ///
  /// In pt, this message translates to:
  /// **'O app para de sincronizar. Os dados deste aparelho e o arquivo na nuvem continuam.'**
  String get syncDisconnectBody;

  /// No description provided for @syncConnectFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível conectar ao Google Drive.'**
  String get syncConnectFailed;

  /// No description provided for @syncNeedsLogin.
  ///
  /// In pt, this message translates to:
  /// **'Entre de novo no Google Drive.'**
  String get syncNeedsLogin;

  /// No description provided for @syncUnavailable.
  ///
  /// In pt, this message translates to:
  /// **'O Google Drive não está disponível nesta versão do app.'**
  String get syncUnavailable;

  /// No description provided for @syncErrorOffline.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Tenta de novo na próxima vez.'**
  String get syncErrorOffline;

  /// No description provided for @syncErrorNewerVersion.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo na nuvem é de uma versão mais nova do app. Atualize o app.'**
  String get syncErrorNewerVersion;

  /// No description provided for @syncErrorDamaged.
  ///
  /// In pt, this message translates to:
  /// **'O arquivo na nuvem está danificado.'**
  String get syncErrorDamaged;

  /// No description provided for @syncErrorNoSpace.
  ///
  /// In pt, this message translates to:
  /// **'Seu Google Drive está sem espaço.'**
  String get syncErrorNoSpace;

  /// when é a data e a hora local.
  ///
  /// In pt, this message translates to:
  /// **'Backup salvo antes de sincronizar: {when}'**
  String syncBackupSaved(String when);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
