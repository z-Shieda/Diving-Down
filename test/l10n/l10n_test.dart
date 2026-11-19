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
    const sameInBoth = {
      'appTitle',
      'settingsPortuguese',
      'settingsEnglish',
      'catalogHiraganaName',
      'catalogKatakanaName',
      'kanaTitle',
      'kanaQuiz',
      'kanaGroupExtra',
      'navDecks',
      'lobbyDate',
    };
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

  test('ANKI-05 motivos de recusa do apkg em português e inglês', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));
    // O texto do `reason` não pode aparecer: a tradução vem das chaves.
    RuleError refused(ImportReason reason, {String? detail}) =>
        RuleError.invalidImport(reason, 'não mostrar', detail: detail);

    final cases = {
      refused(ImportReason.apkgNotZip): (
        'Arquivo inválido: o arquivo não é um pacote do Anki',
        'Invalid file: the file is not an Anki package',
      ),
      refused(ImportReason.apkgNoDatabase): (
        'Arquivo inválido: o pacote não tem um banco do Anki',
        'Invalid file: the package has no Anki database',
      ),
      refused(ImportReason.apkgCorrupted): (
        'Arquivo inválido: o banco do Anki está corrompido',
        'Invalid file: the Anki database is corrupted',
      ),
      refused(ImportReason.apkgBadCompression): (
        'Arquivo inválido: o banco do Anki não pôde ser descomprimido',
        'Invalid file: the Anki database could not be decompressed',
      ),
      refused(ImportReason.apkgUnknownVersion, detail: '19'): (
        'Arquivo inválido: versão do Anki desconhecida: 19',
        'Invalid file: unknown Anki version: 19',
      ),
    };
    cases.forEach((error, expected) {
      expect(ruleMessage(pt, error), expected.$1);
      expect(ruleMessage(en, error), expected.$2);
    });
  });

  test('ANKI-06 mensagem de arquivo sem cartões em português e inglês', () {
    const noCards = RuleError.invalidImport(ImportReason.apkgNoCards, 'não mostrar');

    expect(ruleMessage(lookupAppLocalizations(const Locale('pt')), noCards),
        'Arquivo inválido: nenhum cartão para importar');
    expect(ruleMessage(lookupAppLocalizations(const Locale('en')), noCards), 'Invalid file: no cards to import');
  });

  test('MAP-05 mensagem de campos em português e inglês', () {
    const missing = RuleError(RuleCode.ankiFieldsMissing, 'não mostrar');

    expect(ruleMessage(lookupAppLocalizations(const Locale('pt')), missing), 'Escolha os campos de Frente e Verso.');
    expect(ruleMessage(lookupAppLocalizations(const Locale('en')), missing), 'Choose the Front and Back fields.');
  });

  test('IMP-03 texto do resultado em português e inglês', () {
    expect(lookupAppLocalizations(const Locale('pt')).ankiImportResult(101, 3, 2),
        'Importados: 101 cartões em 3 decks. Ignorados: 2.');
    expect(lookupAppLocalizations(const Locale('en')).ankiImportResult(101, 3, 2),
        'Imported: 101 cards in 3 decks. Ignored: 2.');
  });

  test('IMP-03 resultado usa singular para um cartão e um deck', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(pt.ankiImportResult(1, 1, 0), 'Importados: 1 cartão em 1 deck. Ignorados: 0.');
    expect(en.ankiImportResult(1, 1, 0), 'Imported: 1 card in 1 deck. Ignored: 0.');
    expect(pt.ankiImportResult(2, 1, 1), 'Importados: 2 cartões em 1 deck. Ignorados: 1.');
    expect(en.ankiImportResult(1, 2, 3), 'Imported: 1 card in 2 decks. Ignored: 3.');
  });

  test('LFILE-02 motivos de recusa da lição em português e inglês', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));
    // O texto do `reason` não pode aparecer: a tradução vem das chaves.
    RuleError refused(ImportReason reason, {String? detail}) =>
        RuleError.invalidImport(reason, 'não mostrar', detail: detail);

    final cases = {
      refused(ImportReason.lessonNotLesson): (
        'Arquivo inválido: o arquivo não é uma lição',
        'Invalid file: the file is not a lesson',
      ),
      refused(ImportReason.lessonUnknownVersion, detail: '2'): (
        'Arquivo inválido: versão de formato desconhecida: 2',
        'Invalid file: unknown format version: 2',
      ),
      refused(ImportReason.lessonMissingTitle): (
        'Arquivo inválido: a lição não tem título',
        'Invalid file: the lesson has no title',
      ),
      refused(ImportReason.lessonUnknownLanguage, detail: 'en'): (
        'Arquivo inválido: idioma desconhecido: en',
        'Invalid file: unknown language: en',
      ),
      refused(ImportReason.lessonMissingWords): (
        'Arquivo inválido: a lição não tem palavras',
        'Invalid file: the lesson has no words',
      ),
      refused(ImportReason.lessonInvalidWord, detail: '4'): (
        'Arquivo inválido: palavra 4 inválida',
        'Invalid file: word 4 is invalid',
      ),
      refused(ImportReason.lessonWordFieldsEmpty, detail: '7'): (
        'Arquivo inválido: palavra 7 sem escrita, kana ou tradução',
        'Invalid file: word 7 has no writing, kana or translation',
      ),
    };
    expect(cases, hasLength(7));
    cases.forEach((error, expected) {
      expect(ruleMessage(pt, error), expected.$1);
      expect(ruleMessage(en, error), expected.$2);
    });
  });

  test('GEN-04 GEN-05 avisos do Claude em português e inglês', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(pt.generatePromptCopied, 'Prompt copiado. Cole no Claude e anexe o seu material.');
    expect(en.generatePromptCopied, 'Prompt copied. Paste it into Claude and attach your material.');
    expect(pt.generateClaudeFailed, 'Não foi possível abrir o Claude. O prompt está copiado.');
    expect(en.generateClaudeFailed, 'Could not open Claude. The prompt is copied.');
    expect([pt.generateLesson, pt.generateFromPdf, pt.generateFromTheme, pt.generateFromProgress],
        ['Gerar lição com Claude', 'A partir de um PDF', 'Sobre um tema', 'A partir do meu progresso']);
  });

  test('EXE-05 placar e textos da lição em português e inglês', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(pt.exerciseScore(9, 1), 'Acertos: 9, Erros: 1');
    expect(en.exerciseScore(9, 1), 'Correct: 9, Wrong: 1');
    expect([pt.lessonWordCount(1), pt.lessonWordCount(10)], ['1 palavra', '10 palavras']);
    expect([en.lessonWordCount(1), en.lessonWordCount(10)], ['1 word', '10 words']);
    expect([pt.settingsShowRomaji, pt.settingsShowKana, pt.lessonNext], ['Mostrar romaji', 'Mostrar kana', 'Próxima']);
  });

  test('CRED-02 textos do catálogo em português e inglês', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // Cada texto novo: valor exato em português e em inglês, diferentes entre si.
    final pairs = <(String, String, String)>[
      (pt.catalogTitle, en.catalogTitle, 'Conteúdo pronto'),
      (pt.catalogKanjiName, en.catalogKanjiName, 'Kanji básicos'),
      (pt.catalogHiraganaDescription, en.catalogHiraganaDescription, 'Aprenda a ler os 104 sons do hiragana.'),
      (pt.catalogKatakanaDescription, en.catalogKatakanaDescription, 'Aprenda a ler os 104 sons do katakana.'),
      (pt.catalogKanjiDescription, en.catalogKanjiDescription,
          'Os 100 kanji mais usados, com significado, leituras e exemplo.'),
      (pt.catalogCardCount(104), en.catalogCardCount(104), '104 cartões'),
      (pt.catalogAdd, en.catalogAdd, 'Adicionar'),
      (pt.catalogAlreadyAdded, en.catalogAlreadyAdded, 'Já adicionado'),
      (pt.catalogDeckAdded('Hiragana'), en.catalogDeckAdded('Hiragana'), 'Deck adicionado: Hiragana'),
      (pt.catalogAddFailed, en.catalogAddFailed, 'Não foi possível adicionar o deck.'),
    ];
    for (final (ptText, enText, expected) in pairs) {
      expect(ptText, expected);
      expect(enText.trim(), isNotEmpty, reason: expected);
      expect(enText, isNot(ptText), reason: expected);
    }
    expect([en.catalogTitle, en.catalogKanjiName, en.catalogAdd, en.catalogAlreadyAdded],
        ['Ready-made content', 'Basic kanji', 'Add', 'Already added']);
    expect([en.catalogCardCount(100), en.catalogCardCount(1), pt.catalogCardCount(1)],
        ['100 cards', '1 card', '1 cartão']);
    expect([en.catalogDeckAdded('Basic kanji'), en.catalogAddFailed],
        ['Deck added: Basic kanji', 'Could not add the deck.']);
    // Hiragana e Katakana são nomes iguais nas duas línguas por definição.
    expect([pt.catalogHiraganaName, pt.catalogKatakanaName], ['Hiragana', 'Katakana']);
    expect([en.catalogHiraganaName, en.catalogKatakanaName], ['Hiragana', 'Katakana']);
  });
}
