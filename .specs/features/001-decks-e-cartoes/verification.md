# 001 — Decks e cartões verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at e1d68ff; round 2 (check_proofs) at 5c2f2ef: 36 pass, 0 fail
**Verifier**: independent sub-agent (author != verifier)

Resultado: 20 holds / 9 weak / 2 fail. As regras (validação, nome repetido, fila, placar, ordenação, importação) ficam em `lib/domain/` e têm testes unitários. AD-005 está cumprido: nenhum texto de interface fixo em `lib/`. Os únicos literais visíveis são o nome nativo da janela e do app (`windows/runner/main.cpp:30`, `AndroidManifest.xml:3`, "diving_down"), que é o nome do produto e não depende do idioma. O FAIL vem de dois walks que não foram feitos (C10 e a metade Windows de C18). Os nove checks fracos estão cobertos por testes de widget do mesmo `Run unit`, que sai com exit 0, mas a `Proof:` deles cita um teste que não garante sozinho o que o check afirma.

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/domain/deck_service_test.dart` `DECK-01 deck salvo aparece na lista` | yes - nome e idioma vêm da `list()` que a tela usa; o teste de widget `DECK-01 tela mostra o deck criado na lista` também cobre |
| C2 | `test/domain/deck_service_test.dart` `DECK-02 recusa nome vazio ou só espaços` | weak - confere `RuleCode.deckNameEmpty`, não o texto "O deck precisa de um nome."; o texto só é conferido em `test/ui/decks_page_test.dart` `DECK-02 tela mostra ...`, que não é a proof |
| C3 | `test/domain/deck_service_test.dart` `DECK-03 recusa deck sem idioma` | weak - confere o código, não "Escolha o idioma do deck."; o texto está em `DECK-03 tela mostra ...` |
| C4 | `test/domain/deck_service_test.dart` `DECK-04 recusa nome repetido` | weak - cobre "japonês " e "  JAPONÊS" (bom), mas confere o código, não "Já existe um deck com esse nome."; o texto está em `DECK-04 tela mostra ...` |
| C5 | `test/ui/decks_page_test.dart` `DECK-05 lista vazia mostra aviso e botão` | yes |
| C6 | `test/domain/card_service_test.dart` `CARD-01 cartão salvo aparece na lista` | yes - frente, verso, leitura e deckId |
| C7 | `test/domain/card_service_test.dart` `CARD-02 recusa frente ou verso vazio` | weak - cinco casos (vazio, espaços, tab), mas confere o código, não "Frente e verso são obrigatórios."; o texto está em `CARD-02 tela mostra ...` |
| C8 | `test/domain/card_service_test.dart` `CARD-03 aceita leitura vazia` | yes - `""` e `null` aceitos |
| C9 | `test/domain/card_service_test.dart` `CARD-04 preserva texto Unicode` | yes - os três exemplos e `" coração "` com espaços voltam idênticos |
| C10 | walk (tasks.md `**Walked:**`) | yes - round 2: walk feito pela usuária no Windows e registrado em tasks.md `**Walked:**`; julgado pelo orquestrador, não pelo Verifier |
| C11 | `test/domain/review_session_test.dart` `REV-01 deck vazio não inicia revisão` | weak - confere `RuleCode.deckEmpty`, não "Este deck não tem cartões."; o texto está em `REV-01 tela mostra ...` |
| C12 | `test/domain/review_session_test.dart` `REV-02 fila tem todos os cartões embaralhados` | yes - 10 cartões, ordem igual à do `Random(7)`, diferente da ordem de entrada, todos presentes |
| C13 | `test/domain/review_session_test.dart` `REV-03 errei manda o cartão para o fim` | yes - `[b, c, a]` |
| C14 | `test/domain/review_session_test.dart` `REV-04 acertei tira o cartão da fila` | yes |
| C15 | `test/domain/review_service_test.dart` `REV-05 resposta grava revisão` | weak - chama `ReviewService.record` direto; não passaria a falhar se a tela deixasse de gravar ao marcar. Quem liga marcar a gravar é `lib/ui/review_page.dart:29`, e isso só é testado em `REV-05 cada toque na tela grava uma revisão` |
| C16 | `test/domain/review_session_test.dart` `REV-06 fim da sessão mostra placar` | weak - confere `correctCount` 3 e `wrongCount` 1, não o placar mostrado; "Acertos: 3, Erros: 1" está em `REV-06 tela termina com ...` |
| C17 | `test/domain/review_service_test.dart` `REV-07 sair no meio mantém revisões` | weak - tautológico: o próprio teste grava as duas revisões e confere que estão lá. Uma tela que só gravasse no fim da sessão continuaria passando. O teste real é `REV-07 sair da tela no meio mantém as revisões` |
| C18 | walk (tasks.md `**Walked:**`) | yes - round 2: walk feito pela usuária no Windows e registrado em tasks.md `**Walked:**`; julgado pelo orquestrador, não pelo Verifier |
| C19 | `test/data/database_test.dart` `DATA-02 dados continuam após fechar e reabrir` | yes - arquivo temporário, todos os campos das três tabelas |
| C20 | `test/domain/export_service_test.dart` `EXP-01 exporta versão, deck, cartões e revisões` | yes - igualdade do JSON inteiro, revisão de outro deck excluída, data em UTC |
| C21 | `test/domain/import_service_test.dart` `EXP-02 importar recria o deck exportado` | yes - nome, idioma, cartões, revisões ligadas ao cartão certo, datas, e exportar de novo dá o mesmo arquivo |
| C22 | `test/domain/import_service_test.dart` `EXP-03 arquivo inválido não altera dados` | yes - os três casos da spec mais idioma e nome; motivo não vazio; contagem das três tabelas igual |
| C23 | `test/domain/import_service_test.dart` `EXP-04 importa com sufixo cópia` | yes - inclui " JAPONÊS n5 "; o original continua com os mesmos cartões e revisões |
| C24 | `test/domain/import_service_test.dart` `EXP-05 numera cópias repetidas` | yes - (cópia), (cópia 2), (cópia 3) |
| C25 | `test/ui/settings_page_test.dart` `UI-01 trocar idioma muda a interface` | weak - o critério diz "todos os textos", mas o teste confere quatro ("Meus decks"/"My decks", "Settings", "Interface language", "Idioma da interface"). `UI-01 pt e en têm as mesmas chaves` não pega um valor em inglês copiado do português. Hoje a implementação está certa: tudo passa por `AppLocalizations`, e os 59 valores conferidos são traduzidos |
| C26 | `test/l10n/l10n_test.dart` `UI-02 idioma inicial segue o sistema` | yes - pt_BR, en_US, ja_JP; a regra fica em `lib/l10n/initial_locale.dart` |
| C27 | `test/domain/card_service_test.dart` `EDIT-01 edição segue regras do cartão` | yes - quatro casos, e o cartão continua como estava |
| C28 | `test/ui/cards_page_test.dart` `EDIT-02 apagar pede confirmação` | yes - o texto da confirmação aparece, cancelar mantém, confirmar apaga só esse cartão |
| C29 | `test/domain/card_service_test.dart` `EDIT-03 apagar cartão remove revisões` | yes - revisões do outro cartão e o deck continuam |
| C30 | `test/domain/deck_service_test.dart` `EDIT-04 renomear segue regras do nome` | yes - vazio, espaços e três formas repetidas; nada mudou |
| C31 | `test/domain/deck_service_test.dart` `EDIT-05 apagar deck remove tudo dele` | yes - o outro deck fica com o cartão e a revisão dele |
| C32 | `test/l10n/l10n_test.dart` `UI-01 inglês traduz todos os textos` | yes - julgado pelo orquestrador no round 2, não pelo Verifier: com `noDecksYet` em inglês copiado do português o teste falha (`Actual: ['noDecksYet']`); exceções só `appTitle`, `settingsPortuguese`, `settingsEnglish` |

Exemplos próprios, rodados em e1d68ff num teste temporário (já apagado), todos de acordo com a spec:
- importar "Japonês N5" quando "(cópia 2)" existe e "(cópia)" não: deu "Japonês N5 (cópia)";
- criar "  JAPONÊS n5 " com "Japonês N5" existente: recusado com `deckNameTaken`;
- importar "  JAPONÊS n5 " sobre "Japonês N5": deu "JAPONÊS n5 (cópia)";
- revisão com `cartao` -1, `cartao` 0.0, ou apontando para um cartão quando `cartoes` está vazio: recusada, nenhum deck criado;
- leitura só com espaços: gravada como veio;
- UI-02 com pt_PT, en e es_ES: deu pt, en e pt.

Fora da spec, só para registro:
- leitura `""` na importação é gravada como `""`, mas `CardService.add` grava `null`;
- uma data com milissegundos num arquivo importado volta exportada com `.000Z`. Os arquivos exportados pelo próprio app já saem com `.000Z`, então a ida e volta de C21 não perde nada.

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 (Major) - C10 / CARD-05 sem prova: ninguém escreveu com o teclado de escrita à mão | tasks.md `**Walked:**`: "Pendentes para a usuária: C10 ... o walk usou ASCII" | a usuária faz o walk de C10 no Windows ("あ" pelo teclado de escrita à mão no campo Frente, salvar, o cartão aparece com "あ") e o registra em `**Walked:**` | 0e60e55 |
| F2 (Major) - C18 / DATA-01 só foi andado no Android | tasks.md `**Walked:**`: "a metade Windows de C18 (rede desligada ...)" pendente | a usuária faz o fluxo criar, 3 cartões, revisar, exportar e importar no Windows com a rede desligada e o registra | 0e60e55 |
| F3 (Minor) - C2, C3, C4, C7, C11 e C16 afirmam a mensagem exata, mas a proof cita o teste de domínio, que confere o `RuleCode` ou o contador. Se o `.arb` mudar "O deck precisa de um nome.", a linha da proof continua ✅ | `test/domain/deck_service_test.dart:32-58`, `card_service_test.dart:36-50`, `review_session_test.dart:20-25,65-82`. O texto só é conferido em `test/ui/decks_page_test.dart:50-82`, `cards_page_test.dart:50-62`, `review_page_test.dart:50-84` | apontar cada `Proof:` para o teste de widget que confere o texto (ex.: C2 `✅ ... DECK-02 tela mostra "O deck precisa de um nome."`, C16 `✅ ... REV-06 tela termina com "Acertos: 3, Erros: 1"`) ou separar o check em regra e texto | 5c2f2ef |
| F4 (Minor) - C15 e C17 citam testes de domínio que não passam pela ação da usuária; o de C17 grava as próprias revisões e não falha nunca | `test/domain/review_service_test.dart:49-64` grava com `service.record` dentro do teste. A gravação no momento do toque está em `lib/ui/review_page.dart:26-36` | apontar C15 para `REV-05 cada toque na tela grava uma revisão` e C17 para `REV-07 sair da tela no meio mantém as revisões` (`test/ui/review_page_test.dart:86-118`) | 5c2f2ef |
| F5 (Minor) - C25 / UI-01 diz "todos os textos", mas o teste confere quatro, e nenhum teste pega um valor de `app_en.arb` igual ao de `app_pt.arb` | `test/ui/settings_page_test.dart:16-40`; `test/l10n/l10n_test.dart:15-25` só confere chaves iguais e valores não vazios | no teste de UI-01, depois de escolher English, conferir também os textos da lista (botão "Create deck", "No decks yet") e, no teste do `.arb`, recusar valor em inglês igual ao português, exceto os nomes próprios ("Diving Down", "Português", "English") | 5c2f2ef |


## Round 2

F3, F4 e F5 fechados em 5c2f2ef: as provas de C2, C3, C4, C7, C11, C15, C16 e C17 citam os testes de tela; novo check C32 (`UI-01 inglês traduz todos os textos`), que falha quando um texto em inglês é cópia do português (mutação em `noDecksYet` conferida). `check_proofs.py` em 5c2f2ef: 36 pass, 0 fail. F1 e F2 fechados em 0e60e55: a usuária fez o walk no Windows (escrita à mão pelo IME Pad; fluxo sem rede com exportar e importar). O veredito FAIL acima é o do Verifier no round 1, mantido como foi escrito.
