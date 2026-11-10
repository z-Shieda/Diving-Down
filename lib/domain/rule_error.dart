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
}

/// Erro de regra de negócio, com o código da regra e, na importação, o motivo.
class RuleError implements Exception {
  const RuleError(this.code, [this.reason]);

  final RuleCode code;
  final String? reason;

  @override
  String toString() =>
      reason == null ? 'RuleError(${code.name})' : 'RuleError(${code.name}: $reason)';
}
