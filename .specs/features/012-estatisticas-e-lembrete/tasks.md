# 012 Estatísticas e lembrete Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/012-estatisticas-e-lembrete/design.md`
**Status**: Done
**Approved**: 2026-11-23 - user: "Td aprovado"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus o padrão das features 009/010/011/014 (`test/domain`, `test/ui`, `test/l10n`, `test/data`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Banco (`lib/data/database.dart`) | integration | Migração 6 → 7 preserva dados e cria `study_days`; banco novo já tem a tabela | `test/data/*_test.dart` | `flutter test -r github` |
| Regras (`lib/domain/stats/`) | integration | Banco drift em memória e relógio fixo; todos os ramos; 1:1 com os critérios; bordas (sem estudo, deck vazio, dia sem respostas, virada de mês, treino, cartão novo, atrasado) | `test/domain/stats/*_test.dart` | `flutter test -r github` |
| Regras puras (`streak.dart`, `reminder_plan.dart`) | unit | Todos os ramos; datas fixas; hoje estudado/não estudado; horário já passou | `test/domain/stats/*_test.dart` | `flutter test -r github` |
| Plugin (`lib/data/notifier.dart`, `LocalNotifier`) | none | Build gate + walk no emulador Android (LEMB-07, LEMB-09, LEMB-10) | - | build gate |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + cada aviso + texto exato; banco em memória e relógio fixo; `FakeNotifier` que registra pedidos e horários; parâmetro `platform` | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor, com plural | `test/l10n/*_test.dart` | `flutter test -r github` |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco | `flutter test -r github` |
| Build | Fim de fase e tarefa do plugin | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Dados e regras

```
T01 → T02 → T03 → T04 → T05 → T06 → T07
```

### Phase 2: Gravar o dia e lembrete

```
T08 → T09 → T10 → T11 → T12 → T13
```

### Phase 3: Telas

```
T14 → T15 → T16 → T17 → T18 → T19 → T20
```

---

## Task Breakdown

### T01: Tabela de dias estudados

**What**: Tabela `StudyDays` (`day` meia-noite local, chave primária), `schemaVersion` 7 com `createTable` na migração de 6; código gerado.
**Where**: `lib/data/database.dart`
**Depends on**: None
**Reuses**: migrações existentes de `onUpgrade`
**Requirement**: SEQ-01

**Done when**:

- [x] Teste: banco v6 com revisões migra para v7 com as revisões intactas e `study_days` vazia
- [x] Teste: inserir o mesmo dia duas vezes deixa uma linha
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T02: Dias estudados

**What**: `StudyDays` com `mark(at)`, `days()` (união de revisões e treinos, lições concluídas, quiz de kana, kanji escritos, frases salvas e `study_days`, como dia local) e `studiedToday()`.
**Where**: `lib/domain/stats/study_days.dart`
**Depends on**: T01
**Reuses**: dia local de `Scheduler.fromHistory`, padrão de `DailyProgress`
**Requirement**: SEQ-01

**Done when**:

- [x] Teste: cada uma das 6 fontes, sozinha, faz o dia contar; duas fontes no mesmo dia dão um dia só
- [x] Teste: 23:59 e 00:01 locais caem em dias diferentes
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T03: Sequência e recorde

**What**: `Streak.from(days, today)` com `current`, `best` e `studiedToday`.
**Where**: `lib/domain/stats/streak.dart`
**Depends on**: T02
**Reuses**: nenhum
**Requirement**: SEQ-04, SEQ-05

**Done when**:

- [x] Testes: termina hoje; termina ontem sem hoje; sem hoje nem ontem = 0; recorde maior que a atual; buraco de um dia quebra; virada de mês e de ano; conjunto vazio = 0 e 0
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T04: Respostas dos últimos 30 dias

**What**: `StatsService.last30Days({deckId})` com 30 `DayAnswers{day, total, correct}` de hoje-29 a hoje e `percent` nulo sem respostas.
**Where**: `lib/domain/stats/stats_service.dart`
**Depends on**: T03
**Reuses**: join `reviews` → `cards`
**Requirement**: STAT-02, STAT-04, STAT-05, STAT-06, STAT-11, STAT-14

**Done when**:

- [x] Testes: agenda e treino contam; "De novo" não conta como acerto; fora dos 30 dias não entra; filtro de deck; dia sem respostas com `percent` nulo; total e acerto dos 30 dias arredondados
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T05: Estado dos cartões

**What**: `StatsService.cardStates({deckId})` e `cardStatesByDeck()` com novos, aprendendo (< 21 dias) e maduros (≥ 21 dias).
**Where**: `lib/domain/stats/stats_service.dart`
**Depends on**: T04
**Reuses**: `Scheduler.fromHistory`
**Requirement**: STAT-07, STAT-08, STAT-10, STAT-13

**Done when**:

- [x] Testes: cartão só com treino é novo; intervalo 20 é aprendendo e 21 é maduro; por deck inclui deck vazio com zeros; filtro de deck
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T06: Próximos 7 dias

**What**: `StatsService.forecast({deckId})` com 7 contagens de hoje a hoje+6, atrasados em hoje, sem cartões novos.
**Where**: `lib/domain/stats/stats_service.dart`
**Depends on**: T05
**Reuses**: `Scheduler.fromHistory`
**Requirement**: STAT-09, STAT-10

**Done when**:

- [x] Testes: atrasado conta em hoje; hoje+6 entra e hoje+7 não; cartão novo fora; treino não muda a data; filtro de deck
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T07: Horários do lembrete

**What**: `ReminderPlan.fireTimes(now, hour, minute, studiedToday, days: 30)`.
**Where**: `lib/domain/stats/reminder_plan.dart`
**Depends on**: T06
**Reuses**: nenhum
**Requirement**: LEMB-07, LEMB-08

**Done when**:

- [x] Testes: não estudado e antes do horário → hoje é o primeiro de 30; estudado → começa amanhã; horário de hoje já passou → começa amanhã; 30 horários em dias seguidos no horário pedido
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T08: Fala grava o dia

**What**: A rodada de fala chama `StudyDays.mark` quando ouve uma palavra (resultado `Heard` com alternativas), sem gravar a %.
**Where**: `lib/ui/speaking_page.dart`
**Depends on**: None
**Reuses**: `SpeakingPage._hear`
**Requirement**: SEQ-02

**Done when**:

- [x] Teste de widget: com `FakeHearer` que ouve, o dia de hoje aparece em `StudyDays.days()`; com falha de reconhecimento, não aparece; nenhuma tabela guarda a %
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T09: Ouvir grava o dia

**What**: A rodada de ouvir chama `StudyDays.mark` em toda resposta; a agenda do cartão fora da data não muda.
**Where**: `lib/ui/listening_page.dart`
**Depends on**: T08
**Reuses**: resposta em `ListeningPage` (linha 87)
**Requirement**: SEQ-03

**Done when**:

- [x] Teste de widget: responder um cartão fora da data grava o dia e nenhuma revisão
- [x] Testes da 011 seguem verdes
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T10: Escrita grava o dia

**What**: `WritingHistoryService.recordCandidate` e `saveSentence` também gravam o dia em `study_days`.
**Where**: `lib/domain/writing/writing_history_service.dart`
**Depends on**: T09
**Reuses**: `StudyDays.mark`
**Requirement**: SEQ-01

**Done when**:

- [x] Teste: escrever o mesmo kanji em dois dias deixa os dois dias em `StudyDays.days()`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T11: Configuração do lembrete

**What**: `ReminderSettings` (`ChangeNotifier`) em `SharedPreferences`: `enabled` (padrão falso), `time` (padrão 20:00), `setEnabled`, `setTime`.
**Where**: `lib/ui/settings_page.dart`
**Depends on**: T10
**Reuses**: `ReadingSettings`, `WritingSettings`
**Requirement**: LEMB-01, LEMB-11

**Done when**:

- [x] Testes: padrão desligado e 20:00; valores gravados voltam numa instância nova sobre as mesmas preferências
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T12: Notificações do sistema

**What**: Interface `Notifier` e `LocalNotifier` com `flutter_local_notifications` 23.0.4, `timezone` 0.11.2 e `flutter_timezone` 5.1.1 (pubspec), permissões e receivers no `AndroidManifest.xml` e desugaring se o pacote pedir; antes de escrever, ler o README e o exemplo do pacote no pub cache; agenda inexata.
**Where**: `lib/data/notifier.dart`
**Depends on**: T11
**Reuses**: padrão de fronteira de `Speaker` / `Hearer`
**Requirement**: LEMB-03, LEMB-07, LEMB-09, LEMB-10

**Done when**:

- [x] `flutter build apk --debug` e `flutter build windows --debug` passam
- [x] `FakeNotifier` em `test/support/` registra permissão, horários, título e texto
- [x] Gate check passes: build gate

**Tests**: none
**Gate**: build

---

### T13: Sincronizar o lembrete

**What**: `ReminderSync.refresh()`: desligado → `cancelAll`; ligado → `replaceAll(ReminderPlan.fireTimes(...))` com título e texto; erro do plugin não sobe.
**Where**: `lib/domain/stats/reminder_sync.dart`
**Depends on**: T12
**Reuses**: `StudyDays.studiedToday`, `ReminderPlan`
**Requirement**: LEMB-05, LEMB-06, LEMB-07, LEMB-08

**Done when**:

- [x] Testes com `FakeNotifier`: desligado cancela; ligado agenda 30 a partir de hoje; estudado hoje começa amanhã; horário novo troca os horários; título "Diving Down" e texto "Você ainda não estudou japonês hoje."; `Notifier` que lança não derruba `refresh`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T14: Textos da 012

**What**: Chaves pt e en: sequência (plural), aviso de manter, recorde, título da tela, "Todos os decks", respostas, acerto, estados, próximos 7 dias, "0 respostas", lembrete diário, permissão negada, texto da notificação.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None
**Reuses**: padrão das chaves da 011
**Requirement**: SEQ-10

**Done when**:

- [x] Teste: cada chave nova em pt e en, valor a valor; "1 dia seguido" / "2 dias seguidos" e "1 day in a row" / "2 days in a row"
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T15: Cartão da sequência

**What**: `LobbyStreak` mostra "N dias seguidos", "Recorde: M dias" e, sem estudo hoje com sequência > 0, "Estude hoje para manter a sequência"; toque chama `onOpen`.
**Where**: `lib/ui/lobby_streak.dart`
**Depends on**: T14
**Reuses**: estilo de `LobbyToday`
**Requirement**: SEQ-06, SEQ-07

**Done when**:

- [x] Testes de widget: textos exatos; aviso só sem estudo hoje e com sequência > 0
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T16: Sequência no Início

**What**: O lobby carrega `Streak` junto com o resto, mostra `LobbyStreak` e abre `StatsPage` no toque; recarrega na volta.
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: T15
**Reuses**: `_controller.load()` na volta (linha 91)
**Requirement**: SEQ-08, SEQ-09

**Done when**:

- [x] Testes de widget: depois de uma revisão e da volta ao Início a sequência sobe; toque no cartão abre a tela de estatísticas; testes da 014 seguem verdes
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T17: Gráfico de 30 dias

**What**: `StatsChart` com 30 barras proporcionais, total e acerto abaixo, toque numa barra mostra data, respostas e acerto do dia; "—" sem respostas e "0 respostas" no dia vazio.
**Where**: `lib/ui/stats_chart.dart`
**Depends on**: T16
**Reuses**: `DayAnswers`
**Requirement**: STAT-04, STAT-05, STAT-06, STAT-12, STAT-14

**Done when**:

- [x] Testes de widget: 30 barras com alturas proporcionais; total e acerto; toque mostra o dia; vazio com "—"; dia vazio "0 respostas" sem %
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T18: Tela de estatísticas

**What**: `StatsPage` com seletor de deck ("Todos os decks" primeiro), sequência e recorde, `StatsChart`, estados (total e por deck em "Todos os decks") e próximos 7 dias; deck sumido volta para "Todos os decks".
**Where**: `lib/ui/stats_page.dart`
**Depends on**: T17
**Reuses**: `StatsService`, `StudyDays`, `Streak`
**Requirement**: STAT-01, STAT-02, STAT-03, STAT-07, STAT-08, STAT-09, STAT-15

**Done when**:

- [x] Testes de widget com banco em memória: seletor e troca de deck mudam gráfico, estados e previsão; sequência igual nos dois; lista por deck só em "Todos os decks"; deck apagado volta a "Todos os decks"
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T19: Lembrete em Configurações

**What**: Item "Lembrete diário" (interruptor + horário com `showTimePicker`) só no Android; ligar pede permissão; negada desliga e avisa; mudar horário ou desligar chama `ReminderSync.refresh`.
**Where**: `lib/ui/settings_page.dart`
**Depends on**: T18
**Reuses**: `ReminderSettings`, `ReminderSync`, `FakeNotifier`
**Requirement**: LEMB-01, LEMB-02, LEMB-03, LEMB-04, LEMB-05, LEMB-06

**Done when**:

- [x] Testes de widget: Android mostra desligado e 20:00; Windows não mostra; ligar com permissão agenda; negar volta a desligado com o aviso exato; novo horário reagenda; desligar cancela
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T20: Lembrete no ciclo do app

**What**: `HomeShell` chama `ReminderSync.refresh()` ao abrir, em `resumed`, em `paused` e na volta ao Início; `main.dart` inicia o `LocalNotifier` e o app abre no Início pela notificação.
**Where**: `lib/ui/home_shell.dart`
**Depends on**: T19
**Reuses**: `didChangeAppLifecycleState` (linha 104)
**Requirement**: LEMB-08, LEMB-09, LEMB-10

**Done when**:

- [x] Testes de widget com `FakeNotifier`: abrir, `paused` e `resumed` chamam `refresh`; depois de estudar e ir para o segundo plano o primeiro horário é amanhã
- [x] Gate check passes: build gate

**Tests**: widget
**Gate**: build

**Commit**: `feat(stats): ...` por tarefa

---

## Checks

**C1** - Cada uma das fontes (revisão, treino, lição, quiz de kana, ouvir, fala, escrita, frase) faz o dia local contar como estudado, uma vez por dia (SEQ-01, AC 1)
Proof: run unit | ✅ SEQ-01 cada fonte conta o dia uma vez

**C2** - A rodada de fala grava o dia ao ouvir uma palavra e não grava a % (SEQ-02, AC 2)
Proof: run unit | ✅ SEQ-02 fala grava só o dia

**C3** - Responder na rodada de ouvir um cartão fora da data grava o dia sem revisão nova (SEQ-03, AC 3)
Proof: run unit | ✅ SEQ-03 ouvir fora da data grava o dia sem revisão

**C4** - A sequência termina hoje, ou ontem sem estudo hoje, e é 0 sem hoje nem ontem (SEQ-04, AC 4)
Proof: run unit | ✅ SEQ-04 sequência atual termina hoje ou ontem

**C5** - O recorde é a maior sequência já registrada (SEQ-05, AC 5)
Proof: run unit | ✅ SEQ-05 recorde é a maior sequência

**C6** - O Início mostra "N dias seguidos" e "Recorde: M dias" (SEQ-06, AC 6)
Proof: run unit | ✅ SEQ-06 cartão do Início com sequência e recorde

**C7** - Sem estudo hoje e com sequência > 0, o cartão mostra "Estude hoje para manter a sequência" (SEQ-07, AC 7)
Proof: run unit | ✅ SEQ-07 aviso de manter só sem estudo hoje

**C8** - Na volta ao Início depois de uma revisão, a sequência aparece atualizada (SEQ-08, AC 8)
Proof: run unit | ✅ SEQ-08 volta ao Início atualiza a sequência

**C9** - Tocar no cartão da sequência abre a tela de estatísticas (SEQ-09, AC 9)
Proof: run unit | ✅ SEQ-09 toque no cartão abre as estatísticas

**C10** - Os textos usam "1 dia" e "N dias" em pt e en (SEQ-10, AC 10)
Proof: run unit | ✅ SEQ-10 plural de dias em pt e en

**C11** - O seletor tem "Todos os decks" primeiro, depois cada deck, e começa em "Todos os decks" (STAT-01, AC 1)
Proof: run unit | ✅ STAT-01 seletor começa em Todos os decks

**C12** - Escolher um deck filtra gráfico, estados e próximos 7 dias (STAT-02, AC 2)
Proof: run unit | ✅ STAT-02 deck escolhido filtra os números

**C13** - A sequência e o recorde da tela são os do Início, com qualquer deck escolhido (STAT-03, AC 3)
Proof: run unit | ✅ STAT-03 sequência da tela igual à do Início

**C14** - O gráfico tem 30 barras de hoje-29 a hoje, com altura proporcional às respostas de agenda e treino (STAT-04, AC 4)
Proof: run unit | ✅ STAT-04 30 barras proporcionais às respostas

**C15** - Abaixo do gráfico: total dos 30 dias e acerto inteiro arredondado sem "De novo" (STAT-05, AC 5)
Proof: run unit | ✅ STAT-05 total e acerto dos 30 dias

**C16** - Tocar numa barra mostra a data, as respostas e o acerto do dia (STAT-06, AC 6)
Proof: run unit | ✅ STAT-06 toque na barra mostra o dia

**C17** - Novos = sem revisão da agenda; aprendendo = intervalo < 21; maduros = intervalo ≥ 21 (STAT-07, AC 7)
Proof: run unit | ✅ STAT-07 novos aprendendo e maduros com corte em 21

**C18** - Com "Todos os decks", aparecem os estados de cada deck (STAT-08, AC 8)
Proof: run unit | ✅ STAT-08 estados por deck em Todos os decks

**C19** - Próximos 7 dias de hoje a hoje+6, atrasados em hoje, sem cartões novos (STAT-09, AC 9)
Proof: run unit | ✅ STAT-09 previsão de 7 dias com atrasados em hoje

**C20** - Intervalos e datas seguem a agenda da revisão e ignoram treinos (STAT-10, AC 10)
Proof: run unit | ✅ STAT-10 treino não muda intervalo nem data

**C21** - Os números da tela saem do `StatsService`, testados sem tela (STAT-11, AC 11)
Proof: run unit | ✅ STAT-11 serviço calcula sem tela

**C22** - Sem estudo: sequência 0, recorde 0, 30 barras vazias e acerto "—" (STAT-12, edge 1)
Proof: run unit | ✅ STAT-12 sem estudo mostra zeros e travessão

**C23** - Deck sem cartões mostra 0 novos, 0 aprendendo e 0 maduros (STAT-13, edge 2)
Proof: run unit | ✅ STAT-13 deck vazio com zeros

**C24** - Dia sem respostas: barra vazia e "0 respostas" sem % no toque (STAT-14, edge 3)
Proof: run unit | ✅ STAT-14 dia vazio sem porcentagem

**C25** - Deck escolhido apagado: a tela volta para "Todos os decks" (STAT-15, edge 4)
Proof: run unit | ✅ STAT-15 deck apagado volta para Todos os decks

**C26** - No Android, Configurações mostra "Lembrete diário" desligado e 20:00 na primeira vez (LEMB-01, AC 1)
Proof: run unit | ✅ LEMB-01 Android mostra lembrete desligado às 20:00

**C27** - No Windows, "Lembrete diário" não aparece (LEMB-02, AC 2)
Proof: run unit | ✅ LEMB-02 Windows sem lembrete

**C28** - Ligar pede a permissão e, concedida, agenda os avisos no horário (LEMB-03, AC 3)
Proof: run unit | ✅ LEMB-03 ligar pede permissão e agenda

**C29** - Permissão negada deixa desligado e mostra "Sem permissão de notificação. Libere nas configurações do Android." (LEMB-04, AC 4)
Proof: run unit | ✅ LEMB-04 permissão negada desliga e avisa

**C30** - Outro horário grava e reagenda para ele (LEMB-05, AC 5)
Proof: run unit | ✅ LEMB-05 novo horário reagenda

**C31** - Desligar cancela os avisos (LEMB-06, AC 6)
Proof: run unit | ✅ LEMB-06 desligar cancela os avisos

**C32** - O aviso agendado tem título "Diving Down" e texto "Você ainda não estudou japonês hoje." e aparece no horário no Android (LEMB-07, AC 7)
Proof: walk - emulador Android, lembrete ligado para 2 minutos à frente, sem estudar no dia: a notificação aparece com esse título e texto

**C33** - Com estudo hoje, o primeiro aviso é amanhã (LEMB-08, AC 8)
Proof: run unit | ✅ LEMB-08 estudado hoje começa amanhã

**C34** - Tocar na notificação abre o app no Início, também com o app aberto em outra aba ou tela (LEMB-09, AC 9; app fechado visto no walk)
Proof: run unit | ✅ LEMB-09 toque na notificação volta ao Início

**C35** - Depois de reiniciar o aparelho, o aviso continua agendado (LEMB-10, AC 10)
Proof: walk - emulador Android, lembrete ligado, reiniciar o emulador sem abrir o app: a notificação aparece no horário

**C36** - Ligado e horário ficam gravados depois de fechar o app (LEMB-11, AC 11)
Proof: run unit | ✅ LEMB-11 configuração do lembrete persiste

**C37** - Estudar fora do Início com o app aberto reagenda o lembrete para amanhã (LEMB-08, AC 8)
Proof: run unit | ✅ LEMB-08 estudo fora do Início reagenda o lembrete

---

## Handoff

**Settled mid-build:** publicar no fim (push, tag e Release v0.19.0 com zip do Windows e APKs): user: "Td aprovado" / "Ao fim, faz o commit no github"
**Dispatched:** lote 1 (Fase 1, T01-T07) em 5bcd4fe, returned (3687420, 771 testes); lote 2 (Fase 2, T08-T13) em 832fd26, returned (52132e0, 785 testes); lote 3 (Fase 3, T14-T20) em 076a0c6, returned (4a72d20, 817 testes); Verifier em f25dbf5 (provas 40/40), returned FAIL 3 findings (6f45e6d); correções F1 e F3 por sub-agente em 6f45e6d, returned (813bddb, d5516ca, 818 testes); F2 fechado pela decisão da usuária no Design (7892b72)
**Walked:** 2026-11-23, emulador Medium_Phone_API_37.0, APK release de 4a72d20, dados de estudo existentes no emulador. P1 Sequência: Início mostra "0 dias seguidos · Recorde: 4 dias"; toque abre "Estatísticas" (Todos os decks, 3 barras nos últimos 30 dias, "29 respostas · Acerto: 90%", estados total e por deck). P1 Lembrete: Configurações (engrenagem do Início, rolar até o fim) mostra "Lembrete diário" desligado e "Horário 20:00"; ligar abriu o pedido de permissão do Android, Allow ligou; horário 21:33 pelo seletor (modo teclado); app em segundo plano sem estudo: às 21:33 a notificação "Diving Down / Você ainda não estudou japonês hoje." apareceu (C32). Horário 21:36, HOME e `am kill` do processo; notificação chegou às 21:37; tocar nela abriu o app no Início (C34). Horário 21:43, emulador desligado (o `adb reboot` derrubou o emulador) e ligado do zero sem abrir o app: o boot receiver do plugin reagendou 24/11 21:43 em diante e mostrou a notificação de 21:43 (C35).

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T01 → T02 → T03 → T04 → T05 → T06 → T07
Phase 2:  T08 → T09 → T10 → T11 → T12 → T13
Phase 3:  T14 → T15 → T16 → T17 → T18 → T19 → T20
```
