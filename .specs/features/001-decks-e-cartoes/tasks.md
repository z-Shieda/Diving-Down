# 001 — Decks e cartões Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/001-decks-e-cartoes/design.md`
**Status**: Approved
**Approved**: 2026-11-09 - user: "Aprovado"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from project guidelines and spec. Guidelines found: none in the repo (projeto novo) - strong defaults applied, plus the princípios em `.specs/STATE.md` e na spec (falhar rápido, teste por critério).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/`) | unit | Todos os ramos; 1:1 com os critérios da spec; todo caso de borda listado | `test/domain/*_test.dart` | `flutter test -r github` |
| Dados (`lib/data/`) | integration | Abrir, gravar, fechar e reabrir; banco em memória e em arquivo temporário | `test/data/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto da spec: caminho feliz + mensagem de erro + estado vazio | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | As duas línguas têm as mesmas chaves | `test/l10n/*_test.dart` | `flutter test -r github` |
| Configuração do projeto | none | build gate only | - | build gate only |

Todo teste tem no nome o ID do requisito que prova (ex.: `DECK-02 recusa nome vazio`).

## Gate Check Commands

> Generated from the design - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefas com teste de banco | `flutter test -r github` |
| Build | Fim de fase e tarefas só de configuração | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` |

---

## Execution Plan

### Phase 1: Base

```
T01 → T02 → T03
```

### Phase 2: Regras

```
T04 → T05 → T06 → T07 → T08 → T09
```

### Phase 3: Exportar e importar

```
T10 → T11
```

### Phase 4: Telas

```
T12 → T13 → T14 → T15 → T16 → T17 → T18
```

---

## Task Breakdown

### T01: Criar o projeto Flutter

**What**: Projeto `diving_down` criado com Android e Windows, repositório git iniciado, app padrão abrindo nos dois sistemas.
**Where**: `pubspec.yaml`
**Depends on**: None
**Reuses**: `flutter create --platforms=android,windows`
**Requirement**: DATA-01

**Done when**:

- [x] `flutter create --platforms=android,windows --org dev.shieda diving_down` rodado na raiz da pasta (como `--project-name diving_down .`, para o `pubspec.yaml` ficar na raiz)
- [x] `git init` feito, `.specs/` versionado, primeiro commit
- [x] `flutter run -d windows` abre o app (janela "diving_down")
- [x] `flutter run` abre o app no Android (emulador Medium_Phone_API_37.0; NDK 28.2.13676358 instalado)
- [x] Gate check passes: `flutter analyze; flutter build windows --debug`

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `chore: cria projeto Flutter (T01)`

---

### T02: Pacotes e teste de fumaça do banco

**What**: Pacotes do design adicionados com versões fixas e um teste que abre um banco drift em memória e passa no Windows.
**Where**: `test/data/smoke_test.dart`
**Depends on**: T01
**Reuses**: Exemplo de banco em memória da doc do drift
**Requirement**: DATA-02

**Done when**:

- [x] `drift`, `drift_flutter`, `file_picker`, `flutter_localizations`, `intl`, `drift_dev`, `build_runner` no `pubspec.yaml`, com versões fixas (drift 2.35.4, drift_flutter 0.3.1, file_picker 13.3.2, intl 0.20.3, drift_dev 2.35.3, build_runner 2.17.1)
- [x] `flutter test -r github` imprime `✅` para o teste de fumaça (relatório `github` confirmado: imprime `✅ <nome do teste>`)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 1 test passes (o `test/widget_test.dart` padrão do `flutter create` foi removido)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `chore: adiciona drift, file_picker e l10n (T02)`

---

### T03: AppDatabase com Decks, Cards e Reviews

**What**: Banco drift com as três tabelas do design, versão de schema 1.
**Where**: `lib/data/database.dart`
**Depends on**: T02
**Reuses**: Tabelas do design.md
**Requirement**: DATA-02

**Done when**:

- [x] Tabelas `Decks`, `Cards`, `Reviews` iguais às do design (seção Data Model, escrita nesta tarefa)
- [x] Teste `DATA-02 dados continuam após fechar e reabrir` grava em arquivo temporário, fecha, reabre e lê o mesmo deck, cartão e revisão
- [x] O teste de fumaça da T02 é substituído por este
- [x] Gate check passes: `flutter test -r github` (e o gate de fim de fase: build_runner, analyze, test, build windows)
- [x] Test count: 1 test passes

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): banco com decks, cartões e revisões (T03)`

---

### T04: DeckService.create e RuleError

**What**: Criação de deck com as regras de nome e idioma, lançando `RuleError` com código.
**Where**: `lib/domain/deck_service.dart`
**Depends on**: None (roda depois da Fase 1)
**Reuses**: `AppDatabase`
**Requirement**: DECK-01, DECK-02, DECK-03, DECK-04

**Done when**:

- [x] Testes `DECK-01`, `DECK-02` (vazio e só espaços), `DECK-03`, `DECK-04` (inclusive "japonês " = "Japonês")
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 6 tests pass (DATA-02 + 5 de deck; `RuleError` em `lib/domain/rule_error.dart`)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): criar deck com validação (T04)`

---

### T05: CardService.add

**What**: Adicionar cartão com frente, verso e leitura opcional, gravando o texto como digitado.
**Where**: `lib/domain/card_service.dart`
**Depends on**: T04
**Reuses**: `RuleError`, `AppDatabase`
**Requirement**: CARD-01, CARD-02, CARD-03, CARD-04

**Done when**:

- [x] Testes `CARD-01`, `CARD-02` (frente vazia, verso vazio, só espaços), `CARD-03`, `CARD-04` ("ありがとう", "漢字", "coração" voltam idênticos)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 10 tests pass (os casos de CARD-02 ficam num teste só; leitura `""` é gravada como `null`)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): adicionar cartão (T05)`

---

### T06: ReviewSession

**What**: Fila da sessão: embaralha, acerto sai, erro vai para o fim, termina com o placar.
**Where**: `lib/domain/review_session.dart`
**Depends on**: T05
**Reuses**: `RuleError`
**Requirement**: REV-01, REV-02, REV-03, REV-04, REV-06

**Done when**:

- [x] Testes `REV-01` (lista vazia lança `deckEmpty`), `REV-02` (com `Random(seed)` fixo a ordem é a esperada e contém todos), `REV-03`, `REV-04`, `REV-06` (3 cartões, 1 erro → acertos 3, erros 1)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 15 tests pass

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): fila de revisão (T06)`

---

### T07: ReviewService.record

**What**: Gravar cada resposta com cartão, resultado e data e hora no momento em que é dada.
**Where**: `lib/domain/review_service.dart`
**Depends on**: T06
**Reuses**: `AppDatabase`
**Requirement**: REV-05, REV-07

**Done when**:

- [x] Testes `REV-05` (grava cardId, resultado e data) e `REV-07` (2 respostas, sessão abandonada → 2 revisões gravadas)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 17 tests pass

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): grava revisões (T07)`

---

### T08: DeckService.rename e delete

**What**: Renomear com as regras de nome e apagar deck, cartões e revisões em transação.
**Where**: `lib/domain/deck_service.dart` (modify)
**Depends on**: T07
**Reuses**: Regras de nome da T04
**Requirement**: EDIT-04, EDIT-05

**Done when**:

- [x] Testes `EDIT-04` (nome vazio e repetido recusados) e `EDIT-05` (deck, cartões e revisões somem; outro deck fica intacto)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 20 tests pass (o próprio deck não conta como nome repetido ao renomear)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): renomear e apagar deck (T08)`

---

### T09: CardService.update e delete

**What**: Editar cartão com as regras da T05 e apagar cartão e revisões em transação.
**Where**: `lib/domain/card_service.dart` (modify)
**Depends on**: T08
**Reuses**: Regras da T05
**Requirement**: EDIT-01, EDIT-03

**Done when**:

- [x] Testes `EDIT-01` (edição com verso vazio recusada) e `EDIT-03` (cartão e revisões somem; outros cartões ficam)
- [x] Gate check passes: `flutter test -r github` (e o gate de fim de fase: build_runner, analyze sem issues, test, build windows)
- [x] Test count: 23 tests pass

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): editar e apagar cartão (T09)`

---

### T10: ExportService

**What**: Gerar o JSON versão 1 do deck com cartões e revisões.
**Where**: `lib/domain/export_service.dart`
**Depends on**: None (roda depois da Fase 2)
**Reuses**: Formato do design.md
**Requirement**: EXP-01

**Done when**:

- [x] Teste `EXP-01` confere `versao_formato` 1, nome, idioma, cartões (com leitura) e revisões
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 24 tests pass

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): exportar deck (T10)`

---

### T11: ImportService

**What**: Ler o JSON em transação, recusar arquivo inválido sem mudar nada e criar "(cópia)" quando o nome existir.
**Where**: `lib/domain/import_service.dart`
**Depends on**: T10
**Reuses**: `ExportService` nos testes de ida e volta
**Requirement**: EXP-02, EXP-03, EXP-04, EXP-05

**Done when**:

- [x] Teste `EXP-02`: exportar → importar em banco vazio → mesmo nome, idioma, cartões e revisões
- [x] Testes `EXP-03`: não-JSON, versão 2, sem nome, idioma "fr", cartão sem verso → recusa; contagem de linhas do banco igual antes e depois
- [x] Testes `EXP-04` e `EXP-05`: "(cópia)", depois "(cópia 2)"; o original não muda
- [x] Gate check passes: `flutter test -r github` (e o gate de fim de fase: build_runner, analyze sem issues, test, build windows)
- [x] Test count: 29 tests pass (os casos de EXP-03 ficam em 2 testes; o segundo cobre as demais recusas do design)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): importar deck (T11)`

---

### T12: Traduções pt/en e idioma inicial

**What**: Arquivos `.arb` com todos os textos da spec e a regra do idioma inicial.
**Where**: `lib/l10n/`
**Depends on**: None (roda depois da Fase 3)
**Reuses**: `flutter_localizations`
**Requirement**: UI-02

**Done when**:

- [x] `app_pt.arb` e `app_en.arb` com as mesmas chaves; teste confere isso (`UI-01 pt e en têm as mesmas chaves`)
- [x] Teste `UI-02`: sistema "pt_BR" → pt; "en_US" → en; "ja_JP" → pt
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 31 tests pass (29 + 2; o 37 era estimativa anterior ao Lote 1). Arquivos de ligação: `l10n.yaml`, `pubspec.yaml` (`generate: true`); `lib/l10n/rule_messages.dart` traduz `RuleCode` em texto

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos pt/en (T12)`

---

### T13: Tela de configurações

**What**: Escolher português ou inglês e a interface trocar na hora; escolha guardada.
**Where**: `lib/ui/settings_page.dart`
**Depends on**: T12
**Reuses**: Traduções da T12
**Requirement**: UI-01

**Done when**:

- [x] Teste de widget `UI-01`: escolher "English" muda o título da lista de decks para o texto em inglês (e volta para português); extras: escolha guardada ao reabrir, primeira abertura em sistema inglês
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 34 tests pass. A escolha fica no `shared_preferences` 2.5.6 (pacote novo, sem mudar o schema do banco). Arquivos de ligação: `lib/ui/app.dart`, `lib/ui/decks_page.dart` (esqueleto com o título e o botão de configurações), `lib/main.dart`, `test/ui/app_harness.dart`, `pubspec.yaml`/`pubspec.lock`

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): configurações de idioma (T13)`

---

### T14: Tela de lista de decks e criar deck

**What**: Lista de decks, estado vazio e formulário de criar deck com as mensagens da spec.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T13
**Reuses**: `DeckService`
**Requirement**: DECK-01, DECK-02, DECK-03, DECK-04, DECK-05

**Done when**:

- [x] Testes de widget: lista vazia mostra "Nenhum deck ainda" e o botão de criar (DECK-05); criar mostra o deck na lista; cada erro mostra o texto exato da spec
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 39 tests pass (34 + 5)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): lista e criação de decks (T14)`

---

### T15: Tela de cartões do deck

**What**: Lista de cartões, adicionar, editar e apagar com confirmação.
**Where**: `lib/ui/cards_page.dart`
**Depends on**: T14
**Reuses**: `CardService`
**Requirement**: CARD-01, CARD-02, CARD-03, EDIT-01, EDIT-02, EDIT-03

**Done when**:

- [x] Testes de widget: adicionar aparece na lista; frente vazia mostra "Frente e verso são obrigatórios."; apagar abre confirmação e só apaga ao confirmar (EDIT-02); extra: edição com verso vazio recusada na tela (EDIT-01)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 43 tests pass (39 + 4). Ligação: `lib/ui/decks_page.dart` abre os cartões ao tocar no deck

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): cartões do deck (T15)`

---

### T16: Tela de revisão

**What**: Mostrar o cartão, revelar o verso, botões "acertei"/"errei", tela final com o placar.
**Where**: `lib/ui/review_page.dart`
**Depends on**: T15
**Reuses**: `ReviewSession`, `ReviewService`
**Requirement**: REV-01, REV-05, REV-06

**Done when**:

- [x] Testes de widget: deck vazio mostra "Este deck não tem cartões."; 3 cartões com 1 erro termina com o placar de acertos 3 e erros 1; cada toque grava uma revisão; extra: sair no meio mantém as revisões (REV-07)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 47 tests pass (43 + 4). Ligação: botão "Revisar" na barra de `lib/ui/cards_page.dart`

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): revisão (T16)`

---

### T17: Renomear e apagar deck na tela

**What**: Ações de renomear e apagar (com confirmação) na lista de decks.
**Where**: `lib/ui/decks_page.dart` (modify)
**Depends on**: T16
**Reuses**: `DeckService.rename/delete`
**Requirement**: EDIT-04, EDIT-05

**Done when**:

- [x] Testes de widget: renomear para nome repetido mostra "Já existe um deck com esse nome." (e nome vazio mostra "O deck precisa de um nome."); renomear válido mostra o nome novo; apagar pede confirmação e remove da lista
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 50 tests pass (47 + 3)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): renomear e apagar deck (T17)`

---

### T18: Exportar e importar na tela

**What**: Botões de exportar (salvar arquivo) e importar (escolher arquivo) usando `file_picker`, com a mensagem de erro de arquivo inválido.
**Where**: `lib/ui/decks_page.dart` (modify)
**Depends on**: T17
**Reuses**: `ExportService`, `ImportService`
**Requirement**: EXP-01, EXP-02, EXP-03

**Done when**:

- [x] Testes de widget com o seletor de arquivo simulado: importar arquivo inválido mostra "Arquivo inválido: <motivo>"; cancelar o seletor não muda nada; extras: importar válido mostra o deck "(cópia)", exportar salva o arquivo do deck, cancelar o salvar, motivo em inglês com a interface em inglês
- [x] Gate check passes: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug` e `flutter build apk --debug`
- [x] Test count: 56 tests pass (50 + 6). O motivo da recusa virou `ImportReason` no `RuleError` (traduzido pelos `.arb`, AD-005); `reason` em português continua igual. `android/gradle.properties` ganhou `kotlin.incremental=false`: com o projeto em G: e o pub cache em C:, o Kotlin do `android_file_picker` não compilava

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): exportar e importar deck (T18)`

---

## Checks

Os nomes abaixo são os nomes dos testes. Na T02 as linhas são conferidas contra uma execução real e ajustadas se o relatório imprimir diferente.

**C1** - Salvar deck com nome e idioma mostra o deck na lista (DECK-01, AC 1)
Proof: run unit | ✅ DECK-01 deck salvo aparece na lista

**C2** - Nome vazio ou só espaços é recusado com "O deck precisa de um nome." (DECK-02, AC 2)
Proof: run unit | ✅ DECK-02 tela mostra "O deck precisa de um nome."

**C3** - Deck sem idioma é recusado com "Escolha o idioma do deck." (DECK-03, AC 3)
Proof: run unit | ✅ DECK-03 tela mostra "Escolha o idioma do deck."

**C4** - Nome repetido, sem diferenciar maiúsculas e espaços, é recusado com "Já existe um deck com esse nome." (DECK-04, AC 4)
Proof: run unit | ✅ DECK-04 tela mostra "Já existe um deck com esse nome."

**C5** - Lista vazia mostra "Nenhum deck ainda" e o botão de criar deck (DECK-05, AC 5)
Proof: run unit | ✅ DECK-05 lista vazia mostra aviso e botão

**C6** - Cartão com frente e verso aparece na lista do deck (CARD-01, AC 1)
Proof: run unit | ✅ CARD-01 cartão salvo aparece na lista

**C7** - Frente ou verso vazio ou só espaços é recusado com "Frente e verso são obrigatórios." (CARD-02, AC 2)
Proof: run unit | ✅ CARD-02 tela mostra "Frente e verso são obrigatórios."

**C8** - Cartão com leitura vazia é aceito (CARD-03, AC 3)
Proof: run unit | ✅ CARD-03 aceita leitura vazia

**C9** - "ありがとう", "漢字" e "coração" voltam idênticos do banco (CARD-04, AC 4)
Proof: run unit | ✅ CARD-04 preserva texto Unicode

**C10** - Texto do teclado de escrita à mão entra nos campos (CARD-05, AC 5)
Proof: walk - no Windows, com o teclado de escrita à mão do sistema, escrever "あ" no campo Frente e salvar; o cartão aparece com "あ"

**C11** - Revisão de deck sem cartões não inicia e mostra "Este deck não tem cartões." (REV-01, AC 1)
Proof: run unit | ✅ REV-01 tela mostra "Este deck não tem cartões."

**C12** - A fila contém todos os cartões, em ordem dada pelo embaralhamento (REV-02, AC 2)
Proof: run unit | ✅ REV-02 fila tem todos os cartões embaralhados

**C13** - "Errei" manda o cartão para o fim da fila (REV-03, AC 3)
Proof: run unit | ✅ REV-03 errei manda o cartão para o fim

**C14** - "Acertei" tira o cartão da fila (REV-04, AC 4)
Proof: run unit | ✅ REV-04 acertei tira o cartão da fila

**C15** - Cada resposta grava cartão, resultado e data e hora (REV-05, AC 5)
Proof: run unit | ✅ REV-05 cada toque na tela grava uma revisão

**C16** - Fila vazia encerra e mostra acertos 3 e erros 1 no exemplo da spec (REV-06, AC 6)
Proof: run unit | ✅ REV-06 tela termina com "Acertos: 3, Erros: 1"

**C17** - Sair no meio mantém as revisões já respondidas (REV-07, AC 7)
Proof: run unit | ✅ REV-07 sair da tela no meio mantém as revisões

**C18** - Criar, editar, revisar, exportar e importar funcionam sem rede (DATA-01, AC 1)
Proof: walk - Android em modo avião e Windows com a rede desligada: criar deck, 3 cartões, revisar, exportar e importar sem erro

**C19** - Fechar e reabrir mantém decks, cartões e revisões (DATA-02, AC 2)
Proof: run unit | ✅ DATA-02 dados continuam após fechar e reabrir

**C20** - O arquivo exportado tem versão 1, nome, idioma, cartões e revisões (EXP-01, AC 1)
Proof: run unit | ✅ EXP-01 exporta versão, deck, cartões e revisões

**C21** - Exportar e importar recria o mesmo deck, cartões e revisões (EXP-02, AC 2)
Proof: run unit | ✅ EXP-02 importar recria o deck exportado

**C22** - Arquivo inválido é recusado e o banco não muda (EXP-03, AC 3)
Proof: run unit | ✅ EXP-03 arquivo inválido não altera dados

**C23** - Nome existente na importação vira "<nome> (cópia)" e o original não muda (EXP-04, AC 4)
Proof: run unit | ✅ EXP-04 importa com sufixo cópia

**C24** - Se "(cópia)" já existe, usa "(cópia 2)" (EXP-05, AC 5)
Proof: run unit | ✅ EXP-05 numera cópias repetidas

**C25** - Escolher inglês troca os textos da interface para inglês (UI-01, AC 1)
Proof: run unit | ✅ UI-01 trocar idioma muda a interface

**C26** - Idioma inicial: pt_BR → pt, en_US → en, ja_JP → pt (UI-02, AC 2)
Proof: run unit | ✅ UI-02 idioma inicial segue o sistema

**C27** - Edição com verso vazio é recusada (EDIT-01, AC 1)
Proof: run unit | ✅ EDIT-01 edição segue regras do cartão

**C28** - Apagar cartão abre confirmação e só apaga ao confirmar (EDIT-02, AC 2)
Proof: run unit | ✅ EDIT-02 apagar pede confirmação

**C29** - Apagar cartão remove o cartão e as revisões dele, e nada mais (EDIT-03, AC 3)
Proof: run unit | ✅ EDIT-03 apagar cartão remove revisões

**C30** - Renomear com nome vazio ou repetido é recusado (EDIT-04, AC 4)
Proof: run unit | ✅ EDIT-04 renomear segue regras do nome

**C31** - Apagar deck remove deck, cartões e revisões, e outro deck fica intacto (EDIT-05, AC 5)
Proof: run unit | ✅ EDIT-05 apagar deck remove tudo dele

**C32** - Todo texto da interface tem tradução em inglês diferente do português, exceto o nome do app e os nomes das línguas (UI-01, AC 1 - "todos os textos"; finding F5 do Verifier)
Proof: run unit | ✅ UI-01 inglês traduz todos os textos

---

## Handoff

**Settled mid-build:** 2026-11-09 - sub-agentes autorizados a partir da T04, user: "Os subagentes, você ta autorizado a criar quando achar que o escopo já permite, pode ser na T04." Fase 1 (T01-T03) roda inline. `ambiente.txt` e `checar-ambiente.bat` ficam fora do git (arquivos da máquina). Remoto: https://github.com/z-Shieda/Diving-Down.git; push autorizado para subir o ambiente. 2026-11-09 - push no fim de cada lote, cada um com tag e Release no GitHub, user: "Pode subir, mas separe em versões pra eu conseguir acompanhar o que foi feito em cada uma posteriormente. Pode fazer no fim de cada lote sim." Fase 1 = v0.1.0, Lote 1 (T04-T11) = v0.2.0, Lote 2 (T12-T18) = v0.3.0.
**Dispatched:** 2026-11-09 - Lote 1 (Fases 2+3, T04-T11) - batch worker, base HEAD 362b4d3 - returned 2026-11-10, HEAD f1895b0, 29 testes, tag v0.2.0. 2026-11-10 - Lote 2 (Fase 4, T12-T18) - batch worker, base HEAD f1895b0 - returned 2026-11-10, HEAD d1a158e, 56 testes. 2026-11-10 - Verifier - base HEAD e1d68ff - returned 2026-11-10: fail por F1/F2 (walk Windows pendente da usuária); F3-F5 fechados em 5c2f2ef; round 2: 36 pass. Tag v0.3.0
**Walked:** 2026-11-10, HEAD d1a158e, pelo orquestrador via adb (uiautomator), emulador Android Medium_Phone_API_37.0 (sistema em inglês) com modo avião ligado (`settings get global airplane_mode_on` = 1, ping sem rede), dados limpos (`pm clear`). Caminho: abrir o app → abre em inglês ("My decks", "No decks yet") = UI-02 → engrenagem "Settings" → "Português" → voltar: textos em português na hora = UI-01. "Criar deck" → Salvar vazio: "O deck precisa de um nome." → nome "Japones N5" sem idioma: "Escolha o idioma do deck." → Japonês + Salvar: deck na lista (DECK-01). Criar "japones n5" Inglês: "Já existe um deck com esse nome." (DECK-04). Tocar no deck → "Nenhum cartão ainda"; "Revisar": "Este deck não tem cartões." (REV-01). "Adicionar cartão" → Salvar vazio: "Frente e verso são obrigatórios." (CARD-02); 3 cartões: arigatou/obrigado, neko/gato com leitura neko-r, inu/cachorro sem leitura (CARD-01, CARD-03). "Revisar" → "Mostrar verso" → Errei no 1º (neko), Acertei nos demais: neko voltou no fim; "Sessão encerrada", "Acertos: 3, Erros: 1" (REV-03, REV-04, REV-06). Menu ⋮ → Exportar → SAVE em Downloads: "Japones N5.json" com versao_formato 1, 3 cartões e 4 revisões (EXP-01, REV-05). "Importar" → o mesmo arquivo: "Japones N5 (cópia)" com os 3 cartões, original intacto (EXP-02, EXP-04). Importar quebrado.json (versao_formato 2): "Arquivo inválido: versão de formato desconhecida: 2", nada criado (EXP-03). ⋮ → Renomear a cópia para "Japones N5": "Já existe um deck com esse nome."; para "Revisao": renomeado (EDIT-04). ⋮ → Apagar: confirmação 'Apagar o deck "Revisao" com os cartões e revisões?' → Cancelar mantém, Apagar remove (EDIT-05). Cartão inu → verso apagado + Salvar: "Frente e verso são obrigatórios." (EDIT-01); lixeira → "Apagar este cartão e as revisões dele?" → Apagar remove só ele (EDIT-02, EDIT-03). `am force-stop` + reabrir: "Japones N5" com arigatou e neko, interface ainda em português (DATA-02, UI-01). Windows: o build d1a158e abre a janela "diving_down"; fluxo interativo no Windows NÃO feito pelo agente. **Walk no Windows pela usuária (build a806eae):** user: "Funcionou como previsto, sem internet. Consegui exportar e importar o arquivo normalmente. No teclado, usei o IME PAD, e ele identificou os caracteres normalmente." C10: escrita à mão pelo IME Pad do Windows. C18 metade Windows: fluxo sem rede, com exportar e importar.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4

Phase 1:  T01 → T02 → T03
Phase 2:  T04 → T05 → T06 → T07 → T08 → T09
Phase 3:  T10 → T11
Phase 4:  T12 → T13 → T14 → T15 → T16 → T17 → T18
```

18 tarefas. Na execução, a skill agrupa as fases em lotes de ~7 tarefas (Fase 1+2 = 9, Fase 3+4 = 9) e oferece um sub-agente por lote antes de começar.
