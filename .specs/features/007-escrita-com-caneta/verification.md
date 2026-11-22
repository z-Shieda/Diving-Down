# 007-escrita-com-caneta verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 2c4ebe8
**Verifier**: independent sub-agent (author != verifier)

Faixa julgada: `cae728a..d412795`. Sem capturas (sem screens sub-agent). Exemplos próprios rodados como testes descartáveis em HEAD, sem commit: o segmentador com 55 frases (godan, ichidan, する/来る em kanji e em kana, adjetivos) e a prática por cima com os 32.363 traços do conjunto (cada traço invertido, e cada traço posterior escrito como o primeiro).

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | test/ui/writing_page_test.dart `REC-01 aba Escrever abre com quadro vazio` | yes |
| C2 | test/ui/writing_page_test.dart e test/ui/writing_canvas_test.dart `REC-02 fim do traço mostra 5 candidatos em ordem` | yes |
| C3 | test/ui/writing_page_test.dart `REC-04 desfazer traço recalcula candidatos` | yes |
| C4 | test/ui/writing_page_test.dart `REC-05 desfazer último traço e limpar esvaziam o quadro` | yes |
| C5 | test/domain/writing/offline_recognizer_test.dart e fallback_recognizer_test.dart `REC-06 offline só devolve caracteres do conjunto` | yes |
| C6 | test/domain/writing/offline_recognizer_test.dart `REC-07 modelo limpo em 1º para 99% do conjunto` | yes |
| C7 | test/domain/writing/offline_recognizer_test.dart `REC-08 modelo com tremor entre os 5 para 95% do conjunto` | yes |
| C8 | test/ui/writing_page_test.dart `REC-09 candidato tocado vai para o fim da frase` | yes |
| C9 | test/data/google_handwriting_test.dart `REC-10 online pede candidatos ao Google em japonês` | yes |
| C10 | test/data/google_handwriting_test.dart `REC-11 online aceita palavra inteira` | yes |
| C11 | test/domain/writing/fallback_recognizer_test.dart e test/ui/writing_page_test.dart `REC-12 erro ou 3 s sem resposta usa o offline com aviso` | yes |
| C12 | test/domain/writing/recognizer_test.dart `REC-13 candidatos só com kanji e kana` | no - espera "ー" sozinho mantido; a spec (Assumptions, Candidatos online) manda tirá-lo |
| C13 | test/domain/writing/recognizer_test.dart e test/ui/writing_page_test.dart `REC-14 resposta antiga é ignorada` | yes |
| C14 | test/ui/kanji_info_sheet_test.dart `REC-15 candidato de vários kanji abre o primeiro` | yes |
| C15 | test/domain/writing/kanji_dictionary_test.dart e test/ui/kanji_info_sheet_test.dart `INFO-01 tradução mostra leituras romaji e significado` | yes |
| C16 | test/domain/writing/kanji_dictionary_test.dart `INFO-02 okurigana entre parênteses` | yes |
| C17 | test/domain/writing/kanji_dictionary_test.dart e test/ui/kanji_info_sheet_test.dart `INFO-03 sem português mostra o inglês` | yes |
| C18 | test/domain/writing/kanji_dictionary_test.dart e test/ui/kanji_info_sheet_test.dart `INFO-04 kana mostra kana e romaji` | yes |
| C19 | test/ui/kanji_info_sheet_test.dart `INFO-05 ouvir fala a primeira leitura` | yes |
| C20 | test/assets/writing_data_test.dart `INFO-06 todo kanji tem significado em português ou inglês` | yes |
| C21 | test/domain/writing/kanji_dictionary_test.dart e test/ui/kanji_info_sheet_test.dart `INFO-07 kanji fora do conjunto avisa sem dados` | yes |
| C22 | test/ui/kanji_info_sheet_test.dart `HIDE-01 esconder cobre três blocos` | yes |
| C23 | test/ui/kanji_info_sheet_test.dart `HIDE-02 tocar bloco revela só ele` | yes |
| C24 | test/ui/kanji_info_sheet_test.dart `HIDE-03 outro caractere volta coberto` | yes |
| C25 | test/ui/writing_settings_test.dart `HIDE-04 esconder é lembrado` | yes |
| C26 | test/ui/writing_sentence_test.dart `HIDE-05 esconder cobre o palavra por palavra` | yes |
| C27 | test/ui/kanji_info_sheet_test.dart `HIDE-06 desligar mostra tudo` | yes |
| C28 | test/domain/writing/writing_history_service_test.dart e test/ui/writing_page_test.dart `HIST-01 candidato grava ou soma kanji no histórico` | yes |
| C29 | test/domain/writing/writing_history_service_test.dart e test/ui/writing_history_page_test.dart `HIST-02 histórico lista do mais recente` | yes |
| C30 | test/domain/writing/writing_history_service_test.dart e test/ui/writing_history_page_test.dart `HIST-03 busca por kanji kana romaji e significado` | yes |
| C31 | test/ui/writing_history_page_test.dart `HIST-04 kanji do histórico abre a tradução` | yes |
| C32 | test/ui/writing_history_page_test.dart `HIST-05 histórico vazio avisa` | yes |
| C33 | test/ui/writing_history_page_test.dart `HIST-06 busca vazia avisa` | yes |
| C34 | test/data/migration_v6_test.dart `HIST-07 histórico persiste no banco` | yes |
| C35 | test/ui/stroke_order_page_test.dart `ORD-01 animação traço a traço numerada` | yes |
| C36 | test/ui/stroke_order_page_test.dart `ORD-02 repetir recomeça a animação` | yes |
| C37 | test/domain/writing/stroke_practice_test.dart e test/ui/stroke_order_page_test.dart `ORD-03 próximo e anterior com contagem` | yes |
| C38 | test/ui/stroke_practice_view_test.dart `ORD-04 praticar mostra o modelo apagado` | yes |
| C39 | test/domain/writing/stroke_practice_test.dart e test/ui/stroke_practice_view_test.dart `ORD-05 traço certo é pintado` | yes |
| C40 | test/domain/writing/stroke_practice_test.dart e test/ui/stroke_practice_view_test.dart `ORD-06 traço fora da ordem avisa o número` | no - só 十; em 113 caracteres (劇, 喜, 報...) um traço posterior escrito primeiro é pintado como certo |
| C41 | test/domain/writing/stroke_practice_test.dart e test/ui/stroke_practice_view_test.dart `ORD-07 sentido invertido avisa` | no - só o traço longo de 十; todo traço com menos de 20/109 de comprimento, invertido, é aceito como certo |
| C42 | test/domain/writing/stroke_practice_test.dart e test/ui/stroke_practice_view_test.dart `ORD-08 traço sem casar pede de novo` | yes |
| C43 | test/domain/writing/stroke_practice_test.dart e test/ui/stroke_practice_view_test.dart `ORD-09 fim da prática mostra Pronto e erros` | yes |
| C44 | test/assets/writing_data_test.dart `ORD-10 todo caractere tem traços` | yes |
| C45 | test/ui/writing_sentence_test.dart `FRASE-01 linha da frase aparece` | yes |
| C46 | test/ui/writing_sentence_test.dart `FRASE-02 apagar tira o último caractere` | yes |
| C47 | test/domain/writing/segmenter_test.dart e test/ui/writing_sentence_test.dart `FRASE-03 palavra por palavra com os quatro campos` | yes |
| C48 | test/domain/writing/word_dictionary_test.dart `FRASE-04 palavra das lições em português` | yes |
| C49 | test/domain/writing/word_dictionary_test.dart `FRASE-05 palavra do JMdict marcada inglês` | no - asserta o campo `meaningIsEnglish`, não a marca "(inglês)" que a tela mostra |
| C50 | test/domain/writing/segmenter_test.dart `FRASE-06 formas conjugadas acham o dicionário` | no - prova os exemplos nomeados; 来る em kana (きます, きた, こない) e 分かった/分かって erram |
| C51 | test/domain/writing/segmenter_test.dart `FRASE-07 caractere sem palavra aparece sozinho` | yes |
| C52 | test/data/google_translator_test.dart e test/ui/writing_sentence_test.dart `FRASE-08 traduzir mostra a tradução no app` | yes |
| C53 | test/ui/writing_sentence_test.dart `FRASE-09 traduzir desativado sem frase` | yes |
| C54 | test/domain/writing/writing_history_service_test.dart e test/ui/writing_sentence_test.dart `FRASE-10 frase gravada sem duplicar` | yes |
| C55 | test/ui/writing_sentence_test.dart `FRASE-11 limpar frase esvazia a linha` | yes |
| C56 | test/domain/writing/writing_history_service_test.dart e test/ui/writing_history_page_test.dart `FRASE-12 frases da mais recente` | yes |
| C57 | test/ui/writing_history_page_test.dart `FRASE-13 frase da lista volta para a linha` | yes |
| C58 | test/ui/writing_history_page_test.dart `FRASE-14 frases vazia avisa` | yes |
| C59 | test/domain/writing/segmenter_test.dart `FRASE-15 palavra por palavra sem rede` | yes |
| C60 | test/data/google_translator_test.dart e test/ui/writing_sentence_test.dart `FRASE-16 abrir no Google Tradutor com a frase` | yes |
| C61 | test/ui/writing_sentence_test.dart `FRASE-17 frase mudada tira a tradução` | yes |
| C62 | test/domain/writing/writing_deck_test.dart `DECK-01 cria o deck Kanji escritos` | yes |
| C63 | test/domain/writing/writing_deck_test.dart `DECK-02 acrescenta só os que faltam` | yes |
| C64 | test/domain/writing/writing_deck_test.dart `DECK-03 cartão no formato do catálogo` | yes |
| C65 | test/ui/writing_history_page_test.dart `DECK-04 aviso com o número adicionado` | yes |
| C66 | test/ui/writing_history_page_test.dart `DECK-05 adicionar desativado sem histórico` | yes |
| C67 | test/ui/writing_nav_test.dart `NAV-01 aba Escrever depois de Lições` | yes |
| C68 | test/ui/writing_nav_test.dart `NAV-02 atalho do Início abre Escrever` | yes |
| C69 | test/ui/credits_page_test.dart `NAV-03 créditos com KanjiVG KANJIDIC2 e JMdict` | yes |
| C70 | test/l10n/writing_l10n_test.dart `NAV-04 textos novos em pt e en` | yes |
| C71 | test/ui/writing_page_test.dart `EDGE-01 desfazer desativado com quadro vazio` | yes |
| C72 | test/domain/writing/offline_recognizer_test.dart e test/ui/writing_canvas_test.dart `EDGE-02 toque conta como traço` | yes |
| C73 | test/domain/writing/offline_recognizer_test.dart e test/ui/writing_page_test.dart `EDGE-03 traços demais ainda mostram 5` | yes |
| C74 | test/data/google_translator_test.dart e test/ui/writing_sentence_test.dart `EDGE-04 tradução falha avisa e mantém a frase` | yes |
| C75 | test/ui/writing_history_page_test.dart `EDGE-05 histórico grande monta só o visível` | yes |
| C76 | test/ui/writing_sentence_test.dart `EDGE-06 falha ao abrir o tradutor avisa` | yes |
| C77 | test/ui/writing_page_test.dart `REC-16 Ctrl+Z desfaz o último traço` | yes - self-verified (degraded - no sub-agent): falha sem o atalho (conferido com a mudança de lib/ guardada); Z sem Ctrl não desfaz; segundo Ctrl+Z esvazia o quadro |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 (ORD-07, C41): traço curto escrito ao contrário é pintado como certo, sem "Sentido invertido." | `lib/domain/writing/stroke_practice.dart:71` e `:122-125`: o casamento só olha as pontas a até `endLimit` 0,2 da caixa e a forma média a até 0,12; um traço com menos de ~22/109 cabe nos dois limites invertido. Em HEAD, 6.976 de 6.976 traços com menos de 20/109 (pontos de 海, ぅ 1, う 1, お 3, dakuten de が e じ...) e 1.754 de 6.371 entre 20 e 30 são aceitos invertidos. O teste (`test/domain/writing/stroke_practice_test.dart:79`) só inverte o horizontal longo de 十 | Decidir o sentido pela direção do traço (vetor início→fim ou as direções reamostradas) antes de aceitar como certo, com limite relativo ao tamanho do traço; testar um traço curto invertido (ex.: ぅ traço 1, ou um ponto de 海) esperando `reversed` | 3ec47ee |
| F2 (ORD-06, C40): em 113 caracteres um traço posterior escrito primeiro é pintado como o traço 1 | `lib/domain/writing/stroke_practice.dart:70-73` aceita o traço esperado antes de comparar com os outros; traços paralelos e próximos (劇, 喜, 報, 壁, 幹, 慧...) casam com o esperado dentro de 0,2/0,12. O teste só usa 十, de traços distantes | Quando o traço casa com o esperado e com outro, ficar com o de menor custo de forma e avisar "Fora da ordem" se o outro for mais próximo; testar com 喜 ou 劇 escrevendo um traço posterior primeiro | 18ab204 |
| F3 (FRASE-06, C50): 来る escrito em kana e 分かった/分かって não acham a forma do dicionário | `lib/domain/writing/segmenter.dart:157-159`: as regras de きます/きた/こない procuram `くる`, mas o dicionário só tem a escrita 来る; きます sai き + ます ("trout", inglês), きた sai き + た, こない sai こ + ない, embora o comentário da linha 153 prometa "(します, きた)". `segmenter.dart:172-177` testa os godan em ordem fixa (う, つ, る), então 分かった e 分かって viram 分かつ ("to divide") em vez de 分かる. O teste (`test/domain/writing/segmenter_test.dart:62`) prova só os exemplos nomeados | Achar 来る também pela leitura くる nas regras de kana; entre godan ambíguos (った, って) preferir a palavra das lições ou tentar る antes de つ; testar きます, きた, こない e 分かった | 0a6a06f |
| F4 (REC-13, C12): "ー" sozinho continua candidato, e o teste espera isso | `lib/domain/writing/recognizer.dart:26` aceita qualquer texto só de kana, e U+30FC entra pela linha 39; `test/domain/writing/recognizer_test.dart:12` espera `['一', 'ー', '勉強', ...]`. A spec (Assumptions, "Candidatos online") diz que "ー" sozinho sai | Tirar o candidato feito só de marcas (ー, ゝ, ゞ, ヽ, ヾ, 々) e trocar a expectativa do teste para "ー" sozinho sair, mantendo コーヒー | 2fe7d1c |
| F5 (FRASE-05, C49): o teste da marca "(inglês)" asserta o campo, não o que a tela mostra | `test/domain/writing/word_dictionary_test.dart:45` só olha `meaningIsEnglish`; nenhum teste de tela procura "(inglês)" no palavra por palavra, que `lib/ui/writing_sentence.dart:181` monta | Em `test/ui/writing_sentence_test.dart`, escrever uma palavra só do JMdict (ex.: 経済) e esperar o significado seguido de " (inglês)" dentro de `writing-words`, e uma palavra das lições sem a marca | ea09add |
