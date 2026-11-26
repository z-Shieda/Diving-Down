# 002-repeticao-espacada verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 05312de
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/theme_test.dart` `THEME-01 sem escolha abre escuro` | yes - sistema em modo claro, brilho escuro |
| C2 | `test/ui/theme_test.dart` `THEME-02 escolher Claro muda na hora` | yes |
| C3 | `test/ui/theme_test.dart` `THEME-03 escolher Escuro muda na hora` | yes |
| C4 | `test/ui/theme_test.dart` `THEME-04 tema fica guardado ao reabrir` | yes - controlador novo sobre as mesmas preferências, nos dois sentidos |
| C5 | `test/ui/theme_test.dart` `THEME-05 telas usam fundo escuro` | weak - não abre o formulário do limite de novos, criado nesta feature |
| C6 | walk, linha `**Walked:**` de `tasks.md` | yes - round 2: Android no walk do orquestrador; Windows pela usuária, registrado em tasks.md `**Walked:**`; julgado pelo orquestrador, não pelo Verifier |
| C7 | `test/ui/review_page_test.dart` `ANS-01 mostrar verso traz os quatro botões` | yes |
| C8 | `test/ui/review_page_test.dart` `ANS-02 tocar Errei manda o cartão para o fim` | yes |
| C9 | `test/ui/review_page_test.dart` `ANS-03 tocar Difícil, Bom ou Fácil tira da fila` | yes |
| C10 | `test/ui/review_page_test.dart` `ANS-04 cada toque grava a resposta` | yes - cartão, resposta e data exata nas quatro respostas |
| C11 | `test/ui/review_page_test.dart` `ANS-05 placar conta as quatro respostas` | yes |
| C12 | `test/domain/scheduler_test.dart` `SRS-01 sem resposta que conte é novo` | yes |
| C13 | `test/domain/scheduler_test.dart` `SRS-02 primeira resposta do dia define a data` | yes |
| C14 | `test/domain/scheduler_test.dart` `SRS-03 segunda resposta do dia não muda a data` | yes |
| C15 | `test/domain/scheduler_test.dart` `SRS-04 Errei volta no dia seguinte` | yes - fixa o intervalo 1; a conversão em data está no teste de C13 |
| C16 | `test/domain/scheduler_test.dart` `SRS-05 Fácil maior que Bom maior que Difícil` | yes - valores exatos, com os empates de arredondamento |
| C17 | `test/domain/scheduler_test.dart` `SRS-06 Difícil dá pelo menos 1 dia` | yes |
| C18 | `test/domain/scheduler_test.dart` `SRS-07 Bom em sequência aumenta o intervalo` | weak - para em 4 e 6 respostas; a regra quebra em sequências longas |
| C19 | `test/domain/scheduler_test.dart` `SRS-08 agenda sai do histórico` | yes |
| C20 | `test/data/migration_test.dart` `SRS-09 revisão antiga vira Bom ou Errei` | yes |
| C21 | `test/domain/daily_queue_service_test.dart` `DAY-01 fila tem vencidos e novos no limite` | yes |
| C22 | `test/domain/daily_queue_service_test.dart` `DAY-02 data futura fica fora da fila` | yes |
| C23 | `test/domain/daily_queue_service_test.dart` `DAY-03 fila em ordem aleatória` | yes |
| C24 | `test/ui/review_page_test.dart` `DAY-04 tela mostra nada para revisar e o botão` | yes |
| C25 | `test/ui/review_page_test.dart` `DAY-05 revisar tudo abre todos os cartões` | weak - `unorderedEquals` prova "todos", não a "ordem aleatória" da DAY-05 |
| C26 | `test/ui/review_page_test.dart` `DAY-06 resposta no treino grava a marca` | yes |
| C27 | `test/domain/scheduler_test.dart` `DAY-07 treino não muda a agenda` | yes |
| C28 | `test/ui/decks_page_test.dart` `DAY-08 lista mostra N para hoje` | weak - só confere a lista depois de navegar; com a lista aberta o número fica velho |
| C29 | `test/domain/daily_queue_service_test.dart` `DAY-09 dia vira à meia-noite` | yes - agenda e limite, na fila; a lista está no achado de C28 |
| C30 | `test/domain/daily_queue_service_test.dart` `NEW-01 limite padrão é 20` | yes |
| C31 | `test/ui/deck_edit_test.dart` `NEW-02 salvar limite muda a contagem` | yes |
| C32 | `test/ui/deck_edit_test.dart` `NEW-03 tela mostra erro do limite` | yes |
| C33 | `test/domain/daily_queue_service_test.dart` `NEW-04 entram os novos mais antigos` | yes |
| C34 | `test/domain/daily_queue_service_test.dart` `NEW-05 limite atingido espera o dia seguinte` | yes |
| C35 | `test/data/migration_test.dart` `MIG-01 banco da 001 mantém os dados` | yes - arquivo real no schema 1 |
| C36 | `test/domain/export_service_test.dart` `EXP-06 exporta versão 2` | yes |
| C37 | `test/domain/import_service_test.dart` `EXP-07 importa versão 2` | yes |
| C38 | `test/domain/import_service_test.dart` `EXP-08 importa versão 1` | yes |
| C39 | `test/domain/import_service_test.dart` `EXP-09 recusa versão desconhecida` | yes |
| C40 | `test/domain/import_service_test.dart` `EXP-10 recusa resposta desconhecida` | yes |
| C41 | `test/domain/scheduler_test.dart` `SRS-10 intervalo não passa de 36500 dias` | yes - julgado pelo orquestrador no round 2, não pelo Verifier: 60 respostas Bom param em 36500 e a data fica válida |
| C42 | `test/ui/decks_page_test.dart` `DAY-09 lista recalcula ao voltar em outro dia` | yes - julgado pelo orquestrador no round 2, não pelo Verifier: sem a recarga, o teste falha (mutação conferida) |
| C43 | `test/ui/theme_test.dart` `THEME-05 aviso de rodapé usa fundo escuro` | yes - julgado pelo orquestrador no round 2, não pelo Verifier: antes da correção o teste falhou com luminância 0.76 |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| Major - C6/THEME-06: a metade Windows nunca foi percorrida, e `proofs.md` marca C6 como `pass (Walked)` | `tasks.md:638`: "Windows: não feito pelo agente. Pendente para a usuária: metade Windows de C6". O script só confere que a linha existe. A leitura de `windows/runner/flutter_window.cpp:31` indica que a janela só aparece no primeiro quadro, mas a prova escolhida é o walk | abrir o app no Windows, confirmar que não há fundo branco antes da primeira tela e registrar na linha `**Walked:**` | ec1d349 |
| Major - C28/DAY-08 e DAY-09: a lista de decks fica com a contagem de ontem depois da meia-noite | `lib/ui/decks_page.dart:134-138` e `:180`: `load()` só roda ao abrir a tela e ao voltar dos cartões; nada observa o dia nem o retorno do app. Teste descartável: cartão com Errei em 10/11 às 23:50, lista "0 para hoje"; relógio em 11/11 às 8h, app `paused` e `resumed`; `countFor` devolve 1 e a tela continua "0 para hoje" | recalcular a contagem quando o app volta ao primeiro plano e na virada do dia, com um teste de widget que avance o relógio sem navegar | 4cf58bc |
| Major - C18/SRS-07 e DAY-02: o intervalo não tem teto e a próxima data estoura em sequências longas | `lib/domain/scheduler.dart:33-34` e `:73`. Teste descartável, 1 Bom por dia: n=20 dá intervalo 77489063 e data no ano 214183; n=21 dá 193722658 e data no ano -52134, no passado; n=60 dá intervalo 9223372036854775807, que para de crescer, e data 2026-02-28. Arquivo versão 1 com 21 acertos em dias seguidos: em 22/01/2026 `countFor` devolve 1, e o esperado é 0, porque o cartão volta como vencido. Acontece com histórico da 001 (SRS-09, que mostrava todos os cartões em toda sessão) ou arquivo importado; só com respostas da 002 não se alcança. `test/domain/scheduler_test.dart:85-86` para em 33 dias | limitar o intervalo a um máximo que caiba em `DateTime` e testar uma sequência longa, por `next` e por `fromHistory` | 9ad3f48 |
| Minor - C5/THEME-05: o formulário do limite de novos não é conferido | `test/ui/theme_test.dart:109-155` abre os formulários de renomear, criar deck e cartão, mas não `NewCardsLimitDialog` (`lib/ui/decks_page.dart:373`), e a THEME-05 nomeia "formulários" | abrir esse formulário no teste e chamar `expectDarkBackground` | 4cf58bc |
| Minor - C25/DAY-05: o teste não fixa a ordem aleatória | `test/ui/review_page_test.dart:332` usa `unorderedEquals(fronts)`. O embaralhamento só é provado em `REV-02`, na `ReviewSession`; nada prova que o treino livre passa por ele | provar que a fila do treino sai embaralhada, com `Random` injetado | 4cf58bc |

Exemplos próprios em HEAD, além dos achados: limite salvo abaixo do já gasto no dia (2 e 3 com 3 novos respondidos) dá 0 novos, sem erro; limite 4 dá 1 novo; limite 999 dá os 2 restantes. Os testes descartáveis foram apagados.

## Round 2

C28/DAY-08, C5 e C25 fechados em 4cf58bc; C18/SRS-07 em 9ad3f48, com o novo critério SRS-10 na spec. O achado de C6 fechou em ec1d349: a usuária abriu o app no Windows e não viu fundo branco. O veredito FAIL acima é o do Verifier no round 1, mantido como foi escrito.
