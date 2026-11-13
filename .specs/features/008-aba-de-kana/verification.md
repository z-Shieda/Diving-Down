# 008 Aba de kana verification

**Verdict**: PASS
**Proofs**: `proofs.md` at bf35b78 (HEAD fc8bee6 só acrescenta `proofs.md`; diff da feature `9f0540a..fc8bee6`)
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/kana_nav_test.dart` `NAV-01 botão Kana abre a tela com Hiragana selecionada` | yes - toca no botão de tooltip "Kana" na lista, "Kana" na AppBar, as duas abas e `controller.index` 0 |
| C2 | `test/l10n/kana_l10n_test.dart` `NAV-02 textos da tela de kana em pt e en` | yes - as 32 chaves novas do diff do `app_pt.arb` conferidas valor a valor em pt e en, com os parâmetros; nenhum texto fixo nas telas novas (`grep` em `lib/ui/kana_*.dart`) |
| C3 | `test/ui/kana_flow_test.dart` `NAV-03 tela de kana e quiz sem rede` | yes - `HttpOverrides` recusa e conta toda conexão; abre a tela, joga uma rodada e volta com 0 tentativas e 10 respostas gravadas |
| C4 | `test/domain/kana/kana_chart_test.dart` `BOARD-01 quadro com grupos na ordem e extras` | yes - 105/127 itens, 46/25/33/1 e 46/25/33/23, a sequência inteira comparada com o asset da 005 + extras na ordem da spec; a tela confere a ordem dos títulos em `BOARD-01 quadro na tela mostra grupos na ordem` |
| C5 | `test/ui/kana_board_test.dart` `BOARD-02 cores dos estados e rótulo de acessibilidade` | yes - rótulos exatos "あ, a, Aprendido" / "い, i, Aprendendo" / "う, u, Novo", três fundos distintos e mesmo estado com a mesma cor |
| C6 | `test/ui/kana_board_test.dart` `BOARD-03 tocar no kana mostra romaji e estado` | yes - toca em し e acha し, "shi" e "Aprendendo" dentro do `BottomSheet`; ティ "ti" no teste irmão e os 21 romaji do estendido conferidos contra a tabela da spec no domínio |
| C7 | `test/ui/kana_board_test.dart` `BOARD-04 sinal mostra explicação e palavras` | yes - ー e っ tocados, frase exata e as 4 palavras com romaji dentro da folha; ッ e suas palavras no domínio (`BOARD-04 っ, ッ e ー com o sinal e as 4 palavras`) |
| C8 | `test/ui/kana_board_test.dart` `BOARD-05 quadro em 360 dp sem rolagem horizontal` | yes - nas duas abas (katakana com os 23 extras), tema escuro, toda célula dentro de 0..360, todo `Scrollable` vertical e rola até フュ sem exceção |
| C9 | `test/ui/kana_page_test.dart` `BOARD-06 indicador enquanto carrega` | yes - leitura presa num `Completer`: indicador e nenhum kana; ao completar, quadro e sem indicador |
| C10 | `test/domain/kana/kana_status_test.dart` `STATE-01 sem revisão contada é Novo` | yes - sem revisão e só treino → Novo; deck não adicionado em `STATE-08` (progresso) |
| C11 | `test/domain/kana/kana_status_test.dart` `STATE-02 intervalo menor que 7 é Aprendendo` | yes - intervalos 2 e 6 conferidos pelo Scheduler, e treino não muda |
| C12 | `test/domain/kana/kana_status_test.dart` `STATE-03 intervalo de 7 ou mais é Aprendido` | yes - borda exata 7 e 13 |
| C13 | `test/domain/kana/kana_status_test.dart` `STATE-04 quiz sem acerto é Novo` | yes - vazio e só erros |
| C14 | `test/domain/kana/kana_status_test.dart` `STATE-05 três dias de acerto depois do erro é Aprendido` | yes - acertos no mesmo dia do erro contam só depois dele, dois registros no mesmo dia contam um dia; `três acertos no mesmo dia não é Aprendido` cobre o outro lado |
| C15 | `test/domain/kana/kana_status_test.dart` `STATE-06 acerto sem sequência é Aprendendo` | yes - 1 acerto, erro→acerto, acertos antes do erro; o teste irmão faz Aprendido → erro → 2 dias (Aprendendo) → 3º dia (Aprendido) |
| C16 | `test/domain/kana/kana_status_test.dart` `STATE-07 somados é o mais avançado` | yes - os 9 pares |
| C17 | `test/domain/kana/kana_progress_test.dart` `STATE-08 cartão associado pela frente no deck do catálogo` | yes - banco real com `CatalogService.add`; あ Aprendido, し Aprendendo, い Novo; katakana sem deck → nulo; deck sem catalogId ou de outro id ignorado no teste irmão |
| C18 | `test/domain/kana/kana_progress_test.dart` `STATE-09 cartão apagado é Novo` | yes - apaga pelo `CardService`; あ Novo e い segue Aprendendo |
| C19 | `test/ui/kana_deck_banner_test.dart` `STATE-10 deck apagado volta o aviso` | yes - apaga pelo `DeckService`, reabre: aviso exato, "Adicionar deck" e nenhum rótulo Aprendendo/Aprendido; o domínio confere os 127 kana Novo |
| C20 | `test/ui/kana_progress_bar_test.dart` `PROG-01 barras geral e por grupo com dois trechos` | yes - 5 barras na ordem, dois trechos cada, larguras 2/46, 3/46, 2/105, 3/105 da barra com epsilon 0.01 e trechos 0 sem progresso |
| C21 | `test/ui/kana_progress_bar_test.dart` `PROG-02 texto da barra com contagens` | yes - texto exato "2 aprendidos · 3 aprendendo · de 46" dentro da barra certa; 105 no hiragana e 127 no katakana em Somados e em Quiz |
| C22 | `test/ui/kana_page_test.dart` `PROG-03 trocar a fonte recalcula` | yes - o mesmo あ muda de Aprendido para Novo e volta, nas três fontes; as barras mudam com a fonte em `PROG-03 barras mudam com a fonte` (mesma corrida) |
| C23 | `test/ui/kana_progress_bar_test.dart` `PROG-04 visão revisão sem extras` | yes - 4 barras, nenhuma de Extras, "de 104" nos dois alfabetos e っ (Aprendendo no quiz) aparece como Novo |
| C24 | `test/ui/kana_page_test.dart` `PROG-05 abre em Somados` | yes - `selected == {combined}` |
| C25 | `test/ui/kana_flow_test.dart` `PROG-06 volta do quiz com estado novo` | yes - rodada pela tela, "Voltar": あいうえお Aprendendo e "0 aprendidos · 5 aprendendo"; o caminho da revisão em `PROG-06 depois de revisar o deck o estado da revisão aparece` |
| C26 | `test/ui/kana_quiz_setup_test.dart` `QUIZ-01 escolha mostra grupos e linhas` | yes - as 28 linhas, cada uma sob o título do seu grupo, 4 "Marcar todo o grupo", e marcar o grupo marca só as linhas dele; aba Katakana abre a escolha do katakana (`kana_flow_test`) |
| C27 | `test/ui/kana_quiz_setup_test.dart` `QUIZ-02 Começar desativado sem marcação` | yes - desativado, ativo com uma linha, desativado de novo ao desmarcar; devolve as linhas marcadas |
| C28 | `test/domain/kana/kana_quiz_test.dart` `QUIZ-03 rodada de 10 das linhas marcadas` | yes - 200 rodadas: sempre 10, o conjunto exato de あ行+か行; só あ行 repete cada kana 2 vezes no teste irmão |
| C29 | `test/domain/kana/kana_quiz_test.dart` `QUIZ-04 dois sentidos de pergunta` | yes - cada sentido em mais de 40% das perguntas, com o prompt e as alternativas do tipo certo |
| C30 | `test/domain/kana/kana_quiz_test.dart` `QUIZ-05 quatro alternativas distintas` | yes - nos dois alfabetos: 4 distintas, a certa confere com o quadro, todas do alfabeto, romaji distintos no sentido romaji→kana; ヂ/ディ e ヅ/ドゥ nunca juntos no teste irmão |
| C31 | `test/domain/kana/kana_quiz_test.dart` `QUIZ-06 sinal pergunta por palavra` | yes - prompt é uma das 4 palavras do sinal, alternativas só de palavras, uma certa |
| C32 | `test/ui/kana_quiz_page_test.dart` `QUIZ-07 resposta gravada e marcada com Continuar` | yes - errar marca a escolhida e a certa, desativa as opções, mostra "Errado" e "Continuar", grava (kana, false, hora exata); acertar marca só a certa |
| C33 | `test/ui/kana_quiz_page_test.dart` `QUIZ-08 resultado com acertos e errados` | yes - "Acertou 8 de 10", os 2 errados com o romaji na mesma linha, os certos ausentes, "Jogar de novo" e "Voltar"; "Jogar de novo" refaz a rodada com as mesmas linhas no teste irmão |
| C34 | `test/ui/kana_quiz_page_test.dart` `QUIZ-09 sair no meio mantém respostas` | yes - sai na 4ª pergunta sem `AlertDialog`; as 3 respostas gravadas na ordem com o acerto certo |
| C35 | `test/domain/kana/kana_quiz_test.dart` `QUIZ-10 quiz não cria revisões` | yes - revisões e cartões iguais antes e depois de 3 respostas |
| C36 | `test/ui/kana_deck_banner_test.dart` `DECK-01 aviso de deck não adicionado` | yes - texto exato nas duas abas, com "Adicionar deck" e sem "Revisar deck" |
| C37 | `test/ui/kana_deck_banner_test.dart` `DECK-02 adicionar deck pela tela de kana` | yes - toca, troca por "Revisar deck", deck `katakana` com 104 cartões; voltar à lista e ver o deck está em `DECK-02 deck adicionado na tela de kana aparece na lista ao voltar` (`kana_nav_test`) |
| C38 | `test/ui/kana_deck_banner_test.dart` `DECK-03 revisar deck abre a revisão` | yes - abre `ReviewPage` com um dos 20 novos do dia |
| C39 | `test/ui/kana_deck_banner_test.dart` `DECK-04 falha ao adicionar mantém o aviso` | yes - gatilho aborta o 3º cartão: mensagem exata, aviso e botão ativo, nenhum deck no banco |

Exemplos próprios rodados em `HEAD` (teste descartável em `test/`, apagado; `git status` limpo):
- Quiz: acerto d1, erro d2, acerto d3, erro d4, acertos d5 e d6 → Aprendendo; mais d7 → Aprendido. Três acertos e um erro mais tarde no dia do 3º → Aprendendo. Respostas fora de ordem de inserção → ordena pela hora. Acertos às 23:59 de 31/10 e 00:01 de 1/11 contam dois dias. Correto.
- Quiz com só わ行 (2 kana), 300 rodadas: 10 perguntas, わ e を 5 vezes cada, 4 alternativas distintas; só ん行 → 10 vezes ん. Katakana com ダ行 + Extras + ア行: romaji→kana nunca tem dois kana com o mesmo romaji. Correto. No quadro, só o katakana tem romaji repetido (di: ヂ/ディ; du: ヅ/ドゥ), e o quiz os separa.
- Folha de detalhe a 411 px (largura do emulador): o `BottomSheet` mede 411 de 411; o conteúdo é uma coluna centralizada de 72 px para し. A "~1/3 da largura" do walk é o conteúdo estreito centralizado, não a folha. Nenhum critério fixa a largura; não é finding.
- Notas sem finding: o rótulo de っ/ッ/ー é "<kana>, <estado>" (o sinal não tem romaji, pela Assumption da spec); no resultado do quiz, o erro de um sinal aparece como a palavra perguntada (ex.: きって kitte).

## Findings

None - os 39 testes das provas abertos e julgados contra os critérios; probes das bordas de STATE-05 (intercalado, mesmo dia, virada de mês), QUIZ-03/05 (わ行, ん行, romaji igual ヂ/ディ), 360 px com extras do katakana no tema escuro e a largura da folha de detalhe.
