import '../domain/rule_error.dart';
import 'app_localizations.dart';

/// Texto que a tela mostra para cada regra violada.
String ruleMessage(AppLocalizations l, RuleError e) => switch (e.code) {
      RuleCode.deckNameEmpty => l.errorDeckNameEmpty,
      RuleCode.deckLanguageMissing => l.errorDeckLanguageMissing,
      RuleCode.deckNameTaken => l.errorDeckNameTaken,
      RuleCode.cardFieldsEmpty => l.errorCardFieldsEmpty,
      RuleCode.deckEmpty => l.errorDeckEmpty,
      RuleCode.invalidImport => l.errorInvalidFile(_importReason(l, e)),
      RuleCode.newCardsLimitInvalid => l.errorNewCardsLimitInvalid,
      RuleCode.ankiFieldsMissing => l.errorAnkiFieldsMissing,
      RuleCode.catalogAlreadyAdded => l.errorCatalogAlreadyAdded,
      RuleCode.kanaQuizNoRows => l.errorKanaQuizNoRows,
    };

/// EXP-03: o motivo da recusa na língua da interface.
String _importReason(AppLocalizations l, RuleError e) {
  final d = e.detail ?? '';
  return switch (e.importReason) {
    ImportReason.notJson => l.importNotJson,
    ImportReason.notObject => l.importNotObject,
    ImportReason.unknownVersion => l.importUnknownVersion(d),
    ImportReason.missingDeck => l.importMissingDeck,
    ImportReason.missingName => l.importMissingName,
    ImportReason.unknownLanguage => l.importUnknownLanguage(d),
    ImportReason.missingCards => l.importMissingCards,
    ImportReason.invalidCard => l.importInvalidCard(d),
    ImportReason.cardFieldsEmpty => l.importCardFieldsEmpty(d),
    ImportReason.invalidReading => l.importInvalidReading(d),
    ImportReason.missingReviews => l.importMissingReviews,
    ImportReason.invalidReview => l.importInvalidReview(d),
    ImportReason.reviewCardMissing => l.importReviewCardMissing(d),
    ImportReason.reviewResultMissing => l.importReviewResultMissing(d),
    ImportReason.reviewDateInvalid => l.importReviewDateInvalid(d),
    ImportReason.reviewAnswerUnknown => l.importReviewAnswerUnknown(d),
    ImportReason.reviewPracticeInvalid => l.importReviewPracticeInvalid(d),
    ImportReason.invalidNewCardsLimit => l.importInvalidNewCardsLimit(d),
    ImportReason.apkgNotZip => l.importApkgNotZip,
    ImportReason.apkgNoDatabase => l.importApkgNoDatabase,
    ImportReason.apkgCorrupted => l.importApkgCorrupted,
    ImportReason.apkgBadCompression => l.importApkgBadCompression,
    ImportReason.apkgUnknownVersion => l.importApkgUnknownVersion(d),
    ImportReason.apkgNoCards => l.importApkgNoCards,
    // Arquivo de lição (LFILE-02, LFILE-03).
    ImportReason.lessonNotLesson => l.importLessonNotLesson,
    ImportReason.lessonUnknownVersion => l.importUnknownVersion(d),
    ImportReason.lessonMissingTitle => l.importLessonMissingTitle,
    ImportReason.lessonUnknownLanguage => l.importUnknownLanguage(d),
    ImportReason.lessonMissingWords => l.importLessonMissingWords,
    ImportReason.lessonInvalidWord => l.importLessonInvalidWord(d),
    ImportReason.lessonWordFieldsEmpty => l.importLessonWordFieldsEmpty(d),
    null => e.reason ?? '',
  };
}
