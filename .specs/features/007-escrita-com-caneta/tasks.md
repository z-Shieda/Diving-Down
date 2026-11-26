# 007 Escrita com caneta Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/007-escrita-com-caneta/design.md`
**Status**: Approved
**Approved**: 2026-11-22 - user: "continua a 007, aprovado com sub-agentes"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: `CLAUDE.md` (comandos de teste e build) - strong defaults applied, mais o padrão das features anteriores (`test/domain`, `test/data`, `test/ui`, `test/l10n`, `test/assets`, `test/support`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras da escrita (`lib/domain/writing/`) | unit | Todos os ramos; 1:1 com os critérios; bordas: toque sem movimento, traços demais, empate, vazio, kana, okurigana, conjugações | `test/domain/writing/*_test.dart` | `flutter test -r github` |
| Clientes HTTP (`lib/data/google_*.dart`) | integration | Função HTTP falsa com respostas reais gravadas: sucesso, erro HTTP, corpo inválido, tempo esgotado | `test/data/google_*_test.dart` | `flutter test -r github` |
| Banco e histórico (`lib/data/database.dart`, `writing_history_service.dart`) | integration | drift em memória: migração v5→v6, gravar, somar, buscar, deduplicar frase, deck | `test/data/migration_v6_test.dart`, `test/domain/writing/writing_history_service_test.dart` | `flutter test -r github` |
| Preferência (`WritingSettings`) | integration | `SharedPreferences.setMockInitialValues`: padrão, gravar, reabrir | `test/ui/writing_settings_test.dart` | `flutter test -r github` |
| Dados embutidos (`assets/writing/`) | unit | Formato, cobertura do conjunto, todo kanji com PT e traços | `test/assets/writing_data_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + cada falha + texto exato; Android e Windows por `debugDefaultTargetPlatformOverride`; reconhecedor e tradutor falsos | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/writing_l10n_test.dart` | `flutter test -r github` |
| Gerador de dados (`tool/writing_data/`) e manifesto Android | none | - (provado pelo teste dos dados embutidos e pelo build) | - | build gate only |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco, HTTP falso ou SharedPreferences | `flutter test -r github` |
| Build | Fim de fase, dados, manifesto e navegação | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Dados

```
T01 → T02 → T03 → T04 → T05
```

### Phase 2: Reconhecimento e tradução

```
T06 → T07 → T08 → T09 → T10 → T11
```

### Phase 3: Regras da frase, dos traços e do histórico

```
T12 → T13 → T14 → T15 → T16 → T17
```

### Phase 4: Tela de escrever

```
T18 → T19 → T20 → T21
```

### Phase 5: Traços, histórico e navegação

```
T22 → T23 → T24 → T25 → T26
```

---

## Task Breakdown

### T01: Gerador dos dados da escrita

**What**: Script que baixa (fora do repo) KanjiVG r20260714, KANJIDIC2 e JMdict e gera `strokes_v1.bin`, `kanji_v1.json` e `words_v1.json` no formato do design; README com fontes, licenças e como regenerar.
**Where**: `tool/writing_data/build_writing_data.py`
**Depends on**: None
**Reuses**: `tool/lesson_pack/build_pack.py` (download, recusa de pasta no repo, marcas de frequência do JMdict)
**Requirement**: REC-06, ORD-10, INFO-06

**Done when**:

- [x] Roda com `py -3 -I` e recusa `--data`/`--out` dentro do repo
- [x] Conjunto = Jōyō + jinmeiyō presentes no KanjiVG + 176 kana
- [x] Grava `pt` vazio e `en` para os kanji sem PT no KANJIDIC2
- [x] Gate check passes: build

**Tests**: none
**Gate**: build
**Commit**: `feat(writing-data): gerador dos dados da escrita`

---

### T02: Traduções do app e dados embutidos

**What**: Os três arquivos gerados em `assets/writing/`, o `pubspec.yaml` com os assets e o teste dos dados.
**Where**: `assets/writing/` (gerado), `test/assets/writing_data_test.dart`
**Depends on**: T01
**Reuses**: molde de `test/assets/catalog_test.dart`
**Requirement**: INFO-06, ORD-10, REC-06

**Done when**:

- [x] Testes de INFO-06, ORD-10, REC-06 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: build

**Tests**: unit
**Gate**: build
**Commit**: `feat(writing-data): dados de traços, kanji e palavras`

---

### T03: Tinta e StrokeLibrary

**What**: `InkPoint`, `Stroke`, `Ink` e `StrokeLibrary.parse(ByteData)` com `strokesOf` e `characters`.
**Where**: `lib/domain/writing/stroke_library.dart`
**Depends on**: T02
**Reuses**: -
**Requirement**: ORD-10, REC-06

**Done when**:

- [x] Testes de leitura do binário (caractere, nº de traços, ordem dos pontos) passam
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): tinta e leitura dos traços`

---

### T04: KanjiDictionary

**What**: `KanjiDictionary.lookup` com leituras em kana e romaji, okurigana entre parênteses, PT, inglês quando não há PT e primeira leitura; kana devolve kana + romaji.
**Where**: `lib/domain/writing/kanji_dictionary.dart`
**Depends on**: T03
**Reuses**: `Romaji.fromKana`
**Requirement**: INFO-01, INFO-02, INFO-03, INFO-04, INFO-07

**Done when**:

- [x] Testes de INFO-01, INFO-02, INFO-03, INFO-04, INFO-07 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): dicionário de kanji com leituras e significado`

---

### T05: WordDictionary

**What**: Dicionário de palavras de `words_v1.json` somado às palavras das lições (PT primeiro), com busca por escrita.
**Where**: `lib/domain/writing/word_dictionary.dart`
**Depends on**: T04
**Reuses**: `LessonRepository`/pacotes de lições
**Requirement**: FRASE-04, FRASE-05

**Done when**:

- [x] Testes de FRASE-04, FRASE-05 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): dicionário de palavras com as lições primeiro`

---

### T06: OfflineRecognizer

**What**: Reconhecedor offline do design (normalizar, reamostrar, filtro de nº de traços, alinhamento por programação dinâmica), top 5.
**Where**: `lib/domain/writing/offline_recognizer.dart`
**Depends on**: None (fase anterior concluída)
**Reuses**: `StrokeLibrary`
**Requirement**: REC-06, REC-07, REC-08, EDGE-02, EDGE-03

**Done when**:

- [x] Testes de REC-06, REC-07, REC-08, EDGE-02, EDGE-03 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): reconhecedor offline`

---

### T07: CandidateFilter e RecognitionGate

**What**: Filtro de candidatos (só kanji/kana, sem repetir, 5 primeiros) e porta de sequência que descarta respostas antigas.
**Where**: `lib/domain/writing/recognizer.dart`
**Depends on**: T06
**Reuses**: -
**Requirement**: REC-13, REC-14

**Done when**:

- [x] Testes de REC-13, REC-14 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): filtro de candidatos e pedido mais novo`

---

### T08: GoogleHandwriting

**What**: Cliente do reconhecimento de escrita do Google: monta o JSON dos traços (`language: ja`, área de escrita) e lê `["SUCCESS", ...]`.
**Where**: `lib/data/google_handwriting.dart`
**Depends on**: T07
**Reuses**: resposta real gravada em 2026-11-22 como fixture
**Requirement**: REC-10, REC-11

**Done when**:

- [x] Testes de REC-10, REC-11 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full
**Commit**: `feat(writing): reconhecimento de escrita online do Google`

---

### T09: FallbackRecognizer

**What**: Online primeiro com 3 s; erro, corpo inválido ou tempo esgotado usam o offline e marcam `offline: true`.
**Where**: `lib/domain/writing/fallback_recognizer.dart`
**Depends on**: T08
**Reuses**: `OfflineRecognizer`, `GoogleHandwriting`
**Requirement**: REC-12, REC-06

**Done when**:

- [x] Testes de REC-12, REC-06 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): reserva offline do reconhecimento`

---

### T10: GoogleTranslator

**What**: Cliente da tradução ja→pt (10 s), junção dos trechos e `externalTranslateUri`.
**Where**: `lib/data/google_translator.dart`
**Depends on**: T09
**Reuses**: resposta real gravada em 2026-11-22 como fixture
**Requirement**: FRASE-08, FRASE-16, EDGE-04

**Done when**:

- [x] Testes de FRASE-08, FRASE-16, EDGE-04 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full
**Commit**: `feat(writing): tradução da frase pelo Google`

---

### T11: Permissão de internet no Android

**What**: `<uses-permission android:name="android.permission.INTERNET"/>` no manifesto principal.
**Where**: `android/app/src/main/AndroidManifest.xml`
**Depends on**: T10
**Reuses**: -
**Requirement**: REC-10, FRASE-08

**Done when**:

- [x] `flutter build apk --debug` passa e o manifesto mesclado tem `INTERNET`
- [x] Gate check passes: build

**Tests**: none
**Gate**: build
**Commit**: `fix(android): permissão de internet para a escrita online`

---

### T12: Segmenter

**What**: Palavra por palavra: maior palavra a partir de cada posição, conjugações do design, caractere solto com dados do kanji ou romaji do kana.
**Where**: `lib/domain/writing/segmenter.dart`
**Depends on**: None (fase anterior concluída)
**Reuses**: `WordDictionary`, `KanjiDictionary`
**Requirement**: FRASE-03, FRASE-06, FRASE-07, FRASE-15

**Done when**:

- [x] Testes de FRASE-03, FRASE-06, FRASE-07, FRASE-15 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): palavra por palavra da frase`

---

### T13: StrokeStepper e PracticeSession

**What**: Passo a passo ("3 de 4") e julgamento da prática (`correct`, `outOfOrder(n)`, `reversed`, `retry`, erros, fim).
**Where**: `lib/domain/writing/stroke_practice.dart`
**Depends on**: T12
**Reuses**: `StrokeLibrary`, reamostragem do `OfflineRecognizer`
**Requirement**: ORD-03, ORD-05, ORD-06, ORD-07, ORD-08, ORD-09

**Done when**:

- [x] Testes de ORD-03, ORD-05, ORD-06, ORD-07, ORD-08, ORD-09 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick
**Commit**: `feat(writing): passo a passo e julgamento da prática`

---

### T14: Banco v6

**What**: Tabelas `written_kanji` e `written_sentences`, `schemaVersion` 6 e migração v5→v6.
**Where**: `lib/data/database.dart`
**Depends on**: T13
**Reuses**: molde de `test/data/migration_v5_test.dart`
**Requirement**: HIST-07

**Done when**:

- [x] Testes de HIST-07 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: build

**Tests**: integration
**Gate**: build
**Commit**: `feat(db): tabelas do histórico da escrita`

---

### T15: WritingHistoryService

**What**: `recordCandidate`, `list(query)` com busca sem acento/maiúscula, `saveSentence` com deduplicação e `sentences()`.
**Where**: `lib/domain/writing/writing_history_service.dart`
**Depends on**: T14
**Reuses**: `KanjiDictionary` para a busca por leitura e significado
**Requirement**: HIST-01, HIST-02, HIST-03, FRASE-10, FRASE-12

**Done when**:

- [x] Testes de HIST-01, HIST-02, HIST-03, FRASE-10, FRASE-12 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full
**Commit**: `feat(writing): histórico de kanji e frases`

---

### T16: Deck Kanji escritos

**What**: Extrai `kanjiCardBack` do catálogo e faz `addAllToDeck()` (cria ou completa o deck "Kanji escritos", devolve N).
**Where**: `lib/domain/writing/writing_deck.dart`
**Depends on**: T15
**Reuses**: `DeckService`, `CardService`, verso do cartão de `lib/domain/catalog/catalog.dart`
**Requirement**: DECK-01, DECK-02, DECK-03

**Done when**:

- [x] Testes de DECK-01, DECK-02, DECK-03 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full
**Commit**: `feat(writing): histórico vira o deck Kanji escritos`

---

### T17: WritingSettings

**What**: `WritingSettings` com `hideTranslations` na pref `flutter.writing_hide_translations`.
**Where**: `lib/ui/settings_page.dart`
**Depends on**: T16
**Reuses**: `ReadingSettings`
**Requirement**: HIDE-04

**Done when**:

- [x] Testes de HIDE-04 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full
**Commit**: `feat(writing): lembrar Esconder traduções`

---

### T18: WritingCanvas

**What**: Quadro com `Listener` (caneta, dedo, mouse), linha de grossura fixa, entrega cada traço ao terminar (toque conta).
**Where**: `lib/ui/writing_canvas.dart`
**Depends on**: None (fase anterior concluída)
**Reuses**: -
**Requirement**: REC-02, EDGE-02

**Done when**:

- [x] Testes de REC-02, EDGE-02 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): quadro de escrita`

---

### T19: WritingPage - quadro e candidatos

**What**: Aba com quadro, candidatos, Desfazer traço, Limpar, aviso offline e candidato indo para a frase e para o histórico.
**Where**: `lib/ui/writing_page.dart`
**Depends on**: T18
**Reuses**: `FallbackRecognizer`, `RecognitionGate`, `WritingHistoryService`
**Requirement**: REC-01, REC-02, REC-04, REC-05, REC-09, REC-12, EDGE-01, EDGE-03

**Done when**:

- [x] Testes de REC-01, REC-02, REC-04, REC-05, REC-09, REC-12, EDGE-01, EDGE-03 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): aba Escrever com candidatos`

---

### T20: HiddenBlock e KanjiInfoSheet

**What**: Folha da tradução com blocos escondíveis, significado em inglês quando não há PT, ouvir, Ordem dos traços, kanji do candidato tocáveis e kanji fora do conjunto.
**Where**: `lib/ui/kanji_info_sheet.dart`
**Depends on**: T19
**Reuses**: `ListenButtons`, `Speaker`, `WritingSettings`
**Requirement**: INFO-01, INFO-03, INFO-04, INFO-05, INFO-07, HIDE-01, HIDE-02, HIDE-03, HIDE-06, REC-15

**Done when**:

- [x] Testes de INFO-01, INFO-03, INFO-04, INFO-05, INFO-07, HIDE-01, HIDE-02, HIDE-03, HIDE-06, REC-15 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): tradução do caractere com esconder`

---

### T21: Linha da frase

**What**: Linha da frase com Apagar, Limpar frase, palavra por palavra, Traduzir frase, tradução no app, Abrir no Google Tradutor e mensagens de falha.
**Where**: `lib/ui/writing_sentence.dart`
**Depends on**: T20
**Reuses**: `Segmenter`, `GoogleTranslator`, `UrlOpener`, `WritingHistoryService`
**Requirement**: FRASE-01, FRASE-02, FRASE-03, FRASE-08, FRASE-09, FRASE-10, FRASE-11, FRASE-16, FRASE-17, HIDE-05, EDGE-04, EDGE-06

**Done when**:

- [x] Testes de FRASE-01, FRASE-02, FRASE-03, FRASE-08, FRASE-09, FRASE-10, FRASE-11, FRASE-16, FRASE-17, HIDE-05, EDGE-04, EDGE-06 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): frase do livro com tradução`

---

### T22: StrokeOrderPage - animação

**What**: Animação numerada pelos traços do KanjiVG, Repetir, Anterior/Próximo com "3 de 4".
**Where**: `lib/ui/stroke_order_page.dart`
**Depends on**: None (fase anterior concluída)
**Reuses**: `StrokeLibrary`, `StrokeStepper`
**Requirement**: ORD-01, ORD-02, ORD-03

**Done when**:

- [x] Testes de ORD-01, ORD-02, ORD-03 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): animação da ordem dos traços`

---

### T23: Praticar por cima

**What**: Modo Praticar com modelo apagado, traço certo pintado, mensagens de ordem, sentido e de novo, e "Pronto!".
**Where**: `lib/ui/stroke_practice_view.dart`
**Depends on**: T22
**Reuses**: `PracticeSession`, `WritingCanvas`
**Requirement**: ORD-04, ORD-05, ORD-06, ORD-07, ORD-08, ORD-09

**Done when**:

- [x] Testes de ORD-04, ORD-05, ORD-06, ORD-07, ORD-08, ORD-09 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): praticar os traços por cima`

---

### T24: WritingHistoryPage

**What**: Histórico com abas Kanji e Frases, busca, lista preguiçosa, vazios, abrir tradução, carregar frase e Adicionar ao deck.
**Where**: `lib/ui/writing_history_page.dart`
**Depends on**: T23
**Reuses**: `WritingHistoryService`, `addAllToDeck`, `KanjiInfoSheet`
**Requirement**: HIST-02, HIST-03, HIST-04, HIST-05, HIST-06, FRASE-12, FRASE-13, FRASE-14, DECK-04, DECK-05, EDGE-05

**Done when**:

- [x] Testes de HIST-02, HIST-03, HIST-04, HIST-05, HIST-06, FRASE-12, FRASE-13, FRASE-14, DECK-04, DECK-05, EDGE-05 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick
**Commit**: `feat(writing): histórico com busca, frases e deck`

---

### T25: Aba Escrever e atalho no Início

**What**: `HomeTab.writing` depois de Lições (lateral e inferior) e atalho "Escrever" nas atividades do Início (celular em 3 linhas: 2, 2, 1).
**Where**: `lib/ui/home_shell.dart`
**Depends on**: T24
**Reuses**: `LobbyActivities`
**Requirement**: NAV-01, NAV-02

**Done when**:

- [x] Testes de NAV-01, NAV-02 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: build

**Tests**: widget
**Gate**: build
**Commit**: `feat(writing): aba Escrever e atalho no Início`

---

### T26: Créditos e traduções

**What**: Fontes do pacote de escrita nos Créditos e todas as chaves novas em pt e en.
**Where**: `lib/ui/credits_page.dart`
**Depends on**: T25
**Reuses**: `PackSource.merge`
**Requirement**: NAV-03, NAV-04

**Done when**:

- [x] Testes de NAV-03, NAV-04 desta camada passam, com os nomes das linhas de prova em `## Checks`
- [x] Gate check passes: build

**Tests**: unit
**Gate**: build
**Commit**: `feat(writing): créditos e traduções da escrita`

---

## Checks

**C1** - Tocar a aba Escrever mostra o quadro vazio e nenhum candidato (REC-01, AC 1)
Proof: run unit | ✅ REC-01 aba Escrever abre com quadro vazio

**C2** - Ao terminar um traço o quadro desenha o traço e mostra 5 candidatos na ordem do reconhecedor (REC-02, AC 2)
Proof: run unit | ✅ REC-02 fim do traço mostra 5 candidatos em ordem

**C3** - Desfazer traço tira o último traço e recalcula os candidatos com os restantes (REC-04, AC 4)
Proof: run unit | ✅ REC-04 desfazer traço recalcula candidatos

**C4** - Desfazer o único traço ou Limpar deixa o quadro vazio e sem candidatos (REC-05, AC 5)
Proof: run unit | ✅ REC-05 desfazer último traço e limpar esvaziam o quadro

**C5** - Sem internet o reconhecedor offline só devolve caracteres do conjunto (2.910 kanji + 176 kana) (REC-06, AC 6)
Proof: run unit | ✅ REC-06 offline só devolve caracteres do conjunto

**C6** - Os traços do próprio modelo põem o caractere em 1º para pelo menos 99% do conjunto (REC-07, AC 7)
Proof: run unit | ✅ REC-07 modelo limpo em 1º para 99% do conjunto

**C7** - Os traços do modelo com tremor e deslocamento (semente fixa) põem o caractere entre os 5 para pelo menos 95% (REC-08, AC 8)
Proof: run unit | ✅ REC-08 modelo com tremor entre os 5 para 95% do conjunto

**C8** - Tocar um candidato limpa o quadro e acrescenta o texto do candidato ao fim da frase (REC-09, AC 9)
Proof: run unit | ✅ REC-09 candidato tocado vai para o fim da frase

**C9** - Com internet o fim do traço manda os traços ao Google com language ja e lê os candidatos (REC-10, AC 10)
Proof: run unit | ✅ REC-10 online pede candidatos ao Google em japonês

**C10** - Online, vários caracteres no quadro voltam candidatos de vários caracteres (勉強) (REC-11, AC 11)
Proof: run unit | ✅ REC-11 online aceita palavra inteira

**C11** - Sem resposta em 3 s ou com erro, mostra os candidatos offline e o aviso "Sem internet: reconhecimento offline." (REC-12, AC 12)
Proof: run unit | ✅ REC-12 erro ou 3 s sem resposta usa o offline com aviso

**C12** - Os candidatos mostrados têm só kanji e kana; símbolos do Google saem (REC-13, AC 13)
Proof: run unit | ✅ REC-13 candidatos só com kanji e kana

**C13** - A resposta de um traço anterior que chega depois da do traço novo é ignorada (REC-14, AC 14)
Proof: run unit | ✅ REC-14 resposta antiga é ignorada

**C14** - Tocar um candidato de vários kanji abre o primeiro kanji e os outros ficam tocáveis (REC-15, AC 15)
Proof: run unit | ✅ REC-15 candidato de vários kanji abre o primeiro

**C15** - A tradução de 日 mostra ニチ、ジツ, ひ、か, os romaji e "dia; sol" (INFO-01, AC 1)
Proof: run unit | ✅ INFO-01 tradução mostra leituras romaji e significado

**C16** - Leitura ひと.つ aparece como "ひと(つ)" e "hito(tsu)" (INFO-02, AC 2)
Proof: run unit | ✅ INFO-02 okurigana entre parênteses

**C17** - Kanji sem PT na fonte mostra o significado em inglês, sem "tradução do app" (INFO-03, AC 3)
Proof: run unit | ✅ INFO-03 sem português mostra o inglês

**C18** - Um kana tocado mostra o kana e o romaji (INFO-04, AC 4)
Proof: run unit | ✅ INFO-04 kana mostra kana e romaji

**C19** - O botão de ouvir fala a primeira leitura (INFO-05, AC 5)
Proof: run unit | ✅ INFO-05 ouvir fala a primeira leitura

**C20** - Todo kanji do conjunto tem significado em português do KANJIDIC2 ou, sem ele, em inglês (INFO-06, AC 6)
Proof: run unit | ✅ INFO-06 todo kanji tem significado em português ou inglês

**C21** - Kanji fora do conjunto mostra "Sem leitura e significado no app para este kanji." sem a ordem dos traços (INFO-07, AC 7)
Proof: run unit | ✅ INFO-07 kanji fora do conjunto avisa sem dados

**C22** - Ligar Esconder traduções cobre kana, romaji e significado em três blocos (HIDE-01, AC 1)
Proof: run unit | ✅ HIDE-01 esconder cobre três blocos

**C23** - Tocar um bloco coberto revela só aquele bloco (HIDE-02, AC 2)
Proof: run unit | ✅ HIDE-02 tocar bloco revela só ele

**C24** - Abrir outro caractere com Esconder ligado volta a cobrir todos os blocos (HIDE-03, AC 3)
Proof: run unit | ✅ HIDE-03 outro caractere volta coberto

**C25** - Esconder traduções é lembrado depois de reabrir o app (HIDE-04, AC 4)
Proof: run unit | ✅ HIDE-04 esconder é lembrado

**C26** - Com Esconder ligado o palavra por palavra também fica coberto (HIDE-05, AC 5)
Proof: run unit | ✅ HIDE-05 esconder cobre o palavra por palavra

**C27** - Desligar Esconder mostra todos os blocos (HIDE-06, AC 6)
Proof: run unit | ✅ HIDE-06 desligar mostra tudo

**C28** - Tocar um candidato grava cada kanji com contagem 1 ou soma 1 e atualiza a data (HIST-01, AC 1)
Proof: run unit | ✅ HIST-01 candidato grava ou soma kanji no histórico

**C29** - O histórico lista cada kanji uma vez com significado, contagem e data, do mais recente ao mais antigo (HIST-02, AC 2)
Proof: run unit | ✅ HIST-02 histórico lista do mais recente

**C30** - A busca acha por caractere, kana, romaji ou significado, sem maiúsculas e acentos (HIST-03, AC 3)
Proof: run unit | ✅ HIST-03 busca por kanji kana romaji e significado

**C31** - Tocar um kanji do histórico abre a tradução dele (HIST-04, AC 4)
Proof: run unit | ✅ HIST-04 kanji do histórico abre a tradução

**C32** - Histórico vazio mostra "Nenhum kanji escrito ainda." (HIST-05, AC 5)
Proof: run unit | ✅ HIST-05 histórico vazio avisa

**C33** - Busca sem resultado mostra "Nada encontrado." (HIST-06, AC 6)
Proof: run unit | ✅ HIST-06 busca vazia avisa

**C34** - O histórico continua lá depois de fechar e abrir o banco (HIST-07, AC 7)
Proof: run unit | ✅ HIST-07 histórico persiste no banco

**C35** - Ordem dos traços anima os traços um a um, na ordem do KanjiVG, com números (ORD-01, AC 1)
Proof: run unit | ✅ ORD-01 animação traço a traço numerada

**C36** - Repetir recomeça do primeiro traço (ORD-02, AC 2)
Proof: run unit | ✅ ORD-02 repetir recomeça a animação

**C37** - Próximo e Anterior param a animação e mostram "3 de 4" (ORD-03, AC 3)
Proof: run unit | ✅ ORD-03 próximo e anterior com contagem

**C38** - Praticar mostra o modelo apagado para escrever por cima (ORD-04, AC 4)
Proof: run unit | ✅ ORD-04 praticar mostra o modelo apagado

**C39** - O próximo traço certo é pintado e o seguinte passa a ser esperado (ORD-05, AC 5)
Proof: run unit | ✅ ORD-05 traço certo é pintado

**C40** - Traço que casa com outro do modelo mostra "Fora da ordem: esse é o traço N." (ORD-06, AC 6)
Proof: run unit | ✅ ORD-06 traço fora da ordem avisa o número

**C41** - Traço certo no sentido contrário mostra "Sentido invertido." (ORD-07, AC 7)
Proof: run unit | ✅ ORD-07 sentido invertido avisa

**C42** - Traço que não casa com nenhum mostra "Tente de novo." (ORD-08, AC 8)
Proof: run unit | ✅ ORD-08 traço sem casar pede de novo

**C43** - O último traço mostra "Pronto!" com os erros e "Praticar de novo" (ORD-09, AC 9)
Proof: run unit | ✅ ORD-09 fim da prática mostra Pronto e erros

**C44** - Todo caractere do conjunto tem traços no arquivo de dados (ORD-10, AC 10)
Proof: run unit | ✅ ORD-10 todo caractere tem traços

**C45** - Com caracteres, a frase aparece numa linha acima do quadro (FRASE-01, AC 1)
Proof: run unit | ✅ FRASE-01 linha da frase aparece

**C46** - Apagar tira o último caractere da frase (FRASE-02, AC 2)
Proof: run unit | ✅ FRASE-02 apagar tira o último caractere

**C47** - A frase mostra as palavras com escrita, kana, romaji e significado (FRASE-03, AC 3)
Proof: run unit | ✅ FRASE-03 palavra por palavra com os quatro campos

**C48** - Palavra das lições aparece com o português das lições (FRASE-04, AC 4)
Proof: run unit | ✅ FRASE-04 palavra das lições em português

**C49** - Palavra só do JMdict aparece com "(inglês)" (FRASE-05, AC 5)
Proof: run unit | ✅ FRASE-05 palavra do JMdict marcada inglês

**C50** - します, 勉強して, 食べなかった e 高くない acham a forma do dicionário (FRASE-06, AC 6)
Proof: run unit | ✅ FRASE-06 formas conjugadas acham o dicionário

**C51** - Caractere sem palavra aparece sozinho com dados do kanji ou romaji do kana (FRASE-07, AC 7)
Proof: run unit | ✅ FRASE-07 caractere sem palavra aparece sozinho

**C52** - Traduzir frase mostra a tradução do Google abaixo da frase (FRASE-08, AC 8)
Proof: run unit | ✅ FRASE-08 traduzir mostra a tradução no app

**C53** - Sem frase, Traduzir frase fica desativado (FRASE-09, AC 9)
Proof: run unit | ✅ FRASE-09 traduzir desativado sem frase

**C54** - Traduzir ou Limpar frase grava a frase com a data, sem duplicar o mesmo texto (FRASE-10, AC 10)
Proof: run unit | ✅ FRASE-10 frase gravada sem duplicar

**C55** - Limpar frase esvazia a linha (FRASE-11, AC 11)
Proof: run unit | ✅ FRASE-11 limpar frase esvazia a linha

**C56** - Frases lista da mais recente para a mais antiga com a data (FRASE-12, AC 12)
Proof: run unit | ✅ FRASE-12 frases da mais recente

**C57** - Tocar uma frase da lista a carrega na linha com o palavra por palavra (FRASE-13, AC 13)
Proof: run unit | ✅ FRASE-13 frase da lista volta para a linha

**C58** - Lista de frases vazia mostra "Nenhuma frase ainda." (FRASE-14, AC 14)
Proof: run unit | ✅ FRASE-14 frases vazia avisa

**C59** - O palavra por palavra sai sem nenhuma chamada de rede (FRASE-15, AC 15)
Proof: run unit | ✅ FRASE-15 palavra por palavra sem rede

**C60** - Abrir no Google Tradutor abre translate.google.com com sl=ja, tl=pt e a frase (FRASE-16, AC 16)
Proof: run unit | ✅ FRASE-16 abrir no Google Tradutor com a frase

**C61** - Mudar a frase depois de traduzida tira a tradução (FRASE-17, AC 17)
Proof: run unit | ✅ FRASE-17 frase mudada tira a tradução

**C62** - Adicionar ao deck sem o deck cria "Kanji escritos" com um cartão por kanji (DECK-01, AC 1)
Proof: run unit | ✅ DECK-01 cria o deck Kanji escritos

**C63** - Adicionar de novo só acrescenta os kanji que faltam (DECK-02, AC 2)
Proof: run unit | ✅ DECK-02 acrescenta só os que faltam

**C64** - O cartão tem o kanji na frente e o verso no formato dos cartões de kanji do catálogo (DECK-03, AC 3)
Proof: run unit | ✅ DECK-03 cartão no formato do catálogo

**C65** - Ao terminar mostra "N kanji adicionados ao deck Kanji escritos." inclusive com 0 (DECK-04, AC 4)
Proof: run unit | ✅ DECK-04 aviso com o número adicionado

**C66** - Histórico vazio deixa Adicionar ao deck desativado (DECK-05, AC 5)
Proof: run unit | ✅ DECK-05 adicionar desativado sem histórico

**C67** - A aba Escrever aparece depois de Lições na barra lateral (Windows) e inferior (Android) (NAV-01, AC 1)
Proof: run unit | ✅ NAV-01 aba Escrever depois de Lições

**C68** - O atalho Escrever do Início abre a aba Escrever (NAV-02, AC 2)
Proof: run unit | ✅ NAV-02 atalho do Início abre Escrever

**C69** - Os Créditos mostram KanjiVG (CC BY-SA 3.0), KANJIDIC2 e JMdict (NAV-03, AC 3)
Proof: run unit | ✅ NAV-03 créditos com KanjiVG KANJIDIC2 e JMdict

**C70** - Os textos novos existem em português e inglês, valor a valor (NAV-04, AC 4)
Proof: run unit | ✅ NAV-04 textos novos em pt e en

**C71** - Com o quadro vazio Desfazer traço fica desativado (EDGE-01, AC 1)
Proof: run unit | ✅ EDGE-01 desfazer desativado com quadro vazio

**C72** - Um toque sem movimento conta como traço (EDGE-02, AC 2)
Proof: run unit | ✅ EDGE-02 toque conta como traço

**C73** - Mais traços que o maior caractere ainda mostra 5 candidatos (EDGE-03, AC 3)
Proof: run unit | ✅ EDGE-03 traços demais ainda mostram 5

**C74** - Tradução com erro ou 10 s sem resposta mostra "Não foi possível traduzir agora. Confira a internet." e mantém a frase (EDGE-04, AC 4)
Proof: run unit | ✅ EDGE-04 tradução falha avisa e mantém a frase

**C75** - O histórico com 3.000 kanji monta só as linhas visíveis (EDGE-05, AC 5)
Proof: run unit | ✅ EDGE-05 histórico grande monta só o visível

**C76** - Falha ao abrir o tradutor mostra "Não foi possível abrir o tradutor." (EDGE-06, AC 6)
Proof: run unit | ✅ EDGE-06 falha ao abrir o tradutor avisa

**C77** - Ctrl+Z na tela de escrever tira o último traço e recalcula os candidatos (REC-16, AC 16)
Proof: run unit | ✅ REC-16 Ctrl+Z desfaz o último traço

---

## Handoff

**Settled mid-build:** sem tradução do app (meanings_pt_app.tsv e pt_app saem); kanji sem PT no KANJIDIC2 mostra o inglês, user: "Vamo fazer o seguinte, tira essa parte da tradução offline, ela é a que ta mais pesando não é?"; kanji fora do conjunto sem ordem dos traços (INFO-07), user: "Aceitar assim (Recomendado)"; T25: cinco abas, com LOBBY-02 e LOBBY-43 esperando Escrever depois de Lições, user: "Sim, 5 abas (Recomendado)"; atalhos do Início compactados só no celular (ícone e nome numa linha) para Meus decks caber sem rolar como antes, user: "Compactar os atalhos"
**Dispatched:** lote 1 (Phase 1, T01-T05) a partir de HEAD cae728a em 2026-11-22, returned (3161ecf); lote 2 (Phase 2, T06-T11) a partir de HEAD 70355cf em 2026-11-22, returned (8cc9627); lote 3 (Phase 3, T12-T17) em 2026-11-22, returned (ad5356d); lote 4 (Phases 4+5, T18-T26) em 2026-11-22, returned (8806c6f); Verifier em 2026-11-22 sobre HEAD 2c4ebe8 (sem screens: a 007 não tem capturas), returned FAIL 5 findings (b9e5248); correções F1-F5 em 2026-11-22
**Walked:** 2026-11-22, pela usuária no Android com o APK arm64 release de 4b0a703 (com as correções F1-F5): aba Escrever (barra inferior ou atalho no Início), escrever no quadro com o dedo e tocar um candidato; user: "No apk a escrita deu certo." e "ate o momento, o que eu notei ta certo". Windows não testado com a caneta (usuária fora do PC). Caminhos: tradução = tocar candidato; Ordem dos traços e Praticar dentro da ficha; Histórico pelo ícone na barra da aba Escrever; Créditos em Configurações. Sem dados prévios necessários. Windows com a caneta em 2026-11-22, Release v0.17.0: aba Escrever, ficha, frase com Traduzir frase, ordem dos traços com Praticar, histórico e sem internet; user: "Ok, ta tudo funcionando, notei que ta meio ruim escrever com a caneta, deve ser por conta da pressão, mas depois damos o upgrade nisso."

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T01 → T02 → T03 → T04 → T05
Phase 2:  T06 → T07 → T08 → T09 → T10 → T11
Phase 3:  T12 → T13 → T14 → T15 → T16 → T17
Phase 4:  T18 → T19 → T20 → T21
Phase 5:  T22 → T23 → T24 → T25 → T26
```
