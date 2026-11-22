import 'dart:ui';

import 'package:diving_down/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('NAV-04 textos novos em pt e en', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    final en = lookupAppLocalizations(const Locale('en'));

    // (chave, português, inglês), valor a valor; os textos em português são os da spec.
    final texts = <(String, String, String)>[
      ('writingTitle', pt.writingTitle, en.writingTitle),
      ('writingUndoStroke', pt.writingUndoStroke, en.writingUndoStroke),
      ('writingClear', pt.writingClear, en.writingClear),
      ('writingOfflineNotice', pt.writingOfflineNotice, en.writingOfflineNotice),
      ('writingHideTranslations', pt.writingHideTranslations, en.writingHideTranslations),
      ('writingTapToReveal', pt.writingTapToReveal, en.writingTapToReveal),
      ('writingReadings', pt.writingReadings, en.writingReadings),
      ('writingRomaji', pt.writingRomaji, en.writingRomaji),
      ('writingMeaning', pt.writingMeaning, en.writingMeaning),
      ('writingMeaningEnglish', pt.writingMeaningEnglish, en.writingMeaningEnglish),
      ('writingNoData', pt.writingNoData, en.writingNoData),
      ('writingStrokeOrder', pt.writingStrokeOrder, en.writingStrokeOrder),
      ('writingBackspace', pt.writingBackspace, en.writingBackspace),
      ('writingClearSentence', pt.writingClearSentence, en.writingClearSentence),
      ('writingTranslate', pt.writingTranslate, en.writingTranslate),
      ('writingOpenTranslator', pt.writingOpenTranslator, en.writingOpenTranslator),
      ('writingTranslateFailed', pt.writingTranslateFailed, en.writingTranslateFailed),
      ('writingOpenTranslatorFailed', pt.writingOpenTranslatorFailed, en.writingOpenTranslatorFailed),
      ('writingEnglishTag', pt.writingEnglishTag, en.writingEnglishTag),
      ('writingReplay', pt.writingReplay, en.writingReplay),
      ('writingPrevious', pt.writingPrevious, en.writingPrevious),
      ('writingNext', pt.writingNext, en.writingNext),
      ('writingStrokeStep', pt.writingStrokeStep(3, 4), en.writingStrokeStep(3, 4)),
      ('writingPractice', pt.writingPractice, en.writingPractice),
      ('writingOutOfOrder', pt.writingOutOfOrder(2), en.writingOutOfOrder(2)),
      ('writingReversed', pt.writingReversed, en.writingReversed),
      ('writingTryAgain', pt.writingTryAgain, en.writingTryAgain),
      ('writingDone', pt.writingDone, en.writingDone),
      ('writingPracticeErrors 0', pt.writingPracticeErrors(0), en.writingPracticeErrors(0)),
      ('writingPracticeErrors 1', pt.writingPracticeErrors(1), en.writingPracticeErrors(1)),
      ('writingPracticeErrors 3', pt.writingPracticeErrors(3), en.writingPracticeErrors(3)),
      ('writingPracticeAgain', pt.writingPracticeAgain, en.writingPracticeAgain),
      ('writingHistory', pt.writingHistory, en.writingHistory),
      ('writingHistoryKanji', pt.writingHistoryKanji, en.writingHistoryKanji),
      ('writingHistorySentences', pt.writingHistorySentences, en.writingHistorySentences),
      ('writingHistorySearch', pt.writingHistorySearch, en.writingHistorySearch),
      ('writingAddToDeck', pt.writingAddToDeck, en.writingAddToDeck),
      ('writingAddedToDeck', pt.writingAddedToDeck(1), en.writingAddedToDeck(1)),
      ('writingHistoryEmpty', pt.writingHistoryEmpty, en.writingHistoryEmpty),
      ('writingHistoryNotFound', pt.writingHistoryNotFound, en.writingHistoryNotFound),
      ('writingSentencesEmpty', pt.writingSentencesEmpty, en.writingSentencesEmpty),
      ('writingHistoryCount 1', pt.writingHistoryCount(1, '22/11'), en.writingHistoryCount(1, '22/11')),
      ('writingHistoryCount 2', pt.writingHistoryCount(2, '22/11'), en.writingHistoryCount(2, '22/11')),
    ];

    const expected = <String, (String, String)>{
      'writingTitle': ('Escrever', 'Write'),
      'writingUndoStroke': ('Desfazer traço', 'Undo stroke'),
      'writingClear': ('Limpar', 'Clear'),
      'writingOfflineNotice': ('Sem internet: reconhecimento offline.', 'No internet: offline recognition.'),
      'writingHideTranslations': ('Esconder traduções', 'Hide translations'),
      'writingTapToReveal': ('Toque para ver', 'Tap to reveal'),
      'writingReadings': ('Leituras em kana', 'Kana readings'),
      'writingRomaji': ('Leituras em romaji', 'Romaji readings'),
      'writingMeaning': ('Significado', 'Meaning'),
      'writingMeaningEnglish': ('Significado (inglês)', 'Meaning (English)'),
      'writingNoData': ('Sem leitura e significado no app para este kanji.', 'No reading or meaning in the app for this kanji.'),
      'writingStrokeOrder': ('Ordem dos traços', 'Stroke order'),
      'writingBackspace': ('Apagar', 'Delete'),
      'writingClearSentence': ('Limpar frase', 'Clear sentence'),
      'writingTranslate': ('Traduzir frase', 'Translate sentence'),
      'writingOpenTranslator': ('Abrir no Google Tradutor', 'Open in Google Translate'),
      'writingTranslateFailed': ('Não foi possível traduzir agora. Confira a internet.', 'Could not translate now. Check the internet.'),
      'writingOpenTranslatorFailed': ('Não foi possível abrir o tradutor.', 'Could not open the translator.'),
      'writingEnglishTag': ('(inglês)', '(English)'),
      'writingReplay': ('Repetir', 'Replay'),
      'writingPrevious': ('Anterior', 'Previous'),
      'writingNext': ('Próximo', 'Next'),
      'writingStrokeStep': ('3 de 4', '3 of 4'),
      'writingPractice': ('Praticar', 'Practice'),
      'writingOutOfOrder': ('Fora da ordem: esse é o traço 2.', 'Out of order: that is stroke 2.'),
      'writingReversed': ('Sentido invertido.', 'Reversed direction.'),
      'writingTryAgain': ('Tente de novo.', 'Try again.'),
      'writingDone': ('Pronto!', 'Done!'),
      'writingPracticeErrors 0': ('Nenhum erro', 'No mistakes'),
      'writingPracticeErrors 1': ('1 erro', '1 mistake'),
      'writingPracticeErrors 3': ('3 erros', '3 mistakes'),
      'writingPracticeAgain': ('Praticar de novo', 'Practice again'),
      'writingHistory': ('Histórico', 'History'),
      'writingHistoryKanji': ('Kanji', 'Written kanji'),
      'writingHistorySentences': ('Frases', 'Sentences'),
      'writingHistorySearch': ('Buscar', 'Search'),
      'writingAddToDeck': ('Adicionar ao deck', 'Add to deck'),
      'writingAddedToDeck': ('1 kanji adicionados ao deck Kanji escritos.', '1 kanji added to the Kanji escritos deck.'),
      'writingHistoryEmpty': ('Nenhum kanji escrito ainda.', 'No kanji written yet.'),
      'writingHistoryNotFound': ('Nada encontrado.', 'Nothing found.'),
      'writingSentencesEmpty': ('Nenhuma frase ainda.', 'No sentences yet.'),
      'writingHistoryCount 1': ('1 vez · 22/11', 'once · 22/11'),
      'writingHistoryCount 2': ('2 vezes · 22/11', '2 times · 22/11'),
    };

    expect(texts.length, expected.length);
    for (final (key, p, e) in texts) {
      expect((p, e), expected[key], reason: key);
      expect(p, isNot(e), reason: '$key sem tradução para o inglês');
    }
  });
}
