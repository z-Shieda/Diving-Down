# 014-pagina-inicial Design

**Spec**: `.specs/features/014-pagina-inicial/spec.md`
**Status**: Approved

**Approved**: 2026-11-18 - user: "Pode sim, mas me manda 3 metodos de interface grafica"

---

## Architecture Overview

Abordagem escolhida (A): um `HomeShell` vira o `home` do `MaterialApp`. Ele tem um `NavigationBar` com quatro abas e um `IndexedStack` com as telas Início (`LobbyPage`), Decks (`DecksPage`), Kana (`KanaPage`) e Lições (`LessonsPage`). As telas abertas por cima (deck, revisão, lição, quiz, fala, Configurações) continuam indo para o `Navigator` raiz. Por isso cobrem a barra inteira (LOBBY-04) sem código extra.

Alternativa rejeitada (B): um `Navigator` por aba, com a barra visível também nas telas abertas por cima. Contraria LOBBY-04 e complica o voltar do Android.

As regras que mudam o que aparece na tela (total para hoje, ordem e corte dos decks, próximo deck, kanji do dia, mostrar ou não "Continuar") ficam em classes de domínio puras, testadas com valores exatos. As telas só desenham o que elas devolvem.

```mermaid
flowchart TD
    App[DivingDownApp] --> Shell[HomeShell: NavigationBar + IndexedStack + PopScope]
    Shell --> Lobby[LobbyPage]
    Shell --> Decks[DecksPage]
    Shell --> Kana[KanaPage]
    Shell --> Lessons[LessonsPage]
    Shell -- dono --> DC[DecksController: decks + dueToday]
    Lobby -- lê --> DC
    Decks -- lê --> DC
    Lobby --> Plan[LobbySummary: total, top 5, próximo deck]
    Lobby --> KOD[KanjiOfDay: catálogo + data]
    Lobby --> Last[LastLessonStore: SharedPreferences]
    Lessons -- grava ao abrir --> Last
    Lobby -- Revisar --> Chain[reviewChain: startDeckReview em sequência]
    Chain --> Review[ReviewPage]
```

Sequência do "Revisar" (LOBBY-11 a LOBBY-14):

```mermaid
sequenceDiagram
    participant U as Usuária
    participant L as LobbyPage
    participant S as LobbySummary
    participant R as startDeckReview
    U->>L: toca "Revisar"
    L->>S: nextDeck(decks, dueToday)
    S-->>L: deck com mais cartões (empate: nome)
    L->>R: revisa o deck
    R-->>L: finished = true/false
    alt terminou e S.nextDeck(recarregado) existe
        L->>U: "Revisar o próximo deck" (nome, N) / "Voltar ao início"
    else terminou e não há próximo
        L->>U: lobby com "Nada para revisar hoje"
    else saiu antes de terminar
        L->>U: lobby atualizado, sem oferta
    end
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `DecksController` (decks, `dueToday`, create, import) | `lib/ui/decks_page.dart:89` | Passa a ser criado pelo `HomeShell` e entregue ao Lobby e ao Decks: os dois mostram os mesmos números (LOBBY-10) |
| Recarga à meia-noite e ao voltar do segundo plano | `lib/ui/decks_page.dart` `_scheduleMidnightReload`, `didChangeAppLifecycleState` | Sobe para o `HomeShell`, que recarrega o controller e o kanji do dia |
| `startDeckReview` | `lib/ui/deck_review_launcher.dart` | Usado pela cadeia de revisão; passa a devolver se a sessão terminou |
| `ReviewPage` (botão "Concluído" ao terminar) | `lib/ui/review_page.dart:131` | O `pop` devolve `true` quando a sessão terminou |
| Criar deck, importar `.apkg`, abrir deck, rodada de fala | `lib/ui/decks_page.dart` `_createDeck`, `_importDeck`, `_openDeck`, `_speak` | Extraídos para `lib/ui/deck_actions.dart` e chamados pelo Decks e pelo Lobby |
| `CatalogPage`, `loadBundledCatalog`, `KanjiEntry` | `lib/ui/catalog_page.dart`, `lib/domain/catalog/catalog.dart` | Atalho "Conteúdo pronto" e dados do kanji do dia |
| `LessonsPage._open`, `LessonRepository.list()` (`completed`) | `lib/ui/lessons_page.dart:91`, `lib/domain/lessons/lesson_repository.dart` | O abrir de lição vira função pública usada também pelo "Continuar"; `list()` diz se a lição existe e se foi concluída |
| `KanaPage`, `KanaQuizSetupPage(chart)` | `lib/ui/kana_page.dart:65` | A aba Kana é a tela atual; o atalho do quiz carrega o quadro do mesmo jeito |
| `ListenButtons`/`Speaker` da 009 | `lib/ui/listen_buttons.dart` | Botão de ouvir do exemplo do kanji, com o aviso de voz ausente (LOBBY-39, LOBBY-42) |
| `SettingsPage` | `lib/ui/settings_page.dart:93` | Aberta pela engrenagem do lobby |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Banco (drift) | Só leitura pelo `DecksController`, `DailyQueueService` e `LessonRepository`; nenhuma tabela nova |
| SharedPreferences | Nova chave `lastOpenedLesson` (chave da lição); fora da exportação (LOBBY-35) |
| Traduções | Novas chaves em `app_pt.arb` e `app_en.arb` (AD-005) |

---

## Components

### HomeShell

- **Purpose**: Barra inferior, troca de abas, voltar do Android e recarga dos dados compartilhados.
- **Location**: `lib/ui/home_shell.dart`
- **Interfaces**:
  - `HomeShell({db, locale, theme, reading, loadLessonPack, loadCatalog, files, readApkg, ankiImport, now, random, openUrl, prefs})`
  - `selectTab(HomeTab tab)` - usado pelos atalhos do lobby (LOBBY-19, LOBBY-21)
- **Behavior**: abre na aba Início (LOBBY-01); `PopScope(canPop: tab == inicio)` e, fora do Início, o voltar leva ao Início (LOBBY-05, LOBBY-06); ao mudar de aba, recarrega o `DecksController` (LOBBY-16).
- **Reuses**: `NavigationBar` do Material 3, recarga da meia-noite tirada do `DecksPage`.

### LobbyPage

- **Purpose**: Desenha o Início: engrenagem, boas-vindas ou revisão de hoje + Meus decks, Continuar, atividades e kanji do dia.
- **Location**: `lib/ui/lobby_page.dart`
- **Interfaces**: `LobbyPage({controller, summary, kanjiOfDay, lastLesson, onSelectTab, ...dependências das ações})`
- **Reuses**: `deck_actions.dart`, `startDeckReview`, `CatalogPage`, `KanaQuizSetupPage`, `SettingsPage`, `ListenButtons`.

### LobbySummary (domínio, puro)

- **Purpose**: Os números e a ordem do lobby.
- **Location**: `lib/domain/lobby_summary.dart`
- **Interfaces**:
  - `LobbySummary(List<Deck> decks, Map<int, int> dueToday)`
  - `int get totalToday` - soma de `dueToday` (LOBBY-10, LOBBY-15)
  - `List<Deck> get topDecks` - até 5, por `dueToday` desc e depois nome (LOBBY-17, LOBBY-41)
  - `bool get hasMore` - mais de 5 decks ("Ver todos")
  - `Deck? get nextToReview` - maior `dueToday` > 0, empate pelo nome (LOBBY-11, LOBBY-12, LOBBY-14)
  - `List<Deck> get japaneseDecks` - para a rodada de fala (LOBBY-23 a LOBBY-25)
- **Dependencies**: nenhuma.

### KanjiOfDay (domínio, puro)

- **Purpose**: Escolhe o kanji do dia só pela data.
- **Location**: `lib/domain/kanji_of_day.dart`
- **Interfaces**: `KanjiEntry pick(List<KanjiEntry> kanji, DateTime now)`
- **Rule**: dia local = `DateTime(now.year, now.month, now.day)`; `n` = dias desde 2026-01-01 (UTC da data local, para o horário de verão não pular dia). A lista passa por uma permutação fixa (`Random(20261118)` embaralha os índices uma vez), e o kanji é `perm[n % length]`. Assim, o mesmo dia dá sempre o mesmo kanji, e dias seguidos não repetem antes de passar pela lista toda (LOBBY-37, LOBBY-38).
- **Dependencies**: os kanji do deck `kanji-basicos` do `Catalog`.

### LastLessonStore

- **Purpose**: Guarda e lê a última lição aberta.
- **Location**: `lib/data/last_lesson_store.dart`
- **Interfaces**: `String? get key`, `Future<void> remember(String lessonKey)`
- **Dependencies**: `SharedPreferences` (o mesmo objeto do `main.dart`).
- **Regra de mostrar (domínio)**: `LessonEntry? continueEntry(String? key, List<LessonEntry> entries)` em `lib/domain/lessons/continue_lesson.dart` devolve a entrada se ela existe e não está concluída; senão `null` (LOBBY-32, LOBBY-34).

### deck_actions.dart

- **Purpose**: Ações de deck usadas pelo Decks e pelo Lobby, tiradas do `_DecksPageState`.
- **Location**: `lib/ui/deck_actions.dart`
- **Interfaces**: `createDeck(context, controller)`, `importDeckFile(context, ...)`, `openDeck(context, deck, ...)`, `startSpeaking(context, deck, ...)`, `pickJapaneseDeckAndSpeak(context, decks, ...)`
- **Reuses**: o código atual do `DecksPage`, sem mudar o comportamento.

### reviewChain

- **Purpose**: "Revisar" do lobby, um deck após o outro.
- **Location**: `lib/ui/lobby_review.dart`
- **Interfaces**: `Future<void> reviewChain(context, {controller, ...})`
- **Behavior**: revisa `nextToReview`; se a sessão terminou, recarrega o controller e, havendo próximo, mostra um diálogo com "Revisar o próximo deck" (nome e número) e "Voltar ao início" (LOBBY-12, LOBBY-13); sem próximo, volta ao lobby (LOBBY-14); saindo antes de terminar, volta sem oferta.

---

## Data Models

Nenhuma tabela nova. Única informação nova: `lastOpenedLesson` (String, chave da lição) no SharedPreferences, fora da exportação (AD-003 não muda).

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Decks ainda carregando | `controller.decks == null` | Indicador de carregamento (LOBBY-40) |
| Sem deck em japonês na rodada de fala | `japaneseDecks.isEmpty` | Aviso em SnackBar (LOBBY-25) |
| Lição guardada não existe mais ou foi concluída | `continueEntry` devolve `null` | "Continuar" some (LOBBY-34) |
| Voz japonesa ausente | `ListenButtons` da 009 | Mesmo aviso da 009 (LOBBY-42) |
| Catálogo não carrega | Erro do `loadCatalog` | Cartão do kanji não aparece; o resto do lobby segue |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| `DecksPage` é grande e as ações moram no `State` | `lib/ui/decks_page.dart:62` | Extrair pode quebrar importar, criar e falar | Extração numa tarefa própria, sem mudar comportamento, com os testes atuais do Decks como gate |
| ~10 testes chegam a Lições, Kana e Configurações pelos ícones da barra do Decks | `test/ui/lessons_page_test.dart`, `settings_page_test.dart`, `theme_test.dart`, `reading_settings_test.dart` etc. | Ficam vermelhos com LOBBY-08 | Um ajudante de teste (`openTab`, `openSettings`) e atualização desses testes na mesma tarefa da troca |
| `ReviewPage` não diz se a sessão terminou | `lib/ui/review_page.dart:131` | A cadeia não sabe se deve oferecer o próximo | O "Concluído" faz `pop(true)`; `startDeckReview` devolve `bool` |
| `dueToday` vem de `countFor`, a revisão de `queueFor` | `lib/domain/daily_queue_service.dart` | Total e fila poderiam divergir | O total usa o mesmo `dueToday` do Decks; um teste confere o número com o tamanho da fila aberta |
| `IndexedStack` mantém as quatro abas vivas | `HomeShell` | Lições e Kana carregam ao abrir o app | Aceito: só leem o banco local; se pesar, carregar sob demanda |

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Navegação | `NavigationBar` + `IndexedStack` + `Navigator` raiz | Esconde a barra nas telas por cima sem código (LOBBY-04) e mantém o estado de cada aba |
| Fonte única dos números | Um `DecksController` do `HomeShell`, dividido por Lobby e Decks | Total do lobby e lista do Decks não divergem (LOBBY-10) |
| Sorteio do kanji | Permutação fixa indexada pelo dia | Parece aleatório, é estável no dia e não repete em dias seguidos |
| Última lição | SharedPreferences | Igual às configurações; não é dado de estudo (LOBBY-35) |
