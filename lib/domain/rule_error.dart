/// Qual regra da spec foi violada. A tela traduz o código em mensagem (T12).
enum RuleCode {
  /// DECK-02: nome vazio ou só espaços.
  deckNameEmpty,

  /// DECK-03: nenhum idioma escolhido.
  deckLanguageMissing,

  /// DECK-04: já existe um deck com esse nome.
  deckNameTaken,

  /// CARD-02: frente ou verso vazio ou só espaços.
  cardFieldsEmpty,

  /// REV-01: deck sem cartões não inicia revisão.
  deckEmpty,

  /// EXP-03: arquivo de importação inválido; [RuleError.reason] diz o motivo.
  invalidImport,

  /// NEW-03: limite de cartões novos fora de 0 a 999.
  newCardsLimitInvalid,

  /// MAP-05: Frente ou Verso sem campo escolhido.
  ankiFieldsMissing,

  /// CAT-03: o item do catálogo já tem um deck adicionado.
  catalogAlreadyAdded,

  /// QUIZ-02: quiz de kana sem nenhuma linha marcada.
  kanaQuizNoRows,
}

/// Por que o arquivo de importação foi recusado (EXP-03). A tela traduz o
/// motivo pelos arquivos de tradução (AD-005); [RuleError.detail] completa o
/// texto (versão, idioma ou número do cartão ou da revisão).
enum ImportReason {
  notJson,
  notObject,
  unknownVersion,
  missingDeck,
  missingName,
  unknownLanguage,
  missingCards,
  invalidCard,
  cardFieldsEmpty,
  invalidReading,
  missingReviews,
  invalidReview,
  reviewCardMissing,
  reviewResultMissing,
  reviewDateInvalid,
  reviewAnswerUnknown,
  reviewPracticeInvalid,
  invalidNewCardsLimit,
  apkgNotZip,
  apkgNoDatabase,
  apkgCorrupted,
  apkgBadCompression,
  apkgUnknownVersion,
  apkgNoCards,
  // Arquivo de lição (LFILE-02, LFILE-03).
  lessonNotLesson,
  lessonUnknownVersion,
  lessonMissingTitle,
  lessonUnknownLanguage,
  lessonMissingWords,
  lessonInvalidWord,
  lessonWordFieldsEmpty,
}

/// Erro de regra de negócio, com o código da regra e, na importação, o motivo.
class RuleError implements Exception {
  const RuleError(this.code, [this.reason])
      : importReason = null,
        detail = null;

  /// EXP-03: arquivo recusado; [reason] é o motivo em português.
  const RuleError.invalidImport(ImportReason this.importReason, this.reason, {this.detail})
      : code = RuleCode.invalidImport;

  final RuleCode code;
  final String? reason;
  final ImportReason? importReason;
  final String? detail;

  @override
  String toString() =>
      reason == null ? 'RuleError(${code.name})' : 'RuleError(${code.name}: $reason)';
}
