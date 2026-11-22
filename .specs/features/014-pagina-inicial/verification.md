# 014-pagina-inicial verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 8e01e0d
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/home_shell_test.dart` `LOBBY-01 app abre na aba Início` | yes - Android e Windows; Início marcado, sem DecksPage nem lista |
| C2 | `test/ui/home_shell_test.dart` `LOBBY-02 Android mostra barra inferior com as quatro abas em ordem` | yes - rótulos, ordem na tela e barra no pé |
| C3 | `test/ui/home_shell_test.dart` `LOBBY-03 tocar na aba mostra a tela e marca a aba` | yes - cada aba, tela única visível e índice marcado |
| C4 | `test/ui/home_shell_test.dart` `LOBBY-04 tela aberta por cima esconde a barra` | yes - deck, revisão, lição e Configurações; quiz e rodada não são abertos no teste, mas usam o mesmo Navigator raiz (não há Navigator aninhado em `lib/`) |
| C5 | `test/ui/home_shell_test.dart` `LOBBY-05 voltar fora do Início leva ao Início` | yes - Decks, Kana e Lições; `SystemNavigator.pop` não chamado |
| C6 | `test/ui/home_shell_test.dart` `LOBBY-06 voltar no Início fecha o app` | yes - falharia com `canPop` sempre falso |
| C7 | `test/ui/lobby_page_test.dart` `LOBBY-07 engrenagem abre Configurações` | yes |
| C8 | `test/ui/decks_page_test.dart` `LOBBY-08 barra do Decks só com Importar e Catálogo` | yes - lista exata de tooltips nas duas plataformas |
| C9 | `test/l10n/lobby_l10n_test.dart` `LOBBY-09 textos do lobby em português e inglês` | yes - todas as chaves novas do diff do `.arb`, valor a valor |
| C10 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_today_test.dart` `LOBBY-10 total de hoje soma os decks` | yes - soma e os mesmos números na aba Decks |
| C11 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_review_test.dart` `LOBBY-11 Revisar abre o deck com mais cartões e desempata pelo nome` | yes - mas só com nomes ASCII; ver achado do desempate |
| C12 | `test/ui/lobby_review_test.dart` `LOBBY-12 ao terminar oferece o próximo deck` | yes - nome, número e os dois botões |
| C13 | `test/ui/lobby_review_test.dart` `LOBBY-13 próximo deck abre a revisão oferecida` | yes - confere os cartões do deck aberto |
| C14 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_review_test.dart` `LOBBY-14 sem próximo volta ao lobby sem oferta` | yes - fim sem próximo e saída no meio |
| C15 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_today_test.dart` `LOBBY-15 total zero mostra Nada para revisar hoje` | yes |
| C16 | `test/ui/home_shell_test.dart` `LOBBY-16 lobby atualiza ao voltar` | no - o passo de criar afirma o mesmo total de antes (`'4'`) e nenhum passo confere o resumo de Meus decks |
| C17 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_decks_test.dart` `LOBBY-17 Meus decks mostra até cinco na ordem` | yes - ordem, corte no quinto e número de cada um; nomes só ASCII |
| C18 | `test/ui/lobby_decks_test.dart` `LOBBY-18 tocar no deck abre o deck` | yes |
| C19 | `test/ui/lobby_decks_test.dart` `LOBBY-19 Ver todos abre a aba Decks` | yes |
| C20 | `test/ui/lobby_activities_test.dart` `LOBBY-20 lobby mostra as quatro atividades` | yes |
| C21 | `test/ui/lobby_activities_test.dart` `LOBBY-21 atalhos de Lições e Kana trocam de aba` | yes - aba marcada e barra visível |
| C22 | `test/ui/lobby_activities_test.dart` `LOBBY-22 Quiz de kana abre a escolha de linhas` | yes |
| C23 | `test/ui/deck_actions_test.dart` e `test/ui/lobby_activities_test.dart` `LOBBY-23 um deck japonês abre a rodada direto` | yes - com um deck em inglês junto |
| C24 | `test/domain/lobby_summary_test.dart`, `test/ui/deck_actions_test.dart` e `test/ui/lobby_activities_test.dart` `LOBBY-24 vários decks japoneses pedem a escolha` | yes - pelos testes de tela; o de domínio prova `LobbySummary.japaneseDecks`, que a UI não usa |
| C25 | `test/domain/lobby_summary_test.dart`, `test/ui/deck_actions_test.dart` e `test/ui/lobby_activities_test.dart` `LOBBY-25 sem deck japonês avisa e não abre a rodada` | yes - texto exato, com e sem decks |
| C26 | `test/ui/lobby_page_test.dart` `LOBBY-26 sem decks mostra boas-vindas com três botões` | yes |
| C27 | `test/ui/lobby_page_test.dart` `LOBBY-27 Conteúdo pronto abre o Catálogo` | yes |
| C28 | `test/ui/lobby_page_test.dart` `LOBBY-28 Importar do Anki abre a escolha do arquivo` | yes |
| C29 | `test/ui/lobby_page_test.dart` `LOBBY-29 Criar deck abre o formulário` | yes |
| C30 | `test/ui/lobby_activities_test.dart` `LOBBY-30 sem decks mantém atividades e kanji do dia` | yes |
| C31 | `test/data/last_lesson_store_test.dart` e `test/ui/lessons_page_test.dart` `LOBBY-31 entrar na lição grava a última aberta` | yes - grava e substitui |
| C32 | `test/domain/lessons/continue_lesson_test.dart` e `test/ui/lobby_continue_test.dart` `LOBBY-32 Continuar mostra a lição não concluída` | yes |
| C33 | `test/ui/lobby_continue_test.dart` `LOBBY-33 Continuar abre a lição` | yes |
| C34 | `test/domain/lessons/continue_lesson_test.dart` e `test/ui/lobby_continue_test.dart` `LOBBY-34 Continuar some com lição concluída ou ausente` | yes - mutação (ignorar `completed`) faz os dois subcasos de concluída falharem |
| C35 | `test/data/last_lesson_store_test.dart` `LOBBY-35 última lição fora da exportação` | yes - `exportDeck` é a única exportação em `lib/` |
| C36 | `test/ui/lobby_kanji_test.dart` `LOBBY-36 cartão do kanji do dia mostra os campos do catálogo` | yes |
| C37 | `test/domain/kanji_of_day_test.dart` `LOBBY-37 kanji do dia fica igual no dia e muda no seguinte` | yes - 00:00/23:59, dia seguinte, horário de verão, sem repetir em 100 dias |
| C38 | `test/domain/kanji_of_day_test.dart` `LOBBY-38 kanji do dia depende só da data` | yes |
| C39 | `test/ui/lobby_kanji_test.dart` `LOBBY-39 ouvir fala o exemplo do kanji` | yes - texto e velocidade exatos |
| C40 | `test/ui/lobby_page_test.dart` `LOBBY-40 carregando mostra indicador` | yes |
| C41 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_decks_test.dart` `LOBBY-41 até cinco decks sem Ver todos` | yes - 0, 1, 5 e 6 decks |
| C42 | `test/ui/lobby_kanji_test.dart` `LOBBY-42 sem voz japonesa mostra o aviso` | yes |
| C43 | `test/ui/home_shell_test.dart` `LOBBY-43 Windows mostra barra lateral com engrenagem no pé` | yes |
| C44 | `captures/lobby-celular-claro.running.png` | não julgado aqui - screens sub-agent |
| C45 | `captures/lobby-celular-escuro.running.png` | não julgado aqui - screens sub-agent |
| C46 | `captures/lobby-desktop-claro.running.png` | não julgado aqui - screens sub-agent |
| C47 | `captures/lobby-desktop-escuro.running.png` | não julgado aqui - screens sub-agent |
| C48 | `test/domain/lobby_summary_test.dart` e `test/ui/lobby_today_test.dart` `LOBBY-48 linha de decks abaixo do total` | yes - texto exato com " · " e corte de uma linha |
| C49 | `test/domain/daily_progress_test.dart` e `test/ui/lobby_today_test.dart` `LOBBY-49 barra de progresso do dia` | yes - ontem, 00:00, repetido, vários decks, treino livre, amanhã; frações 0, 0.25 e 1 |
| C50 | `test/ui/lobby_decks_test.dart` `LOBBY-50 deck sem cartões mostra em dia` | yes |
| C51 | `test/ui/lobby_page_test.dart` `LOBBY-51 Windows mostra a data por extenso` | yes - pt e en, quarta e sábado |
| C52 | `test/ui/lobby_kanji_test.dart` `LOBBY-52 cartão do kanji do dia com rótulos e romaji` | yes no celular e na janela estreita do Windows - textos literais (日 e 上 com "…" no kun e on de exatamente 3 sem "…"), ordem dos rótulos, pt e en; no no Windows a 1280×800 - o teste roda a 800×600, onde o cartão é o estreito (`wide: false`), e o cartão largo das duas colunas não é exercitado |
| C53 | `test/ui/lobby_kanji_test.dart` `LOBBY-53 tocar no kanji do dia abre a ficha` | yes no celular e na janela estreita - confere o kanji da ficha (`info-character` = 日), kana, romaji, significado e Ordem dos traços abrindo `StrokeOrderPage`; no no Windows a 1280×800 - mesmo tamanho de 800×600, o toque no cartão largo não é testado |
| C54 | `test/ui/lobby_decks_test.dart` `LOBBY-54 Windows mostra Ver todos com poucos decks` | yes - Windows a 1280×800 com 1 e 3 decks, ao lado de "Meus decks", toque abre a aba Decks com os decks; Android com 3 continua sem; o C41 alterado espera "Ver todos" só no Windows com 1 e 5 decks e ausente no Android |

Exemplos próprios rodados em `HEAD` (teste descartável, não commitado): kanji do dia em 31/12/2025 (antes da época), 31/12/2026, 28/02/2020 e no fim do ciclo de 100 dias - mesmo kanji às 00:00 e 23:59:59 e outro no dia seguinte, passou; data por extenso no domingo e no 1º de janeiro (`Domingo, 22 de novembro`, `Sunday, November 22`, `Sexta, 1 de janeiro`), passou; 7 decks todos com cartões - Meus decks 5, linha de hoje 7, total 7, passou; desempate com `Ábaco`, `bola` e `Casa` empatados em 4 - falhou (achado abaixo).

Verificação complementar de 2026-11-22 sobre eb7747e (faixa `eb7747e~4..eb7747e`): C52, C53, C54 e as mudanças dos testes de C36 e C41. Exemplos próprios rodados em `HEAD` (teste descartável, não commitado): todos os 100 kanji do kanji-basicos existem no `KanjiDictionary` (a ficha nunca abre vazia), 5 não têm kun (議, 地, 員, 題, 意) e o cartão mostra só o on, o romaji de todas as leituras e exemplos sai só em letras latinas (com `'` em `san'nin`, `an'nai`, `zen'in`, `kan'nuki`); Windows a 1280×800 com 上 - cartão largo (`wide: true`) com os três rótulos, kun com "…" e o toque na linha do exemplo abre a ficha de 上, passou; Windows numa janela de 800×700 com 1 deck mostra "Ver todos", passou; os testes de C36, C52 e C53 rodam a 800×600 no Windows, com o cartão estreito (achado abaixo).

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| O desempate "pelo nome em ordem alfabética" (LOBBY-11, LOBBY-17) põe nomes com inicial acentuada depois do Z | `lib/domain/lobby_summary.dart:37` compara `toLowerCase()` por unidade de código; com `Ábaco`, `bola` e `Casa` empatados em 4, `topDecks` dá `[bola, Casa, Ábaco]` e `nextToReview` dá `bola`, não `Ábaco`; os testes de C11 e C17 só usam nomes ASCII | comparar sem acento (tirar diacríticos antes de `compareTo`) e acrescentar aos testes de C11 e C17 um empate com nome de inicial acentuada | 1c85231 |
| C16 passa sem que o lobby se atualize depois de criar um deck, e nunca confere o resumo de decks | `test/ui/home_shell_test.dart:264-275` - criar um deck vazio e afirmar `lobbyTotal == '4'`, o mesmo valor de antes; nenhum passo de revisar, criar, importar ou apagar olha a seção Meus decks, que o critério também nomeia | depois de criar, afirmar `Vazio` com "em dia" na seção `lobby-decks`; depois de apagar, `Kanji` fora da seção; depois de importar, `Katakana` com "4 para hoje" | 84b8bbd |
| C52, C53 e o C36 alterado não exercitam o cartão largo do Windows (duas colunas, a 1280×800 das capturas): o código tem um ramo próprio (`kanjiCard(wide: true)`, rótulo do significado e leituras empilhadas) que pode perder um rótulo, o romaji ou o toque sem nenhum teste falhar | `test/ui/lobby_kanji_test.dart:52-59` - `pumpLobbyOn` não fixa o tamanho; a 800×600 o `LayoutBuilder` de `lib/ui/lobby_page.dart:267` escolhe uma coluna e `LobbyKanji.wide` é `false` nas duas plataformas; antes de 564f368 o C36 cobria o largo porque `wide` era `usesSideNavigation` | em `pumpLobbyOn`, fixar 1280×800 no Windows e 390×844 no Android (como `pumpLobby` em `lobby_decks_test.dart`) e afirmar `LobbyKanji.wide == true` no Windows; manter um caso de Windows estreito se quiser cobrir os dois | b75f77d |
