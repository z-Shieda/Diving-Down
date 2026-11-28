// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Diving Down';

  @override
  String get decksTitle => 'Meus decks';

  @override
  String get noDecksYet => 'Nenhum deck ainda';

  @override
  String get createDeck => 'Criar deck';

  @override
  String get deckName => 'Nome';

  @override
  String get deckLanguage => 'Idioma';

  @override
  String get languageJa => 'Japonês';

  @override
  String get languageEn => 'Inglês';

  @override
  String get languagePt => 'Português';

  @override
  String get save => 'Salvar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Apagar';

  @override
  String get edit => 'Editar';

  @override
  String get rename => 'Renomear';

  @override
  String get renameDeck => 'Renomear deck';

  @override
  String deleteDeckQuestion(String name) {
    return 'Apagar o deck \"$name\" com os cartões e revisões?';
  }

  @override
  String get errorDeckNameEmpty => 'O deck precisa de um nome.';

  @override
  String get errorDeckLanguageMissing => 'Escolha o idioma do deck.';

  @override
  String get errorDeckNameTaken => 'Já existe um deck com esse nome.';

  @override
  String get errorCardFieldsEmpty => 'Frente e verso são obrigatórios.';

  @override
  String get errorDeckEmpty => 'Este deck não tem cartões.';

  @override
  String errorInvalidFile(String reason) {
    return 'Arquivo inválido: $reason';
  }

  @override
  String get settings => 'Configurações';

  @override
  String get interfaceLanguage => 'Idioma da interface';

  @override
  String get settingsPortuguese => 'Português';

  @override
  String get settingsEnglish => 'English';

  @override
  String get noCardsYet => 'Nenhum cartão ainda';

  @override
  String get addCard => 'Adicionar cartão';

  @override
  String get editCard => 'Editar cartão';

  @override
  String get cardFront => 'Frente';

  @override
  String get cardBack => 'Verso';

  @override
  String get cardReading => 'Leitura';

  @override
  String get deleteCardQuestion => 'Apagar este cartão e as revisões dele?';

  @override
  String get review => 'Revisar';

  @override
  String get showBack => 'Mostrar verso';

  @override
  String get sessionFinished => 'Sessão encerrada';

  @override
  String score(int correct, int wrong) {
    return 'Acertos: $correct, Erros: $wrong';
  }

  @override
  String get done => 'Concluir';

  @override
  String get exportDeck => 'Exportar';

  @override
  String get importDeck => 'Importar';

  @override
  String get deckExported => 'Deck exportado.';

  @override
  String deckImported(String name) {
    return 'Deck importado: $name';
  }

  @override
  String get importNotJson => 'o arquivo não é JSON';

  @override
  String get importNotObject => 'o arquivo não é um objeto JSON';

  @override
  String importUnknownVersion(String detail) {
    return 'versão de formato desconhecida: $detail';
  }

  @override
  String get importMissingDeck => 'falta o deck';

  @override
  String get importMissingName => 'o deck não tem nome';

  @override
  String importUnknownLanguage(String detail) {
    return 'idioma desconhecido: $detail';
  }

  @override
  String get importMissingCards => 'falta a lista de cartões';

  @override
  String importInvalidCard(String detail) {
    return 'cartão $detail inválido';
  }

  @override
  String importCardFieldsEmpty(String detail) {
    return 'cartão $detail sem frente ou verso';
  }

  @override
  String importInvalidReading(String detail) {
    return 'cartão $detail com leitura inválida';
  }

  @override
  String get importMissingReviews => 'falta a lista de revisões';

  @override
  String importInvalidReview(String detail) {
    return 'revisão $detail inválida';
  }

  @override
  String importReviewCardMissing(String detail) {
    return 'revisão $detail aponta para um cartão que não existe';
  }

  @override
  String importReviewResultMissing(String detail) {
    return 'revisão $detail sem resultado';
  }

  @override
  String importReviewDateInvalid(String detail) {
    return 'revisão $detail com data inválida';
  }

  @override
  String importReviewAnswerUnknown(String detail) {
    return 'revisão $detail com resposta desconhecida';
  }

  @override
  String importReviewPracticeInvalid(String detail) {
    return 'revisão $detail com marca de treino inválida';
  }

  @override
  String importInvalidNewCardsLimit(String detail) {
    return 'limite de novos inválido: $detail';
  }

  @override
  String get gradeAgain => 'Errei';

  @override
  String get gradeHard => 'Difícil';

  @override
  String get gradeGood => 'Bom';

  @override
  String get gradeEasy => 'Fácil';

  @override
  String get nothingToReviewToday => 'Nada para revisar hoje';

  @override
  String get reviewEverything => 'Revisar tudo mesmo assim';

  @override
  String dueToday(int count) {
    return '$count para hoje';
  }

  @override
  String get errorNewCardsLimitInvalid =>
      'O limite precisa ser um número de 0 a 999.';

  @override
  String get newCardsPerDay => 'Cartões novos por dia';

  @override
  String get newCardsLimitTitle => 'Limite de cartões novos';

  @override
  String get interfaceTheme => 'Tema';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get importApkgNotZip => 'o arquivo não é um pacote do Anki';

  @override
  String get importApkgNoDatabase => 'o pacote não tem um banco do Anki';

  @override
  String get importApkgCorrupted => 'o banco do Anki está corrompido';

  @override
  String get importApkgBadCompression =>
      'o banco do Anki não pôde ser descomprimido';

  @override
  String importApkgUnknownVersion(String detail) {
    return 'versão do Anki desconhecida: $detail';
  }

  @override
  String get importApkgNoCards => 'nenhum cartão para importar';

  @override
  String get errorAnkiFieldsMissing => 'Escolha os campos de Frente e Verso.';

  @override
  String get errorCatalogAlreadyAdded => 'Este deck já foi adicionado.';

  @override
  String get ankiImportTitle => 'Importar do Anki';

  @override
  String get ankiFieldNone => 'Nenhum';

  @override
  String get ankiImportConfirm => 'Importar cartões';

  @override
  String get ankiImporting => 'Importando…';

  @override
  String get ankiImportFailed =>
      'Não foi possível importar. Nenhum dado foi alterado.';

  @override
  String ankiImportResult(int cards, int decks, int ignored) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards cartões',
      one: '1 cartão',
    );
    String _temp1 = intl.Intl.pluralLogic(
      decks,
      locale: localeName,
      other: '$decks decks',
      one: '1 deck',
    );
    return 'Importados: $_temp0 em $_temp1. Ignorados: $ignored.';
  }

  @override
  String get importLessonNotLesson => 'o arquivo não é uma lição';

  @override
  String get importLessonMissingTitle => 'a lição não tem título';

  @override
  String get importLessonMissingWords => 'a lição não tem palavras';

  @override
  String importLessonInvalidWord(String detail) {
    return 'palavra $detail inválida';
  }

  @override
  String importLessonWordFieldsEmpty(String detail) {
    return 'palavra $detail sem escrita, kana ou tradução';
  }

  @override
  String get lessonsTitle => 'Lições';

  @override
  String lessonWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras',
      one: '1 palavra',
    );
    return '$_temp0';
  }

  @override
  String get lessonCompleted => 'Concluída';

  @override
  String lessonProgress(int current, int total) {
    return 'Palavra $current de $total';
  }

  @override
  String get lessonNext => 'Próxima';

  @override
  String get lessonTapToReveal => 'Toque para ver a leitura';

  @override
  String get exerciseTitle => 'Exercício';

  @override
  String get exerciseQuestion => 'Qual é a tradução?';

  @override
  String get exerciseContinue => 'Continuar';

  @override
  String exerciseScore(int correct, int wrong) {
    return 'Acertos: $correct, Erros: $wrong';
  }

  @override
  String get exerciseLessonDone => 'Lição concluída';

  @override
  String get exerciseBackToLessons => 'Voltar às lições';

  @override
  String get settingsReading => 'Leitura';

  @override
  String get settingsShowRomaji => 'Mostrar romaji';

  @override
  String get settingsShowKana => 'Mostrar kana';

  @override
  String get settingsCredits => 'Créditos';

  @override
  String get creditsIntro => 'O conteúdo das lições vem destas fontes abertas.';

  @override
  String creditsLicense(String license) {
    return 'Licença: $license';
  }

  @override
  String get generateLesson => 'Gerar lição com Claude';

  @override
  String get generateFromPdf => 'A partir de um PDF';

  @override
  String get generateFromTheme => 'Sobre um tema';

  @override
  String get generateFromProgress => 'A partir do meu progresso';

  @override
  String get generatePromptCopied =>
      'Prompt copiado. Cole no Claude e anexe o seu material.';

  @override
  String get generateClaudeFailed =>
      'Não foi possível abrir o Claude. O prompt está copiado.';

  @override
  String lessonImported(String title) {
    return 'Lição importada: $title';
  }

  @override
  String get catalogTitle => 'Conteúdo pronto';

  @override
  String get catalogHiraganaName => 'Hiragana';

  @override
  String get catalogHiraganaDescription =>
      'Aprenda a ler os 104 sons do hiragana.';

  @override
  String get catalogKatakanaName => 'Katakana';

  @override
  String get catalogKatakanaDescription =>
      'Aprenda a ler os 104 sons do katakana.';

  @override
  String get catalogKanjiName => 'Kanji básicos';

  @override
  String get catalogKanjiDescription =>
      'Os 100 kanji mais usados, com significado, leituras e exemplo.';

  @override
  String catalogCardCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartões',
      one: '1 cartão',
    );
    return '$_temp0';
  }

  @override
  String get catalogAdd => 'Adicionar';

  @override
  String get catalogAlreadyAdded => 'Já adicionado';

  @override
  String catalogDeckAdded(String name) {
    return 'Deck adicionado: $name';
  }

  @override
  String get catalogAddFailed => 'Não foi possível adicionar o deck.';

  @override
  String get errorKanaQuizNoRows => 'Marque ao menos uma linha.';

  @override
  String get kanaTitle => 'Kana';

  @override
  String get kanaSourceCombined => 'Somados';

  @override
  String get kanaSourceReview => 'Revisão';

  @override
  String get kanaQuiz => 'Quiz';

  @override
  String get kanaGroupAll => 'Geral';

  @override
  String get kanaGroupBasic => 'Básicos';

  @override
  String get kanaGroupVoiced => 'Com ゛ e ゜';

  @override
  String get kanaGroupCombo => 'Combinações';

  @override
  String get kanaGroupExtra => 'Extras';

  @override
  String get kanaStatusNew => 'Novo';

  @override
  String get kanaStatusLearning => 'Aprendendo';

  @override
  String get kanaStatusLearned => 'Aprendido';

  @override
  String kanaProgressCounts(int learned, int learning, int total) {
    return '$learned aprendidos · $learning aprendendo · de $total';
  }

  @override
  String kanaDeckMissing(String name) {
    return 'O deck $name ainda não foi adicionado';
  }

  @override
  String get kanaAddDeck => 'Adicionar deck';

  @override
  String get kanaReviewDeck => 'Revisar deck';

  @override
  String get kanaSignDoubleConsonant => 'Dobra a consoante seguinte';

  @override
  String get kanaSignLongVowel => 'Alonga a vogal anterior';

  @override
  String get kanaExamples => 'Exemplos';

  @override
  String get kanaQuizSetupTitle => 'Escolha o que treinar';

  @override
  String get kanaQuizSelectGroup => 'Marcar todo o grupo';

  @override
  String get kanaQuizStart => 'Começar';

  @override
  String kanaQuizProgress(int current, int total) {
    return 'Pergunta $current de $total';
  }

  @override
  String get kanaQuizCorrect => 'Certo!';

  @override
  String get kanaQuizWrong => 'Errado';

  @override
  String get kanaQuizContinue => 'Continuar';

  @override
  String kanaQuizScore(int correct, int total) {
    return 'Acertou $correct de $total';
  }

  @override
  String get kanaQuizMistakes => 'Errados';

  @override
  String get kanaQuizPlayAgain => 'Jogar de novo';

  @override
  String get kanaQuizBack => 'Voltar';

  @override
  String get listen => 'Ouvir';

  @override
  String get listenSlow => 'Ouvir devagar';

  @override
  String get speechNoVoiceTitle =>
      'A voz em japonês não está instalada neste aparelho.';

  @override
  String get speechStepsAndroid =>
      'Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > ⚙ do mecanismo > Instalar dados de voz > Japonês';

  @override
  String get speechStepsWindows =>
      'Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês';

  @override
  String get speechStepsLinux =>
      'Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001';

  @override
  String get speak => 'Falar';

  @override
  String get speakNoEligible =>
      'Revise alguns cartões com japonês deste deck antes de praticar a fala.';

  @override
  String speakWordCounter(int current, int total) {
    return 'Palavra $current de $total';
  }

  @override
  String get speakMicrophone => 'Microfone';

  @override
  String get speakListening => 'Ouvindo…';

  @override
  String get speakHeard => 'Ouvido:';

  @override
  String speakBest(int percent) {
    return 'Melhor: $percent%';
  }

  @override
  String get speakNoSpeech => 'Não ouvi nada. Tente de novo.';

  @override
  String get speakMicTitle => 'O app precisa do microfone para ouvir você.';

  @override
  String get speakMicStepsAndroid =>
      'Configurações > Apps > Diving Down > Permissões > Microfone';

  @override
  String get speakMicStepsWindows =>
      'Configurações > Privacidade e segurança > Microfone';

  @override
  String get speakMicStepsLinux =>
      'O reconhecimento de fala ainda não funciona no Linux.';

  @override
  String get speakUnavailableTitle =>
      'O reconhecimento de fala em japonês não está disponível neste aparelho.';

  @override
  String get speakRecognizerStepsAndroid =>
      'Configurações > Sistema > Idiomas e entrada > Reconhecimento de fala no dispositivo > Japonês';

  @override
  String get speakRecognizerStepsWindows =>
      'Configurações > Hora e idioma > Idioma e região > Japonês > Opções de idioma > Reconhecimento de fala';

  @override
  String get speakRecognizerStepsLinux =>
      'O reconhecimento de fala ainda não funciona no Linux.';

  @override
  String get speakOnline =>
      'Usando o reconhecimento online: precisa de internet.';

  @override
  String get speakNoInternet =>
      'Sem internet. O reconhecimento de japonês deste aparelho precisa de conexão.';

  @override
  String get speakNext => 'Próxima';

  @override
  String get speakResult => 'Resultado';

  @override
  String get speakAverage => 'Média';

  @override
  String get navHome => 'Início';

  @override
  String get navDecks => 'Decks';

  @override
  String get lobbyToday => 'Hoje';

  @override
  String lobbyCardsWord(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cartões',
      one: 'cartão',
    );
    return '$_temp0';
  }

  @override
  String get lobbySeeAll => 'Ver todos';

  @override
  String get lobbyUpToDate => 'em dia';

  @override
  String get lobbyActivities => 'Atividades';

  @override
  String get lobbyKanaQuiz => 'Quiz de kana';

  @override
  String get lobbySpeakingRound => 'Rodada de fala';

  @override
  String get lobbyContinue => 'Continuar';

  @override
  String get lobbyKanjiOfDay => 'Kanji do dia';

  @override
  String get lobbyKanjiMeaning => 'Significado';

  @override
  String get lobbyKanjiReading => 'Leitura';

  @override
  String get lobbyKanjiExample => 'Palavra de exemplo';

  @override
  String get lobbyWelcome => 'Boas-vindas! Por onde você quer começar?';

  @override
  String get lobbyReviewNextDeck => 'Revisar o próximo deck';

  @override
  String lobbyNextDeck(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cartões',
      one: '1 cartão',
    );
    return '$name: $_temp0 para hoje';
  }

  @override
  String get lobbyBackToHome => 'Voltar ao início';

  @override
  String get lobbyChooseDeck => 'Escolha o deck';

  @override
  String get lobbyNoJapaneseDeck =>
      'Crie ou importe um deck em japonês para usar a rodada de fala.';

  @override
  String lobbyDate(String weekday, DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    String _temp0 = intl.Intl.selectLogic(weekday, {
      '1': 'Segunda',
      '2': 'Terça',
      '3': 'Quarta',
      '4': 'Quinta',
      '5': 'Sexta',
      '6': 'Sábado',
      'other': 'Domingo',
    });
    return '$_temp0, $dateString';
  }

  @override
  String get writingTitle => 'Escrever';

  @override
  String get writingUndoStroke => 'Desfazer traço';

  @override
  String get writingClear => 'Limpar';

  @override
  String get writingOfflineNotice => 'Sem internet: reconhecimento offline.';

  @override
  String get writingHideTranslations => 'Esconder traduções';

  @override
  String get writingTapToReveal => 'Toque para ver';

  @override
  String get writingReadings => 'Leituras em kana';

  @override
  String get writingRomaji => 'Leituras em romaji';

  @override
  String get writingMeaning => 'Significado';

  @override
  String get writingMeaningEnglish => 'Significado (inglês)';

  @override
  String get writingNoData =>
      'Sem leitura e significado no app para este kanji.';

  @override
  String get writingStrokeOrder => 'Ordem dos traços';

  @override
  String get writingBackspace => 'Apagar';

  @override
  String get writingClearSentence => 'Limpar frase';

  @override
  String get writingTranslate => 'Traduzir frase';

  @override
  String get writingOpenTranslator => 'Abrir no Google Tradutor';

  @override
  String get writingTranslateFailed =>
      'Não foi possível traduzir agora. Confira a internet.';

  @override
  String get writingOpenTranslatorFailed =>
      'Não foi possível abrir o tradutor.';

  @override
  String get writingEnglishTag => '(inglês)';

  @override
  String get writingReplay => 'Repetir';

  @override
  String get writingPrevious => 'Anterior';

  @override
  String get writingNext => 'Próximo';

  @override
  String writingStrokeStep(int shown, int total) {
    return '$shown de $total';
  }

  @override
  String get writingPractice => 'Praticar';

  @override
  String writingOutOfOrder(int n) {
    return 'Fora da ordem: esse é o traço $n.';
  }

  @override
  String get writingReversed => 'Sentido invertido.';

  @override
  String get writingTryAgain => 'Tente de novo.';

  @override
  String get writingDone => 'Pronto!';

  @override
  String writingPracticeErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros',
      one: '1 erro',
      zero: 'Nenhum erro',
    );
    return '$_temp0';
  }

  @override
  String get writingPracticeAgain => 'Praticar de novo';

  @override
  String get writingHistory => 'Histórico';

  @override
  String get writingHistoryKanji => 'Kanji';

  @override
  String get writingHistorySentences => 'Frases';

  @override
  String get writingHistorySearch => 'Buscar';

  @override
  String get writingAddToDeck => 'Adicionar ao deck';

  @override
  String writingAddedToDeck(int count) {
    return '$count kanji adicionados ao deck Kanji escritos.';
  }

  @override
  String get writingHistoryEmpty => 'Nenhum kanji escrito ainda.';

  @override
  String get writingHistoryNotFound => 'Nada encontrado.';

  @override
  String get writingSentencesEmpty => 'Nenhuma frase ainda.';

  @override
  String writingHistoryCount(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes',
      one: '1 vez',
    );
    return '$_temp0 · $date';
  }

  @override
  String get listenRound => 'Rodada de ouvir';

  @override
  String get lobbyListen => 'Ouvir';

  @override
  String listenWordOf(int current, int total) {
    return 'Palavra $current de $total';
  }

  @override
  String get listenAgain => 'Ouvir de novo';

  @override
  String listenScore(int correct, int total) {
    return '$correct de $total acertos';
  }

  @override
  String get listenWrongWords => 'Palavras erradas';

  @override
  String get listenNoEligible => 'Este deck não tem palavras para ouvir.';

  @override
  String get listenNeedMeanings =>
      'Este deck precisa de pelo menos 2 significados diferentes.';

  @override
  String get lobbyNoJapaneseDeckListen =>
      'Crie ou importe um deck em japonês para usar a rodada de ouvir.';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias seguidos',
      one: '1 dia seguido',
      zero: '0 dias seguidos',
    );
    return '$_temp0';
  }

  @override
  String streakBest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return 'Recorde: $_temp0';
  }

  @override
  String get streakKeep => 'Estude hoje para manter a sequência';

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get statsAllDecks => 'Todos os decks';

  @override
  String get statsLast30Days => 'Últimos 30 dias';

  @override
  String statsAnswers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count respostas',
      one: '1 resposta',
      zero: '0 respostas',
    );
    return '$_temp0';
  }

  @override
  String statsAccuracy(String value) {
    return 'Acerto: $value';
  }

  @override
  String get statsCardStates => 'Estado dos cartões';

  @override
  String get statsNew => 'Novos';

  @override
  String get statsLearning => 'Aprendendo';

  @override
  String get statsMature => 'Maduros';

  @override
  String get statsNext7Days => 'Próximos 7 dias';

  @override
  String get reminderTitle => 'Lembrete diário';

  @override
  String get reminderTime => 'Horário';

  @override
  String get reminderDenied =>
      'Sem permissão de notificação. Libere nas configurações do Android.';

  @override
  String get reminderNotificationBody => 'Você ainda não estudou japonês hoje.';

  @override
  String get typeRound => 'Rodada de digitar';

  @override
  String get deckActivities => 'Atividades';

  @override
  String get lobbyType => 'Digitar';

  @override
  String get typeHint => 'Digite a leitura';

  @override
  String get typeCheck => 'Conferir';

  @override
  String get typeDontKnow => 'Não sei';

  @override
  String typeYouTyped(String typed) {
    return 'Você digitou: $typed';
  }

  @override
  String typeReadings(String readings) {
    return 'Leitura: $readings';
  }

  @override
  String typeMeaning(String meaning) {
    return 'Significado: $meaning';
  }

  @override
  String get typeNoEligible =>
      'Este deck não tem palavras com kanji já revisadas para digitar.';

  @override
  String get lobbyNoJapaneseDeckType =>
      'Crie ou importe um deck em japonês para usar a rodada de digitar.';

  @override
  String get syncTitle => 'Sincronização';

  @override
  String get syncConnectGoogle => 'Conectar ao Google Drive';

  @override
  String get syncConnecting => 'Abrindo o login do Google…';

  @override
  String syncConnectedAs(String email) {
    return 'Conectado ao Google Drive como $email';
  }

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncRunning => 'Sincronizando…';

  @override
  String get syncDone => 'Sincronizado.';

  @override
  String syncLast(String when) {
    return 'Última sincronização: $when';
  }

  @override
  String get syncDisconnect => 'Desconectar';

  @override
  String get syncDisconnectTitle => 'Desconectar do Google Drive?';

  @override
  String get syncDisconnectBody =>
      'O app para de sincronizar. Os dados deste aparelho e o arquivo na nuvem continuam.';

  @override
  String get syncConnectFailed => 'Não foi possível conectar ao Google Drive.';

  @override
  String get syncNeedsLogin => 'Entre de novo no Google Drive.';

  @override
  String get syncUnavailable =>
      'O Google Drive não está disponível nesta versão do app.';

  @override
  String get syncErrorOffline => 'Sem conexão. Tenta de novo na próxima vez.';

  @override
  String get syncErrorNewerVersion =>
      'O arquivo na nuvem é de uma versão mais nova do app. Atualize o app.';

  @override
  String get syncErrorDamaged => 'O arquivo na nuvem está danificado.';

  @override
  String get syncErrorNoSpace => 'Seu Google Drive está sem espaço.';

  @override
  String syncBackupSaved(String when) {
    return 'Backup salvo antes de sincronizar: $when';
  }
}
