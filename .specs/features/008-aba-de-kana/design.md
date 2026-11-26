# 008 Aba de kana Design

**Spec**: `.specs/features/008-aba-de-kana/spec.md`
**Status**: Approved (autorização da usuária em `context.md`: "Sim, aprova e executa tudo (Recomendado)")

Conforma com AD-001 (Flutter), AD-002 (offline), AD-005 (pt/en), AD-007 (drift) e AD-008 (estado da revisão sai de `Scheduler.fromHistory`). AD-003: as respostas do quiz ficam fora do arquivo de exportação, como a conclusão de lições da 003 (`CompletedLessons` também não é exportada) — registrado no Out of Scope da spec.

---

## Architecture Overview

Abordagem escolhida: regras puras no domínio (quadro, estados, contagens, montagem do quiz), um serviço fino que lê o banco, e telas que só desenham. Alternativas descartadas: calcular estados nas telas (sem teste das regras, fere a regra 6) e gravar o quiz como revisões de treino nos decks (misturaria fontes e quebraria QUIZ-10).

```mermaid
flowchart TD
    D[DecksPage: botão Kana] --> K[KanaPage abas Hiragana/Katakana]
    K --> C[KanaChart.build catálogo + extras]
    K --> P[KanaProgressService.load]
    P --> R[(Decks/Cards/Reviews)]
    P --> Q[(KanaQuizAttempts)]
    P --> S[KanaStatusRules: reviewStatus / quizStatus / combine]
    K --> B[KanaProgress.counts por grupo e fonte]
    K --> A[Adicionar deck: CatalogService.add]
    K --> V[Revisar deck: startDeckReview]
    K --> QS[KanaQuizSetupPage] --> QP[KanaQuizPage]
    QP --> QB[KanaQuiz.build: 10 perguntas]
    QP --> QR[KanaQuizService.record] --> Q
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Catalog` / `CatalogDeck.kana` | `lib/domain/catalog/catalog.dart` | Lista e ordem dos 104 kana de cada alfabeto (BOARD-01) |
| `loadBundledCatalog` / `CatalogLoader` | `lib/ui/catalog_page.dart:14` | Carregar o catálogo na KanaPage (injetável nos testes) |
| `CatalogService.add` / `addedIds` | `lib/domain/catalog/catalog_service.dart` | "Adicionar deck" (DECK-02), mesma transação e mesma recusa de duplicado |
| `Romaji.fromKana` | `lib/domain/lessons/romaji.dart` | Romaji dos 104 e das palavras de exemplo (ー repete a vogal: コーヒー = koohii) |
| `Scheduler.fromHistory` | `lib/domain/scheduler.dart:51` | Estado pela revisão: `firstDay == null` → Novo; `state.interval >= 7` → Aprendido |
| Início da revisão de um deck | `lib/ui/cards_page.dart:97` (`_startReview`) | Extrair para `startDeckReview(...)` e usar na CardsPage e na KanaPage (DECK-03) |
| Padrão "Continuar" do exercício | `lib/ui/exercise_page.dart` | Mesmo fluxo de resposta → feedback → Continuar (QUIZ-07) |
| `app_harness.dart` | `test/ui/app_harness.dart` | Montar o app com banco em memória nos testes de UI |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Banco (drift) | Tabela nova `KanaQuizAttempts`; `schemaVersion` 4 → 5 com `_migrateTo5` (`createTable`) |
| Lista de decks | `IconButton` "Kana" no AppBar de `DecksPage`, ao lado de Lições (NAV-01) |
| l10n | Chaves novas em `lib/l10n/app_pt.arb` e `app_en.arb`; `flutter gen-l10n` |

---

## Components

### KanaChart (domínio)

- **Purpose**: Os itens do quadro de um alfabeto, com grupo, linha, romaji e exemplos.
- **Location**: `lib/domain/kana/kana_chart.dart`
- **Interfaces**:
  - `enum KanaScript { hiragana, katakana }` (`catalogId` = `'hiragana'`/`'katakana'`)
  - `enum KanaGroup { basic, voiced, combo, extra }`
  - `class KanaItem { String kana; String romaji; KanaGroup group; String row; KanaSign? sign; List<KanaWord> words }`
  - `enum KanaSign { doubleConsonant, longVowel }`; `class KanaWord { String kana; String romaji }`
  - `class KanaRow { String id; String label; KanaGroup group; List<KanaItem> items }`
  - `static KanaChart build(KanaScript script, CatalogDeck deck)` - 104 do catálogo em ordem + extras
  - `List<KanaItem> items`, `List<KanaRow> rows`, `List<KanaItem> itemsOf(KanaGroup g)`
- **Rules**: básicos = 46 primeiros, ゛゜ = 25 seguintes, combinações = 33 últimos do catálogo. Linhas dos básicos: あ か さ た な は ま や ら わ (わ, を) ん; ゛゜: が ざ だ ば ぱ; combinações: uma linha por consoante (きゃ…, しゃ…, … ぴゃ…). Extras numa linha só: hiragana [っ]; katakana [ッ, ー, 21 estendidos]. Rótulo da linha = primeiro kana + "行" (extras: texto traduzido "Extras").
- **Extras** (tabela fixa no código): estendidos e romaji da spec; palavras: っ きって, がっこう, ざっし, いっぱい; ッ ベッド, カップ, ネット, ロボット; ー コーヒー, ケーキ, ルール, スーパー; romaji das palavras por `Romaji.fromKana`. Romaji de っ/ッ/ー no item: vazio (a tela mostra a explicação, BOARD-04).

### KanaStatusRules (domínio, puro)

- **Purpose**: Os três estados por fonte (STATE-01 a STATE-07).
- **Location**: `lib/domain/kana/kana_status.dart`
- **Interfaces**:
  - `enum KanaStatus { newKana, learning, learned }` (ordem = avanço)
  - `enum KanaSource { combined, review, quiz }`
  - `static KanaStatus fromReviews(Iterable<Review> reviews)` - via `Scheduler.fromHistory`; sem revisão contada → Novo; intervalo ≥ 7 → Aprendido; senão Aprendendo
  - `static KanaStatus fromQuiz(Iterable<KanaQuizAttempt> attempts)` - sem acerto → Novo; dias locais distintos com acerto depois do último erro ≥ 3 → Aprendido; senão Aprendendo
  - `static KanaStatus combine(KanaStatus a, KanaStatus b)` - o maior

### KanaProgress + KanaProgressService

- **Purpose**: Ler o banco e entregar estados e contagens prontos para a tela.
- **Location**: `lib/domain/kana/kana_progress.dart`
- **Interfaces**:
  - `KanaProgressService(AppDatabase db)`; `Future<KanaProgress> load(KanaChart chart)` - acha o deck com `catalogId` do alfabeto (STATE-08), cartões por `front`, revisões por cartão, tentativas do quiz por kana
  - `KanaProgress { Deck? deck; KanaStatus statusOf(String kana, KanaSource source); KanaCounts count(KanaSource source, {KanaGroup? group}) }`
  - `KanaCounts { int learned; int learning; int total }` - na fonte `review`, os extras ficam fora do total e são Novo (PROG-04)
- **Dependencies**: `AppDatabase`, `KanaStatusRules`.

### KanaQuiz + KanaQuizService

- **Purpose**: Montar a rodada e gravar respostas.
- **Location**: `lib/domain/kana/kana_quiz.dart`
- **Interfaces**:
  - `static List<KanaQuestion> KanaQuiz.build(KanaChart chart, Set<String> rowIds, Random random)` - exatamente 10; kana sorteados das linhas marcadas (repetindo se < 10); sentido sorteado; 4 alternativas distintas do mesmo alfabeto, sem romaji repetido; para っ/ッ/ー usa uma palavra do item e alternativas de palavras (das 12 palavras de exemplo e, se faltar, palavras formadas pelas mesmas regras não entram: as 12 bastam para 3 erradas)
  - `class KanaQuestion { KanaItem item; KanaQuizDirection direction; String prompt; List<String> options; int correctIndex }`
  - `KanaQuizService(AppDatabase db, {DateTime Function()? now})`; `Future<void> record(String kana, bool correct)` - só grava em `KanaQuizAttempts` (QUIZ-10)
  - `RuleError` quando `rowIds` vazio (QUIZ-02 na UI já desativa)

### Telas

- **KanaPage** (`lib/ui/kana_page.dart`): `DefaultTabController` Hiragana/Katakana; `SegmentedButton<KanaSource>` (Somados por padrão, PROG-05); barras (`KanaProgressBar` com dois trechos e texto PROG-02); quadro em `Wrap`/grade de células com `Semantics(label: "<kana>, <romaji>, <estado>")`; toque abre `showModalBottomSheet` com romaji e estado (ou explicação e palavras para っ/ッ/ー); aviso de deck com "Adicionar deck"/"Revisar deck"; botão "Quiz". Recarrega o progresso ao voltar de revisão ou quiz (PROG-06). Carregamento: `CircularProgressIndicator` (BOARD-06).
- **KanaQuizSetupPage** (`lib/ui/kana_quiz_setup_page.dart`): grupos com `CheckboxListTile` por linha e "Marcar todo o grupo"; "Começar" desativado sem marcação.
- **KanaQuizPage** (`lib/ui/kana_quiz_page.dart`): pergunta, 4 botões, feedback, "Continuar", resultado com "Acertou X de 10", errados, "Jogar de novo" e "Voltar".
- **startDeckReview** (`lib/ui/deck_review_launcher.dart`): extraído de `CardsPage._startReview` sem mudar o comportamento (fila do dia, treino livre com confirmação).

---

## Data Models

```dart
/// Resposta do quiz de kana (QUIZ-07). Não é revisão de deck (QUIZ-10).
class KanaQuizAttempts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kana => text()();          // ex.: "あ", "ティ", "っ"
  BoolColumn get correct => boolean()();
  DateTimeColumn get answeredAt => dateTime()();
}
```

**Relationships**: nenhuma chave estrangeira; o kana é a chave lógica (hiragana e katakana não colidem). Migração 4 → 5 cria a tabela; dados antigos intactos.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Falha ao adicionar o deck (DECK-04) | `try/catch` em volta de `CatalogService.add` | SnackBar "Não foi possível adicionar o deck."; aviso continua |
| Deck já adicionado por outra tela | `RuleCode.catalogAlreadyAdded` → recarrega o progresso | Mostra "Revisar deck" |
| Cartão de kana apagado (STATE-09) | Kana sem cartão → Novo pela revisão | Cor de Novo |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Lógica de início de revisão presa na CardsPage | `lib/ui/cards_page.dart:97` | Duplicar na KanaPage divergiria | Extrair `startDeckReview` numa tarefa própria; testes da CardsPage seguem verdes |
| Carregar revisões de 208 cartões | `KanaProgressService.load` | Consulta por cartão seria lenta | Uma consulta de cartões do deck e uma de revisões com `cardId IN (...)`, agrupadas em memória |
| `ウォ` = "wo" colidiria com ヲ | tabela de extras | Pergunta com duas certas | ウォ fora da lista (spec); QUIZ-05 proíbe romaji repetido nas alternativas |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Onde guardar o quiz | Tabela própria, fora de `Reviews` | QUIZ-10: o quiz não mexe na agenda |
| Dia do quiz | Dia local de `answeredAt`, como o `Scheduler` | Mesma noção de dia da revisão |
| Contagens | Em `KanaProgress.count`, no domínio | Regra 6: contagens testadas sem tela |
