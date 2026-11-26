# 003 — Lições guiadas Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/003-licoes-guiadas/design.md`
**Status**: Approved
**Approved**: 2026-11-11 - user: "Tudo aprovado."
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `.specs/STATE.md` and `.specs/LESSONS.md`.

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/lessons/`) | unit | Todos os ramos; 1:1 com os critérios; todo caso de borda listado | `test/domain/lessons/*_test.dart` | `flutter test -r github` |
| Dados (`lib/data/`) | integration | Migração com banco real no schema 2 | `test/data/*_test.dart` | `flutter test -r github` |
| Conteúdo (`assets/lessons/`) | unit | O asset real lido e conferido: formato, quantidade, campos | `test/assets/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + erro + vazio | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Mesmas chaves e todos os textos traduzidos | `test/l10n/*_test.dart` | `flutter test -r github` |
| Script do pacote (`tool/`) | none | Ferramenta de montagem; o resultado é provado pelo teste do asset | - | build gate only |

Todo teste tem no nome o ID do requisito que prova. Provas de mensagem e de gesto citam o teste de tela. Lições do `.specs/LESSONS.md` valem aqui: exemplo com pelo menos dois registros quando o critério escolhe o primeiro; ordem aleatória provada com semente e ordem exata.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefas com teste de banco | `dart run build_runner build --delete-conflicting-outputs; flutter test -r github` |
| Build | Fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` |

---

## Execution Plan

### Phase 1: Base

```
T01 → T02 → T03 → T04
```

### Phase 2: Conteúdo

```
T05 → T06
```

### Phase 3: Regras

```
T07 → T08 → T09 → T10
```

### Phase 4: Telas de lição

```
T11 → T12 → T13 → T14
```

### Phase 5: Telas finais

```
T15 → T16 → T17 → T18
```

---

## Task Breakdown

### T01: Romaji a partir do kana

**What**: Converter hiragana e katakana em romaji no estilo de digitação.
**Where**: `lib/domain/lessons/romaji.dart`
**Depends on**: None
**Reuses**: Nada
**Requirement**: READ-05

**Done when**:

- [x] Teste `READ-05`: "toukyou", "kitte", "sensei", "kon'nichiha" ou a regra de "n'" do design, "kyou", "jaa", "koohii" para コーヒー, "chotto", "shashin", "tsukue"
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 202 tests pass (205)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): romaji a partir do kana (T01)`

---

### T02: Formato do arquivo de lição

**What**: Modelo da lição e leitura do JSON com os motivos de recusa.
**Where**: `lib/domain/lessons/lesson_file.dart`
**Depends on**: T01
**Reuses**: `RuleError`, `ImportReason`
**Requirement**: LFILE-02, LFILE-03

**Done when**:

- [x] Testes de leitura válida e de cada recusa do design, com o número da palavra em LFILE-03
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 206 tests pass (215)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): formato do arquivo de lição (T02)`

---

### T03: Schema versão 3

**What**: Tabelas de lições importadas, palavras e lições concluídas, com migração.
**Where**: `lib/data/database.dart`
**Depends on**: T02
**Reuses**: Migração da 002
**Requirement**: LES-02, LES-03

**Done when**:

- [x] Teste de migração com banco real no schema 2: dados da 002 intactos e tabelas novas vazias
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter test -r github`
- [x] Test count: pelo menos 207 tests pass (217)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): schema 3 com lições (T03)`

---

### T04: LessonRepository

**What**: Lista ordenada (pacote e importadas) e marca de concluída.
**Where**: `lib/domain/lessons/lesson_repository.dart`
**Depends on**: T03
**Reuses**: `LessonFile`
**Requirement**: LES-01, LES-02, LES-03

**Done when**:

- [x] Testes com um pacote de teste de 3 lições e 2 importadas: ordem, contagem de palavras, concluída
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 210 tests pass (222)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): repositório de lições (T04)`

---

### T05: Script do pacote

**What**: Script que baixa JMdict e Tatoeba, escolhe as 300 palavras e frases e gera o rascunho do pacote.
**Where**: `tool/lesson_pack/build_pack.py`
**Depends on**: None (roda depois da Fase 1)
**Reuses**: Pacote e fontes do design.md
**Requirement**: LES-01, WORD-01

**Done when**:

- [x] Script com README; downloads e saída intermediária fora do git
- [x] Rascunho com 300 itens, cada um com escrita, kana, significados em inglês e, quando houver, frase do Tatoeba com tradução em português
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `feat(tool): script do pacote de lições (T05)`

---

### T06: Pacote de 30 lições

**What**: `pack_ja_v1.json` com 30 lições de 10 palavras, traduções para o português, exemplos e fontes.
**Where**: `assets/lessons/pack_ja_v1.json`
**Depends on**: T05
**Reuses**: Rascunho da T05
**Requirement**: LES-01, LES-04, WORD-01, WORD-02, CRED-01

**Done when**:

- [x] Teste que lê o asset real: 30 lições, 10 palavras cada, campos obrigatórios cheios, `kana` só com kana, escrita sem kanji igual ao kana, nenhuma palavra repetida, fontes com nome, licença e site
- [x] Asset declarado no `pubspec.yaml`
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 211 tests pass (227)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(content): pacote com 30 lições de japonês (T06)`

---

### T07: ExerciseSession

**What**: Ordem aleatória, 4 opções sem repetição, respostas e placar.
**Where**: `lib/domain/lessons/exercise_session.dart`
**Depends on**: None (roda depois da Fase 2)
**Reuses**: Padrão da `ReviewSession`
**Requirement**: EXE-01, EXE-02, EXE-03, EXE-04, EXE-05, EXE-06

**Done when**:

- [x] Testes com `Random(seed)` e ordem exata; opções distintas e de outras palavras; lição de 3 palavras; placar
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 217 tests pass (234)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): exercício da lição (T07)`

---

### T08: LessonCompletionService

**What**: Concluir a lição: deck, cartões, revisões e marca de concluída, em uma transação.
**Where**: `lib/domain/lessons/lesson_completion_service.dart`
**Depends on**: T07
**Reuses**: `DeckService`, `CardService`, `ReviewService`
**Requirement**: SRS-11, SRS-12, SRS-13, SRS-14, SRS-15

**Done when**:

- [x] Testes `SRS-11` a `SRS-15`, com a agenda conferida pelo `Scheduler`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 222 tests pass (240)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): concluir lição cria cartões (T08)`

---

### T09: LessonImportService

**What**: Gravar a lição importada no fim da lista, com "(cópia)".
**Where**: `lib/domain/lessons/lesson_import_service.dart`
**Depends on**: T08
**Reuses**: `LessonFile`, `ImportService.freeName`
**Requirement**: LFILE-01, LFILE-04

**Done when**:

- [x] Testes de gravação e de "(cópia)", "(cópia 2)"
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 225 tests pass (244)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): importar lição (T09)`

---

### T10: LessonPrompts

**What**: Os três prompts com regras e formato.
**Where**: `lib/domain/lessons/lesson_prompts.dart`
**Depends on**: T09
**Reuses**: Formato do design.md
**Requirement**: GEN-03, GEN-06

**Done when**:

- [x] Teste: o exemplo de arquivo dentro de cada prompt é lido por `LessonFile.parse` sem erro; cada prompt pede arquivo para baixar; o de progresso pede prioridade às palavras com mais erros
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 228 tests pass (246)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: build

**Commit**: `feat(domain): prompts para gerar lição com Claude (T10)`

---

### T11: Textos pt/en

**What**: Textos das telas novas em português e inglês.
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None (roda depois da Fase 3)
**Reuses**: Testes de l10n
**Requirement**: GEN-04, GEN-05, LFILE-02

**Done when**:

- [x] Textos exatos da spec; testes de l10n verdes sem exceção nova
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 229 tests pass (249)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos das lições (T11)`

---

### T12: Configurações de leitura

**What**: "Mostrar romaji" e "Mostrar kana", guardados.
**Where**: `lib/ui/settings_page.dart` (modify)
**Depends on**: T11
**Reuses**: Padrão do `ThemeController`
**Requirement**: READ-01, READ-02, READ-04

**Done when**:

- [x] Testes de widget `READ-04` e das opções nas configurações
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 232 tests pass (252)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): opções de leitura (T12)`

---

### T13: Tela de lições

**What**: Lista de lições, acesso pela lista de decks, marca de concluída.
**Where**: `lib/ui/lessons_page.dart`
**Depends on**: T12
**Reuses**: `LessonRepository`
**Requirement**: LES-01, LES-02, LES-03

**Done when**:

- [x] Testes de widget `LES-01`, `LES-02`, `LES-03`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 235 tests pass (257)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tela de lições (T13)`

---

### T14: Apresentação das palavras

**What**: Uma palavra por vez, com leitura escondível e revelação ao tocar.
**Where**: `lib/ui/lesson_page.dart`
**Depends on**: T13
**Reuses**: `Romaji`, `ReadingSettings`
**Requirement**: WORD-01, WORD-02, WORD-03, WORD-04, READ-01, READ-02, READ-03

**Done when**:

- [x] Testes de widget `WORD-01` a `WORD-04`, `READ-01` a `READ-03`, a 360 px e no tema escuro
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] Test count: pelo menos 242 tests pass (265)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): apresentação das palavras (T14)`

---

### T15: Tela do exercício e conclusão

**What**: Exercício com 4 opções, placar e conclusão da lição.
**Where**: `lib/ui/exercise_page.dart`
**Depends on**: None (roda depois da Fase 4)
**Reuses**: `ExerciseSession`, `LessonCompletionService`
**Requirement**: EXE-01, EXE-03, EXE-04, EXE-05, SRS-11, SRS-15

**Done when**:

- [x] Testes de widget: tocar certo, tocar errado (mostra a certa), placar, cartões criados ao concluir, nada criado ao sair no meio
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 247 tests pass (273)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): exercício e conclusão da lição (T15)`

---

### T16: Romaji na revisão

**What**: A revisão mostra o romaji de leituras em kana, seguindo as opções de leitura.
**Where**: `lib/ui/review_page.dart` (modify)
**Depends on**: T15
**Reuses**: `Romaji`, `ReadingSettings`
**Requirement**: READ-06, READ-01, READ-02

**Done when**:

- [x] Testes de widget `READ-06`: leitura em kana mostra o romaji; leitura com letras não; opções desligadas escondem
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 250 tests pass (279)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): romaji na revisão (T16)`

---

### T17: Gerar lição com Claude

**What**: Botão com três opções, copia o prompt e abre o Claude.
**Where**: `lib/ui/lessons_page.dart` (modify)
**Depends on**: T16
**Reuses**: `LessonPrompts`, `url_launcher`
**Requirement**: GEN-01, GEN-02, GEN-04, GEN-05

**Done when**:

- [x] `url_launcher` com versão fixa; abridor injetado para o teste
- [x] Testes de widget `GEN-01`, `GEN-02` (conteúdo da área de transferência e link aberto), `GEN-04`, `GEN-05`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: pelo menos 254 tests pass (284)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): gerar lição com Claude (T17)`

---

### T18: Importar lição e créditos

**What**: Importar reconhece arquivo de lição; tela de créditos nas configurações.
**Where**: `lib/ui/decks_page.dart` (modify)
**Depends on**: T17
**Reuses**: `LessonImportService`, `DeckFiles`
**Requirement**: LFILE-01, LFILE-02, LFILE-03, LFILE-05, CRED-01

**Done when**:

- [x] Testes de widget de lição importada, recusa com texto exato e número da palavra, deck `.json` e `.apkg` como antes, créditos com as fontes
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug`
- [x] `flutter build apk --debug` passa
- [x] Test count: pelo menos 259 tests pass (290)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): importar lição e créditos (T18)`

---

## Checks

Os nomes abaixo são os nomes dos testes.

**C1** - "Lições" mostra as lições do pacote em ordem, com título e número de palavras (LES-01, AC 1)
Proof: run unit | ✅ LES-01 tela lista as lições em ordem

**C2** - Lições importadas vêm depois das do pacote (LES-02, AC 2)
Proof: run unit | ✅ LES-02 tela mostra importadas no fim

**C3** - Lição concluída aparece marcada (LES-03, AC 3)
Proof: run unit | ✅ LES-03 tela marca lição concluída

**C4** - As lições do pacote abrem sem rede (LES-04, AC 4)
Proof: walk - em modo avião no emulador Android, abrir "Lições" e a lição 1

**C5** - Uma palavra por vez com escrita, kana, romaji, tradução, exemplo e tradução do exemplo (WORD-01, AC 1)
Proof: run unit | ✅ WORD-01 tela mostra a palavra completa

**C6** - Sem kanji, a escrita é o kana, sem repetição (WORD-02, AC 2)
Proof: run unit | ✅ WORD-02 palavra sem kanji não repete o kana

**C7** - "Próxima" mostra a palavra seguinte (WORD-03, AC 3)
Proof: run unit | ✅ WORD-03 próxima mostra a palavra seguinte

**C8** - "Próxima" na última palavra inicia o exercício (WORD-04, AC 4)
Proof: run unit | ✅ WORD-04 última palavra abre a tela do exercício

**C9** - "Mostrar romaji" desligado esconde o romaji (READ-01, AC 1)
Proof: run unit | ✅ READ-01 esconder romaji na lição

**C10** - "Mostrar kana" desligado esconde kana e romaji (READ-02, AC 2)
Proof: run unit | ✅ READ-02 esconder kana na lição

**C11** - Tocar na palavra revela a leitura escondida (READ-03, AC 3)
Proof: run unit | ✅ READ-03 tocar revela a leitura
Proof: run unit | ✅ READ-03 exercício: tocar na palavra revela a leitura

**C12** - As escolhas de leitura continuam depois de reabrir (READ-04, AC 4)
Proof: run unit | ✅ READ-04 opções de leitura ficam guardadas

**C13** - Romaji no estilo de digitação (READ-05, AC 5)
Proof: run unit | ✅ READ-05 romaji no estilo de digitação

**C14** - Leitura em kana mostra o romaji na revisão (READ-06, AC 6)
Proof: run unit | ✅ READ-06 revisão mostra romaji da leitura

**C15** - Cada palavra uma vez, em ordem aleatória, com 4 opções (EXE-01, AC 1)
Proof: run unit | ✅ EXE-01 exercício pergunta cada palavra uma vez

**C16** - As 3 opções erradas são de outras palavras da lição, sem repetir (EXE-02, AC 2)
Proof: run unit | ✅ EXE-02 opções erradas vêm da lição

**C17** - Opção certa: marca certa; a próxima palavra só vem ao tocar em "Continuar" (EXE-03, AC 3)
Proof: run unit | ✅ EXE-03 tocar certo avança

**C18** - Opção errada: marca errada, mostra a certa; a próxima palavra só vem ao tocar em "Continuar" (EXE-04, AC 4)
Proof: run unit | ✅ EXE-04 tocar errado mostra a certa

**C19** - Fim: "Acertos: N, Erros: M" e lição concluída (EXE-05, AC 5)
Proof: run unit | ✅ EXE-05 fim mostra placar e conclui

**C20** - Lição com menos de 4 palavras mostra todas as traduções (EXE-06, AC 6)
Proof: run unit | ✅ EXE-06 lição pequena mostra todas as opções

**C21** - Concluir cria um cartão por palavra no deck "Lições de japonês" (SRS-11, AC 1)
Proof: run unit | ✅ SRS-11 concluir cria os cartões

**C22** - Acerto vira "Bom" e erro vira "Errei" na agenda (SRS-12, AC 2)
Proof: run unit | ✅ SRS-12 respostas do exercício viram revisões

**C23** - O deck é criado com idioma Japonês quando não existe (SRS-13, AC 3)
Proof: run unit | ✅ SRS-13 cria o deck de lições

**C24** - Palavra repetida usa o cartão existente (SRS-14, AC 4)
Proof: run unit | ✅ SRS-14 palavra repetida usa o cartão existente

**C25** - Sair no meio não cria cartões nem conclui (SRS-15, AC 5)
Proof: run unit | ✅ SRS-15 sair no meio não cria nada

**C26** - "Gerar lição com Claude" oferece as três opções (GEN-01, AC 1)
Proof: run unit | ✅ GEN-01 tela oferece as três opções

**C27** - Escolher uma opção copia o prompt e abre o Claude (GEN-02, AC 2)
Proof: run unit | ✅ GEN-02 copia o prompt e abre o Claude

**C28** - Cada prompt tem as regras e o formato e pede arquivo para baixar (GEN-03, AC 3)
Proof: run unit | ✅ GEN-03 prompts têm regras e formato

**C29** - Mostra "Prompt copiado. Cole no Claude e anexe o seu material." (GEN-04, AC 4)
Proof: run unit | ✅ GEN-04 tela avisa prompt copiado

**C30** - Sem abrir o Claude, mostra o aviso e o prompt continua copiado (GEN-05, AC 5)
Proof: run unit | ✅ GEN-05 tela avisa que o Claude não abriu

**C31** - O prompt de progresso pede prioridade às palavras com mais erros (GEN-06, AC 6)
Proof: run unit | ✅ GEN-06 prompt de progresso prioriza erros

**C32** - Arquivo de lição válido entra no fim da lista (LFILE-01, AC 1)
Proof: run unit | ✅ LFILE-01 tela importa lição

**C33** - Arquivo fora do formato mostra "Arquivo inválido: <motivo>" sem mudar dados (LFILE-02, AC 2)
Proof: run unit | ✅ LFILE-02 tela recusa lição inválida

**C34** - Palavra sem campo obrigatório recusa com o número dela (LFILE-03, AC 3)
Proof: run unit | ✅ LFILE-03 tela diz a palavra inválida

**C35** - Título repetido usa "(cópia)" (LFILE-04, AC 4)
Proof: run unit | ✅ LFILE-04 título repetido vira cópia

**C36** - Deck `.json` e `.apkg` importam como antes (LFILE-05, AC 5)
Proof: run unit | ✅ LFILE-05 decks importam como antes

**C37** - "Créditos" mostra nome, licença e site de cada fonte (CRED-01, AC 1)
Proof: run unit | ✅ CRED-01 tela de créditos mostra as fontes

**C38** - Rolada até o fim, a última lição fica inteira acima do botão "Gerar lição com Claude", com a barra de navegação do sistema (LES-05, AC 5)
Proof: run unit | ✅ LES-05 botão não cobre a última lição

---

## Handoff

**Settled mid-build:** 2026-11-11 - sub-agentes por lote; push, tag e Release no fim de cada lote (Lote 1 = v0.9.0, Lote 2 = v0.10.0, Lote 3 = v0.11.0); ao final, abrir o app para a usuária ver tudo, user: "Tudo aprovado. Pode fazer os subagentes, upe do github e ao final de tudo abra o programa que eu quero ver tudo que foi feito".
**Settled mid-build:** 2026-11-11 - decisões após o Verifier: F1 romaji de ん antes de な行 com apóstrofo, user: "kon'nichiha (Recomendado)"; F4 o exercício avança com o botão "Continuar", user: "Botão Continuar (Recomendado)"; escolhas do Lote 3 (exercício mostra escrita/kana/romaji conforme as opções de leitura; conclusão gravada na última resposta e placar no toque seguinte; na revisão, leitura que não é só kana aparece sempre), user: "Aprovo os três"; detalhes do walk: corrigir só o botão que cobre a última lição, user: "Botão cobre a última lição" (kana repetido na revisão e を como "wo" ficam como estão).
**Dispatched:** 2026-11-11 - Lote 1 (Fases 1+2, T01-T06) - batch worker - returned 2026-11-11, HEAD 5968d65, 227 testes, tag v0.9.0. Lote 2 (Fases 3+4, T07-T14) - batch worker - returned 2026-11-11, HEAD 982f782, 265 testes, tag v0.10.0. Lote 3 (Fase 5, T15-T18) - batch worker - returned 2026-11-11, HEAD 4f174b3, 290 testes, tag v0.11.0. Walk (adb, emulador) - helper sub-agent - sent 2026-11-11, HEAD 16f58cc - returned 2026-11-11. Verifier - sub-agent - returned 2026-11-11, 4 findings. Correções (F1-F4 + botão) - fix sub-agent - returned 2026-11-11, HEAD 5aab4d7
**Walked:** 2026-11-11, HEAD 16f58cc, por helper sub-agent via adb (uiautomator dump + input tap), emulador Android Medium_Phone_API_37.0, APK debug instalado por cima (`adb install -r`, dados mantidos), modo avião ligado (`cmd connectivity airplane-mode enable`; `settings get global airplane_mode_on` = 1; ping: "Network is unreachable") nas etapas 1-4. Lista de decks → ícone "Lições": "Lição 1 - Cumprimentos" a "Lição 30 - Planos e imprevistos", em ordem, cada uma com "10 palavras" (LES-01, LES-04). Lição 1 → "Palavra 1 de 10": こんにちは / konnichiha / "olá; boa tarde" / こんにちは、トム。 / "Olá, Tom.", sem kana repetido (WORD-01, WORD-02); "Próxima" passa as 10 (気をつける / きをつける / kiwotsukeru) (WORD-03). Lição 9 - Dias e horas, palavra 2: 今日 / きょう / kyou / "hoje" / 今日は日曜日だ。 / "Hoje é domingo.". Configurações → Leitura → desligar "Mostrar romaji" → `am force-stop` + `am start` → continua desligado (READ-04); lição 9: "今日 / きょう / Toque para ver a leitura"; tocar na palavra → "kyou" (READ-01, READ-03). Lição 1 → "Próxima" na palavra 10 → "Exercício", "Palavra 1 de 10", 4 opções (WORD-04, EXE-01); どうぞ → "tomar cuidado": escolhida marcada em vermelho com X e a certa "por favor; fique à vontade" em verde, botão "Continuar" (EXE-04); as outras 9 certas → "Lição concluída", "Acertos: 9, Erros: 1", "Voltar às lições" → "Lição 1 - Cumprimentos / 10 palavras / Concluída" (EXE-05, LES-03). Lição 9 aberta até o exercício e "Voltar": continua sem "Concluída" (SRS-15). Lista de decks: "Lições de japonês / Japonês / 0 para hoje" com os 10 cartões (どうぞ · por favor; fique à vontade, ...) (SRS-11, SRS-13). "Revisar" → "Revisar tudo mesmo assim" → ただいま → "Mostrar verso": com romaji desligado "ただいま / Toque para ver a leitura", tocar → "tadaima"; com romaji ligado de novo: どうぞ → "douzo" direto (READ-06, READ-01 na revisão). Sem responder na revisão. Modo avião desligado (`airplane_mode_on` = 0, ping ok). Lições → "Gerar lição com Claude": "A partir de um PDF", "Sobre um tema", "A partir do meu progresso" (GEN-01) → "Sobre um tema": o Chrome abre (topResumedActivity com.android.chrome, primeira execução) e depois claude.ai/login?...returnTo=/new (GEN-02); área de transferência colada na barra do Chrome: "Crie uma lição de japonês para o meu app de estudo sobre um tema que vou dize..." ... `"kana": "ありがとう", "traducao": "obrigado" } ] }` ... "Entregue o resultado como um arquivo .json para eu baixar e importar no app, com esse formato e nada além dele. Tema:" (GEN-02, GEN-03). O aviso "Prompt copiado..." (GEN-04) não foi visto: o app vai ao fundo antes, e ao voltar não havia aviso. `adb push` de licao_viagem.json (tipo licao, "Viagem teste", 10 palavras) e licao_quebrada.json (palavra 3 com traducao "") para /sdcard/Download. "Importar" → licao_viagem.json: "Lição importada: Viagem teste"; de novo o mesmo arquivo: "Lição importada: Viagem teste (cópia)" (LFILE-04); Lições: "Viagem teste" e "Viagem teste (cópia)" depois da lição 30, abre com 駅 / えき / eki / "estação" (LFILE-01, LES-02). licao_quebrada.json: "Arquivo inválido: palavra 3 sem escrita, kana ou tradução", nada novo na lista (LFILE-02, LFILE-03). Configurações → "Créditos": "JMdict (EDRDG) / Licença: CC BY-SA 4.0 / https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project" e "Tatoeba / Licença: CC BY 2.0 FR / https://tatoeba.org" (CRED-01). Romaji religado; app deixado instalado com esses dados.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1:  T01 → T02 → T03 → T04
Phase 2:  T05 → T06
Phase 3:  T07 → T08 → T09 → T10
Phase 4:  T11 → T12 → T13 → T14
Phase 5:  T15 → T16 → T17 → T18
```

18 tarefas em 3 lotes: Fases 1+2 (6), Fases 3+4 (8), Fase 5 (4).
