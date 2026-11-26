# 005 — Conteúdo pronto Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/005-conteudo-pronto/design.md`
**Status**: Approved
**Approved**: 2026-11-12 - user: "Aprovo + sub-agentes + GitHub (Recomendado)"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `CLAUDE.md`, `.specs/STATE.md` and `.specs/LESSONS.md`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/catalog/`, `lib/domain/lessons/`) | unit | Todos os ramos; 1:1 com os critérios; todo caso de borda listado | `test/domain/catalog/*_test.dart`, `test/domain/lessons/*_test.dart` | `flutter test -r github` |
| Dados (`lib/data/`) | integration | Migração com banco real no schema 3 | `test/data/*_test.dart` | `flutter test -r github` |
| Conteúdo (`assets/catalog/`, `assets/lessons/`) | unit | O asset real lido e conferido: contagem exata, ordem, campos, sem repetição | `test/assets/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + erro; texto exato das mensagens; 360 px e tema escuro nas telas novas | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Mesmas chaves e todo valor novo traduzido, comparado valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |
| Scripts (`tool/lesson_pack/`) | none | Ferramenta de montagem; o resultado é provado pelo teste do asset | - | build gate only |

Todo teste tem no nome o ID do requisito que prova. Provas de mensagem e de gesto citam o teste de tela que faz o gesto (L-001, L-002). Critério que escolhe "o primeiro" usa pelo menos dois registros (L-011). Tradução provada valor a valor (L-003).

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefas com teste de banco | `dart run build_runner build --delete-conflicting-outputs; flutter test -r github` |
| Build | Fim de fase e tarefas de script ou asset | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` |

---

## Execution Plan

### Phase 1: Base

```
T01 → T02 → T03 → T04
```

### Phase 2: Conteúdo

```
T05 → T06 → T07 → T08
```

### Phase 3: Telas

```
T09 → T10 → T11 → T12 → T13 → T14
```

---

## Task Breakdown

### T01: Schema versão 4

**What**: Coluna `catalogId` (texto, nula) em `Decks` e migração 3→4.
**Where**: `lib/data/database.dart`
**Depends on**: None
**Reuses**: Padrão de `_migrateTo3`; teste `test/data/migration_v3_test.dart`
**Requirement**: CAT-03, CAT-04, CAT-05

**Done when**:

- [x] `schemaVersion` 4; `_migrateTo4` faz só `addColumn(decks, decks.catalogId)` numa transação
- [x] Teste novo `test/data/migration_v4_test.dart` com banco real no schema 3 (deck, cartões, revisões, lição importada, `pack:1` concluída): tudo intacto, `catalog_id` nulo em todo deck, `user_version` 4
- [x] `migration_test.dart` e `migration_v3_test.dart` passam a esperar `user_version` 4 (migram até a versão atual; nenhuma outra asserção muda)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 1 (294)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): schema 4 com origem do catálogo (T01)`

---

### T02: Modelo do catálogo

**What**: `Catalog.parse`, `CatalogDeck` e a montagem dos cartões de kana e de kanji.
**Where**: `lib/domain/catalog/catalog.dart`
**Depends on**: T01
**Reuses**: `Romaji.fromKana`, `PackSource`
**Requirement**: KANA-03, KANA-05, KANJI-02, KANJI-03

**Done when**:

- [x] Testes em `test/domain/catalog/catalog_test.dart` com um catálogo de teste (2 kana, 2 kanji): verso de し = "shi", ん = "n", しゃ = "sha", じゃ = "ja", ツ = "tsu"; leitura nula em todos; frente do kanji = só o kanji; verso de 日 = `dia; sol\nニチ、ジツ\nひ、か\n日本 (にほん) Japão`; kanji sem kun não tem a linha de kun; `cardCount`
- [x] Recusa clara (`FormatException`) para `tipo` ou `versao_formato` diferentes
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 6 (302)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): modelo do catálogo de conteúdo (T02)`

---

### T03: CatalogService

**What**: `addedIds()` e `add(deck, name)` em uma transação, com nome livre, japonês e 20 novos.
**Where**: `lib/domain/catalog/catalog_service.dart`
**Depends on**: T02
**Reuses**: `ImportService.freeName`, `DeckService`, `RuleError`
**Requirement**: CAT-02, CAT-03, CAT-04, CAT-05, CAT-06, CAT-07, CAT-08

**Done when**:

- [x] Testes em `test/domain/catalog/catalog_service_test.dart`: `CAT-02` cartões na ordem do catálogo (pelo menos 3); `CAT-03` `addedIds` e segunda chamada recusada com `catalogAlreadyAdded`; `CAT-04` apagar pelo `DeckService.delete` libera; `CAT-05` renomear pelo `DeckService.rename` mantém; `CAT-06` "Hiragana (cópia)" e "Hiragana (cópia 2)" com decks da usuária; `CAT-07 falha no meio não cria deck nem cartão` com gatilho SQL que aborta o 3º cartão (como `anki_import_service_test.dart:522`); `CAT-08 deck do catálogo em japonês com 20 novos`
- [x] `RuleCode.catalogAlreadyAdded` com mensagem em `rule_messages.dart` (pt/en nos `.arb`)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 7 (309)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): adicionar deck do catálogo (T03)`

---

### T04: Somar pacotes de lições

**What**: `LessonPack.combine` e `PackSource.merge`.
**Where**: `lib/domain/lessons/lesson_repository.dart`
**Depends on**: T03
**Reuses**: `LessonRepository` sem mudança de chave
**Requirement**: PACK2-01, PACK2-05

**Done when**:

- [x] Testes em `test/domain/lessons/lesson_repository_test.dart`: dois pacotes de teste (2 + 2 lições) somados dão `pack:1..4` em ordem, importadas no fim (`PACK2-01`); `PACK2-05 lições concluídas de 1 a 30 continuam concluídas` (conclusões gravadas em `pack:1` e `pack:2` antes de somar continuam marcadas, `pack:3` não); fontes repetidas pelo nome aparecem uma vez, na ordem
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: contagem anterior + pelo menos 3 (312)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): somar pacotes de lições (T04)`

---

### T05: Script do catálogo

**What**: Script que gera o rascunho do catálogo: quadro de kana fixo e os 100 kanji do KANJIDIC2 com leituras, acepções em português e palavra de exemplo do JMdict.
**Where**: `tool/lesson_pack/build_catalog.py`
**Depends on**: None (roda depois da Fase 1)
**Reuses**: `download`, `read_jmdict`, `candidate`, `read_indices`, `usage` de `build_pack.py` (pasta do script inserida no `sys.path`, porque `-I` não a põe)
**Requirement**: KANA-01, KANA-02, KANA-04, KANJI-01, KANJI-03, KANJI-04

**Done when**:

- [x] Script roda com `py -3 -I`, baixa `kanjidic2.xml.gz` só se faltar, recusa `--data` e `--out` dentro do repositório (como `build_pack.py`)
- [x] Rascunho com `hiragana` (104, ordem do design), `katakana` (os mesmos convertidos), e 100 kanji `freq` 1..100 com `significado` (duas primeiras acepções pt, primeira letra minúscula), `on`, `kun` normalizados pela regra do design, e `exemplo` (`escrita`, `kana`, significados em inglês)
- [x] README de `tool/lesson_pack/` com fontes (KANJIDIC2 + licença), comando e regras
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `feat(tool): script do catálogo de kana e kanji (T05)`

---

### T06: Asset do catálogo

**What**: `catalog_ja_v1.json` gerado pelo script, com a tradução em português das palavras de exemplo escrita na montagem e as fontes.
**Where**: `assets/catalog/catalog_ja_v1.json`
**Depends on**: T05
**Reuses**: Rascunho da T05, `Catalog.parse`, `CatalogService`
**Requirement**: KANA-01, KANA-02, KANA-03, KANA-04, KANJI-01, KANJI-02, KANJI-03, KANJI-04

**Done when**:

- [x] Asset declarado no `pubspec.yaml`; `fontes` com KANJIDIC (EDRDG) e JMdict (EDRDG), nome, licença e site
- [x] Teste `test/assets/catalog_test.dart` lendo o asset real por `rootBundle`:
  - `KANA-01 Hiragana tem os 104 kana do quadro`: lista exata escrita no teste (46 + 25 + 33)
  - `KANA-02 Katakana tem os 104 equivalentes`: 104, e cada item = o hiragana da mesma posição convertido para katakana
  - `KANA-03 verso do kana é o romaji de digitação`: cartões do asset com し "shi", ち "chi", つ "tsu", ふ "fu", を "wo", ん "n", しゃ "sha", じゃ "ja", e os mesmos em katakana
  - `KANA-04 kana chegam na ordem do quadro`: Hiragana adicionado com `CatalogService` num banco em memória; `CardService.listByDeck` na ordem do asset; a fila do primeiro dia (`DailyQueueService`) tem exatamente os 20 primeiros (あ…と)
  - `KANJI-01 Kanji básicos tem os 100 mais frequentes em ordem`: 100 itens, `frequencia` 1..100 em ordem, kanji sem repetir
  - `KANJI-02 frente do kanji é só o kanji`: todo cartão com frente de um caractere kanji e leitura nula
  - `KANJI-03 verso do kanji tem significado, leituras e exemplo`: 日 com as três primeiras linhas `dia; sol`, `ニチ、ジツ`, `ひ、か` e a última no formato `<escrita com 日> (<kana>) <tradução>`; em todo cartão, on só katakana, kun só hiragana, exemplo contém o kanji
  - `KANJI-04 todo kanji tem significado e leitura`: significado não vazio e pelo menos uma leitura nos 100
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: contagem anterior + pelo menos 8 (321)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(content): catálogo com hiragana, katakana e 100 kanji (T06)`

---

### T07: Script do pacote 2

**What**: `build_pack.py` com `--skip <arquivo>`: tira as palavras (escrita e kana) de um pacote pronto antes de escolher, e grava `frases_tatoeba` em cada item.
**Where**: `tool/lesson_pack/build_pack.py`
**Depends on**: T06
**Reuses**: `select`, `attach_examples`
**Requirement**: PACK2-03, PACK2-04

**Done when**:

- [x] Com `--skip assets/lessons/pack_ja_v1.json --count 300`, o rascunho tem 300 itens novos na ordem do script, nenhum com a mesma escrita e o mesmo kana de uma palavra do pacote 1; a reserva também pula o pacote 1
- [x] Sem `--skip`, a saída é a mesma de antes
- [x] README atualizado com o comando do pacote 2
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `feat(tool): pacote 2 de lições sem repetir o pacote 1 (T07)`

---

### T08: Pacote de lições 31 a 60

**What**: `pack_ja_v2.json` com 30 lições de 10 palavras, traduções, exemplos, `frequencia` por palavra e fontes.
**Where**: `assets/lessons/pack_ja_v2.json`
**Depends on**: T07
**Reuses**: Rascunho da T07; formato do `pack_ja_v1.json`
**Requirement**: PACK2-02, PACK2-03, PACK2-04

**Done when**:

- [x] Asset declarado no `pubspec.yaml`
- [x] Teste `test/assets/lesson_pack_v2_test.dart` lendo os assets reais:
  - `PACK2-02 pacote 2 tem 30 lições de 10 palavras completas`: títulos "Lição 31 - " a "Lição 60 - " com tema, idioma `ja`, 10 palavras, `kana` só kana, tradução, exemplo e tradução do exemplo não vazios, traduções distintas dentro da lição
  - `PACK2-03 pacote 2 não repete palavra do pacote 1`: nenhum par (escrita, kana) dos 300 do v2 está no v1, e nenhum se repete no v2
  - `PACK2-04 pacote 2 segue a frequência`: `frequencia` de cada palavra (lição por lição, em ordem) nunca é maior que a da anterior, e todas são inteiros > 0
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: contagem anterior + pelo menos 3 (324)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(content): lições 31 a 60 de japonês (T08)`

---

### T09: Textos pt/en

**What**: Textos do catálogo: botão "Conteúdo pronto", nomes e frases dos três decks, "{n} cartões", "Adicionar", "Já adicionado", "Deck adicionado: {name}", "Não foi possível adicionar o deck.".
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None (roda depois da Fase 2)
**Reuses**: `test/l10n/l10n_test.dart`
**Requirement**: CRED-02, CAT-01, CAT-02, CAT-03

**Done when**:

- [x] Mesmas chaves em `app_en.arb`; nomes dos decks de Hiragana e Katakana entram em `sameInBoth` (iguais por definição)
- [x] Teste `CRED-02 textos do catálogo em português e inglês`: cada chave nova tem o texto exato em pt e um texto en diferente, fora as duas de `sameInBoth`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 1 (325)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos do conteúdo pronto (T09)`

---

### T10: Tela do catálogo

**What**: Lista dos decks do catálogo com contagem, frase, "Adicionar" e "Já adicionado".
**Where**: `lib/ui/catalog_page.dart`
**Depends on**: T09
**Reuses**: `CatalogService`, `Catalog`, padrão de loader do `LessonPackLoader`
**Requirement**: CAT-01, CAT-02, CAT-03, CAT-06, CAT-07

**Done when**:

- [x] Testes de widget em `test/ui/catalog_page_test.dart`, com o asset real:
  - `CAT-01 catálogo mostra os três decks com cartões e descrição`: "Hiragana", "Katakana", "Kanji básicos" em ordem, "104 cartões", "104 cartões", "100 cartões" e a frase de cada um
  - `CAT-02 adicionar cria o deck com os cartões em ordem e avisa`: toque em "Adicionar" no Kanji básicos; aviso "Deck adicionado: Kanji básicos"; 100 cartões no banco, o 1º e o 2º na ordem do asset
  - `CAT-03 item adicionado mostra Já adicionado sem botão`: "Já adicionado" no item, nenhum "Adicionar" tocável nele, os outros dois ainda com "Adicionar"
  - `CAT-06 nome repetido vira cópia`: com um deck "Hiragana" da usuária, o aviso é "Deck adicionado: Hiragana (cópia)"
  - falha (gatilho SQL) mostra "Não foi possível adicionar o deck." e "Adicionar" volta
- [x] A 360 px e no tema escuro sem estouro
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 6 (331)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tela de conteúdo pronto (T10)`

---

### T11: Botão "Conteúdo pronto" na lista de decks

**What**: Ícone ao lado de "Importar" que abre o catálogo; a lista de decks recarrega ao voltar.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T10
**Reuses**: `CatalogPage`, `DeckService`
**Requirement**: CAT-01, CAT-04, CAT-05

**Done when**:

- [x] Testes de widget em `test/ui/catalog_flow_test.dart`, com gestos na tela real:
  - abrir pelo ícone "Conteúdo pronto" e voltar com o deck novo na lista
  - `CAT-04 apagar o deck volta Adicionar`: adicionar Hiragana, apagar pela lista de decks (menu, confirmar), abrir o catálogo e ver "Adicionar" no Hiragana
  - `CAT-05 renomear o deck mantém Já adicionado`: adicionar Katakana, renomear para "Meu katakana" pela lista, abrir o catálogo e ver "Já adicionado" no Katakana
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 3 (334)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): acesso ao conteúdo pronto (T11)`

---

### T12: Lições 31 a 60 na tela Lições

**What**: `loadBundledLessonPack` lê os dois assets e soma com `LessonPack.combine`.
**Where**: `lib/ui/lessons_page.dart`
**Depends on**: T11
**Reuses**: `LessonPack.combine`
**Requirement**: PACK2-01, PACK2-05

**Done when**:

- [x] Teste de widget `PACK2-01 tela mostra as lições 31 a 60 depois da 30 e antes das importadas` com os assets reais e uma lição importada: títulos da 30 e da 31 em sequência, a 60 por último antes da importada
- [x] Teste de widget: com `pack:1` concluída, a lição 1 mostra "Concluída" e a 31 não
- [x] Testes da 003 sobre o pacote 1 continuam verdes sem mudança
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 2 (336)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): lições 31 a 60 (T12)`

---

### T13: Créditos com KANJIDIC

**What**: A tela de créditos lista as fontes do pacote e do catálogo, sem repetir.
**Where**: `lib/ui/credits_page.dart`
**Depends on**: T12
**Reuses**: `PackSource.merge`, `CatalogLoader`
**Requirement**: CRED-01

**Done when**:

- [x] Teste de widget `CRED-01 créditos listam KANJIDIC, JMdict e Tatoeba` com os assets reais, pelo caminho Configurações → Créditos: "KANJIDIC (EDRDG)" com "Licença: CC BY-SA 4.0" e o site, JMdict e Tatoeba como antes, JMdict uma vez só
- [x] Teste da 003 `CRED-01 tela de créditos mostra as fontes` continua verde
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: contagem anterior + pelo menos 1 (337)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): créditos do KANJIDIC (T13)`

---

### T14: Revisão de cartões do catálogo

**What**: O cartão da revisão rola quando o verso é longo; kana sem linha de leitura.
**Where**: `lib/ui/review_page.dart`
**Depends on**: T13
**Reuses**: `CatalogService`, asset real
**Requirement**: KANA-05, KANJI-03

**Done when**:

- [x] Testes de widget em `test/ui/catalog_review_test.dart`:
  - `KANA-05 revisão de kana sem linha de leitura`: deck Hiragana adicionado, revisar, "Mostrar verso": o romaji aparece e nenhuma linha de leitura (nem "Toque para ver a leitura"), com "Mostrar romaji" e "Mostrar kana" ligados e desligados
  - verso de 生 (o kanji com mais leituras) a 360×640 sem erro de layout, com as 4 linhas visíveis ao rolar e os botões de resposta alcançáveis
- [x] Testes da revisão da 002 e da 003 (`review_page_test.dart`, `review_romaji_test.dart`) continuam verdes
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] `flutter build apk --debug` passa
- [x] Test count: contagem anterior + pelo menos 2 (339)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): revisão dos cartões do catálogo (T14)`

---

## Checks

Os nomes abaixo são os nomes dos testes.

**C1** - "Conteúdo pronto" mostra Hiragana, Katakana e Kanji básicos com 104, 104 e 100 cartões e a frase de cada um (CAT-01, AC 1)
Proof: run unit | ✅ CAT-01 catálogo mostra os três decks com cartões e descrição

**C2** - "Adicionar" cria o deck com todos os cartões na ordem do catálogo e mostra "Deck adicionado: <nome>" (CAT-02, AC 2)
Proof: run unit | ✅ CAT-02 adicionar cria o deck com os cartões em ordem e avisa

**C3** - Item adicionado mostra "Já adicionado" e não deixa adicionar de novo (CAT-03, AC 3)
Proof: run unit | ✅ CAT-03 item adicionado mostra Já adicionado sem botão

**C4** - Apagar o deck do catálogo volta "Adicionar" no item (CAT-04, AC 4)
Proof: run unit | ✅ CAT-04 apagar o deck volta Adicionar

**C5** - Renomear o deck do catálogo mantém "Já adicionado" (CAT-05, AC 5)
Proof: run unit | ✅ CAT-05 renomear o deck mantém Já adicionado

**C6** - Com um deck da usuária de mesmo nome, o adicionado vira "<nome> (cópia)" (CAT-06, AC 6)
Proof: run unit | ✅ CAT-06 nome repetido vira cópia

**C7** - Falha no meio não deixa deck nem cartão (CAT-07, AC 7)
Proof: run unit | ✅ CAT-07 falha no meio não cria deck nem cartão

**C8** - Deck adicionado com idioma japonês e 20 novos por dia (CAT-08, AC 8)
Proof: run unit | ✅ CAT-08 deck do catálogo em japonês com 20 novos

**C9** - Sem internet, o catálogo abre e adiciona (CAT-09, AC 9)
Proof: walk - em modo avião no emulador Android, abrir "Conteúdo pronto", adicionar "Hiragana" e ver o deck com 104 cartões

**C10** - Hiragana tem exatamente os 104 kana: 46 básicos, 25 com ゛゜, 33 combinações (KANA-01, AC 1)
Proof: run unit | ✅ KANA-01 Hiragana tem os 104 kana do quadro

**C11** - Katakana tem os 104 equivalentes (KANA-02, AC 2)
Proof: run unit | ✅ KANA-02 Katakana tem os 104 equivalentes

**C12** - Frente kana, verso romaji de digitação: し "shi", ち "chi", つ "tsu", ふ "fu", を "wo", ん "n", しゃ "sha", じゃ "ja" (KANA-03, AC 3)
Proof: run unit | ✅ KANA-03 verso do kana é o romaji de digitação

**C13** - Cartões na ordem do quadro, depois ゛゜, depois combinações; os novos chegam nessa ordem (KANA-04, AC 4)
Proof: run unit | ✅ KANA-04 kana chegam na ordem do quadro

**C14** - Cartão de kana sem linha de leitura na revisão (KANA-05, AC 5)
Proof: run unit | ✅ KANA-05 revisão de kana sem linha de leitura

**C15** - Kanji básicos tem os 100 kanji de frequência 1 a 100 do KANJIDIC, nessa ordem (KANJI-01, AC 1)
Proof: run unit | ✅ KANJI-01 Kanji básicos tem os 100 mais frequentes em ordem

**C16** - A frente do cartão de kanji é só o kanji (KANJI-02, AC 2)
Proof: run unit | ✅ KANJI-02 frente do kanji é só o kanji

**C17** - O verso tem significado, on, kun e exemplo; 日 → "dia; sol", "ニチ、ジツ", "ひ、か" (KANJI-03, AC 3)
Proof: run unit | ✅ KANJI-03 verso do kanji tem significado, leituras e exemplo

**C18** - Todo cartão de kanji tem significado em português e pelo menos uma leitura (KANJI-04, AC 4)
Proof: run unit | ✅ KANJI-04 todo kanji tem significado e leitura

**C19** - Lições 31 a 60 aparecem depois da 30 e antes das importadas (PACK2-01, AC 1)
Proof: run unit | ✅ PACK2-01 tela mostra as lições 31 a 60 depois da 30 e antes das importadas

**C20** - Cada lição de 31 a 60 tem 10 palavras completas, com exemplo traduzido (PACK2-02, AC 2)
Proof: run unit | ✅ PACK2-02 pacote 2 tem 30 lições de 10 palavras completas

**C21** - Nenhuma palavra de 31 a 60 repete escrita e kana de 1 a 30 (PACK2-03, AC 3)
Proof: run unit | ✅ PACK2-03 pacote 2 não repete palavra do pacote 1

**C22** - As palavras de 31 a 60 seguem a frequência, da maior para a menor dentro do pacote 2 (PACK2-04, AC 4)
Proof: run unit | ✅ PACK2-04 pacote 2 segue a frequência

**C23** - Lições já concluídas de 1 a 30 continuam concluídas (PACK2-05, AC 5)
Proof: run unit | ✅ PACK2-05 lições concluídas de 1 a 30 continuam concluídas

**C24** - Créditos listam KANJIDIC (EDRDG, CC BY-SA 4.0), JMdict e Tatoeba (CRED-01, Edge 1)
Proof: run unit | ✅ CRED-01 créditos listam KANJIDIC, JMdict e Tatoeba

**C25** - Todos os textos novos existem em português e em inglês (CRED-02, Edge 2)
Proof: run unit | ✅ CRED-02 textos do catálogo em português e inglês

---

## Handoff

**Settled mid-build:** 2026-11-12 - sub-agentes por lote; push, tag e Release no fim de cada lote (Lote 1 = v0.12.0, Lote 2 = v0.13.0), user: "Aprovo + sub-agentes + GitHub (Recomendado)". Ordem dos kana: a revisão continua embaralhando os cartões do dia; KANA-04 vale para a ordem de chegada, user: "Manter embaralhado (Recomendado)".
**Dispatched:** 2026-11-12 - Lote 1 (Fases 1+2, T01-T08) - batch worker - returned 2026-11-12, HEAD e5e41a9, 324 testes, tag v0.12.0. Lote 2 (Fase 3, T09-T14) - batch worker - returned 2026-11-12, HEAD 785398d, 339 testes, tag v0.13.0. Walk (adb, emulador) - helper sub-agent - sent 2026-11-12, HEAD c2b4d1a - returned 2026-11-12. Verifier - sub-agent - returned 2026-11-12, 3 findings. Correções (F1-F3) - fix sub-agent - sent 2026-11-12, HEAD 9090e3e - returned 2026-11-12, HEAD aa5023a
**Walked:** 2026-11-12, HEAD c2b4d1a, por helper sub-agent via adb (uiautomator dump + input tap/text), emulador Android Medium_Phone_API_37.0, APK debug instalado por cima (`adb install -r`, dados da 003 mantidos), modo avião ligado (`cmd connectivity airplane-mode enable`; `settings get global airplane_mode_on` = 1; ping: "Network is unreachable") em todas as etapas, desligado no fim. Migração para o schema 4: ao abrir, a lista de decks mostra os decks antigos ("Fila", "Japones N5", "Lições de japonês", os 3 decks Tofugu) e a lição 1 continua "Concluída" (PACK2-05). Catálogo: lista de decks → ícone "Conteúdo pronto" → "Hiragana / 104 cartões / Aprenda a ler os 104 sons do hiragana.", "Katakana / 104 cartões / Aprenda a ler os 104 sons do katakana.", "Kanji básicos / 100 cartões / Os 100 kanji mais usados, com significado, leituras e exemplo.", cada um com "Adicionar" (CAT-01, CAT-09); "Adicionar" em Hiragana → aviso "Deck adicionado: Hiragana", o item passa a "Já adicionado" sem botão (CAT-02, CAT-03); Voltar → deck "Hiragana / Japonês / 20 para hoje" (a lista mostra "para hoje", não o total); dentro do deck, rolando, 104 cartões: あ/a ... と/to, な ... を/wo, ん/n, が/ga ... ぽ/po, きゃ/kya ... ぴょ/pyo, na ordem do quadro (KANA-01, KANA-04); ち/chi, つ/tsu, ふ/fu, しゃ/sha, じゃ/ja (KANA-03); menu ⋮ → "Cartões novos por dia" = 20 (CAT-08). Kana: Hiragana → Revisar → 20 cartões em ordem aleatória (せ, こ, あ, と, か, ...), exatamente あいうえお かきくけこ さしすせそ たちつてと; "Mostrar verso": あ → "a", し → "shi", só o kana e o romaji, sem linha de leitura (KANA-03, KANA-05); "Sessão encerrada, Acertos: 20, Erros: 0". Katakana: ア/a, イ/i ... シ/shi (KANA-02). Renomear/apagar: menu ⋮ → Renomear → "Hiragana Meu" → catálogo continua "Já adicionado" (CAT-05); menu ⋮ → Apagar → "Apagar o deck "Hiragana Meu" com os cartões e revisões?" → Apagar → catálogo mostra "Adicionar" de novo (CAT-04). Cópia: "Criar deck" "Hiragana" (Japonês) à mão → catálogo → Adicionar → "Deck adicionado: Hiragana (cópia)" (CAT-06); depois o deck vazio foi apagado e a cópia renomeada para "Hiragana" (fica para a usuária). Kanji: "Adicionar" em "Kanji básicos" e "Katakana" → "Deck adicionado: ..."; deck Kanji básicos começa 日 / dia; sol / ニチ、ジツ / ひ、か / 今日 (きょう) hoje, depois 一, 国, 会, 人 (KANJI-01, KANJI-03); Revisar → frente só "十" (KANJI-02) → "Mostrar verso": "dez" / "ジュウ、ジッ、ジュッ" / "とお、と、そ" / "十分 (じゅうぶん) suficiente", uma linha cada, sem rótulos on/kun (KANJI-03, KANJI-04). Lições: ícone "Lições" → rolando, Lição 1 a 60 em ordem, todas "10 palavras", "Lição 30 - Planos e imprevistos" seguida de "Lição 31 - Pessoas e quantidades" ... "Lição 60 - Cidade e preparação", depois as importadas "Viagem teste" e "Viagem teste (cópia)" (PACK2-01); Lição 31 → 10 palavras com kana, romaji, tradução e frase (良い/よい/yoi/"bom"/良くなりました。/"Melhorou." ... 誰も/だれも/daremo/"ninguém; todo mundo"/誰も落第しなかった。) (PACK2-02); exercício 10/10 → "Lição concluída, Acertos: 10, Erros: 0" → lista mostra Lição 31 "Concluída" e Lição 1 "Concluída" (PACK2-05). Créditos: Configurações → Créditos → "JMdict (EDRDG) Licença: CC BY-SA 4.0", "Tatoeba Licença: CC BY 2.0 FR", "KANJIDIC (EDRDG) Licença: CC BY-SA 4.0", JMdict uma vez só (CRED-01). Inglês: Configurações → English → "My decks", ícone "Ready-made content" → "Hiragana / 104 cards / Learn to read the 104 hiragana sounds." + "Add", "Katakana ... Already added", "Basic kanji / 100 cards / The 100 most used kanji, with meaning, readings and an example. / Already added" (CRED-02); voltou para Português.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T01 → T02 → T03 → T04
Phase 2:  T05 → T06 → T07 → T08
Phase 3:  T09 → T10 → T11 → T12 → T13 → T14
```

14 tarefas em 2 lotes: Fases 1+2 (8), Fase 3 (6).
