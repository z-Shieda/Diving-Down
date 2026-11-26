# 014 Página inicial (lobby) Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/014-pagina-inicial/design.md`
**Status**: Approved
**Approved**: 2026-11-18 - user: "Aprova e executa (Recomendado)"
**Settled at approval**: execução com sub-agentes por fase; T19 tema laranja vale para o app inteiro, user: "App inteiro (Recomendado)"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus o padrão das features anteriores (`test/domain`, `test/data`, `test/ui`, `test/l10n`, `test/support`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras do lobby (`lib/domain/lobby_summary.dart`, `kanji_of_day.dart`, `lessons/continue_lesson.dart`) | unit | Todos os ramos; 1:1 com os critérios; empates, 0, exatamente 5 e 6 decks, virada do dia, horário de verão | `test/domain/*_test.dart` | `flutter test -r github` |
| Progresso do dia (`lib/domain/daily_progress.dart`) | integration | Banco drift em memória: sem revisão, revisões de ontem, mesmo cartão revisado 2 vezes, vários decks | `test/domain/daily_progress_test.dart` | `flutter test -r github` |
| Última lição (`lib/data/last_lesson_store.dart`) | integration | `SharedPreferences.setMockInitialValues`: vazio, gravar, substituir | `test/data/last_lesson_store_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + cada falha + texto exato; Android e Windows por `debugDefaultTargetPlatformOverride`; relógio falso | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |
| Tema (`lib/ui/app.dart`) | widget | Cores do esquema claro e escuro conferidas com as capturas | `test/ui/theme_test.dart` | `flutter test -r github` |
| Visual contra as capturas | walk | Imagem `captures/*.running.png` no tamanho da captura, julgada pelo screens sub-agent | `.specs/features/014-pagina-inicial/captures/` | walk |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco ou SharedPreferences | `flutter test -r github` |
| Build | Fim de fase e tarefa de tema/navegação | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Regras

```
T01 → T02 → T03 → T04 → T05
```

### Phase 2: Navegação

```
T06 → T07 → T08 → T09 → T10
```

### Phase 3: Lobby, parte 1

```
T11 → T12 → T13 → T14 → T15
```

### Phase 4: Lobby, parte 2 e visual

```
T16 → T17 → T18 → T19 → T20
```

### Phase 5: Retorno da usuária (2026-11-22)

```
T21 → T22
```

---

## Task Breakdown

### T01: LobbySummary

**What**: Classe pura com `totalToday`, `topDecks` (até 5, por cartões para hoje desc e nome), `hasMore`, `nextToReview` (maior > 0, empate pelo nome), `japaneseDecks` e `todayLine` (decks com cartões para hoje, na ordem de `topDecks` e depois os demais com cartões).
**Where**: `lib/domain/lobby_summary.dart`
**Depends on**: None
**Reuses**: `Deck` e `DeckLanguage` de `lib/data/database.dart`
**Requirement**: LOBBY-10, LOBBY-11, LOBBY-14, LOBBY-15, LOBBY-17, LOBBY-23, LOBBY-24, LOBBY-25, LOBBY-41, LOBBY-48

**Done when**:

- [x] Testes com os nomes de C10, C11, C14, C15, C17, C41 e C48 (parte de regra) passam
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: os testes anteriores + os novos passam (sem remoções)

**Tests**: unit
**Gate**: quick

---

### T02: Progresso do dia

**What**: `DailyProgress.reviewedToday()` conta os cartões distintos com revisão registrada no dia local, em todos os decks, e `fraction(reviewed, due)` devolve revisados ÷ (revisados + para hoje), 0 quando os dois são 0.
**Where**: `lib/domain/daily_progress.dart`
**Depends on**: T01
**Reuses**: Tabela de revisões e a noção de dia local de `DailyQueueService`
**Requirement**: LOBBY-49

**Done when**:

- [x] Testes de C49 passam com banco em memória (sem revisão, ontem, mesmo cartão 2 vezes, vários decks)
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T03: Kanji do dia

**What**: `KanjiOfDay.pick(kanji, now)`: permutação fixa (`Random(20261118)`) indexada pelos dias desde 2026-01-01 contados pela data local.
**Where**: `lib/domain/kanji_of_day.dart`
**Depends on**: T02
**Reuses**: `KanjiEntry` de `lib/domain/catalog/catalog.dart`
**Requirement**: LOBBY-37, LOBBY-38

**Done when**:

- [x] Testes de C37 e C38 passam, incluindo 00:00 e 23:59 do mesmo dia, dia seguinte, troca de horário de verão e a lista real do asset sem repetir em `length` dias seguidos
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T04: Regra do Continuar

**What**: `continueEntry(String? key, List<LessonEntry> entries)` devolve a entrada da chave quando existe e não está concluída; senão `null`.
**Where**: `lib/domain/lessons/continue_lesson.dart`
**Depends on**: T03
**Reuses**: `LessonEntry` de `lib/domain/lessons/lesson_repository.dart`
**Requirement**: LOBBY-32, LOBBY-34

**Done when**:

- [x] Testes de C32 e C34 (parte de regra) passam: sem chave, chave inexistente, concluída, aberta
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T05: LastLessonStore

**What**: Lê e grava a chave `lastOpenedLesson` no SharedPreferences.
**Where**: `lib/data/last_lesson_store.dart`
**Depends on**: T04
**Reuses**: O `SharedPreferences` de `lib/main.dart`, como `LocaleController`
**Requirement**: LOBBY-31, LOBBY-35

**Done when**:

- [x] Testes de C31 (parte de dados) e C35 passam; C35 também confere que o JSON de `ExportService` não contém a chave
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T06: Traduções do lobby

**What**: Chaves novas em `app_pt.arb` e `app_en.arb` (abas, Hoje, Revisar, Nada para revisar hoje, cartões, Meus decks, Ver todos, em dia, Atividades, Quiz de kana, Rodada de fala, Continuar, Kanji do dia, boas-vindas e seus 3 botões, revisar o próximo deck, voltar ao início, aviso da rodada sem deck japonês) e o formato da data por extenso.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None
**Reuses**: Padrão das chaves e testes de `test/l10n/l10n_test.dart`
**Requirement**: LOBBY-09, LOBBY-51

**Done when**:

- [x] `app_en.arb` com as mesmas chaves; arquivos gerados atualizados
- [x] Teste de C9 passa, valor a valor nas duas línguas
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T07: Ações de deck extraídas

**What**: Mover criar deck, importar arquivo/`.apkg`, abrir deck e iniciar a rodada de fala de `_DecksPageState` para funções em `deck_actions.dart`, sem mudar o comportamento; `pickJapaneseDeckAndSpeak` novo (um deck abre direto, vários pedem escolha, nenhum avisa).
**Where**: `lib/ui/deck_actions.dart`
**Depends on**: T06
**Reuses**: O código atual de `lib/ui/decks_page.dart`
**Requirement**: LOBBY-23, LOBBY-24, LOBBY-25

**Done when**:

- [x] Todos os testes atuais do Decks passam sem mudança
- [x] Testes de C23, C24 e C25 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T08: Revisão informa se terminou

**What**: O "Concluído" da `ReviewPage` faz `pop(true)` e `startDeckReview` devolve `Future<bool>` (true só quando a sessão terminou).
**Where**: `lib/ui/deck_review_launcher.dart`
**Depends on**: T07
**Reuses**: `ReviewPage` (`lib/ui/review_page.dart:131`)
**Requirement**: LOBBY-12, LOBBY-14

**Done when**:

- [x] Teste "startDeckReview devolve true ao concluir e false ao sair no meio" passa (base de C12 e C14)
- [x] Testes atuais da revisão passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T09: HomeShell

**What**: Moldura com `IndexedStack` de Início, Decks, Kana e Lições; `NavigationBar` no Android e `NavigationRail` à esquerda com a engrenagem no pé no Windows; `PopScope` (fora do Início volta ao Início; no Início deixa fechar); dona do `DecksController`, recarrega ao trocar de aba, ao voltar do segundo plano e à meia-noite; `app.dart` passa a abrir o `HomeShell`.
**Where**: `lib/ui/home_shell.dart`
**Depends on**: T08
**Reuses**: `DecksController`, recarga da meia-noite do `DecksPage`
**Requirement**: LOBBY-01, LOBBY-02, LOBBY-03, LOBBY-04, LOBBY-05, LOBBY-06, LOBBY-16, LOBBY-43

**Done when**:

- [x] Testes de C1 a C6, C16 e C43 passam (Android e Windows por `debugDefaultTargetPlatformOverride`)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

### T10: Barra do Decks enxuta

**What**: O `DecksPage` recebe o `DecksController` do shell e fica só com Importar e Catálogo na barra de cima; testes que chegavam a Lições, Kana e Configurações pelos ícones passam a usar um ajudante (`openTab`, `openSettings`) em `test/support`.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T09
**Reuses**: `deck_actions.dart` (T07)
**Requirement**: LOBBY-08

**Done when**:

- [x] Teste de C8 passa
- [x] Os ~10 testes ajustados passam sem perder nenhuma asserção
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T11: Esqueleto do lobby

**What**: `LobbyPage` com cabeçalho (nome do app; engrenagem no Android; data por extenso no Windows), carregamento e boas-vindas sem decks com "Conteúdo pronto", "Importar do Anki" e "Criar deck".
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: None
**Reuses**: `CatalogPage`, `deck_actions.dart`, `SettingsPage`
**Requirement**: LOBBY-07, LOBBY-26, LOBBY-27, LOBBY-28, LOBBY-29, LOBBY-30, LOBBY-40, LOBBY-51

**Done when**:

- [x] Testes de C7, C26 a C29, C40 e C51 passam (C30 depende das atividades da T15 e do kanji da T18: o teste nasce na T15 e a T18 acrescenta o kanji)
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T12: Seção Hoje

**What**: Total de hoje, barra de progresso (T02), linha de decks (T01) e "Revisar" ou "Nada para revisar hoje".
**Where**: `lib/ui/lobby_today.dart`
**Depends on**: T11
**Reuses**: `LobbySummary`, `DailyProgress`
**Requirement**: LOBBY-10, LOBBY-15, LOBBY-48, LOBBY-49

**Done when**:

- [x] Testes de tela de C10, C15, C48 e C49 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T13: Revisar um deck após o outro

**What**: `reviewChain` revisa `nextToReview`; ao terminar, recarrega e oferece "Revisar o próximo deck" (nome e número) ou "Voltar ao início"; sem próximo ou saindo no meio, volta ao lobby.
**Where**: `lib/ui/lobby_review.dart`
**Depends on**: T12
**Reuses**: `startDeckReview` (T08), `LobbySummary`
**Requirement**: LOBBY-11, LOBBY-12, LOBBY-13, LOBBY-14

**Done when**:

- [x] Testes de C11 a C14 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T14: Seção Meus decks

**What**: Até 5 decks com o número para hoje ou "em dia", tocar abre o deck, "Ver todos" só com mais de 5 e leva à aba Decks.
**Where**: `lib/ui/lobby_decks.dart`
**Depends on**: T13
**Reuses**: `openDeck` (T07), `HomeShell.selectTab`
**Requirement**: LOBBY-17, LOBBY-18, LOBBY-19, LOBBY-41, LOBBY-50

**Done when**:

- [x] Testes de tela de C17 a C19, C41 e C50 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T15: Seção Atividades

**What**: Lições e Kana trocam de aba; Quiz de kana abre a escolha de linhas; Rodada de fala usa `pickJapaneseDeckAndSpeak`.
**Where**: `lib/ui/lobby_activities.dart`
**Depends on**: T14
**Reuses**: `KanaQuizSetupPage`, `kana_progress`, `deck_actions.dart`
**Requirement**: LOBBY-20, LOBBY-21, LOBBY-22

**Done when**:

- [x] Testes de C20 a C22 passam e o atalho de fala aciona C23 a C25 pelo lobby
- [x] Teste de C30 nasce aqui com as atividades (o kanji do dia entra na T18)
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T16: Lições lembram a última aberta

**What**: Ao entrar numa lição, `LessonsPage` grava a chave no `LastLessonStore`; o abrir de lição vira função pública (`openLesson`) para o Continuar.
**Where**: `lib/ui/lessons_page.dart`
**Depends on**: None
**Reuses**: `LastLessonStore` (T05)
**Requirement**: LOBBY-31

**Done when**:

- [x] Teste de tela de C31 passa
- [x] Testes atuais das lições passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T17: Cartão Continuar

**What**: Mostra "Continuar: <título>" quando `continueEntry` devolve uma lição; tocar abre a lição; some quando concluída ou ausente.
**Where**: `lib/ui/lobby_continue.dart`
**Depends on**: T16
**Reuses**: `continueEntry` (T04), `openLesson` (T16)
**Requirement**: LOBBY-32, LOBBY-33, LOBBY-34

**Done when**:

- [x] Testes de tela de C32 a C34 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T18: Cartão Kanji do dia

**What**: Kanji, significado, on, kun, exemplo com tradução e botão de ouvir o exemplo; sem o catálogo, o cartão não aparece.
**Where**: `lib/ui/lobby_kanji.dart`
**Depends on**: T17
**Reuses**: `KanjiOfDay` (T03), `loadBundledCatalog`, `ListenButtons`/`Speaker` da 009
**Requirement**: LOBBY-36, LOBBY-39, LOBBY-42

**Done when**:

- [x] Testes de C36, C39 e C42 passam
- [x] Teste de C30 (`test/ui/lobby_activities_test.dart`) ganha a asserção do cartão do kanji do dia sem decks
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T19: Tema laranja claro e escuro

**What**: Esquemas de cor claro e escuro do app com as cores das capturas (fundo papel `#FBF7F0` / `#1A1612`, laranja `#C2410C` / `#EE7F3E`, superfícies e bordas) no `DivingDownApp`; o kanji grande usa a fonte serifada japonesa do sistema (Yu Mincho no Windows, serif no Android), sem baixar fonte.
**Where**: `lib/ui/app.dart`
**Depends on**: T18
**Reuses**: `ThemeController` e o teste de tema atual
**Requirement**: LOBBY-44, LOBBY-45, LOBBY-46, LOBBY-47

**Done when**:

- [x] Teste "LOBBY-44 tema claro e escuro usam as cores das capturas" passa
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

### T20: Layout final e captura das telas

**What**: Ordem e disposição do lobby como as capturas: no Android uma coluna (kanji, Hoje, atividades em 2×2, Continuar, decks em cartões lado a lado); no Windows duas colunas (Hoje, atividades em 4, lista de decks | kanji grande, Continuar); depois o walk grava `captures/<captura>.running.png` no tamanho de cada captura.
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: T19
**Reuses**: Seções T12 a T18
**Requirement**: LOBBY-44, LOBBY-45, LOBBY-46, LOBBY-47

**Done when**:

- [x] `captures/lobby-celular-claro.running.png`, `lobby-celular-escuro.running.png` (emulador 390×844 dp) e `lobby-desktop-claro.running.png`, `lobby-desktop-escuro.running.png` (janela 1280×800) gravadas
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

### T21: Kanji do dia com rótulos e ficha

**What**: O cartão do Kanji do dia ganha os rótulos "Significado", "Leitura" (até 3 on e 3 kun em kana com o romaji, "…" quando há mais) e "Palavra de exemplo" (palavra, kana, romaji e tradução), em pt e en; tocar no cartão carrega o kit da escrita e abre a `KanjiInfoSheet` da 007 com o kanji do dia.
**Where**: `lib/ui/lobby_kanji.dart`
**Depends on**: None
**Reuses**: `showKanjiInfo` (`lib/ui/kanji_info_sheet.dart`), `WritingKitLoader` e `WritingSettings` da 007, `Romaji.fromKana`
**Requirement**: LOBBY-52, LOBBY-53

**Done when**:

- [x] Testes de C52 e C53 passam (Android e Windows, data fixa via `now`; C52 em pt e en; C53 toca no cartão e confere a ficha)
- [x] O teste de C36 passa com o novo formato das leituras e do exemplo
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

## Checks`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco ou SharedPreferences | `flutter test -r github` |
| Build | Fim de fase e tarefa de tema/navegação | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Regras

```
T01 → T02 → T03 → T04 → T05
```

### Phase 2: Navegação

```
T06 → T07 → T08 → T09 → T10
```

### Phase 3: Lobby, parte 1

```
T11 → T12 → T13 → T14 → T15
```

### Phase 4: Lobby, parte 2 e visual

```
T16 → T17 → T18 → T19 → T20
```

### Phase 5: Retorno da usuária (2026-11-22)

```
T21 → T22
```

---

## Task Breakdown

### T01: LobbySummary

**What**: Classe pura com `totalToday`, `topDecks` (até 5, por cartões para hoje desc e nome), `hasMore`, `nextToReview` (maior > 0, empate pelo nome), `japaneseDecks` e `todayLine` (decks com cartões para hoje, na ordem de `topDecks` e depois os demais com cartões).
**Where**: `lib/domain/lobby_summary.dart`
**Depends on**: None
**Reuses**: `Deck` e `DeckLanguage` de `lib/data/database.dart`
**Requirement**: LOBBY-10, LOBBY-11, LOBBY-14, LOBBY-15, LOBBY-17, LOBBY-23, LOBBY-24, LOBBY-25, LOBBY-41, LOBBY-48

**Done when**:

- [x] Testes com os nomes de C10, C11, C14, C15, C17, C41 e C48 (parte de regra) passam
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: os testes anteriores + os novos passam (sem remoções)

**Tests**: unit
**Gate**: quick

---

### T02: Progresso do dia

**What**: `DailyProgress.reviewedToday()` conta os cartões distintos com revisão registrada no dia local, em todos os decks, e `fraction(reviewed, due)` devolve revisados ÷ (revisados + para hoje), 0 quando os dois são 0.
**Where**: `lib/domain/daily_progress.dart`
**Depends on**: T01
**Reuses**: Tabela de revisões e a noção de dia local de `DailyQueueService`
**Requirement**: LOBBY-49

**Done when**:

- [x] Testes de C49 passam com banco em memória (sem revisão, ontem, mesmo cartão 2 vezes, vários decks)
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T03: Kanji do dia

**What**: `KanjiOfDay.pick(kanji, now)`: permutação fixa (`Random(20261118)`) indexada pelos dias desde 2026-01-01 contados pela data local.
**Where**: `lib/domain/kanji_of_day.dart`
**Depends on**: T02
**Reuses**: `KanjiEntry` de `lib/domain/catalog/catalog.dart`
**Requirement**: LOBBY-37, LOBBY-38

**Done when**:

- [x] Testes de C37 e C38 passam, incluindo 00:00 e 23:59 do mesmo dia, dia seguinte, troca de horário de verão e a lista real do asset sem repetir em `length` dias seguidos
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T04: Regra do Continuar

**What**: `continueEntry(String? key, List<LessonEntry> entries)` devolve a entrada da chave quando existe e não está concluída; senão `null`.
**Where**: `lib/domain/lessons/continue_lesson.dart`
**Depends on**: T03
**Reuses**: `LessonEntry` de `lib/domain/lessons/lesson_repository.dart`
**Requirement**: LOBBY-32, LOBBY-34

**Done when**:

- [x] Testes de C32 e C34 (parte de regra) passam: sem chave, chave inexistente, concluída, aberta
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T05: LastLessonStore

**What**: Lê e grava a chave `lastOpenedLesson` no SharedPreferences.
**Where**: `lib/data/last_lesson_store.dart`
**Depends on**: T04
**Reuses**: O `SharedPreferences` de `lib/main.dart`, como `LocaleController`
**Requirement**: LOBBY-31, LOBBY-35

**Done when**:

- [x] Testes de C31 (parte de dados) e C35 passam; C35 também confere que o JSON de `ExportService` não contém a chave
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T06: Traduções do lobby

**What**: Chaves novas em `app_pt.arb` e `app_en.arb` (abas, Hoje, Revisar, Nada para revisar hoje, cartões, Meus decks, Ver todos, em dia, Atividades, Quiz de kana, Rodada de fala, Continuar, Kanji do dia, boas-vindas e seus 3 botões, revisar o próximo deck, voltar ao início, aviso da rodada sem deck japonês) e o formato da data por extenso.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None
**Reuses**: Padrão das chaves e testes de `test/l10n/l10n_test.dart`
**Requirement**: LOBBY-09, LOBBY-51

**Done when**:

- [x] `app_en.arb` com as mesmas chaves; arquivos gerados atualizados
- [x] Teste de C9 passa, valor a valor nas duas línguas
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T07: Ações de deck extraídas

**What**: Mover criar deck, importar arquivo/`.apkg`, abrir deck e iniciar a rodada de fala de `_DecksPageState` para funções em `deck_actions.dart`, sem mudar o comportamento; `pickJapaneseDeckAndSpeak` novo (um deck abre direto, vários pedem escolha, nenhum avisa).
**Where**: `lib/ui/deck_actions.dart`
**Depends on**: T06
**Reuses**: O código atual de `lib/ui/decks_page.dart`
**Requirement**: LOBBY-23, LOBBY-24, LOBBY-25

**Done when**:

- [x] Todos os testes atuais do Decks passam sem mudança
- [x] Testes de C23, C24 e C25 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T08: Revisão informa se terminou

**What**: O "Concluído" da `ReviewPage` faz `pop(true)` e `startDeckReview` devolve `Future<bool>` (true só quando a sessão terminou).
**Where**: `lib/ui/deck_review_launcher.dart`
**Depends on**: T07
**Reuses**: `ReviewPage` (`lib/ui/review_page.dart:131`)
**Requirement**: LOBBY-12, LOBBY-14

**Done when**:

- [x] Teste "startDeckReview devolve true ao concluir e false ao sair no meio" passa (base de C12 e C14)
- [x] Testes atuais da revisão passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T09: HomeShell

**What**: Moldura com `IndexedStack` de Início, Decks, Kana e Lições; `NavigationBar` no Android e `NavigationRail` à esquerda com a engrenagem no pé no Windows; `PopScope` (fora do Início volta ao Início; no Início deixa fechar); dona do `DecksController`, recarrega ao trocar de aba, ao voltar do segundo plano e à meia-noite; `app.dart` passa a abrir o `HomeShell`.
**Where**: `lib/ui/home_shell.dart`
**Depends on**: T08
**Reuses**: `DecksController`, recarga da meia-noite do `DecksPage`
**Requirement**: LOBBY-01, LOBBY-02, LOBBY-03, LOBBY-04, LOBBY-05, LOBBY-06, LOBBY-16, LOBBY-43

**Done when**:

- [x] Testes de C1 a C6, C16 e C43 passam (Android e Windows por `debugDefaultTargetPlatformOverride`)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

### T10: Barra do Decks enxuta

**What**: O `DecksPage` recebe o `DecksController` do shell e fica só com Importar e Catálogo na barra de cima; testes que chegavam a Lições, Kana e Configurações pelos ícones passam a usar um ajudante (`openTab`, `openSettings`) em `test/support`.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T09
**Reuses**: `deck_actions.dart` (T07)
**Requirement**: LOBBY-08

**Done when**:

- [x] Teste de C8 passa
- [x] Os ~10 testes ajustados passam sem perder nenhuma asserção
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T11: Esqueleto do lobby

**What**: `LobbyPage` com cabeçalho (nome do app; engrenagem no Android; data por extenso no Windows), carregamento e boas-vindas sem decks com "Conteúdo pronto", "Importar do Anki" e "Criar deck".
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: None
**Reuses**: `CatalogPage`, `deck_actions.dart`, `SettingsPage`
**Requirement**: LOBBY-07, LOBBY-26, LOBBY-27, LOBBY-28, LOBBY-29, LOBBY-30, LOBBY-40, LOBBY-51

**Done when**:

- [x] Testes de C7, C26 a C29, C40 e C51 passam (C30 depende das atividades da T15 e do kanji da T18: o teste nasce na T15 e a T18 acrescenta o kanji)
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T12: Seção Hoje

**What**: Total de hoje, barra de progresso (T02), linha de decks (T01) e "Revisar" ou "Nada para revisar hoje".
**Where**: `lib/ui/lobby_today.dart`
**Depends on**: T11
**Reuses**: `LobbySummary`, `DailyProgress`
**Requirement**: LOBBY-10, LOBBY-15, LOBBY-48, LOBBY-49

**Done when**:

- [x] Testes de tela de C10, C15, C48 e C49 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T13: Revisar um deck após o outro

**What**: `reviewChain` revisa `nextToReview`; ao terminar, recarrega e oferece "Revisar o próximo deck" (nome e número) ou "Voltar ao início"; sem próximo ou saindo no meio, volta ao lobby.
**Where**: `lib/ui/lobby_review.dart`
**Depends on**: T12
**Reuses**: `startDeckReview` (T08), `LobbySummary`
**Requirement**: LOBBY-11, LOBBY-12, LOBBY-13, LOBBY-14

**Done when**:

- [x] Testes de C11 a C14 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T14: Seção Meus decks

**What**: Até 5 decks com o número para hoje ou "em dia", tocar abre o deck, "Ver todos" só com mais de 5 e leva à aba Decks.
**Where**: `lib/ui/lobby_decks.dart`
**Depends on**: T13
**Reuses**: `openDeck` (T07), `HomeShell.selectTab`
**Requirement**: LOBBY-17, LOBBY-18, LOBBY-19, LOBBY-41, LOBBY-50

**Done when**:

- [x] Testes de tela de C17 a C19, C41 e C50 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T15: Seção Atividades

**What**: Lições e Kana trocam de aba; Quiz de kana abre a escolha de linhas; Rodada de fala usa `pickJapaneseDeckAndSpeak`.
**Where**: `lib/ui/lobby_activities.dart`
**Depends on**: T14
**Reuses**: `KanaQuizSetupPage`, `kana_progress`, `deck_actions.dart`
**Requirement**: LOBBY-20, LOBBY-21, LOBBY-22

**Done when**:

- [x] Testes de C20 a C22 passam e o atalho de fala aciona C23 a C25 pelo lobby
- [x] Teste de C30 nasce aqui com as atividades (o kanji do dia entra na T18)
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T16: Lições lembram a última aberta

**What**: Ao entrar numa lição, `LessonsPage` grava a chave no `LastLessonStore`; o abrir de lição vira função pública (`openLesson`) para o Continuar.
**Where**: `lib/ui/lessons_page.dart`
**Depends on**: None
**Reuses**: `LastLessonStore` (T05)
**Requirement**: LOBBY-31

**Done when**:

- [x] Teste de tela de C31 passa
- [x] Testes atuais das lições passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T17: Cartão Continuar

**What**: Mostra "Continuar: <título>" quando `continueEntry` devolve uma lição; tocar abre a lição; some quando concluída ou ausente.
**Where**: `lib/ui/lobby_continue.dart`
**Depends on**: T16
**Reuses**: `continueEntry` (T04), `openLesson` (T16)
**Requirement**: LOBBY-32, LOBBY-33, LOBBY-34

**Done when**:

- [x] Testes de tela de C32 a C34 passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T18: Cartão Kanji do dia

**What**: Kanji, significado, on, kun, exemplo com tradução e botão de ouvir o exemplo; sem o catálogo, o cartão não aparece.
**Where**: `lib/ui/lobby_kanji.dart`
**Depends on**: T17
**Reuses**: `KanjiOfDay` (T03), `loadBundledCatalog`, `ListenButtons`/`Speaker` da 009
**Requirement**: LOBBY-36, LOBBY-39, LOBBY-42

**Done when**:

- [x] Testes de C36, C39 e C42 passam
- [x] Teste de C30 (`test/ui/lobby_activities_test.dart`) ganha a asserção do cartão do kanji do dia sem decks
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T19: Tema laranja claro e escuro

**What**: Esquemas de cor claro e escuro do app com as cores das capturas (fundo papel `#FBF7F0` / `#1A1612`, laranja `#C2410C` / `#EE7F3E`, superfícies e bordas) no `DivingDownApp`; o kanji grande usa a fonte serifada japonesa do sistema (Yu Mincho no Windows, serif no Android), sem baixar fonte.
**Where**: `lib/ui/app.dart`
**Depends on**: T18
**Reuses**: `ThemeController` e o teste de tema atual
**Requirement**: LOBBY-44, LOBBY-45, LOBBY-46, LOBBY-47

**Done when**:

- [x] Teste "LOBBY-44 tema claro e escuro usam as cores das capturas" passa
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

### T20: Layout final e captura das telas

**What**: Ordem e disposição do lobby como as capturas: no Android uma coluna (kanji, Hoje, atividades em 2×2, Continuar, decks em cartões lado a lado); no Windows duas colunas (Hoje, atividades em 4, lista de decks | kanji grande, Continuar); depois o walk grava `captures/<captura>.running.png` no tamanho de cada captura.
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: T19
**Reuses**: Seções T12 a T18
**Requirement**: LOBBY-44, LOBBY-45, LOBBY-46, LOBBY-47

**Done when**:

- [x] `captures/lobby-celular-claro.running.png`, `lobby-celular-escuro.running.png` (emulador 390×844 dp) e `lobby-desktop-claro.running.png`, `lobby-desktop-escuro.running.png` (janela 1280×800) gravadas
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

### T21: Kanji do dia com rótulos e ficha

**What**: O cartão do Kanji do dia ganha os rótulos "Significado", "Leitura" (até 3 on e 3 kun em kana com o romaji, "…" quando há mais) e "Palavra de exemplo" (palavra, kana, romaji e tradução), em pt e en; tocar no cartão carrega o kit da escrita e abre a `KanjiInfoSheet` da 007 com o kanji do dia.
**Where**: `lib/ui/lobby_kanji.dart`
**Depends on**: None
**Reuses**: `showKanjiInfo` (`lib/ui/kanji_info_sheet.dart`), `WritingKitLoader` e `WritingSettings` da 007, `Romaji.fromKana`
**Requirement**: LOBBY-52, LOBBY-53

**Done when**:

- [x] Testes de C52 e C53 passam (Android e Windows, data fixa via `now`; C52 em pt e en; C53 toca no cartão e confere a ficha)
- [x] O teste de C36 passa com o novo formato das leituras e do exemplo
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T22: Ver todos no Windows

**What**: Em Meus decks, "Ver todos" aparece sempre no Windows (como na captura do desktop) e abre a aba Decks; no Android continua só com mais de 5 decks.
**Where**: `lib/ui/lobby_decks.dart`
**Depends on**: T21
**Reuses**: `HomeShell.selectTab`
**Requirement**: LOBBY-54, LOBBY-41

**Done when**:

- [ ] Teste de C54 passa (Windows com 1 e 3 decks: "Ver todos" visível e o toque abre a aba Decks)
- [ ] Teste de C41 passa com "Ver todos" ausente só no Android
- [ ] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug`

**Tests**: widget
**Gate**: build

---

## Checks

**C1** - Ao abrir, o app mostra a aba Início e não a lista de decks (LOBBY-01, AC 1)
Proof: run unit | ✅ LOBBY-01 app abre na aba Início

**C2** - No Android há barra inferior com Início, Decks, Kana e Lições nessa ordem (LOBBY-02, AC 2)
Proof: run unit | ✅ LOBBY-02 Android mostra barra inferior com as quatro abas em ordem

**C3** - Tocar numa aba mostra a tela dela e marca a aba (LOBBY-03, AC 3)
Proof: run unit | ✅ LOBBY-03 tocar na aba mostra a tela e marca a aba

**C4** - Com deck, revisão, lição ou Configurações abertos por cima, a barra não aparece (LOBBY-04, AC 4)
Proof: run unit | ✅ LOBBY-04 tela aberta por cima esconde a barra

**C5** - Voltar fora do Início mostra o Início (LOBBY-05, AC 5)
Proof: run unit | ✅ LOBBY-05 voltar fora do Início leva ao Início

**C6** - Voltar no Início deixa o app fechar (LOBBY-06, AC 6)
Proof: run unit | ✅ LOBBY-06 voltar no Início fecha o app

**C7** - A engrenagem abre as Configurações (LOBBY-07, AC 7)
Proof: run unit | ✅ LOBBY-07 engrenagem abre Configurações

**C8** - A barra do Decks tem Importar e Catálogo e não tem Lições, Kana nem Configurações (LOBBY-08, AC 8)
Proof: run unit | ✅ LOBBY-08 barra do Decks só com Importar e Catálogo

**C9** - Todo texto novo existe em pt e en com o valor esperado (LOBBY-09, AC 9)
Proof: run unit | ✅ LOBBY-09 textos do lobby em português e inglês

**C10** - O total de hoje é a soma dos "para hoje" dos decks (LOBBY-10, AC 1)
Proof: run unit | ✅ LOBBY-10 total de hoje soma os decks

**C11** - "Revisar" abre o deck com mais cartões; empate pelo nome (LOBBY-11, AC 2)
Proof: run unit | ✅ LOBBY-11 Revisar abre o deck com mais cartões e desempata pelo nome

**C12** - Ao terminar com outro deck pendente, oferece o próximo com nome e número e "Voltar ao início" (LOBBY-12, AC 3)
Proof: run unit | ✅ LOBBY-12 ao terminar oferece o próximo deck

**C13** - "Revisar o próximo deck" abre o deck oferecido (LOBBY-13, AC 4)
Proof: run unit | ✅ LOBBY-13 próximo deck abre a revisão oferecida

**C14** - Terminando sem próximo, volta ao lobby com "Nada para revisar hoje"; saindo no meio, sem oferta (LOBBY-14, AC 5)
Proof: run unit | ✅ LOBBY-14 sem próximo volta ao lobby sem oferta

**C15** - Total 0 mostra "Nada para revisar hoje" sem "Revisar" (LOBBY-15, AC 6)
Proof: run unit | ✅ LOBBY-15 total zero mostra Nada para revisar hoje

**C16** - Depois de revisar, criar, importar ou apagar, o lobby mostra os números novos (LOBBY-16, AC 7)
Proof: run unit | ✅ LOBBY-16 lobby atualiza ao voltar

**C17** - Até 5 decks, por cartões para hoje e nome, cada um com o número (LOBBY-17, AC 1)
Proof: run unit | ✅ LOBBY-17 Meus decks mostra até cinco na ordem

**C18** - Tocar num deck do lobby abre o deck (LOBBY-18, AC 2)
Proof: run unit | ✅ LOBBY-18 tocar no deck abre o deck

**C19** - "Ver todos" mostra a aba Decks (LOBBY-19, AC 3)
Proof: run unit | ✅ LOBBY-19 Ver todos abre a aba Decks

**C20** - O lobby mostra Lições, Kana, Quiz de kana e Rodada de fala (LOBBY-20, AC 4)
Proof: run unit | ✅ LOBBY-20 lobby mostra as quatro atividades

**C21** - Lições e Kana trocam para a aba correspondente (LOBBY-21, AC 5)
Proof: run unit | ✅ LOBBY-21 atalhos de Lições e Kana trocam de aba

**C22** - Quiz de kana abre a escolha de linhas (LOBBY-22, AC 6)
Proof: run unit | ✅ LOBBY-22 Quiz de kana abre a escolha de linhas

**C23** - Com um deck japonês, a Rodada de fala abre direto nele (LOBBY-23, AC 7)
Proof: run unit | ✅ LOBBY-23 um deck japonês abre a rodada direto

**C24** - Com vários decks japoneses, pede a escolha e abre o escolhido (LOBBY-24, AC 8)
Proof: run unit | ✅ LOBBY-24 vários decks japoneses pedem a escolha

**C25** - Sem deck japonês, mostra "Crie ou importe um deck em japonês para usar a rodada de fala." e não abre a rodada (LOBBY-25, AC 9)
Proof: run unit | ✅ LOBBY-25 sem deck japonês avisa e não abre a rodada

**C26** - Sem decks, boas-vindas com os três botões no lugar de Hoje e Meus decks (LOBBY-26, AC 1)
Proof: run unit | ✅ LOBBY-26 sem decks mostra boas-vindas com três botões

**C27** - "Conteúdo pronto" abre o Catálogo (LOBBY-27, AC 2)
Proof: run unit | ✅ LOBBY-27 Conteúdo pronto abre o Catálogo

**C28** - "Importar do Anki" abre a escolha do arquivo (LOBBY-28, AC 3)
Proof: run unit | ✅ LOBBY-28 Importar do Anki abre a escolha do arquivo

**C29** - "Criar deck" abre o formulário de criar deck (LOBBY-29, AC 4)
Proof: run unit | ✅ LOBBY-29 Criar deck abre o formulário

**C30** - Sem decks, atividades e kanji do dia continuam visíveis (LOBBY-30, AC 5)
Proof: run unit | ✅ LOBBY-30 sem decks mantém atividades e kanji do dia

**C31** - Entrar numa lição a grava como última aberta, substituindo a anterior (LOBBY-31, AC 1)
Proof: run unit | ✅ LOBBY-31 entrar na lição grava a última aberta

**C32** - Com a última lição aberta não concluída, o lobby mostra "Continuar" com o título (LOBBY-32, AC 2)
Proof: run unit | ✅ LOBBY-32 Continuar mostra a lição não concluída

**C33** - Tocar em "Continuar" abre a lição (LOBBY-33, AC 3)
Proof: run unit | ✅ LOBBY-33 Continuar abre a lição

**C34** - Concluída ou inexistente, "Continuar" some (LOBBY-34, AC 4)
Proof: run unit | ✅ LOBBY-34 Continuar some com lição concluída ou ausente

**C35** - A última lição fica no aparelho e fora da exportação (LOBBY-35, AC 5)
Proof: run unit | ✅ LOBBY-35 última lição fora da exportação

**C36** - O cartão mostra kanji, significado, on, kun e exemplo com tradução do deck kanji-basicos (LOBBY-36, AC 1)
Proof: run unit | ✅ LOBBY-36 cartão do kanji do dia mostra os campos do catálogo

**C37** - Mesmo kanji o dia todo e outro no dia seguinte (LOBBY-37, AC 2)
Proof: run unit | ✅ LOBBY-37 kanji do dia fica igual no dia e muda no seguinte

**C38** - A escolha depende só da data, sem decks e sem rede (LOBBY-38, AC 3)
Proof: run unit | ✅ LOBBY-38 kanji do dia depende só da data

**C39** - Ouvir fala a palavra de exemplo em japonês (LOBBY-39, AC 4)
Proof: run unit | ✅ LOBBY-39 ouvir fala o exemplo do kanji

**C40** - Carregando, aparece o indicador no lugar de Hoje e Meus decks (LOBBY-40, edge)
Proof: run unit | ✅ LOBBY-40 carregando mostra indicador

**C41** - Com 5 decks ou menos, todos aparecem e, no Android, não há "Ver todos" (LOBBY-41, edge)
Proof: run unit | ✅ LOBBY-41 até cinco decks sem Ver todos

**C42** - Sem voz japonesa, o ouvir do kanji mostra o aviso da 009 (LOBBY-42, edge)
Proof: run unit | ✅ LOBBY-42 sem voz japonesa mostra o aviso

**C43** - No Windows as quatro abas ficam numa barra lateral com a engrenagem no pé (LOBBY-43, AC 10)
Proof: run unit | ✅ LOBBY-43 Windows mostra barra lateral com engrenagem no pé

**C44** - Início no Android, tema claro, como a captura (LOBBY-44, AC 11)
Proof: browser captures/lobby-celular-claro.running.png

**C45** - Início no Android, tema escuro, como a captura (LOBBY-45, AC 12)
Proof: browser captures/lobby-celular-escuro.running.png

**C46** - Início no Windows, tema claro, como a captura (LOBBY-46, AC 13)
Proof: browser captures/lobby-desktop-claro.running.png

**C47** - Início no Windows, tema escuro, como a captura (LOBBY-47, AC 14)
Proof: browser captures/lobby-desktop-escuro.running.png

**C48** - A linha abaixo do total lista os decks com cartões para hoje, separados por " · ", cortando com "…" (LOBBY-48, AC 8)
Proof: run unit | ✅ LOBBY-48 linha de decks abaixo do total

**C49** - A barra enche revisados ÷ (revisados + para hoje), com cartões distintos do dia local; vazia sem nenhum (LOBBY-49, AC 9)
Proof: run unit | ✅ LOBBY-49 barra de progresso do dia

**C50** - Deck com 0 para hoje mostra "em dia" (LOBBY-50, AC 10)
Proof: run unit | ✅ LOBBY-50 deck sem cartões mostra em dia

**C51** - No Windows o cabeçalho mostra a data por extenso na língua escolhida (LOBBY-51, AC 15)
Proof: run unit | ✅ LOBBY-51 Windows mostra a data por extenso

**C52** - O cartão do kanji do dia mostra "Significado", "Leitura" (kana e romaji) e "Palavra de exemplo" (palavra, kana, romaji e tradução), em pt e en (LOBBY-52, AC 5)
Proof: run unit | ✅ LOBBY-52 cartão do kanji do dia com rótulos e romaji

**C53** - Tocar no cartão do kanji do dia abre a ficha do kanji com leituras, significado e Ordem dos traços (LOBBY-53, AC 6)
Proof: run unit | ✅ LOBBY-53 tocar no kanji do dia abre a ficha

**C54** - No Windows, "Ver todos" aparece com 5 decks ou menos e abre a aba Decks (LOBBY-54, AC 11)
Proof: run unit | ✅ LOBBY-54 Windows mostra Ver todos com poucos decks

---

## Handoff

**Settled mid-build:** 2026-11-22: visual das 4 telas aceito como está, com as divergências restantes da rodada 2 (livro de Lições, cartões de Meus decks perto da barra inferior, fonte), user: "Aceito o visual como está"; Kanji do dia com rótulos e ficha, user: "essa parte de Kanji do dia ta meio confusa... Tem alguma forma de deixar ela mais facil de entender ? Usar esse kanji em alguma frase, ou ter uma explicação melhor?" / "Rótulos + abrir a ficha (Recomendado)" (T21); "Ver todos" no Windows, user: "Corrigir (Recomendado)" (T22). LOBBY-49 sem treino livre (user: "Só revisões da agenda (Recomendado)", spec ad55781). Decisões do agente com autorização da usuária (user: "pode tomar a decicao q vc precisar"): data do cabeçalho segue a captura ("Quarta, 18 de novembro" em pt, sem "-feira"; "Wednesday, November 18" em en); boas-vindas "Boas-vindas! Por onde você quer começar?" / "Welcome! Where would you like to start?".
**Dispatched:** lote 1 (Phase 1, T01-T05) a partir de 69aafe4 - returned (36b9d64); lote 2 (Phase 2, T06-T10) a partir de 36b9d64 - returned (d75334f); lote 3 (Phase 3, T11-T15 + filtro LOBBY-49) a partir de ad55781 - returned (b63b1b7); lote 4 (Phase 4, T16-T20 sem as capturas, que ficam para o walk do orquestrador) a partir de b63b1b7; Verifier e screens sub-agent em 8e01e0d (2026-11-20) - returned (cbb5a60, e8cbc28); screens sub-agent round 2 em aceb803; 2026-11-22 a pedido da usuária (user: "pode passar e publicar"): Verifier dos checks C52-C54 e screens sub-agent sobre as 4 fotos de eb7747e
**Walked:** 2026-11-20, build release em f32f9ff. Windows (`flutter build windows --release`, janela com área cliente 1280×800 via `capwin.ps1`: FindWindow pela classe FLUTTER_RUNNER_WIN32_WINDOW, SetWindowPos e CopyFromScreen; tema pela pref `flutter.interface_theme` em `%APPDATA%/dev.shieda/diving_down/shared_preferences.json`): abre no Início com barra lateral (Início, Decks, Kana, Lições, engrenagem embaixo), Hoje 33 cartões com Revisar e resumo por deck, 4 atividades em linha, Meus decks em lista com "N para hoje", Kanji do dia 首 com ouvir, on/kun e exemplo 首相; claro e escuro gravados. Android (emulador Medium_Phone_API_37.0, `wm size 1170x2532` + `wm density 480` = 390×844 dp, APK release instalado por cima dos dados existentes): abre no Início com barra inferior de 4 abas, engrenagem no topo, Kanji do dia, Hoje 182 cartões com Revisar, atividades 2×2, Meus decks em cartões lado a lado com Ver todos; escuro gravado na abertura, claro depois de Configurações → Tema → Claro e voltar; tema escuro restaurado nos dois. Estado Continuar não aparece nos dados atuais (nenhuma lição iniciada e não concluída): para vê-lo, abrir uma lição em Lições, responder uma questão e voltar ao Início. Regravado em 2026-11-22 em c23ec7c depois da 007 (aba e atalho Escrever). Regravado de novo em 2026-11-22 em 511ff5f (build release, mesmo método; no Windows a cópia de tela de `capwin.ps1`, `*.screen.png`), depois da T21 e da T22: o cartão do Kanji do dia (通 nesse dia) mostra "Significado" com o significado, "Leitura" com on ツウ (tsuu)・ツ (tsu) e kun とおる (tooru)・とおり (toori)・とおす (toosu)…, e "Palavra de exemplo" na linha divisória com 通り (とおり, toori) · rua; avenida e a seta da ficha; tocar no cartão abre a ficha do kanji (leituras, significado, Ordem dos traços). No Windows "Ver todos" aparece ao lado de Meus decks com 3 decks e abre a aba Decks. Android: escuro de verdade na abertura (pref Escuro, fundo marrom quase preto), Configurações → Tema → Escuro e voltar para o escuro, Configurações → Claro e voltar para o claro; restaurado Escuro, `wm size reset`/`wm density reset`, emulador e adb fechados; prefs do Windows restauradas (tema escuro).

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T01 → T02 → T03 → T04 → T05
Phase 2:  T06 → T07 → T08 → T09 → T10
Phase 3:  T11 → T12 → T13 → T14 → T15
Phase 4:  T16 → T17 → T18 → T19 → T20
Phase 5:  T21 → T22
```
