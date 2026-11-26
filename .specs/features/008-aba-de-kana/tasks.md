# 008 Aba de kana Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/008-aba-de-kana/design.md`
**Status**: Done
**Approved**: 2026-11-13 - user: "Sim, aprova e executa tudo (Recomendado)"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

A aprovação respondeu, antes de a usuária sair, a "Posso considerar aprovadas [spec e tarefas] se seguirem exatamente estas respostas?"; o texto da opção dizia "Escrevo spec e tasks com suas respostas, registro esta resposta como aprovação, executo (sub-agentes por lote), Verifier e walk no emulador."

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `CLAUDE.md`, `.specs/STATE.md` e o padrão da 005 (`test/domain`, `test/data`, `test/ui`, `test/l10n`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/kana/`) | unit | Todos os ramos; 1:1 com os critérios; todo caso de borda listado; catálogo real lido do asset | `test/domain/kana/*_test.dart` | `flutter test -r github` |
| Dados (`lib/data/`) | integration | Migração com banco real no schema 4 | `test/data/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + erro; texto exato; 360 px e tema escuro nas telas novas | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Mesmas chaves e todo valor novo traduzido, comparado valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`. Prova de gesto cita o teste de tela que faz o gesto. Regra de "dias diferentes" usa pelo menos dois registros no mesmo dia. Tradução provada valor a valor.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefas com teste de banco | `dart run build_runner build --delete-conflicting-outputs; flutter test -r github` |
| Build | Fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` |

---

## Execution Plan

### Phase 1: Regras

```
T01 → T02 → T03 → T04 → T05
```

### Phase 2: Apoio às telas

```
T06 → T07
```

### Phase 3: Tela de kana

```
T08 → T09 → T10 → T11 → T12
```

### Phase 4: Quiz

```
T13 → T14 → T15
```

---

## Task Breakdown

### T01: Schema versão 5

**What**: Tabela `KanaQuizAttempts` (id, kana, correct, answeredAt) e migração 4→5.
**Where**: `lib/data/database.dart`
**Depends on**: None
**Reuses**: Padrão de `_migrateTo4`; teste `test/data/migration_v4_test.dart`
**Requirement**: QUIZ-07

**Done when**:

- [x] `schemaVersion` 5; `_migrateTo5` faz só `createTable(kanaQuizAttempts)` numa transação
- [x] Teste novo `test/data/migration_v5_test.dart` com banco real no schema 4 (deck do catálogo, cartões, revisões, lição concluída): tudo intacto, tabela nova vazia, `user_version` 5
- [x] Testes de migração anteriores passam a esperar `user_version` 5 (nenhuma outra asserção muda)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter test -r github`
- [x] Test count: 339 + pelo menos 1 (341)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): schema 5 com respostas do quiz de kana (T01)`

---

### T02: Quadro de kana

**What**: `KanaChart.build`, `KanaItem`, `KanaRow`, grupos, linhas e a tabela de extras.
**Where**: `lib/domain/kana/kana_chart.dart`
**Depends on**: T01
**Reuses**: `CatalogDeck.kana`, `Romaji.fromKana`
**Requirement**: BOARD-01, BOARD-03, BOARD-04

**Done when**:

- [x] Testes em `test/domain/kana/kana_chart_test.dart` com o catálogo real (`assets/catalog/catalog_ja_v1.json`): hiragana 105 itens (46/25/33/1), katakana 127 (46/25/33/23), ordem dos grupos e do catálogo; linhas あ行…ん行, が行…ぱ行, きゃ…ぴゃ, Extras; romaji あ "a", し "shi", しゃ "sha", ティ "ti", ファ "fa", ヴ "vu", ジェ "je" e os 21 estendidos da spec; ウォ ausente; っ/ッ/ー com o sinal e as 4 palavras com romaji (きって "kitte", コーヒー "koohii", ロボット "robotto")
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 6 (347)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): quadro de hiragana e katakana com extras (T02)`

---

### T03: Regras de estado

**What**: `KanaStatus`, `KanaSource` e `fromReviews`, `fromQuiz`, `combine`.
**Where**: `lib/domain/kana/kana_status.dart`
**Depends on**: T02
**Reuses**: `Scheduler.fromHistory`
**Requirement**: STATE-01, STATE-02, STATE-03, STATE-04, STATE-05, STATE-06, STATE-07

**Done when**:

- [x] Testes em `test/domain/kana/kana_status_test.dart`, um por critério: sem revisão / só treino → Novo; revisão com intervalo < 7 → Aprendendo; intervalo ≥ 7 → Aprendido e "Errei" depois → Aprendendo; quiz só com erros → Novo; 1 acerto → Aprendendo; acertos em 3 dias diferentes → Aprendido; 3 acertos no mesmo dia → Aprendendo; erro depois de Aprendido zera; combinação devolve o maior nos 9 pares
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 9 (357)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): estados dos kana pela revisão e pelo quiz (T03)`

---

### T04: Progresso dos kana

**What**: `KanaProgressService.load`, `KanaProgress.statusOf` e `count` por grupo e fonte.
**Where**: `lib/domain/kana/kana_progress.dart`
**Depends on**: T03
**Reuses**: `AppDatabase` em memória dos testes; `CatalogService.add`
**Requirement**: STATE-08, STATE-09, STATE-10, PROG-01, PROG-02, PROG-04

**Done when**:

- [x] Testes em `test/domain/kana/kana_progress_test.dart` com banco em memória: associação pela frente do cartão no deck com `catalogId`; deck de outro catalogId ou sem catalogId ignorado; cartão apagado → Novo; deck apagado → todos Novo e `deck` nulo; contagens "learned/learning/total" por grupo e geral nas três fontes; na fonte review os extras ficam fora (total 104) e são Novo; total 105/127 em combined e quiz
- [x] Duas consultas (cartões do deck, revisões com `cardId IN`), sem consulta por cartão
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 7 (364)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): progresso dos kana por grupo e fonte (T04)`

---

### T05: Montagem e gravação do quiz

**What**: `KanaQuiz.build`, `KanaQuestion` e `KanaQuizService.record`.
**Where**: `lib/domain/kana/kana_quiz.dart`
**Depends on**: T04
**Reuses**: `KanaChart`, `RuleError`
**Requirement**: QUIZ-03, QUIZ-04, QUIZ-05, QUIZ-06, QUIZ-07, QUIZ-10

**Done when**:

- [x] Testes em `test/domain/kana/kana_quiz_test.dart` com `Random` de semente fixa e 200 rodadas: sempre 10 perguntas; só kana das linhas marcadas (só あ行 → repete); os dois sentidos aparecem; 4 alternativas distintas, uma certa, mesmo alfabeto, sem romaji repetido; っ/ッ/ー perguntam por palavra com alternativas de palavras; `rowIds` vazio → `RuleError`
- [x] `record` grava kana, acerto e hora em `KanaQuizAttempts` e não cria `Reviews` (QUIZ-10)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 7 (373)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): quiz de kana com 10 perguntas (T05)`

---

### T06: Traduções da tela de kana

**What**: Todas as chaves pt/en da tela de kana, do quiz e do aviso de deck.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None
**Reuses**: Padrão de `test/l10n/*_test.dart`
**Requirement**: NAV-02

**Done when**:

- [x] Chaves em `app_pt.arb` e `app_en.arb` (mesmo commit), `flutter gen-l10n`: Kana, Hiragana, Katakana, Somados/Revisão/Quiz, grupos, Extras, estados, "<A> aprendidos · <B> aprendendo · de <N>", aviso de deck, "Adicionar deck", "Revisar deck", "Não foi possível adicionar o deck.", explicações de っ e ー, Quiz, "Marcar todo o grupo", "Começar", "Continuar", "Acertou X de 10", "Jogar de novo", "Voltar"
- [x] Teste `test/l10n/kana_l10n_test.dart` compara cada valor novo em pt e en
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (374)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos da tela de kana em pt e en (T06)`

---

### T07: Início de revisão reaproveitável

**What**: Extrair `CardsPage._startReview` para `startDeckReview(...)` sem mudar o comportamento.
**Where**: `lib/ui/deck_review_launcher.dart`
**Depends on**: T06
**Reuses**: `DailyQueueService`, `ReviewSession`, `ReviewPage`
**Requirement**: DECK-03

**Done when**:

- [x] `CardsPage` chama `startDeckReview`; os testes de revisão existentes (`cards_page_test.dart`, `review_page_test.dart`, `catalog_review_test.dart`) passam sem mudança
- [x] Teste novo em `test/ui/deck_review_launcher_test.dart`: deck com cartões para hoje abre a revisão; deck sem nada para hoje pede confirmação do treino livre
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: anterior + pelo menos 2 (376)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `refactor(ui): início de revisão de deck reaproveitável (T07)`

---

### T08: Tela de kana

**What**: `KanaPage` com abas Hiragana/Katakana, seletor Somados/Revisão/Quiz e carregamento.
**Where**: `lib/ui/kana_page.dart`
**Depends on**: None
**Reuses**: `CatalogLoader`, `KanaProgressService`, `app_harness.dart`
**Requirement**: NAV-01, BOARD-06, PROG-03, PROG-05

**Done when**:

- [x] Testes em `test/ui/kana_page_test.dart`: abre com Hiragana selecionada e Somados escolhido; indicador de carregamento enquanto o progresso não chega; trocar a fonte recolore (kana Aprendido no quiz e Novo na revisão muda de estado ao trocar)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 3 (379)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tela de kana com abas e fonte do progresso (T08)`

---

### T09: Quadro na tela

**What**: Widget do quadro com células coloridas, rótulo de acessibilidade e detalhe ao tocar.
**Where**: `lib/ui/kana_board.dart`
**Depends on**: T08
**Reuses**: `KanaChart`, `KanaProgress.statusOf`
**Requirement**: BOARD-01, BOARD-02, BOARD-03, BOARD-04, BOARD-05

**Done when**:

- [x] Testes em `test/ui/kana_board_test.dart`: grupos na ordem; três cores diferentes; rótulo "あ, a, Aprendido"; tocar em し mostra "shi" e o estado; tocar em ー mostra a explicação e コーヒー "koohii"; a 360 px de largura sem overflow nem rolagem horizontal, também no tema escuro
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 6 (385)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): quadro de kana colorido pelo estado (T09)`

---

### T10: Barras de progresso

**What**: Barra geral e por grupo, com dois trechos e o texto de contagem.
**Where**: `lib/ui/kana_progress_bar.dart`
**Depends on**: T09
**Reuses**: `KanaProgress.count`
**Requirement**: PROG-01, PROG-02, PROG-04

**Done when**:

- [x] Testes em `test/ui/kana_progress_bar_test.dart`: "2 aprendidos · 3 aprendendo · de 46" nos básicos; trechos proporcionais; total "de 105" no hiragana somado; na visão Revisão sem barra de extras e total "de 104"
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 4 (389)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): barras de progresso dos kana (T10)`

---

### T11: Aviso e botões do deck

**What**: Aviso "ainda não foi adicionado" com "Adicionar deck", e "Revisar deck" quando existe.
**Where**: `lib/ui/kana_deck_banner.dart`
**Depends on**: T10
**Reuses**: `CatalogService.add`, `startDeckReview`
**Requirement**: DECK-01, DECK-02, DECK-03, DECK-04, STATE-10

**Done when**:

- [x] Testes em `test/ui/kana_deck_banner_test.dart`: sem deck mostra o aviso exato; "Adicionar deck" cria o deck (aparece na lista de decks) e troca por "Revisar deck"; "Revisar deck" abre a revisão do deck; falha na adição mostra "Não foi possível adicionar o deck." e mantém o aviso; deck apagado volta o aviso
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 5 (394)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): adicionar e revisar o deck pela tela de kana (T11)`

---

### T12: Botão Kana na lista de decks

**What**: `IconButton` "Kana" no topo da lista de decks, ao lado de Lições.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T11
**Reuses**: Botão de Lições
**Requirement**: NAV-01, NAV-02, NAV-03

**Done when**:

- [x] Testes em `test/ui/kana_nav_test.dart`: tocar em "Kana" na lista abre a tela com Hiragana e Katakana; em inglês os textos da tela vêm do arquivo en; tudo funciona sem rede (nenhum acesso de rede no harness)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: anterior + pelo menos 3 (398)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): botão Kana na lista de decks (T12)`

---

### T13: Escolha do quiz

**What**: `KanaQuizSetupPage` com linhas marcáveis por grupo e "Começar".
**Where**: `lib/ui/kana_quiz_setup_page.dart`
**Depends on**: None
**Reuses**: `KanaChart.rows`
**Requirement**: QUIZ-01, QUIZ-02

**Done when**:

- [x] Testes em `test/ui/kana_quiz_setup_test.dart`: grupos e linhas do alfabeto da aba; "Marcar todo o grupo" marca as linhas do grupo; "Começar" desativado sem marcação e ativo com uma linha; 360 px sem overflow
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 3 (402)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): escolha das linhas do quiz de kana (T13)`

---

### T14: Rodada do quiz

**What**: `KanaQuizPage`: pergunta, 4 alternativas, feedback, "Continuar" e resultado.
**Where**: `lib/ui/kana_quiz_page.dart`
**Depends on**: T13
**Reuses**: `KanaQuiz.build`, `KanaQuizService.record`, padrão de `exercise_page.dart`
**Requirement**: QUIZ-03, QUIZ-04, QUIZ-06, QUIZ-07, QUIZ-08, QUIZ-09

**Done when**:

- [x] Testes em `test/ui/kana_quiz_page_test.dart` com `Random` fixo: 10 perguntas; escolher grava e marca a certa e a escolhida errada e mostra "Continuar"; resultado "Acertou X de 10" com os errados e romaji; "Jogar de novo" recomeça com as mesmas linhas; sair no meio mantém as respostas gravadas sem diálogo
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 5 (409)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): rodada de 10 perguntas do quiz de kana (T14)`

---

### T15: Quiz ligado à tela de kana

**What**: Botão "Quiz" na `KanaPage` e recarga do progresso ao voltar de quiz ou revisão.
**Where**: `lib/ui/kana_page.dart` (modify)
**Depends on**: T14
**Reuses**: `KanaQuizSetupPage`
**Requirement**: PROG-06, QUIZ-01

**Done when**:

- [x] Testes em `test/ui/kana_flow_test.dart`: "Quiz" abre a escolha do alfabeto da aba; depois de uma rodada com acerto em あ, a tela mostra あ como Aprendendo e a barra muda; depois de revisar o deck, o estado da revisão aparece
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: anterior + pelo menos 2 (413)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): quiz e progresso atualizado na tela de kana (T15)`

---

## Checks

**C1** - Tocar em "Kana" na lista de decks abre a tela com as abas Hiragana e Katakana, Hiragana selecionada (NAV-01, AC 1)
Proof: run unit | ✅ NAV-01 botão Kana abre a tela com Hiragana selecionada

**C2** - Os textos novos existem em pt e en, valor a valor (NAV-02, AC 2)
Proof: run unit | ✅ NAV-02 textos da tela de kana em pt e en

**C3** - A tela de kana e o quiz funcionam sem rede (NAV-03, AC 3)
Proof: run unit | ✅ NAV-03 tela de kana e quiz sem rede

**C4** - Quadro com grupos na ordem e 105/127 itens (BOARD-01, AC 1)
Proof: run unit | ✅ BOARD-01 quadro com grupos na ordem e extras

**C5** - Três cores e rótulo "あ, a, Aprendido" (BOARD-02, AC 2)
Proof: run unit | ✅ BOARD-02 cores dos estados e rótulo de acessibilidade

**C6** - Tocar num kana mostra o romaji e o estado; estendido com romaji da tabela (BOARD-03, AC 3)
Proof: run unit | ✅ BOARD-03 tocar no kana mostra romaji e estado

**C7** - Tocar em っ/ッ/ー mostra a explicação e as 4 palavras (BOARD-04, AC 4)
Proof: run unit | ✅ BOARD-04 sinal mostra explicação e palavras

**C8** - Quadro cabe em 360 dp sem rolagem horizontal (BOARD-05, AC 5)
Proof: run unit | ✅ BOARD-05 quadro em 360 dp sem rolagem horizontal

**C9** - Indicador de carregamento enquanto o progresso é lido (BOARD-06, AC 6)
Proof: run unit | ✅ BOARD-06 indicador enquanto carrega

**C10** - Sem revisão que conta → Novo pela revisão (STATE-01, AC 1)
Proof: run unit | ✅ STATE-01 sem revisão contada é Novo

**C11** - Intervalo < 7 → Aprendendo (STATE-02, AC 2)
Proof: run unit | ✅ STATE-02 intervalo menor que 7 é Aprendendo

**C12** - Intervalo ≥ 7 → Aprendido (STATE-03, AC 3)
Proof: run unit | ✅ STATE-03 intervalo de 7 ou mais é Aprendido

**C13** - Quiz sem acerto → Novo (STATE-04, AC 4)
Proof: run unit | ✅ STATE-04 quiz sem acerto é Novo

**C14** - Acertos em 3 dias diferentes depois do último erro → Aprendido; 3 no mesmo dia não (STATE-05, AC 5)
Proof: run unit | ✅ STATE-05 três dias de acerto depois do erro é Aprendido

**C15** - Com acerto e não Aprendido → Aprendendo; erro depois de Aprendido volta (STATE-06, AC 6)
Proof: run unit | ✅ STATE-06 acerto sem sequência é Aprendendo

**C16** - Somados = o mais avançado (STATE-07, AC 7)
Proof: run unit | ✅ STATE-07 somados é o mais avançado

**C17** - Associação pela frente do cartão no deck do catálogo (STATE-08, AC 8)
Proof: run unit | ✅ STATE-08 cartão associado pela frente no deck do catálogo

**C18** - Cartão apagado → Novo pela revisão (STATE-09, Edge)
Proof: run unit | ✅ STATE-09 cartão apagado é Novo

**C19** - Deck apagado → todos Novo e aviso de novo (STATE-10, Edge)
Proof: run unit | ✅ STATE-10 deck apagado volta o aviso

**C20** - Barra geral e por grupo com dois trechos proporcionais (PROG-01, AC 1)
Proof: run unit | ✅ PROG-01 barras geral e por grupo com dois trechos

**C21** - Texto "2 aprendidos · 3 aprendendo · de 46" e total 105/127 (PROG-02, AC 2)
Proof: run unit | ✅ PROG-02 texto da barra com contagens

**C22** - Trocar a fonte recalcula cores e barras (PROG-03, AC 3)
Proof: run unit | ✅ PROG-03 trocar a fonte recalcula

**C23** - Visão Revisão sem barra de extras, total 104, extras Novo (PROG-04, AC 4)
Proof: run unit | ✅ PROG-04 visão revisão sem extras

**C24** - A tela abre em Somados (PROG-05, AC 5)
Proof: run unit | ✅ PROG-05 abre em Somados

**C25** - Ao voltar de quiz ou revisão, estados novos (PROG-06, AC 6)
Proof: run unit | ✅ PROG-06 volta do quiz com estado novo

**C26** - "Quiz" mostra grupos com linhas e "Marcar todo o grupo" (QUIZ-01, AC 1)
Proof: run unit | ✅ QUIZ-01 escolha mostra grupos e linhas

**C27** - "Começar" desativado sem linha marcada (QUIZ-02, AC 2)
Proof: run unit | ✅ QUIZ-02 Começar desativado sem marcação

**C28** - Rodada de exatamente 10, só das linhas marcadas, repetindo se preciso (QUIZ-03, AC 3)
Proof: run unit | ✅ QUIZ-03 rodada de 10 das linhas marcadas

**C29** - Os dois sentidos aparecem (QUIZ-04, AC 4)
Proof: run unit | ✅ QUIZ-04 dois sentidos de pergunta

**C30** - 4 alternativas distintas, uma certa, mesmo alfabeto, sem romaji repetido (QUIZ-05, AC 5)
Proof: run unit | ✅ QUIZ-05 quatro alternativas distintas

**C31** - っ/ッ/ー perguntam por palavra (QUIZ-06, AC 6)
Proof: run unit | ✅ QUIZ-06 sinal pergunta por palavra

**C32** - Escolher grava, marca a certa e a errada e mostra "Continuar" (QUIZ-07, AC 7)
Proof: run unit | ✅ QUIZ-07 resposta gravada e marcada com Continuar

**C33** - Resultado "Acertou X de 10", errados, "Jogar de novo" e "Voltar" (QUIZ-08, AC 8)
Proof: run unit | ✅ QUIZ-08 resultado com acertos e errados

**C34** - Sair no meio mantém as respostas, sem diálogo (QUIZ-09, AC 9)
Proof: run unit | ✅ QUIZ-09 sair no meio mantém respostas

**C35** - O quiz não cria revisões nem muda a agenda (QUIZ-10, Edge)
Proof: run unit | ✅ QUIZ-10 quiz não cria revisões

**C36** - Sem deck, aviso "O deck Hiragana ainda não foi adicionado" com "Adicionar deck" (DECK-01, AC 1)
Proof: run unit | ✅ DECK-01 aviso de deck não adicionado

**C37** - "Adicionar deck" cria o deck e troca por "Revisar deck" (DECK-02, AC 2)
Proof: run unit | ✅ DECK-02 adicionar deck pela tela de kana

**C38** - "Revisar deck" abre a revisão de hoje do deck (DECK-03, AC 3)
Proof: run unit | ✅ DECK-03 revisar deck abre a revisão

**C39** - Falha na adição mostra "Não foi possível adicionar o deck." e mantém o aviso (DECK-04, AC 4)
Proof: run unit | ✅ DECK-04 falha ao adicionar mantém o aviso

---

## Handoff

**Settled mid-build:** 2026-11-13 - a usuária saiu e autorizou seguir até o fim com as opções recomendadas, user: "Sim, aprova e executa tudo (Recomendado)"; push, tag e Release a cada lote e APK no fim, user: "Sim, como antes (Recomendado)". Lote 1 = v0.14.0 (Fases 1+2), Lote 2 = v0.15.0 (Fases 3+4).
**Dispatched:** 2026-11-13 - Lote 1 (Fases 1+2, T01-T07) - batch worker - returned 2026-11-13, HEAD 3e549ce, 376 testes, tag v0.14.0. Lote 2 (Fases 3+4, T08-T15) - batch worker - returned 2026-11-13, HEAD 18c1af8, 413 testes, tag v0.15.0. Walk (adb, emulador) - helper sub-agent - sent 2026-11-13, HEAD 3eea34a - returned 2026-11-13. Verifier - sub-agent - sent 2026-11-13, HEAD fc8bee6 - returned 2026-11-13, PASS, 0 findings
**Walked:** 2026-11-13, HEAD 3eea34a, por helper sub-agent via adb (uiautomator dump + input tap/swipe; screenshots só para cores), emulador Android Medium_Phone_API_37.0, APK debug por cima (`adb install -r`, dados da 005 mantidos), modo avião ligado (`airplane_mode_on` = 1; ping "Network is unreachable") e desligado no fim (NAV-03). Migração para o schema 5: decks antigos intactos; ícones do topo "Lições", "Kana", "Importar", "Conteúdo pronto", "Configurações". "Kana" → tela com abas Hiragana (selecionada) e Katakana, "Revisar deck", "Quiz", seletor Somados (selecionado) / Revisão / Quiz (NAV-01, PROG-05). Somados no hiragana: "Geral 0 aprendidos · 0 aprendendo · de 105", Básicos de 46, "Com ゛ e ゜" de 25, Combinações de 33, Extras de 1; katakana: Geral de 127, Extras de 23; Revisão: Geral de 104 sem barra de Extras; Quiz: de 105 (PROG-01..04). Quadro: "あ, a, Novo" … "ぴょ, pyo, Novo", Extras "っ, Novo"; katakana termina em ッ, ー e ファ fa … フュ fyu (21), até 6 colunas, sem rolagem horizontal (BOARD-01, 02, 05). Toque: し → "し / shi / Novo"; ティ → "ティ / ti / Novo" (BOARD-03); ー → "Alonga a vogal anterior / Exemplos / コーヒー koohii / ケーキ keeki / ルール ruuru / スーパー suupaa"; っ → "Dobra a consoante seguinte / Exemplos / きって kitte / がっこう gakkou / ざっし zasshi / いっぱい ippai" (BOARD-04). Deck: "Revisar deck" (Hiragana) abre a revisão com "て" (DECK-03); deck Katakana sem estudo apagado pela lista → aba Katakana mostra "O deck Katakana ainda não foi adicionado" + "Adicionar deck" (DECK-01, STATE-10) → tocar troca por "Revisar deck" (abre revisão com "オ") e o deck "Katakana / Japonês / 20 para hoje" volta à lista (DECK-02, DECK-03). Quiz: "Quiz" → "Escolha o que treinar" com grupos, linhas (あ行 … ん行, キャ行 … ピャ行, Extras) e "Marcar todo o grupo"; "Começar" desativado sem marcação (QUIZ-01, 02). Só あ行 → "Pergunta 1 de 10", dois sentidos ("i" → も/す/りゃ/い; "お" → o/ha/ka/gyo), 4 alternativas distintas, só あいうえお (QUIZ-03..05); erro proposital: escolhida com borda vermelha e ✕, certa com verde e ✓, "Errado", "Continuar"; demais "Certo!" (QUIZ-07); fim "Acertou 9 de 10 / Errados / い i / Jogar de novo / Voltar" (QUIZ-08); Voltar → "Geral 0 aprendidos · 5 aprendendo · de 105", あ…お Aprendendo; visão Revisão continua 0/0 de 104 (PROG-06, STATE-06, QUIZ-10). Extras do katakana: "ケーキ" → ruuru/keeki/koohii/suupaa, "kappu" → スーパー/ネット/カップ/ロボット (QUIZ-06), "Acertou 10 de 10"; "Jogar de novo", 1 resposta (ヴ vu) e voltar do sistema na pergunta 2 → tela Kana sem diálogo, "Extras 0 aprendidos · 11 aprendendo · de 23" (QUIZ-09). Inglês: "Hiragana", "Review deck", "Quiz", "Combined / Review / Quiz", "Overall 0 learned · 5 learning · of 105", "Basic", "With ゛ and ゜", "Combinations", "Extras", "あ, a, Learning", "Lengthens the previous vowel", "Doubles the next consonant", "Choose what to practice / Select the whole group / Start", "Question 1 of 10", "Correct!" (NAV-02); voltou para Português. Dados deixados: deck Katakana recriado (era sem estudo), あいうえお e 11 extras do katakana Aprendendo pelo quiz. Observação sem critério: a folha de detalhe ocupa ~1/3 da largura no celular.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4

Phase 1:  T01 → T02 → T03 → T04 → T05
Phase 2:  T06 → T07
Phase 3:  T08 → T09 → T10 → T11 → T12
Phase 4:  T13 → T14 → T15
```

15 tarefas em 2 lotes: Fases 1+2 (7), Fases 3+4 (8).
