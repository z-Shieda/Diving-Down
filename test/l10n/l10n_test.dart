import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:diving_down/domain/rule_error.dart';
import 'package:diving_down/l10n/app_localizations.dart';
import 'package:diving_down/l10n/initial_locale.dart';
import 'package:diving_down/l10n/rule_messages.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> readArb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync()) as Map<String, Object?>;

Set<String> messageKeys(Map<String, Object?> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

void main() {
  test('UI-01 pt e en têm as mesmas chaves', () {
    final pt = readArb('app_pt.arb');
    final en = readArb('app_en.arb');

    expect(messageKeys(pt), isNotEmpty);
    expect(messageKeys(en), messageKeys(pt));
    for (final key in messageKeys(pt)) {
      expect((en[key] as String).trim(), isNotEmpty, reason: key);
      expect((pt[key] as String).trim(), isNotEmpty, reason: key);
    }
  });

  test('UI-01 inglês traduz todos os textos', () {
    // Nomes próprios que são iguais nas duas línguas por definição.
    const sameInBoth = {'appTitle', 'settingsPortuguese', 'settingsEnglish'};
    final pt = readArb('app_pt.arb');
    final en = readArb('app_en.arb');

    final untranslated = [
      for (final key in messageKeys(pt))
        if (!sameInBoth.contains(key) && en[key] == pt[key]) key,
    ];

    expect(untranslated, isEmpty);
    for (final key in sameInBoth) {
      expect(en[key], pt[key], reason: key);
    }
  });

  test('UI-02 idioma inicial segue o sistema', () {
    expect(initialLocale(const Locale('pt', 'BR')), const Locale('pt'));
    expect(initialLocale(const Locale('en', 'US')), const Locale('en'));
    expect(initialLocale(const Locale('ja', 'JP')), const Locale('pt'));
  });

  test('AD-005 textos da 002 em português e inglês', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect([pt.gradeAgain, pt.gradeHard, pt.gradeGood, pt.gradeEasy], ['Errei', 'Difícil', 'Bom', 'Fácil']);
    expect([en.gradeAgain, en.gradeHard, en.gradeGood, en.gradeEasy], ['Wrong', 'Hard', 'Good', 'Easy']);
    expect(pt.nothingToReviewToday, 'Nada para revisar hoje');
    expect(en.nothingToReviewToday, 'Nothing to review today');
    expect(pt.reviewEverything, 'Revisar tudo mesmo assim');
    expect(en.reviewEverything, 'Review everything anyway');
    expect(pt.dueToday(12), '12 para hoje');
    expect(en.dueToday(12), '12 for today');
    expect([pt.interfaceTheme, pt.themeDark, pt.themeLight], ['Tema', 'Escuro', 'Claro']);
    expect([en.interfaceTheme, en.themeDark, en.themeLight], ['Theme', 'Dark', 'Light']);
  });

  test('AD-005 limite inválido e recusas novas têm mensagem traduzida', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));
    const limit = RuleError(RuleCode.newCardsLimitInvalid);
    const answer = RuleError.invalidImport(ImportReason.reviewAnswerUnknown, 'x', detail: '2');
    const practice = RuleError.invalidImport(ImportReason.reviewPracticeInvalid, 'x', detail: '3');
    const newCards = RuleError.invalidImport(ImportReason.invalidNewCardsLimit, 'x', detail: '1000');

    expect(ruleMessage(pt, limit), 'O limite precisa ser um número de 0 a 999.');
    expect(ruleMessage(en, limit), 'The limit must be a number from 0 to 999.');
    expect(ruleMessage(pt, answer), 'Arquivo inválido: revisão 2 com resposta desconhecida');
    expect(ruleMessage(en, answer), 'Invalid file: review 2 has an unknown answer');
    expect(ruleMessage(pt, practice), 'Arquivo inválido: revisão 3 com marca de treino inválida');
    expect(ruleMessage(en, practice), 'Invalid file: review 3 has an invalid practice mark');
    expect(ruleMessage(pt, newCards), 'Arquivo inválido: limite de novos inválido: 1000');
    expect(ruleMessage(en, newCards), 'Invalid file: invalid new card limit: 1000');
  });
}