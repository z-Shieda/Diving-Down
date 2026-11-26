# 011 Exercício de ouvir Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/011-exercicio-de-ouvir/design.md`
**Status**: In Progress
**Approved**: 2026-11-23 - user: "execute e faça o update no github"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus o padrão das features 009/010/014 (`test/domain`, `test/ui`, `test/l10n`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/speech/listening_round.dart`) | unit | Todos os ramos; 1:1 com os critérios; `Random` com semente; bordas (menos de 10, menos de 4 versos, 1 verso, só na data, nenhum na data) | `test/domain/speech/listening_round_test.dart` | `flutter test -r github` |
| Agenda (`lib/domain/daily_queue_service.dart`) | integration | Banco drift em memória e relógio fixo: vencido, futuro, novo, só treino, outro deck; igual aos vencidos de `queueFor` | `test/domain/daily_queue_service_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + cada aviso + texto exato; `FakeSpeaker` que registra texto e `slow`; banco em memória para as revisões gravadas; `Random` com semente | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco | `flutter test -r github` |
| Build | Fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Regras

```
T01 → T02 → T03 → T04 → T05
```

### Phase 2: Tela da rodada

```
T06 → T07 → T08 → T09 → T10
```

### Phase 3: Entradas

```
T11 → T12 → T13 → T14
```

---

## Task Breakdown

### T01: Cartões na data do deck

**What**: `DailyQueueService.dueCardIds(deckId)` devolve os ids dos cartões não novos com `nextDate` até hoje; `queueFor` passa a usar o mesmo cálculo.
**Where**: `lib/domain/daily_queue_service.dart`
**Depends on**: None
**Reuses**: `Scheduler.fromHistory`, `_reviewsByCard`
**Requirement**: OUVIR-02, OUVIR-15

**Done when**:

- [x] Teste com relógio fixo: vencido entra; futuro, novo, só treino e cartão de outro deck não entram
- [x] Teste: `dueCardIds` = ids vencidos de `queueFor` no mesmo deck
- [x] Testes de `queueFor` existentes seguem verdes
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T02: Montagem da rodada

**What**: `ListeningRound.start(eligible, dueIds, {random, size = 10})`: na data primeiro (sorteados), depois os outros sorteados, até 10, sem repetir; `index`, `total`, `current`, `finished`.
**Where**: `lib/domain/speech/listening_round.dart`
**Depends on**: T01
**Reuses**: forma de `SpeakingRound.start`
**Requirement**: OUVIR-01, OUVIR-02, EDGE-05

**Done when**:

- [x] Testes: 15 elegíveis, 3 na data → 10 sem repetir, os 3 nas primeiras posições; 6 elegíveis → 6; 12 na data → 10 todos da data
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T03: Opções de significado

**What**: Opções por palavra (verso certo + até 3 versos diferentes dos outros elegíveis, ordem sorteada) e `ListeningRound.hasEnoughMeanings(eligible)`.
**Where**: `lib/domain/speech/listening_round.dart`
**Depends on**: T02
**Reuses**: regra de `_optionsFor` em `lib/domain/lessons/exercise_session.dart:63`
**Requirement**: OUVIR-07, EDGE-02, EDGE-03

**Done when**:

- [x] Testes: 4 opções distintas com o verso certo; verso repetido não duplica opção; 3 versos diferentes → 3 opções; 2 → 2; 1 verso → `hasEnoughMeanings` falso
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T04: Resposta, avanço e resultado

**What**: `answer(option)` → `ListeningAnswer(correct, chosen, correctOption, grade)`, `null` se já respondida; `next()` só depois de responder; `correctCount`, `wrongCards`.
**Where**: `lib/domain/speech/listening_round.dart`
**Depends on**: T03
**Reuses**: `Grade` de `lib/data/database.dart`
**Requirement**: OUVIR-10, OUVIR-11, OUVIR-12, OUVIR-13, OUVIR-14, OUVIR-15

**Done when**:

- [x] Testes: certo na data → `Grade.good`; errado na data → `Grade.again`; fora da data → `grade` nulo; segunda resposta → `null` e não muda a contagem; `next()` sem resposta não avança; contagem e lista de erradas no fim
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T05: Textos da rodada

**What**: Chaves novas em pt e en: "Rodada de ouvir", "Ouvir", "Palavra N de T", "Ouvir de novo", "Ouvir devagar", "Continuar", "N de T acertos", "Palavras erradas", avisos EDGE-01 e EDGE-03.
**Where**: `lib/l10n/app_pt.arb` (com o par em inglês e o código gerado)
**Depends on**: T04
**Reuses**: chaves da 010
**Requirement**: OUVIR-22, EDGE-01, EDGE-03

**Done when**:

- [x] Teste confere cada chave nova em pt e en, valor a valor
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T06: Aviso de voz reutilizável

**What**: Extrair `_showNoVoice` do `ListenButtons` para a função pública `showNoVoiceDialog(context, {platform})`, sem mudar o comportamento da 009.
**Where**: `lib/ui/listen_buttons.dart`
**Depends on**: None
**Reuses**: `_showNoVoice`
**Requirement**: EDGE-04

**Done when**:

- [x] Teste de widget: `showNoVoiceDialog` mostra título e passos do Windows e do Android
- [x] Testes da 009 (`listen_buttons_test.dart`) seguem verdes
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T07: Tela da palavra

**What**: `ListeningPage` com "Palavra N de T", fala ao entrar numa palavra (sem repetir a 1ª quando `firstSpoken`), "Ouvir de novo" e "Ouvir devagar", escrita escondida, opções como botões.
**Where**: `lib/ui/listening_page.dart`
**Depends on**: T06
**Reuses**: layout da `SpeakingPage`, `SpeechScope`, `SpeechText.forCard`
**Requirement**: OUVIR-03, OUVIR-04, OUVIR-05, OUVIR-06

**Done when**:

- [x] Testes com `FakeSpeaker`: 1 fala ao entrar na 2ª palavra, escrita ausente; "Palavra 1 de 10"; 3 toques em "Ouvir de novo" → 3 falas normais; "Ouvir devagar" → fala com `slow: true`; voz falha no meio → aviso da 009 e a rodada segue
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T08: Responder e gravar

**What**: Toque numa opção marca verde/vermelho, revela frente, leitura e verso, ignora outros toques, grava a revisão na hora quando há `grade`; "Continuar" vai à próxima.
**Where**: `lib/ui/listening_page.dart`
**Depends on**: T07
**Reuses**: `ReviewService.record`, `speakGreen` / `speakRed`
**Requirement**: OUVIR-08, OUVIR-09, OUVIR-10, OUVIR-11, OUVIR-13, OUVIR-14, OUVIR-15, OUVIR-16

**Done when**:

- [x] Testes com banco em memória: certa → verde + escrita/leitura/verso + revisão `good` não-treino; errada → vermelho + certa em verde + revisão `again`; fora da data → nenhuma revisão; segundo toque não muda marca nem grava; sair na 3ª palavra → só as 2 revisões respondidas
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: full

---

### T09: Resultado

**What**: Depois da última palavra, "N de T acertos" e a lista das erradas com o significado de cada uma.
**Where**: `lib/ui/listening_page.dart`
**Depends on**: T08
**Reuses**: resultado do quiz de kana (008)
**Requirement**: OUVIR-12

**Done when**:

- [x] Teste: rodada de 3 com 2 certas e 1 errada → "2 de 3 acertos" e a errada com o verso
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T10: Lançador da rodada

**What**: `startListening(context, deck, ...)`: avisos EDGE-01 e EDGE-03, monta a rodada com `speakableCards` e `dueCardIds`, fala a 1ª palavra; sem voz japonesa mostra o aviso e não abre; senão abre a `ListeningPage`.
**Where**: `lib/ui/deck_actions.dart`
**Depends on**: T09
**Reuses**: `startSpeaking`
**Requirement**: OUVIR-01, EDGE-01, EDGE-03, EDGE-04, EDGE-05

**Done when**:

- [x] Testes: deck sem elegível → snackbar EDGE-01 e sem página; 1 verso → snackbar EDGE-03; `noJapaneseVoice` → aviso e sem página; deck com 4 elegíveis → "Palavra 1 de 4" e só uma fala da 1ª palavra
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: full

---

### T11: Botão no deck

**What**: Botão com fone (`Icons.headphones`, dica "Rodada de ouvir") ao lado do microfone, só em decks em japonês, que chama `startListening`.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: None
**Reuses**: botão do microfone (FALA-01)
**Requirement**: OUVIR-18

**Done when**:

- [x] Testes: deck `ja` mostra o botão ao lado de "Falar" e abre a rodada; deck de outra língua não mostra
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T12: Escolha de deck comum

**What**: `pickJapaneseDeck` comum extraído de `pickJapaneseDeckAndSpeak`, e `pickJapaneseDeckAndListen` que abre `startListening`.
**Where**: `lib/ui/deck_actions.dart`
**Depends on**: T11
**Reuses**: `pickJapaneseDeckAndSpeak`
**Requirement**: OUVIR-20

**Done when**:

- [x] Testes: dois decks `ja` → diálogo de escolha e a rodada do escolhido; um deck → abre direto; nenhum → aviso; testes LOBBY-23..25 da fala seguem verdes
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T13: Atalho "Ouvir" nas atividades

**What**: Sexto atalho "Ouvir" (`Icons.headphones_outlined`) com `onListen`; celular em 3 linhas de 2, Windows numa linha.
**Where**: `lib/ui/lobby_activities.dart`
**Depends on**: T12
**Reuses**: `_Activity`, `row`
**Requirement**: OUVIR-19, OUVIR-21

**Done when**:

- [x] Testes: "Ouvir" aparece no Windows e no Android; no Android os 6 atalhos ficam em 3 linhas de 2
- [x] Testes do lobby (014) atualizados para 6 atalhos, sem perder o que provam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T14: Início liga o atalho e recarrega

**What**: `LobbyPage` liga `onListen` a `pickJapaneseDeckAndListen` e, ao voltar da rodada, recarrega decks e revisão de hoje.
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: T13
**Reuses**: recarga de `_openCatalog`
**Requirement**: OUVIR-17, OUVIR-20, OUVIR-21

**Done when**:

- [x] Testes: tocar "Ouvir" abre a rodada; responder 1 cartão da data e voltar aumenta a revisão de hoje em 1; Android 390×844 mostra os 6 atalhos e "Meus decks" sem rolar
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: build

**Commit**: `feat(lobby): atalho Ouvir no Início`

---

## Checks

**C1** - "Rodada de ouvir" num deck abre a rodada com até 10 cartões elegíveis, sem repetir (OUVIR-01, AC 1)
Proof: run unit | ✅ OUVIR-01 rodada com até 10 cartões sem repetir

**C2** - Os cartões na data vêm primeiro e os outros completam até 10 (OUVIR-02, AC 2)
Proof: run unit | ✅ OUVIR-02 cartões na data primeiro e completa até 10

**C3** - Ao entrar numa palavra o app fala uma vez, sem mostrar a escrita (OUVIR-03, AC 3)
Proof: run unit | ✅ OUVIR-03 fala a palavra uma vez sem mostrar a escrita

**C4** - A rodada mostra "Palavra N de T" (OUVIR-04, AC 4)
Proof: run unit | ✅ OUVIR-04 mostra Palavra N de T

**C5** - "Ouvir de novo" fala de novo a cada toque, sem limite (OUVIR-05, AC 5)
Proof: run unit | ✅ OUVIR-05 Ouvir de novo sem limite

**C6** - "Ouvir devagar" fala com `slow: true` (metade da velocidade) (OUVIR-06, AC 6)
Proof: run unit | ✅ OUVIR-06 Ouvir devagar fala lento

**C7** - 4 opções: o verso certo e 3 versos diferentes do deck, em ordem sorteada (OUVIR-07, AC 7)
Proof: run unit | ✅ OUVIR-07 quatro opções com o verso certo

**C8** - Opção certa fica verde e revela escrita, leitura e significado (OUVIR-08, AC 8)
Proof: run unit | ✅ OUVIR-08 certa em verde e revela a palavra

**C9** - Opção errada fica vermelha, a certa verde, e revela a palavra (OUVIR-09, AC 9)
Proof: run unit | ✅ OUVIR-09 errada em vermelho e certa em verde

**C10** - Depois de responder, outros toques são ignorados (OUVIR-10, AC 10)
Proof: run unit | ✅ OUVIR-10 ignora outro toque depois de responder

**C11** - "Continuar" vai para a próxima palavra (OUVIR-11, AC 11)
Proof: run unit | ✅ OUVIR-11 Continuar vai para a próxima

**C12** - No fim, "N de T acertos" e as erradas com o significado (OUVIR-12, AC 12)
Proof: run unit | ✅ OUVIR-12 resultado com acertos e erradas

**C13** - Acerto em cartão na data grava revisão "Bom" não-treino (OUVIR-13, AC 1)
Proof: run unit | ✅ OUVIR-13 acerto na data grava Bom

**C14** - Erro em cartão na data grava revisão "De novo" não-treino (OUVIR-14, AC 2)
Proof: run unit | ✅ OUVIR-14 erro na data grava De novo

**C15** - Cartão fora da data não grava revisão (OUVIR-15, AC 3)
Proof: run unit | ✅ OUVIR-15 fora da data não grava revisão

**C16** - Sair no meio mantém as revisões respondidas e não grava as outras (OUVIR-16, AC 4)
Proof: run unit | ✅ OUVIR-16 sair mantém só as respondidas

**C17** - Revisão gravada pela rodada aumenta a revisão de hoje do Início (OUVIR-17, AC 5)
Proof: run unit | ✅ OUVIR-17 revisão da rodada conta no Início

**C18** - "Rodada de ouvir" aparece nas ações do deck, ao lado da fala (OUVIR-18, AC 1)
Proof: run unit | ✅ OUVIR-18 deck japonês mostra Rodada de ouvir

**C19** - O atalho "Ouvir" aparece no Início no Windows e no Android (OUVIR-19, AC 2)
Proof: run unit | ✅ OUVIR-19 atalho Ouvir no Windows e no Android

**C20** - O atalho "Ouvir" pede o deck e abre a rodada dele (OUVIR-20, AC 3)
Proof: run unit | ✅ OUVIR-20 atalho Ouvir pede o deck e abre a rodada

**C21** - No Android, atalhos em 3 linhas de 2 e "Meus decks" sem rolar em 390×844 (OUVIR-21, AC 4)
Proof: run unit | ✅ OUVIR-21 celular 3 linhas de 2 e Meus decks sem rolar

**C22** - Todo texto novo da rodada existe em português e inglês (OUVIR-22, AC 5)
Proof: run unit | ✅ OUVIR-22 textos da rodada em pt e en

**C23** - Deck sem elegível mostra "Este deck não tem palavras para ouvir." e não abre (EDGE-01)
Proof: run unit | ✅ EDGE-01 deck sem palavras para ouvir

**C24** - Menos de 4 versos diferentes mostra só os que existem, mínimo 2 (EDGE-02)
Proof: run unit | ✅ EDGE-02 menos de 4 versos mostra os que existem

**C25** - Um só verso mostra "Este deck precisa de pelo menos 2 significados diferentes." e não abre (EDGE-03)
Proof: run unit | ✅ EDGE-03 deck com um só significado

**C26** - Sem voz japonesa, aviso da 009 e a rodada não abre (EDGE-04)
Proof: run unit | ✅ EDGE-04 sem voz japonesa não abre

**C27** - Deck com menos de 10 elegíveis faz a rodada com todos (EDGE-05)
Proof: run unit | ✅ EDGE-05 menos de 10 usa todos

---

## Handoff

**Settled mid-build:** none
**Dispatched:** lote 1 (Fase 1, T01-T05) em b158362, returned (dbc6aac); lote 2 (Fase 2, T06-T10) em dbc6aac, returned (f34c448; parou por 529 e foi retomado na T10); lote 3 (Fase 3, T11-T14) em f34c448, returned (2080f06; parou por erro do classificador e foi retomado); Verifier em 4d70a93, returned FAIL 4 findings (271acef); correções F1-F4 em 271acef
**Walked:** none

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T01 → T02 → T03 → T04 → T05
Phase 2:  T06 → T07 → T08 → T09 → T10
Phase 3:  T11 → T12 → T13 → T14
```
