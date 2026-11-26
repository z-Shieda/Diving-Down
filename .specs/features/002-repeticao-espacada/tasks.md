# 002 — Repetição espaçada e tema escuro Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/002-repeticao-espacada/design.md`
**Status**: Approved
**Approved**: 2026-11-10 - user: "Tarefas aprovadas."
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `.specs/STATE.md`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/`) | unit | Todos os ramos; 1:1 com os critérios da spec; todo caso de borda listado | `test/domain/*_test.dart` | `flutter test -r github` |
| Dados (`lib/data/`) | integration | Migração com arquivo real no schema 1 | `test/data/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto da spec: caminho feliz + mensagem de erro + estado vazio | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | As duas línguas têm as mesmas chaves e todos os textos traduzidos | `test/l10n/*_test.dart` | `flutter test -r github` |
| Configuração nativa (`android/`) | none | build gate only, com prova por walk | - | build gate only |

Todo teste tem no nome o ID do requisito que prova. Testes da 001 mantêm os nomes e mudam só as chamadas (design.md, "Tests da 001 afetados").

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefas com teste de banco | `dart run build_runner build --delete-conflicting-outputs; flutter test -r github` |
| Build | Fim de fase e tarefas só de configuração | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` |

---

## Execution Plan

### Phase 1: Dados e agenda

```
T01 → T02 → T03
```

### Phase 2: Regras da revisão

```
T04 → T05 → T06 → T07 → T08
```

### Phase 3: Exportar e importar

```
T09 → T10
```

### Phase 4: Tema e textos

```
T11 → T12 → T13 → T14
```

### Phase 5: Telas

```
T15 → T16 → T17 → T18
```

---

## Task Breakdown

### T01: Schema versão 2 e migração

**What**: Banco na versão 2 com `grade`, `isPractice`, `newCardsPerDay` e índice em `Reviews.cardId`, migrando o banco da 001 sem perder dados. As chamadas que usavam `correct` passam a usar `grade` só para o projeto compilar.
**Where**: `lib/data/database.dart`
**Depends on**: None
**Reuses**: Data Model do design.md
**Requirement**: MIG-01, SRS-09

**Done when**:

- [x] Teste `MIG-01` cria um arquivo real no schema 1 com SQL, abre na versão 2 e encontra os mesmos decks, cartões e revisões
- [x] Teste `SRS-09`: acerto migrado vira `Grade.good`, erro vira `Grade.again`, limite do deck 20, `isPractice` falso
- [x] Testes da 001 trocam `correct: true` por `Grade.good` e `correct: false` por `Grade.again`, mantendo os nomes
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter test -r github`
- [x] Test count: pelo menos 59 tests pass (real: 59)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): schema 2 com respostas e limite de novos (T01)`

---

### T02: Scheduler.next

**What**: Função pura com a tabela de intervalos do design.
**Where**: `lib/domain/scheduler.dart`
**Depends on**: T01
**Reuses**: `Grade`
**Requirement**: SRS-04, SRS-05, SRS-06, SRS-07

**Done when**:

- [x] Testes `SRS-04` (Errei dá 1 dia, inclusive em cartão com intervalo grande), `SRS-05` (Fácil > Bom > Difícil em cartão novo, com intervalo 1 e com intervalo grande), `SRS-06` (Difícil no mínimo 1), `SRS-07` (Bom seguido sempre aumenta, inclusive com `ease` 1.3)
- [x] Valores exatos do design conferidos: cartão novo dá 1, 1, 2, 3
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 63 tests pass (real: 65)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): cálculo de intervalos SM-2 (T02)`

---

### T03: Scheduler.fromHistory

**What**: Calcular o estado e a próxima data de um cartão a partir das revisões.
**Where**: `lib/domain/scheduler.dart` (modify)
**Depends on**: T02
**Reuses**: `Scheduler.next`
**Requirement**: SRS-01, SRS-02, SRS-03, SRS-08, DAY-07

**Done when**:

- [x] Testes `SRS-01` (sem revisões é novo; só com revisões de treino continua novo), `SRS-02` (a primeira resposta do dia define a próxima data), `SRS-03` (segunda resposta no mesmo dia não muda a data), `SRS-08` (o mesmo histórico dá a mesma agenda), `DAY-07` (treino não muda a data)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 68 tests pass (real: 70)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): agenda a partir do histórico (T03)`

---

### T04: ReviewSession com quatro respostas

**What**: `answer(Grade)`: Errei vai para o fim da fila, os outros saem; placar soma Difícil, Bom e Fácil como acertos.
**Where**: `lib/domain/review_session.dart` (modify)
**Depends on**: None (roda depois da Fase 1)
**Reuses**: Fila da 001
**Requirement**: ANS-02, ANS-03, ANS-05

**Done when**:

- [x] Testes da 001 (`REV-03`, `REV-04`, `REV-06`) passam com `Grade`
- [x] Teste novo cobre Difícil, Bom e Fácil saindo da fila e contando como acertos
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 69 tests pass (real: 72)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): sessão com quatro respostas (T04)`

---

### T05: ReviewService com resposta e treino

**What**: `record(cardId, grade, {practice})` gravando a resposta e a marca de treino.
**Where**: `lib/domain/review_service.dart` (modify)
**Depends on**: T04
**Reuses**: `ReviewService` da 001
**Requirement**: ANS-04, DAY-06

**Done when**:

- [x] Teste grava cardId, cada uma das quatro respostas, data e `isPractice`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 70 tests pass (real: 73)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): grava resposta e treino (T05)`

---

### T06: Limite de novos no DeckService

**What**: `setNewCardsPerDay` com a faixa de 0 a 999.
**Where**: `lib/domain/deck_service.dart` (modify)
**Depends on**: T05
**Reuses**: `RuleError`
**Requirement**: NEW-02, NEW-03

**Done when**:

- [x] Testes: 0 e 999 aceitos; -1, 1000 e texto não numérico recusados com o código novo
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 72 tests pass (real: 75)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): limite de cartões novos (T06)`

---

### T07: DailyQueueService.queueFor

**What**: Montar a fila do dia: vencidos e novos dentro do limite, em ordem aleatória.
**Where**: `lib/domain/daily_queue_service.dart`
**Depends on**: T06
**Reuses**: `Scheduler`
**Requirement**: DAY-01, DAY-02, DAY-03, DAY-09, NEW-01, NEW-04, NEW-05

**Done when**:

- [x] Testes `DAY-01`, `DAY-02`, `DAY-03` (com `Random(seed)`), `DAY-09` (às 23:59 e às 00:00 do dia seguinte, com relógio injetado), `NEW-01` (25 novos dão 20), `NEW-04` (os criados há mais tempo), `NEW-05` (20 respondidos hoje; os outros só no dia seguinte)
- [x] Limite 0 não traz cartão novo
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 80 tests pass (real: 85)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): fila do dia (T07)`

---

### T08: DailyQueueService.countFor

**What**: Contagem igual ao tamanho da fila que a revisão montaria.
**Where**: `lib/domain/daily_queue_service.dart` (modify)
**Depends on**: T07
**Reuses**: `queueFor`
**Requirement**: DAY-08

**Done when**:

- [x] Teste: a contagem é igual ao tamanho de `queueFor` num deck com vencidos, futuros e novos acima do limite
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 81 tests pass (real: 86)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): contagem de cartões do dia (T08)`

---

### T09: ExportService versão 2

**What**: Arquivo versão 2 com limite, resposta e treino.
**Where**: `lib/domain/export_service.dart` (modify)
**Depends on**: None (roda depois da Fase 2)
**Reuses**: Export Format do design.md
**Requirement**: EXP-06

**Done when**:

- [x] Teste `EXP-06` confere `versao_formato` 2, `limite_novos`, `resposta` nas quatro formas e `treino`
- [x] Teste `EXP-01` da 001 continua com o mesmo nome e passa a esperar a versão 2
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 82 tests pass (real: 87)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): exportar na versão 2 (T09)`

---

### T10: ImportService versões 1 e 2

**What**: Ler as duas versões, recusando versão desconhecida e resposta inválida.
**Where**: `lib/domain/import_service.dart` (modify)
**Depends on**: T09
**Reuses**: `ExportService` nos testes de ida e volta
**Requirement**: EXP-07, EXP-08, EXP-09, EXP-10

**Done when**:

- [x] Testes `EXP-07` (mesmo limite, revisões e próximas datas), `EXP-08` (arquivo versão 1 literal), `EXP-09` (versão 3 recusada, contagens iguais), `EXP-10` (resposta desconhecida recusada, contagens iguais)
- [x] Recusas do design cobertas: `treino` não booleano e `limite_novos` fora de 0 a 999
- [x] O caso "versão 2" de `EXP-03` passa a usar versão 3
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 87 tests pass (real: 92)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): importar versões 1 e 2 (T10)`

---

### T11: Textos novos pt/en

**What**: Chaves dos textos da 002 em português e inglês.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None (roda depois da Fase 3)
**Reuses**: Teste `UI-01 inglês traduz todos os textos`
**Requirement**: ANS-01, DAY-04, NEW-03, THEME-02

**Done when**:

- [x] `app_pt.arb` e `app_en.arb` têm "Errei", "Difícil", "Bom", "Fácil", "Nada para revisar hoje", "Revisar tudo mesmo assim", "N para hoje", "O limite precisa ser um número de 0 a 999.", "Escuro", "Claro" e o título das opções
- [x] Testes de l10n continuam verdes, sem exceção nova
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 87 tests pass (real: 94)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos da repetição espaçada e do tema (T11)`

---

### T12: ThemeController e opção nas configurações

**What**: Tema escuro por padrão, escolha nas configurações, troca na hora e escolha guardada.
**Where**: `lib/ui/settings_page.dart` (modify)
**Depends on**: T11
**Reuses**: Padrão do `LocaleController`
**Requirement**: THEME-01, THEME-02, THEME-03, THEME-04

**Done when**:

- [x] Testes de widget `THEME-01`, `THEME-02`, `THEME-03`, `THEME-04` tocam nas opções e conferem o brilho do tema aplicado
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 91 tests pass (real: 98)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tema escuro e opção nas configurações (T12)`

---

### T13: Tema escuro em todas as telas

**What**: Conferir e ajustar lista de decks, cartões, revisão, configurações, formulários e menus no tema escuro.
**Where**: `lib/ui/app.dart` (modify)
**Depends on**: T12
**Reuses**: `ThemeController`
**Requirement**: THEME-05

**Done when**:

- [x] Teste de widget `THEME-05` abre cada tela, um formulário e um menu e confere fundo escuro
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 92 tests pass (real: 99)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tema escuro em todas as telas (T13)`

---

### T14: Abertura nativa escura

**What**: Fundo escuro fixo na abertura do Android.
**Where**: `android/app/src/main/res/values/styles.xml` (modify)
**Depends on**: T13
**Reuses**: Temas gerados pelo `flutter create`
**Requirement**: THEME-06

**Done when**:

- [x] `LaunchTheme` e `NormalTheme` usam fundo escuro, com o sistema em modo claro ou escuro
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] `flutter build apk --debug` passa

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `feat(android): abertura com fundo escuro (T14)`

---

### T15: Quatro botões na revisão

**What**: Trocar Acertei/Errei por Errei, Difícil, Bom e Fácil, gravando a resposta.
**Where**: `lib/ui/review_page.dart` (modify)
**Depends on**: None (roda depois da Fase 4)
**Reuses**: `ReviewSession`, `ReviewService`
**Requirement**: ANS-01, ANS-02, ANS-03, ANS-04, ANS-05

**Done when**:

- [x] Testes de widget `ANS-01` a `ANS-05` tocam nos botões e conferem tela e banco
- [x] Os botões cabem sem cortar a 360 px de largura
- [x] Testes da 001 tocam em "Bom" no lugar de "Acertei", com os mesmos nomes
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 97 tests pass (real: 105)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): quatro respostas na revisão (T15)`

---

### T16: Início da revisão e treino livre

**What**: "Revisar" usa a fila do dia; sem nada para hoje, mostra a mensagem e o treino livre.
**Where**: `lib/ui/cards_page.dart` (modify)
**Depends on**: T15
**Reuses**: `DailyQueueService`
**Requirement**: DAY-01, DAY-04, DAY-05, DAY-06

**Done when**:

- [x] Testes de widget `DAY-04` (mensagem e botão), `DAY-05` (o botão abre todos os cartões), `DAY-06` (a resposta no treino grava com a marca)
- [x] Deck sem cartões continua com "Este deck não tem cartões."
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 100 tests pass (real: 109)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): revisão do dia e treino livre (T16)`

---

### T17: "N para hoje" na lista de decks

**What**: Mostrar a contagem do dia em cada deck, atualizando ao voltar da revisão.
**Where**: `lib/ui/decks_page.dart` (modify)
**Depends on**: T16
**Reuses**: `DailyQueueService.countFor`
**Requirement**: DAY-08

**Done when**:

- [x] Teste de widget `DAY-08` confere "2 para hoje" e o número novo depois de responder
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 101 tests pass (real: 111)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): contagem do dia na lista de decks (T17)`

---

### T18: Limite de novos no menu do deck

**What**: Opção no menu ⋮ para editar o limite, com a mensagem de erro da spec.
**Where**: `lib/ui/decks_page.dart` (modify)
**Depends on**: T17
**Reuses**: `DeckService.setNewCardsPerDay`
**Requirement**: NEW-02, NEW-03

**Done when**:

- [x] Testes de widget `NEW-02` (salvar muda a contagem do dia) e `NEW-03` (mostra o texto exato da spec)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] `flutter build apk --debug` passa
- [x] Test count: pelo menos 103 tests pass (real: 113)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): limite de novos no menu do deck (T18)`

---

## Checks

Os nomes abaixo são os nomes dos testes.

**C1** - Sem tema escolhido, o app usa o tema escuro (THEME-01, AC 1)
Proof: run unit | ✅ THEME-01 sem escolha abre escuro

**C2** - Escolher "Claro" mostra o tema claro sem reabrir (THEME-02, AC 2)
Proof: run unit | ✅ THEME-02 escolher Claro muda na hora

**C3** - Escolher "Escuro" mostra o tema escuro sem reabrir (THEME-03, AC 3)
Proof: run unit | ✅ THEME-03 escolher Escuro muda na hora

**C4** - O tema escolhido continua depois de reabrir (THEME-04, AC 4)
Proof: run unit | ✅ THEME-04 tema fica guardado ao reabrir

**C5** - Lista, cartões, revisão, configurações, formulários e menus têm fundo escuro (THEME-05, AC 5)
Proof: run unit | ✅ THEME-05 telas usam fundo escuro

**C6** - A abertura tem fundo escuro no Android e no Windows (THEME-06, AC 6)
Proof: walk - abrir o app no Android com o sistema em modo claro e no Windows; nenhum fundo branco antes da primeira tela

**C7** - "Mostrar verso" traz "Errei", "Difícil", "Bom" e "Fácil" (ANS-01, AC 1)
Proof: run unit | ✅ ANS-01 mostrar verso traz os quatro botões

**C8** - Tocar "Errei" manda o cartão para o fim da fila (ANS-02, AC 2)
Proof: run unit | ✅ ANS-02 tocar Errei manda o cartão para o fim

**C9** - Tocar "Difícil", "Bom" ou "Fácil" tira o cartão da fila (ANS-03, AC 3)
Proof: run unit | ✅ ANS-03 tocar Difícil, Bom ou Fácil tira da fila

**C10** - Cada toque grava cartão, resposta e data e hora (ANS-04, AC 4)
Proof: run unit | ✅ ANS-04 cada toque grava a resposta

**C11** - O placar soma Difícil, Bom e Fácil como acertos e Errei como erros (ANS-05, AC 5)
Proof: run unit | ✅ ANS-05 placar conta as quatro respostas

**C12** - Sem resposta que conte, o cartão é novo (SRS-01, AC 1)
Proof: run unit | ✅ SRS-01 sem resposta que conte é novo

**C13** - A primeira resposta do dia define a próxima data (SRS-02, AC 2)
Proof: run unit | ✅ SRS-02 primeira resposta do dia define a data

**C14** - Outra resposta no mesmo dia não muda a próxima data (SRS-03, AC 3)
Proof: run unit | ✅ SRS-03 segunda resposta do dia não muda a data

**C15** - "Errei" marca a próxima data para o dia seguinte (SRS-04, AC 4)
Proof: run unit | ✅ SRS-04 Errei volta no dia seguinte

**C16** - Fácil tem intervalo maior que Bom, e Bom maior que Difícil (SRS-05, AC 5)
Proof: run unit | ✅ SRS-05 Fácil maior que Bom maior que Difícil

**C17** - "Difícil" dá pelo menos 1 dia (SRS-06, AC 6)
Proof: run unit | ✅ SRS-06 Difícil dá pelo menos 1 dia

**C18** - "Bom" em dias diferentes sempre aumenta o intervalo (SRS-07, AC 7)
Proof: run unit | ✅ SRS-07 Bom em sequência aumenta o intervalo

**C19** - A agenda sai das revisões gravadas (SRS-08, AC 8)
Proof: run unit | ✅ SRS-08 agenda sai do histórico

**C20** - Revisão da 001: acerto conta como Bom, erro como Errei (SRS-09, AC 9)
Proof: run unit | ✅ SRS-09 revisão antiga vira Bom ou Errei

**C21** - A fila tem os vencidos e os novos dentro do limite (DAY-01, AC 1)
Proof: run unit | ✅ DAY-01 fila tem vencidos e novos no limite

**C22** - Cartões com data futura ficam fora da fila (DAY-02, AC 2)
Proof: run unit | ✅ DAY-02 data futura fica fora da fila

**C23** - A fila vem em ordem aleatória (DAY-03, AC 3)
Proof: run unit | ✅ DAY-03 fila em ordem aleatória

**C24** - Sem nada para hoje, mostra "Nada para revisar hoje" e o botão (DAY-04, AC 4)
Proof: run unit | ✅ DAY-04 tela mostra nada para revisar e o botão

**C25** - "Revisar tudo mesmo assim" abre todos os cartões (DAY-05, AC 5)
Proof: run unit | ✅ DAY-05 treino livre tem todos os cartões em ordem aleatória

**C26** - A resposta no treino livre é gravada como treino (DAY-06, AC 6)
Proof: run unit | ✅ DAY-06 resposta no treino grava a marca

**C27** - Revisões de treino não mudam a agenda (DAY-07, AC 7)
Proof: run unit | ✅ DAY-07 treino não muda a agenda

**C28** - Cada deck mostra "N para hoje" igual ao tamanho da fila (DAY-08, AC 8)
Proof: run unit | ✅ DAY-08 lista mostra N para hoje

**C29** - O dia vira à meia-noite no horário do aparelho (DAY-09, AC 9)
Proof: run unit | ✅ DAY-09 dia vira à meia-noite

**C30** - Sem mudança, o limite é 20 (NEW-01, AC 1)
Proof: run unit | ✅ NEW-01 limite padrão é 20

**C31** - Salvar um limite válido muda a fila do dia (NEW-02, AC 2)
Proof: run unit | ✅ NEW-02 salvar limite muda a contagem

**C32** - Limite inválido mostra "O limite precisa ser um número de 0 a 999." (NEW-03, AC 3)
Proof: run unit | ✅ NEW-03 tela mostra erro do limite

**C33** - Com mais novos que o limite, entram os criados há mais tempo (NEW-04, AC 4)
Proof: run unit | ✅ NEW-04 entram os novos mais antigos

**C34** - Limite atingido hoje deixa os outros novos para o dia seguinte (NEW-05, AC 5)
Proof: run unit | ✅ NEW-05 limite atingido espera o dia seguinte

**C35** - Banco da 001 mantém decks, cartões e revisões (MIG-01, AC 1)
Proof: run unit | ✅ MIG-01 banco da 001 mantém os dados

**C36** - O arquivo exportado é versão 2, com limite, resposta e treino (EXP-06, AC 1)
Proof: run unit | ✅ EXP-06 exporta versão 2

**C37** - Importar versão 2 recria limite e revisões (EXP-07, AC 2)
Proof: run unit | ✅ EXP-07 importa versão 2

**C38** - Importar versão 1 conta acerto como Bom, erro como Errei e usa limite 20 (EXP-08, AC 3)
Proof: run unit | ✅ EXP-08 importa versão 1

**C39** - Versão diferente de 1 e 2 é recusada sem mudar dados (EXP-09, AC 4)
Proof: run unit | ✅ EXP-09 recusa versão desconhecida

**C40** - Resposta desconhecida é recusada sem mudar dados (EXP-10, AC 5)
Proof: run unit | ✅ EXP-10 recusa resposta desconhecida

**C41** - O intervalo não passa de 36500 dias (SRS-10, AC 10; finding F3 do Verifier)
Proof: run unit | ✅ SRS-10 intervalo não passa de 36500 dias

**C42** - A lista recalcula "N para hoje" ao voltar ao app em outro dia (DAY-08, DAY-09; finding F2 do Verifier)
Proof: run unit | ✅ DAY-09 lista recalcula ao voltar em outro dia

**C43** - O aviso de rodapé tem fundo escuro e texto claro no tema escuro (THEME-05, AC 5)
Proof: run unit | ✅ THEME-05 aviso de rodapé usa fundo escuro

---

## Handoff

**Settled mid-build:** 2026-11-10 - sub-agentes por lote, user: "Sim, pode usar sub agentes". Push, tag e Release no fim de cada lote, user: "Continue com o combinado do github". Lote 1 (Fases 1+2, T01-T08) = v0.4.0, Lote 2 (Fases 3+4, T09-T14) = v0.5.0, Lote 3 (Fase 5, T15-T18) = v0.6.0.
**Dispatched:** 2026-11-10 - Lote 1 (Fases 1+2, T01-T08) - batch worker - returned 2026-11-10, HEAD ef2d74d, 86 testes, tag v0.4.0. 2026-11-10 - Lote 2 (Fases 3+4, T09-T14) - batch worker, base HEAD ef2d74d - returned 2026-11-10, HEAD 1a9a532, 99 testes, tag v0.5.0. 2026-11-10 - Lote 3 (Fase 5, T15-T18) - batch worker, base HEAD 1a9a532 - returned 2026-11-10, HEAD 251df85, 113 testes. 2026-11-10 - Verifier - base HEAD 05312de - returned 2026-11-10: fail, 5 achados; F2-F5 corrigidos; F1 fechado pelo walk da usuária no Windows; tag v0.6.0
**Walked:** 2026-11-10, HEAD 251df85, pelo orquestrador via adb, emulador Android Medium_Phone_API_37.0, sistema em modo claro (`cmd uimode night no`). APK instalado por cima do app da v0.3.0, sem limpar dados: o deck "Japones N5" continuou, com a interface em português (MIG-01 com dados reais). Captura 250 ms depois de `am start`: fundo escuro, sem branco (THEME-06, Android). Lista: "0 para hoje", correto porque os cartões foram revisados hoje. Tocar no deck → "Revisar": "Nada para revisar hoje" e "Revisar tudo mesmo assim" (DAY-04) → abre os cartões (DAY-05) → "Mostrar verso" mostra Errei, Difícil, Bom, Fácil (ANS-01); responder Fácil e Bom → "Acertos: 2, Erros: 0"; a lista continua "0 para hoje" (DAY-07). Criar deck "Fila" com 3 cartões: "3 para hoje". ⋮ → "Cartões novos por dia": campo com 20 (NEW-01); 1000 mostra "O limite precisa ser um número de 0 a 999." (NEW-03); 2 salva e a lista mostra "2 para hoje" (NEW-02, DAY-08). "Revisar": entram só "um" e "dois" (NEW-04); dois=Errei, um=Difícil, dois=Fácil: o errado voltou no fim (ANS-02, ANS-03); "Acertos: 2, Erros: 1" (ANS-05). "Revisar" de novo: "Nada para revisar hoje", com "tres" fora (NEW-05); lista "0 para hoje". Configurações → "Claro": troca na hora (THEME-02); `am force-stop` e reabrir: continua claro (THEME-04); "Escuro" volta (THEME-03). Tela de revisão, lista e diálogos escuros (THEME-05). ⋮ → Exportar: `Fila.json` com versao_formato 2, limite_novos 2 e respostas errei, dificil, facil (EXP-06). **Windows, pela usuária (build 4cf58bc):** user: "Não teve fundo branco ao iniciar." e "Tema escuro funcionou corretamente". Android, pela usuária antes da 002: user: "Na versão android deu tudo certo." Aviso de rodapé escuro: pedido pela usuária e provado pelo check C43.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T01 → T02 → T03
Phase 2:  T04 → T05 → T06 → T07 → T08
Phase 3:  T09 → T10
Phase 4:  T11 → T12 → T13 → T14
Phase 5:  T15 → T16 → T17 → T18
```

18 tarefas em 3 lotes: Fases 1+2 (8), Fases 3+4 (6), Fase 5 (4).
