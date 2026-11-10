import '../domain/rule_error.dart';
import 'app_localizations.dart';

/// Texto que a tela mostra para cada regra violada.
String ruleMessage(AppLocalizations l, RuleError e) => switch (e.code) {
      RuleCode.deckNameEmpty => l.errorDeckNameEmpty,
      RuleCode.deckLanguageMissing => l.errorDeckLanguageMissing,
      RuleCode.deckNameTaken => l.errorDeckNameTaken,
      RuleCode.cardFieldsEmpty => l.errorCardFieldsEmpty,
      RuleCode.deckEmpty => l.errorDeckEmpty,
      RuleCode.invalidImport => l.errorInvalidFile(e.reason ?? ''),
    };
