# 006 — Importar do Anki Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/006-importar-anki/design.md`
**Status**: Approved
**Approved**: 2026-11-10 - user: "As tarefas eu aprovo"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `.specs/STATE.md`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/anki/`) | unit | Todos os ramos; 1:1 com os critérios da spec; todo caso de borda listado | `test/domain/anki/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto da spec: caminho feliz + mensagem de erro + cancelar | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | As duas línguas têm as mesmas chaves e todos os textos traduzidos | `test/l10n/*_test.dart` | `flutter test -r github` |

Todo teste tem no nome o ID do requisito que prova. Provas de mensagem e de gesto citam o teste de tela.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Build | Fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` |

---

## Execution Plan

### Phase 1: Ler o arquivo

```
T01 → T02 → T03 → T04
```

### Phase 2: Gravar

```
T05 → T06 → T07 → T08
```

### Phase 3: Telas

```
T09 → T10 → T11 → T12
```

---

## Task Breakdown

### T01: AnkiText.clean

**What**: Limpar um campo: HTML vira texto, entidades são decodificadas, som e imagem saem.
**Where**: `lib/domain/anki/anki_text.dart`
**Depends on**: None
**Reuses**: Nada
**Requirement**: CONT-01, CONT-02, CONT-03, CONT-04

**Done when**:

- [x] Testes `CONT-01` (`<u>A</u>` vira "A"; `<br>` e `<div>` viram quebra de linha), `CONT-02` (`&nbsp;`, `&amp;`, `&lt;`, numéricas), `CONT-03` (`[sound:x.mp3]`, `<img src="y.png">`), `CONT-04` ("あ", "漢字" intactos)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 122 tests pass (piso: 122)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): limpeza de campos do Anki (T01)`

---

### T02: ApkgReader no formato atual

**What**: Pacotes `archive` e `sqlite3` com versões fixas, fixture de `.apkg` e leitura de `collection.anki21b`.
**Where**: `lib/domain/anki/apkg_reader.dart`
**Depends on**: T01
**Reuses**: Formatos do design.md
**Requirement**: ANKI-02, ANKI-05

**Done when**:

- [x] `archive` 4.6.0 e `sqlite3` 3.5.2 no `pubspec.yaml`, com versões fixas
- [x] `test/support/apkg_fixture.dart` gera um `.apkg` sintético com zstd sem tamanho no cabeçalho, `collection.anki2` de aviso e collation `unicase`
- [x] Teste `ANKI-02` lê tipos de nota, campos, notas e caminho do deck, ignorando o aviso e as linhas órfãs de `fields`
- [x] Testes `ANKI-05`: bytes que não são zip, zip sem banco, banco corrompido, zstd inválido
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 131 tests pass (piso: 124)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): leitura do formato atual do Anki (T02)`

---

### T03: ApkgReader nos formatos antigos

**What**: Ler `collection.anki21` e `collection.anki2`, com tipos de nota e decks em JSON.
**Where**: `lib/domain/anki/apkg_reader.dart` (modify)
**Depends on**: T02
**Reuses**: Fixture da T02
**Requirement**: ANKI-03, ANKI-04

**Done when**:

- [x] Testes `ANKI-03` e `ANKI-04` leem os mesmos dados do `ANKI-02`, com `::` nos subdecks
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 135 tests pass (piso: 126)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): leitura dos formatos antigos do Anki (T03)`

---

### T04: Cloze, cartões e revisões na leitura

**What**: Marcar tipos cloze e ler as revisões e o deck do primeiro cartão de cada nota.
**Where**: `lib/domain/anki/apkg_reader.dart` (modify)
**Depends on**: T03
**Reuses**: Fixture da T02
**Requirement**: CONT-06, CONT-07, HIS-04

**Done when**:

- [x] Testes de leitura: tipo cloze por `08 01`, por `type` 1 no JSON e por `{{c1::` no texto; nota com 2 cartões usa o de menor `ord`, com as revisões dele
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: 140 tests pass (piso: 129)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): cloze e revisões na leitura do Anki (T04)`

---

### T05: AnkiImportService.preview

**What**: Campos com exemplo e sugestão por tipo de nota.
**Where**: `lib/domain/anki/anki_import_service.dart`
**Depends on**: None (roda depois da Fase 1)
**Reuses**: `AnkiCollection`, `AnkiText`
**Requirement**: MAP-01, MAP-02, ANKI-06

**Done when**:

- [x] Testes: exemplo limpo da primeira nota; sugestão 1º, 2º e 3º; tipo com 2 campos sem Leitura sugerida; arquivo sem nota importável recusado
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 144 tests pass (piso: 132)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): prévia da importação do Anki (T05)`

---

### T06: Gravar decks e cartões

**What**: `importWith` cria os decks e os cartões com os campos escolhidos.
**Where**: `lib/domain/anki/anki_import_service.dart` (modify)
**Depends on**: T05
**Reuses**: Regra de "(cópia)" do `ImportService`
**Requirement**: MAP-03, MAP-04, CONT-05, CONT-06, CONT-07, SUB-01, SUB-02, SUB-03, SUB-04, SUB-05

**Done when**:

- [x] Testes `MAP-03`, `MAP-04`, `CONT-05`, `CONT-06`, `CONT-07`, `SUB-01`, `SUB-02`, `SUB-03`, `SUB-04` (cópia), `SUB-05` (ordem por `notes.id`)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 155 tests pass (piso: 142)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): gravar decks e cartões do Anki (T06)`

---

### T07: Gravar o histórico

**What**: Converter as revisões do Anki e deixar a agenda sair delas.
**Where**: `lib/domain/anki/anki_import_service.dart` (modify)
**Depends on**: T06
**Reuses**: `Scheduler`, `DailyQueueService`
**Requirement**: HIS-01, HIS-02, HIS-03, HIS-05, HIS-06

**Done when**:

- [x] Testes `HIS-01` (1 a 4 e data), `HIS-02`, `HIS-03`, `HIS-05` (próxima data igual à do `Scheduler`), `HIS-06`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 161 tests pass (piso: 147)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): histórico do Anki (T07)`

---

### T08: Validação, transação e resultado

**What**: Recusar sem campos ou idioma, desfazer em erro e devolver as contagens.
**Where**: `lib/domain/anki/anki_import_service.dart` (modify)
**Depends on**: T07
**Reuses**: `RuleError`
**Requirement**: MAP-05, MAP-06, IMP-01, IMP-03

**Done when**:

- [x] Testes de serviço: sem Frente, sem Verso, sem idioma; erro no meio da gravação deixa as contagens iguais; resultado com cartões, decks e ignorados
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: 166 tests pass (piso: 151)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): validação e transação da importação do Anki (T08)`

---

### T09: Textos pt/en

**What**: Textos da tela de importação e motivos de recusa em português e inglês.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None (roda depois da Fase 2)
**Reuses**: Testes de l10n
**Requirement**: MAP-05, ANKI-06, IMP-03

**Done when**:

- [x] `app_pt.arb` e `app_en.arb` têm os textos da spec, com `ruleMessage` traduzindo os motivos novos
- [x] Testes de l10n continuam verdes, sem exceção nova
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 170 tests pass (piso: 152)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos da importação do Anki (T09)`

---

### T10: Escolher `.apkg` em Importar

**What**: O seletor aceita `.apkg`; `.apkg` abre a tela nova e `.json` segue como antes.
**Where**: `lib/ui/decks_page.dart` (modify)
**Depends on**: T09
**Reuses**: `DeckFiles`
**Requirement**: ANKI-01, ANKI-05, ANKI-07

**Done when**:

- [x] Testes de widget `ANKI-01`, `ANKI-05` (texto exato), `ANKI-07`, com o seletor simulado
- [x] Testes da 001 mudam só o simulador, com os mesmos nomes e asserções
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 179 tests pass (piso: 155)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): abrir .apkg em Importar (T10)`

---

### T11: Tela de campos e idioma

**What**: Escolher Frente, Verso, Leitura e idioma, confirmar ou cancelar.
**Where**: `lib/ui/anki_import_page.dart`
**Depends on**: T10
**Reuses**: `AnkiImportService`
**Requirement**: MAP-01, MAP-02, MAP-03, MAP-04, MAP-05, MAP-06, MAP-07

**Done when**:

- [x] Testes de widget `MAP-01` a `MAP-07`, com gestos e textos exatos
- [x] A tela funciona a 360 px de largura e no tema escuro
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 189 tests pass (piso: 162)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tela de campos da importação do Anki (T11)`

---

### T12: Progresso e resultado

**What**: Indicador durante a importação, bloqueio de segunda importação e mensagem final.
**Where**: `lib/ui/anki_import_page.dart` (modify)
**Depends on**: T11
**Reuses**: `Isolate.run`
**Requirement**: IMP-02, IMP-03

**Done when**:

- [x] Testes de widget `IMP-02` e `IMP-03` (texto exato e decks novos na lista)
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] `flutter build apk --debug` passa
- [x] Test count: 194 tests pass (piso: 164)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): progresso e resultado da importação do Anki (T12)`

---

## Checks

Os nomes abaixo são os nomes dos testes.

**C1** - Escolher `.apkg` abre a tela de importação (ANKI-01, AC 1)
Proof: run unit | ✅ ANKI-01 escolher apkg abre a tela

**C2** - O formato atual é lido (ANKI-02, AC 2)
Proof: run unit | ✅ ANKI-02 lê collection.anki21b

**C3** - `collection.anki21` é lido (ANKI-03, AC 3)
Proof: run unit | ✅ ANKI-03 lê collection.anki21

**C4** - `collection.anki2` é lido (ANKI-04, AC 4)
Proof: run unit | ✅ ANKI-04 lê collection.anki2

**C5** - Arquivo inválido mostra "Arquivo inválido: <motivo>" sem mudar dados (ANKI-05, AC 5)
Proof: run unit | ✅ ANKI-05 tela recusa arquivo inválido

**C6** - Sem cartão importável mostra "Arquivo inválido: nenhum cartão para importar" (ANKI-06, AC 6)
Proof: run unit | ✅ ANKI-06 tela recusa arquivo sem cartões

**C7** - `.json` importa como antes (ANKI-07, AC 7)
Proof: run unit | ✅ ANKI-07 json importa como antes

**C8** - A tela mostra cada campo e o texto da primeira nota (MAP-01, AC 1)
Proof: run unit | ✅ MAP-01 tela mostra campos e exemplo

**C9** - A sugestão é 1º Frente, 2º Verso e 3º Leitura (MAP-02, AC 2)
Proof: run unit | ✅ MAP-02 tela sugere os campos

**C10** - Confirmar preenche os cartões com os campos escolhidos (MAP-03, AC 3)
Proof: run unit | ✅ MAP-03 confirmar usa os campos escolhidos

**C11** - "Nenhum" em Leitura importa sem leitura (MAP-04, AC 4)
Proof: run unit | ✅ MAP-04 nenhum importa sem leitura

**C12** - Sem Frente ou Verso mostra "Escolha os campos de Frente e Verso." (MAP-05, AC 5)
Proof: run unit | ✅ MAP-05 tela exige Frente e Verso

**C13** - Sem idioma mostra "Escolha o idioma do deck." (MAP-06, AC 6)
Proof: run unit | ✅ MAP-06 tela exige idioma

**C14** - Cancelar não altera dados (MAP-07, AC 7)
Proof: run unit | ✅ MAP-07 cancelar não altera dados

**C15** - HTML vira texto, com `<br>` e `<div>` em quebra de linha (CONT-01, AC 1)
Proof: run unit | ✅ CONT-01 HTML vira texto

**C16** - Entidades HTML viram caracteres (CONT-02, AC 2)
Proof: run unit | ✅ CONT-02 entidades viram caracteres

**C17** - `[sound:...]` e `<img>` são removidos (CONT-03, AC 3)
Proof: run unit | ✅ CONT-03 remove som e imagem

**C18** - Unicode é preservado (CONT-04, AC 4)
Proof: run unit | ✅ CONT-04 preserva Unicode

**C19** - Frente ou Verso vazios depois da limpeza: nota ignorada e contada (CONT-05, AC 5)
Proof: run unit | ✅ CONT-05 ignora nota vazia

**C20** - Cloze é ignorado e contado (CONT-06, AC 6)
Proof: run unit | ✅ CONT-06 ignora cloze

**C21** - Nota com vários cartões cria um só (CONT-07, AC 7)
Proof: run unit | ✅ CONT-07 um cartão por nota

**C22** - Um deck por deck do Anki com cartões (SUB-01, AC 1)
Proof: run unit | ✅ SUB-01 um deck por subdeck

**C23** - O nome usa o caminho completo com " - " (SUB-02, AC 2)
Proof: run unit | ✅ SUB-02 nome com caminho completo

**C24** - Deck sem cartões não é criado (SUB-03, AC 3)
Proof: run unit | ✅ SUB-03 deck vazio não é criado

**C25** - Nome repetido usa "(cópia)" (SUB-04, AC 4)
Proof: run unit | ✅ SUB-04 nome repetido vira cópia

**C26** - A ordem de criação das notas é mantida (SUB-05, AC 5)
Proof: run unit | ✅ SUB-05 mantém a ordem das notas

**C27** - Respostas 1 a 4 viram Errei, Difícil, Bom e Fácil, com a data (HIS-01, AC 1)
Proof: run unit | ✅ HIS-01 converte respostas e data

**C28** - Revisão em deck filtrado é treino (HIS-02, AC 2)
Proof: run unit | ✅ HIS-02 deck filtrado vira treino

**C29** - Resposta 0 não é gravada (HIS-03, AC 3)
Proof: run unit | ✅ HIS-03 ignora resposta 0

**C30** - Só as revisões do primeiro cartão entram (HIS-04, AC 4)
Proof: run unit | ✅ HIS-04 revisões do primeiro cartão

**C31** - A agenda sai das revisões importadas (HIS-05, AC 5)
Proof: run unit | ✅ HIS-05 agenda sai das revisões importadas

**C32** - Cartão sem revisão que conte é novo (HIS-06, AC 6)
Proof: run unit | ✅ HIS-06 sem revisão é novo

**C33** - Erro na gravação desfaz tudo (IMP-01, AC 1)
Proof: run unit | ✅ IMP-01 erro desfaz a importação

**C34** - Durante a importação há indicador e uma segunda importação é impedida (IMP-02, AC 2)
Proof: run unit | ✅ IMP-02 mostra progresso e bloqueia

**C35** - No fim mostra "Importados: N cartões em M decks. Ignorados: K." e os decks novos (IMP-03, AC 3)
Proof: run unit | ✅ IMP-03 tela mostra resultado

**C36** - A importação funciona sem rede (IMP-04, AC 4)
Proof: walk - em modo avião no emulador Android, importar `All Decks.apkg` e ver "Importados: 101 cartões em 3 decks. Ignorados: 0."

**C37** - Cartão em deck filtrado entra no deck de origem (SUB-06, AC 6)
Proof: run unit | ✅ SUB-06 cartão em deck filtrado entra no deck de origem

**C38** - A mensagem final usa "1 cartão" e "1 deck" no singular (IMP-03, AC 3; pedido em 2026-11-11)
Proof: run unit | ✅ IMP-03 resultado usa singular para um cartão e um deck

---

## Handoff

**Settled mid-build:** 2026-11-10 - sub-agentes por lote, user: "2- Sim, subagentes."; push, tag e Release no fim de cada lote, user: "Pode upar pro github". Lote 1 (Fases 1+2, T01-T08) = v0.7.0, Lote 2 (Fase 3, T09-T12) = v0.8.0.
**Dispatched:** 2026-11-10 - Lote 1 (Fases 1+2, T01-T08) - batch worker - returned 2026-11-10, HEAD 660c1a6, 166 testes, tag v0.7.0. 2026-11-10 - Lote 2 (Fase 3, T09-T12) - batch worker - returned 2026-11-10, HEAD fd76e25, 194 testes. 2026-11-10 - Verifier - base HEAD fa56493 - returned 2026-11-10: fail, 5 achados; fechados em 39aa60c (2026-11-11); tag v0.8.0
**Walked:** 2026-11-10, HEAD fd76e25, pelo orquestrador via adb, emulador Android com modo avião ligado (`airplane_mode_on` = 1, ping sem rede), com o arquivo real da usuária `All Decks.apkg`. Meus decks → "Importar" → seletor lista o `.apkg` → escolher: tela "Importar do Anki" com "Kana: あ", "Romaji: a", "Mnemonic Text: Find the capital \nA in あ." sem HTML, Mnemonic Image e Audio vazios (ANKI-01, ANKI-02, MAP-01, CONT-01, CONT-03); sugestão Frente Kana, Verso Romaji, Leitura Mnemonic Text (MAP-02). "Importar cartões" sem idioma: "Escolha o idioma do deck." (MAP-06). Japonês + "Importar cartões": "Importados: 101 cartões em 3 decks. Ignorados: 0." (IMP-03, IMP-04). Lista: "Tofugu Hiragana Anki Deck - 1: Hiragana" 46 para hoje, "- 2: Dakuten Hiragana" 25, "- 3: Combination Hiragana" 25 (5 vencidos + 20 novos do limite), sem "Default" e sem o deck pai (SUB-01, SUB-02, SUB-03, HIS-05, HIS-06). Banco do app copiado e conferido: cartões 46/25/30; 237 revisões, 12 de treino; again 11, hard 4, good 222, igual ao revlog do arquivo (HIS-01, HIS-02); primeiros cartões あ/a, い/i, う/u, sem HTML.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T01 → T02 → T03 → T04
Phase 2:  T05 → T06 → T07 → T08
Phase 3:  T09 → T10 → T11 → T12
```

12 tarefas em 2 lotes: Fases 1+2 (8), Fase 3 (4).
