# 004 Sincronização Tasks

> **Revisão 3 (2026-11-28)**: este arquivo registra a revisão 2 (Google Drive com login OAuth), implementada e depois retirada pelo AD-017. A revisão em vigor está em `spec.md` e `design.md`; as regras de junção registradas aqui continuam valendo.

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/004-sincronizacao/design.md`
**Status**: Approved
**Approved**: 2026-11-27 -
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build linux --debug`
**Run unit**: `flutter test -r github`

Ambiente: Linux (Zorin OS 18.1), `export PATH=~/development/flutter/bin:$PATH` antes dos comandos. Pré-requisito do Execute: o usuário roda `sudo apt install libsecret-1-dev` (o `flutter_secure_storage` do Linux compila contra ele; o agente não tem sudo). `flutter build windows` e `flutter build apk` não rodam nesta máquina: os testes cobrem os ramos de cada sistema com `TargetPlatform` passado, e os builds e walks do Windows e do Android ficam para o PC com Windows (C53). O cadastro no Google Cloud só é preciso para os walks, não para as tarefas.

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus o padrão das features 001-015 (`test/domain`, `test/data`, `test/ui`, `test/l10n`, migrações em `test/data/migration_v*_test.dart`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras puras (`lib/domain/sync/sync_file.dart`, `sync_merge.dart`, `scheduler.dart`) | unit | 1:1 com os critérios MRG, FIRST, DATA, SYNC-08, MRG-09, ERR-03, ERR-04, ERR-07; cada regra da junção com exemplo próprio | `test/domain/sync/*_test.dart` | `flutter test -r github` |
| Banco e serviços (`lib/data/database.dart`, `lib/domain/**` que escreve, `sync_store.dart`, `sync_backup.dart`, `sync_service.dart`, `sync_controller.dart`) | integration | Banco em memória real + `FakeCloudFile`/`FakeCloudAuth`: cada caminho de escrita carimba e marca; transação tudo ou nada; cada erro da nuvem; dois aparelhos num só arquivo | `test/data/*_test.dart`, `test/domain/sync/*_test.dart` | `flutter test -r github` |
| Clientes da nuvem (`lib/data/drive_cloud_file.dart`, `google_auth_desktop.dart`, `google_auth_android.dart`, `auth_redirect.dart`) | unit | `http` falso (`MockClient` do pacote `http`) e plugin falso: URLs, campos, cabeçalhos, escopos, PKCE, `state`, segredo, revogação, cada código de erro | `test/data/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | `FakeCloudAuth`/`FakeCloudFile` e `TargetPlatform` de cada sistema: textos exatos, estados, gatilhos, recarga | `test/ui/sync_*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Cada chave nova em pt e en, valor a valor | `test/l10n/sync_l10n_test.dart` | `flutter test -r github` |
| Configuração (`.gitignore`, `google_ids.example.json`, docs) | none | prova própria (C50) e build gate | - | `git check-ignore -q google_ids.json` |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefas com banco ou serviço | `flutter test -r github` |
| Build | Fim de fase, pacotes e schema | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build linux --debug` |

---

## Execution Plan

### Phase 1: Identidade nos dados

```
T01 → T02 → T03 → T04 → T05 → T06 → T07
```

### Phase 2: Formato e junção

```
T08 → T09 → T10 → T11 → T12
```

### Phase 3: Banco e serviço

```
T13 → T14 → T15 → T16
```

### Phase 4: Google

```
T17 → T18 → T19 → T20 → T21
```

### Phase 5: Telas e gatilhos

```
T22 → T23 → T24 → T25 → T26 → T27
```

---

## Task Breakdown

### T01: Pacotes novos

**What**: Acrescentar `uuid` 4.6.0, `http` 1.6.0, `oauth2` 2.0.5, `flutter_secure_storage` 11.2.0 e `google_sign_in` 7.2.0 com versão fixa, e confirmar que o build do Linux continua verde.
**Where**: `pubspec.yaml`
**Depends on**: None
**Reuses**: versões fixas como as outras dependências
**Requirement**: CONN-09

**Done when**:

- [x] `flutter pub get` resolve sem conflito
- [x] Gate build passa (inclui `flutter build linux --debug` com `libsecret-1-dev`); 906 testes continuam verdes
- [x] Anotar no `## Handoff` que o build do Windows (ATL do C++) e do APK ficam para o PC com Windows

**Tests**: none
**Gate**: build

---

### T02: Schema 8 e migração 7 → 8

**What**: Colunas `uuid`/`updatedAt`/`updatedBy` (design, tabela "IDs entre aparelhos"), tabelas `OtherWrittenKanji`, `Tombstones`, `SyncState`, índices únicos e a migração 7 → 8 com `alterTable`, chaves `imported:<uuid>`, UUID v5 dos decks do catálogo e cópia da última lição das preferências.
**Where**: `lib/data/database.dart`
**Depends on**: T01
**Reuses**: `_migrateTo2` (`lib/data/database.dart:147`), `test/data/migration_v3_test.dart`
**Requirement**: MRG-06, MRG-07, DATA-05

**Done when**:

- [x] Teste com banco real no schema 7 (decks, cartões, revisões, lição importada concluída, deck do catálogo, quiz, Frase): depois da migração todas as linhas continuam, cada `uuid` é único e v4 (catálogo v5), `imported:<uuid>` aponta para a lição certa
- [x] Gate build passa

**Tests**: integration
**Gate**: build

---

### T03: Carimbo em decks e cartões

**What**: Criar, renomear, mudar limite e editar gravam `updatedAt` e `updatedBy` (id do aparelho em `SyncState`); inserts recebem `uuid` por `clientDefault`.
**Where**: `lib/domain/deck_service.dart`, `lib/domain/card_service.dart`
**Depends on**: T02
**Reuses**: `DeckService`, `CardService`
**Requirement**: MRG-03, MRG-06

**Done when**:

- [x] Um teste por caminho de escrita (criar deck, renomear, limite, criar cartão, editar cartão, importar arquivo 001, importar Anki) confere `uuid` e `updatedAt` novos
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T04: UUID v5 nas lições e no catálogo

**What**: Deck "Lições de japonês" e seus cartões, e decks do catálogo, recebem UUID v5 fixo (design); lições importadas carimbam `updatedAt`; a chave de conclusão passa a `imported:<uuid>`.
**Where**: `lib/domain/lessons/lesson_completion_service.dart`, `lib/domain/lessons/lesson_import_service.dart`, `lib/domain/catalog/`
**Depends on**: T03
**Reuses**: `Uuid.v5`
**Requirement**: MRG-06, MRG-07

**Done when**:

- [x] Dois bancos em memória concluem a mesma lição e geram o mesmo `uuid` de deck e de cartões
- [x] Adicionar o mesmo deck do catálogo em dois bancos gera o mesmo `uuid`
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T05: Marcas ao apagar e revisão em cartão apagado

**What**: Apagar deck, cartão ou Frase grava a marca em `Tombstones` na mesma transação; `ReviewService.record` não grava se o cartão não existe; quiz de kana e Frases recebem `uuid`.
**Where**: `lib/domain/deck_service.dart`, `lib/domain/card_service.dart`, `lib/domain/writing/writing_history_service.dart`, `lib/domain/review_service.dart`
**Depends on**: T04
**Reuses**: transações existentes de `delete`
**Requirement**: MRG-04, MRG-05, DATA-02

**Done when**:

- [x] Teste por caminho de apagar confere a marca; revisão num cartão apagado não lança e não grava
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T06: Última lição no banco

**What**: `LastLessonStore` lê e grava `lastLesson`/`lastLessonAt` em `SyncState` em vez do `SharedPreferences`.
**Where**: `lib/data/last_lesson_store.dart`
**Depends on**: T05
**Reuses**: `SyncState`
**Requirement**: DATA-05

**Done when**:

- [x] Testes do Continuar da 014 continuam verdes; teste novo confere `lastLessonAt` ao abrir lição
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T07: Desempate da agenda por uuid

**What**: `Scheduler.fromHistory` desempata revisões da mesma data por `uuid`, não por `id`.
**Where**: `lib/domain/scheduler.dart`
**Depends on**: T06
**Reuses**: -
**Requirement**: MRG-02

**Done when**:

- [x] Teste: as mesmas revisões com `id` locais diferentes (dois aparelhos) dão a mesma agenda
- [x] Gate build passa (fim da fase 1)

**Tests**: unit
**Gate**: build

---

### T08: SyncDocument e SyncFile

**What**: Modelo `SyncDocument` e `SyncFile.encode`/`parse` no formato versão 1 do design, com validação e ordem fixa.
**Where**: `lib/domain/sync/sync_file.dart`
**Depends on**: None (a fase anterior inteira)
**Reuses**: `gradeFileNames`, estilo de `ImportService._parse`
**Requirement**: SYNC-08, MRG-09, ERR-03, ERR-04

**Done when**:

- [x] Ida e volta igual byte a byte; chaves só as do design; cada motivo de dano; `versao_formato` 2 → versão nova
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T09: Junção de decks, cartões, lições, revisões e marcas

**What**: `SyncMerge.merge` com as regras 2 a 5, 10 e 11 do design.
**Where**: `lib/domain/sync/sync_merge.dart`
**Depends on**: T08
**Reuses**: `DeckService.normalizeName`, `ImportService.freeNameBy`
**Requirement**: MRG-01, MRG-03, MRG-04, MRG-05, MRG-06, MRG-07, MRG-08, ERR-07

**Done when**:

- [x] Um teste por critério com documentos montados à mão; juntar o resultado com ele mesmo não muda nada
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T10: Junção da primeira sincronização

**What**: Regra 1 do design (decks iguais por nome e idioma, cartões iguais, revisões repetidas do mesmo exportado, lições importadas iguais).
**Where**: `lib/domain/sync/sync_merge.dart` (modifica)
**Depends on**: T09
**Reuses**: -
**Requirement**: FIRST-01, FIRST-02, FIRST-03

**Done when**:

- [x] Um teste por critério; fora da primeira sincronização os mesmos documentos não se juntam por nome
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T11: Junção da escrita, Frases, dias, quiz e última lição

**What**: Regras 6 a 9 do design.
**Where**: `lib/domain/sync/sync_merge.dart` (modifica)
**Depends on**: T10
**Reuses**: -
**Requirement**: DATA-01, DATA-02, DATA-03, DATA-04, DATA-05

**Done when**:

- [x] Um teste por critério, incluindo Frase salva de novo depois de apagada e escrita do próprio aparelho que nunca vem do remoto
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T12: Histórico da escrita e sequência com os outros aparelhos

**What**: `WritingHistoryService` soma `WrittenKanji` + `OtherWrittenKanji` (maior data); `StudyDays` continua calculando sequência e recorde sobre a tabela juntada.
**Where**: `lib/domain/writing/writing_history_service.dart`
**Depends on**: T11
**Reuses**: `lib/domain/stats/study_days.dart`
**Requirement**: DATA-01, DATA-03

**Done when**:

- [x] Teste: 2 vezes aqui + 1 em outro aparelho = 3, data mais recente; dia de ontem vindo do outro aparelho faz sequência de 2
- [x] Gate build passa (fim da fase 2)

**Tests**: integration
**Gate**: build

---

### T13: SyncStore

**What**: `readSnapshot` e `apply(MergeResult)` numa transação, condicional ao estado atual de cada linha.
**Where**: `lib/domain/sync/sync_store.dart`
**Depends on**: None (a fase anterior inteira)
**Reuses**: `AppDatabase`
**Requirement**: ERR-02, SYNC-06, MRG-06

**Done when**:

- [x] Falha forçada no meio deixa o banco igual; revisão gravada entre `readSnapshot` e `apply` continua lá; snapshot → apply → snapshot igual
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T14: SyncBackup

**What**: Antes de `apply`, grava o exportado de cada deck que perde o deck inteiro ou mais de 20% dos cartões; mantém 3 pastas; grava `lastBackupAt`.
**Where**: `lib/domain/sync/sync_backup.dart`
**Depends on**: T13
**Reuses**: `ExportService.exportDeck`
**Requirement**: ERR-09

**Done when**:

- [x] Acima do limite o arquivo existe antes do apagamento e importa de volta; abaixo não grava; a 4ª pasta apaga a mais velha
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T15: CloudFile, CloudAuth e SyncService

**What**: Interfaces `CloudFile` e `CloudAuth`, falsos em `test/support/`, e `SyncService.syncOnce` com o fluxo do design (conferir `version`, 3 tentativas, duplicados, limite de 50 MB, erros só por tipo).
**Where**: `lib/domain/sync/sync_service.dart`
**Depends on**: T14
**Reuses**: `SyncStore`, `SyncMerge`, `SyncFile`, `SyncBackup`
**Requirement**: ERR-01, ERR-05, ERR-06, ERR-10, FIRST-04, CONN-06, CONN-08

**Done when**:

- [x] Um teste por critério com banco em memória e falsos; `two_devices_test.dart` roda os Independent Tests das histórias com dois bancos e um `FakeCloudFile`
- [x] Teste confere que `SyncState` não guarda token nem trecho do arquivo depois de cada erro
- [x] Gate full passa

**Tests**: integration
**Gate**: full

---

### T16: SyncController

**What**: Estado para a tela, `request` uma de cada vez com "mais uma", `dataRevision`, `connect`/`disconnect`.
**Where**: `lib/domain/sync/sync_controller.dart`
**Depends on**: T15
**Reuses**: `ChangeNotifier`
**Requirement**: SYNC-07, CONN-04, CONN-05

**Done when**:

- [x] Três pedidos durante uma execução → exatamente duas, nunca sobrepostas; desconectar mantém dados
- [x] Gate build passa (fim da fase 3)

**Tests**: integration
**Gate**: build

---

### T17: DriveCloudFile

**What**: `stat`/`download`/`create`/`update`/`delete` na `appDataFolder` (REST v3) com `http`.
**Where**: `lib/data/drive_cloud_file.dart`
**Depends on**: None (a fase anterior inteira)
**Reuses**: `CloudFile`
**Requirement**: SYNC-08, ERR-01, ERR-06, ERR-10

**Done when**:

- [x] `MockClient`: URLs e campos exatos do design; 401, 403 `storageQuotaExceeded`, 403 de limite, 429, 5xx, sem rede; download para acima de 50 MB
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T18: Retorno local do login

**What**: `AuthRedirect` com servidor em `127.0.0.1` porta 0, página "Pode voltar ao app", `state` conferido, espera de 5 minutos e cancelar.
**Where**: `lib/data/auth_redirect.dart`
**Depends on**: T17
**Reuses**: `dart:io` `HttpServer`
**Requirement**: CONN-01, CONN-03

**Done when**:

- [x] Teste faz o pedido HTTP de retorno real ao servidor; `state` errado e `error=access_denied` → cancelado; só escuta em `127.0.0.1`
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T19: GoogleAuthDesktop

**What**: Login `oauth2` com PKCE, escopos do design, segredo na troca, e-mail do `id_token`, refresh token no cofre e access token só na memória, revogação ao desconectar com `pendingRevoke`.
**Where**: `lib/data/google_auth_desktop.dart`
**Depends on**: T18
**Reuses**: `AuthRedirect`, `flutter_secure_storage`
**Requirement**: CONN-01, CONN-02, CONN-04, CONN-05, CONN-06

**Done when**:

- [x] `MockClient` + `AuthRedirect` falso + cofre falso: URL com `code_challenge`, `state`, escopos e `access_type=offline`; troca com `client_secret`; `invalid_grant` → expirado; `revoke` com o token certo; offline revoga na abertura seguinte; cofre sem access token
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T20: GoogleAuthAndroid

**What**: Login com `google_sign_in` (`initialize(serverClientId)`, `authenticate`, `authorizeScopes`, `authorizationForScopes`, `attemptLightweightAuthentication`, `disconnect`) atrás de uma interface fina do plugin; permissão `INTERNET` no manifest principal.
**Where**: `lib/data/google_auth_android.dart`
**Depends on**: T19
**Reuses**: `CloudAuth`
**Requirement**: CONN-01, CONN-02, CONN-03, CONN-04, CONN-05, CONN-06

**Done when**:

- [x] Plugin falso: sucesso, `canceled` → cancelado, autorização silenciosa nula → expirado, desconectar chama `disconnect`
- [x] `android/app/src/main/AndroidManifest.xml` com `INTERNET` (o build do APK fica para o PC com Windows)
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T21: IDs do Google fora do git

**What**: `lib/data/google_ids.dart` lê os IDs por `String.fromEnvironment`; `google_ids.json` no `.gitignore`; `google_ids.example.json` com campos vazios; `availableClouds` vazio quando faltam os IDs.
**Where**: `lib/data/google_ids.dart`
**Depends on**: T20
**Reuses**: -
**Requirement**: CONN-07

**Done when**:

- [x] Teste: sem os valores, `availableClouds` vem vazio; `git check-ignore -q google_ids.json` sai 0
- [x] Gate build passa (fim da fase 4)

**Tests**: unit
**Gate**: build

---

### T22: Textos da sincronização

**What**: Todas as chaves da seção (botões, estados, erros ERR-01.10, backup) em pt e en.
**Where**: `lib/l10n/` (as duas línguas, AD-005)
**Depends on**: None (a fase anterior inteira)
**Reuses**: padrão das chaves existentes
**Requirement**: ERR-08

**Done when**:

- [x] Teste confere cada valor em pt e en
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T23: Seção Sincronização

**What**: `SyncSection` em Configurações com os estados do design.
**Where**: `lib/ui/sync_section.dart`
**Depends on**: T22
**Reuses**: `lib/ui/settings_page.dart`, `test/ui/app_harness.dart`
**Requirement**: CONN-01, CONN-02, CONN-03, CONN-04, CONN-06, CONN-07, SYNC-03, SYNC-04, ERR-09

**Done when**:

- [x] Widget tests com falsos: cada texto exato, confirmação de desconectar, "Sincronizado.", data e hora local, backup
- [x] Gate quick passa

**Tests**: widget
**Gate**: quick

---

### T24: Escolha do login por sistema

**What**: `app.dart` monta `GoogleAuthAndroid` no Android e `GoogleAuthDesktop` no Windows e no Linux, e passa o `SyncController` às telas.
**Where**: `lib/ui/app.dart`
**Depends on**: T23
**Reuses**: `isDesktop` (`lib/ui/platform_kind.dart`)
**Requirement**: CONN-09

**Done when**:

- [x] Widget test com `TargetPlatform` android, windows e linux confere a implementação escolhida e o botão de conectar
- [x] Gate quick passa

**Tests**: widget
**Gate**: quick

---

### T25: Gatilhos da sincronização

**What**: `main.dart` pede ao restaurar a conta; revisão, conclusão de lição e o fim de cada atividade (fala, ouvir, digitar, escrita, quiz de kana) pedem pelo callback `onStudied`.
**Where**: `lib/main.dart`
**Depends on**: T24
**Reuses**: pontos que já chamam `StudyDays.markToday`
**Requirement**: SYNC-01, SYNC-02

**Done when**:

- [x] Widget tests: abrir o app conectado, terminar revisão, concluir lição e terminar cada atividade contam um pedido no controlador falso
- [x] Gate quick passa

**Tests**: widget
**Gate**: quick

---

### T26: Telas recarregam com dataRevision

**What**: Início, Decks, Cartões, Lições, Kana, histórico da escrita e Estatísticas escutam `dataRevision` e chamam o `load` que já têm.
**Where**: `lib/ui/` (telas de dados)
**Depends on**: T25
**Reuses**: `load` de cada tela
**Requirement**: SYNC-05

**Done when**:

- [x] Widget test: o falso traz um deck novo e a lista mostra sem reabrir; o mesmo para a contagem da escrita
- [x] Gate quick passa

**Tests**: widget
**Gate**: quick

---

### T27: Passo a passo do Google Cloud

**What**: `docs/sincronizacao-google.md` com o cadastro do design (3 clientes, SHA-1, "Em produção") e como criar o `google_ids.json`; link no README.
**Where**: `docs/sincronizacao-google.md`
**Depends on**: T26
**Reuses**: seção "Cadastro no Google Cloud" do design
**Requirement**: CONN-07

**Done when**:

- [x] Documento cobre os 5 passos e o `--dart-define-from-file`
- [x] Gate build passa (fim da fase 5)

**Tests**: none
**Gate**: build

---

## Checks

**C1** - Tocar em "Conectar ao Google Drive" chama o login do Google (CONN-01, AC 1)
Proof: run unit | ✅ CONN-01 conectar abre o login do Google

**C2** - Login com sucesso mostra "Conectado ao Google Drive como <e-mail>" e faz a primeira sincronização (CONN-02, AC 2)
Proof: run unit | ✅ CONN-02 login ok mostra a conta e sincroniza

**C3** - Login cancelado mostra "Não foi possível conectar ao Google Drive." e não muda dados (CONN-03, AC 3)
Proof: run unit | ✅ CONN-03 login cancelado mostra o aviso e não muda dados

**C4** - Desconectar com confirmação para de sincronizar e mantém os dados e o arquivo (CONN-04, AC 4)
Proof: run unit | ✅ CONN-04 desconectar mantém dados e arquivo

**C5** - Reabrir o app continua conectado sem login (CONN-05, AC 5)
Proof: run unit | ✅ CONN-05 reabrir continua conectado

**C6** - Acesso recusado mostra "Entre de novo no Google Drive." e não sincroniza (CONN-06, AC 6)
Proof: run unit | ✅ CONN-06 acesso recusado pede novo login e não sincroniza

**C7** - Desconectado, a seção oferece só o Google Drive (CONN-07, AC 7)
Proof: run unit | ✅ CONN-07 desconectado oferece só as nuvens disponíveis

**C8** - Conectado, a sincronização só usa a nuvem conectada (CONN-08, AC 8)
Proof: run unit | ✅ CONN-08 sincroniza só com a nuvem conectada

**C9** - A conexão existe no Android, no Windows e no Linux (CONN-09, AC 9)
Proof: run unit | ✅ CONN-09 conexão no Android, Windows e Linux

**C10** - Abrir o app conectado sincroniza (SYNC-01, AC 1)
Proof: run unit | ✅ SYNC-01 abrir o app sincroniza

**C11** - Fim de revisão, lição concluída e fim de cada atividade sincronizam (SYNC-02, AC 2)
Proof: run unit | ✅ SYNC-02 revisão, lição e atividades pedem sincronização

**C12** - "Sincronizar agora" mostra "Sincronizado." ao terminar (SYNC-03, AC 3)
Proof: run unit | ✅ SYNC-03 sincronizar agora mostra Sincronizado.

**C13** - Sucesso mostra "Última sincronização: <data e hora local>" (SYNC-04, AC 4)
Proof: run unit | ✅ SYNC-04 última sincronização com data e hora local

**C14** - Mudanças de outro aparelho aparecem na tela aberta (SYNC-05, AC 5)
Proof: run unit | ✅ SYNC-05 tela aberta mostra o deck vindo da nuvem

**C15** - Estudar durante a sincronização funciona e a revisão fica (SYNC-06, AC 6)
Proof: run unit | ✅ SYNC-06 revisão durante a sincronização é mantida

**C16** - Pedidos durante uma execução não iniciam outra ao mesmo tempo (SYNC-07, AC 7)
Proof: run unit | ✅ SYNC-07 pedidos durante a execução não sobrepõem

**C17** - Um arquivo aberto e versionado na pasta do app, igual para qualquer nuvem (SYNC-08, AC 8)
Proof: run unit | ✅ SYNC-08 arquivo único versionado na pasta do app

**C18** - Revisões dos dois aparelhos ficam todas, sem duplicar (MRG-01, AC 1)
Proof: run unit | ✅ MRG-01 revisões dos dois aparelhos sem perda nem duplicata

**C19** - A agenda sai do histórico juntado e é igual nos dois (MRG-02, AC 2)
Proof: run unit | ✅ MRG-02 agenda igual com o histórico juntado

**C20** - Edição nos dois lados: fica a versão inteira mais recente (MRG-03, AC 3)
Proof: run unit | ✅ MRG-03 edição mais recente vence inteira

**C21** - Apagado de um lado e editado do outro: some nos dois (MRG-04, AC 4)
Proof: run unit | ✅ MRG-04 apagar vence editar

**C22** - Apagar deck apaga no outro os cartões e as revisões dele (MRG-05, AC 5)
Proof: run unit | ✅ MRG-05 apagar deck leva cartões e revisões

**C23** - Deck, cartão ou lição criado num aparelho aparece no outro (MRG-06, AC 6)
Proof: run unit | ✅ MRG-06 item criado num aparelho aparece no outro

**C24** - Lição concluída em um aparece concluída nos dois (MRG-07, AC 7)
Proof: run unit | ✅ MRG-07 lição concluída nos dois

**C25** - Sincronizar de novo sem mudanças não muda nada (MRG-08, AC 8)
Proof: run unit | ✅ MRG-08 juntar de novo não muda nada

**C26** - O arquivo não leva Configurações nem lembrete (MRG-09, AC 9)
Proof: run unit | ✅ MRG-09 arquivo sem configurações nem lembrete

**C27** - Escrita: soma por aparelho sem contar duas vezes, data mais recente (DATA-01, AC 1)
Proof: run unit | ✅ DATA-01 escrita soma os aparelhos sem contar duas vezes

**C28** - Frase salva ou apagada num aparelho vale no outro; texto igual vira uma (DATA-02, AC 2)
Proof: run unit | ✅ DATA-02 Frases juntadas e apagadas nos dois

**C29** - Sequência e recorde com os dias dos dois aparelhos (DATA-03, AC 3)
Proof: run unit | ✅ DATA-03 sequência com os dias dos dois aparelhos

**C30** - Quadro de kana com as respostas dos dois, sem duplicar (DATA-04, AC 4)
Proof: run unit | ✅ DATA-04 quiz de kana dos dois sem duplicar

**C31** - O Continuar mostra a última lição aberta em qualquer aparelho (DATA-05, AC 5)
Proof: run unit | ✅ DATA-05 Continuar com a última lição de qualquer aparelho

**C32** - Primeira sincronização junta decks com o mesmo nome e idioma (FIRST-01, AC 1)
Proof: run unit | ✅ FIRST-01 decks com mesmo nome e idioma viram um

**C33** - Cartões iguais nos decks juntados viram um, com as revisões dos dois (FIRST-02, AC 2)
Proof: run unit | ✅ FIRST-02 cartões iguais viram um com as revisões

**C34** - Lições importadas iguais viram uma (FIRST-03, AC 3)
Proof: run unit | ✅ FIRST-03 lições importadas iguais viram uma

**C35** - Sem arquivo na nuvem, ele é criado com os dados do aparelho (FIRST-04, AC 4)
Proof: run unit | ✅ FIRST-04 cria o arquivo com os dados do aparelho

**C36** - Sem internet: dados iguais e "Sem conexão. Tenta de novo na próxima vez." (ERR-01, AC 1)
Proof: run unit | ✅ ERR-01 sem conexão mantém os dados e avisa

**C37** - Falha no meio deixa o banco como antes (ERR-02, AC 2)
Proof: run unit | ✅ ERR-02 falha no meio não muda o banco

**C38** - Versão de formato desconhecida: nada muda e aviso de atualizar (ERR-03, AC 3)
Proof: run unit | ✅ ERR-03 versão nova do arquivo pede atualizar o app

**C39** - Arquivo inválido: nada muda e "O arquivo na nuvem está danificado." (ERR-04, AC 4)
Proof: run unit | ✅ ERR-04 arquivo danificado não muda nada

**C40** - Arquivo mudou antes de gravar: lê, junta e grava sem apagar o do outro (ERR-05, AC 5)
Proof: run unit | ✅ ERR-05 arquivo mudou antes de gravar e nada se perde

**C41** - Drive sem espaço: "Seu Google Drive está sem espaço." e dados mantidos (ERR-06, AC 6)
Proof: run unit | ✅ ERR-06 Drive sem espaço avisa e mantém os dados

**C42** - Dois decks com o mesmo nome: o mais novo ganha " (cópia)" (ERR-07, AC 7)
Proof: run unit | ✅ ERR-07 nome repetido ganha cópia

**C43** - Todos os textos da sincronização em pt e en (ERR-08, AC 8)
Proof: run unit | ✅ ERR-08 textos da sincronização em pt e en

**C44** - Apagar deck inteiro ou mais de 20% dos cartões grava antes o backup e mostra a data (ERR-09, AC 9)
Proof: run unit | ✅ ERR-09 backup antes de apagar muito

**C45** - Arquivo acima de 50 MB não é baixado e nada muda (ERR-10, AC 10)
Proof: run unit | ✅ ERR-10 arquivo acima de 50 MB não é baixado

**C46** - Migração 7 → 8 mantém todos os dados e dá `uuid` único a cada linha (MRG-06, AC 6; AD-016)
Proof: run unit | ✅ MRG-06 migração 7 para 8 mantém dados e cria uuid

**C47** - Desconectar no PC revoga no Google; offline, revoga na abertura seguinte (CONN-04, AC 4; flag 5)
Proof: run unit | ✅ CONN-04 desconectar no PC revoga no Google

**C48** - O cofre guarda só refresh token, e-mail e revogação pendente (CONN-05, AC 5; flag 6)
Proof: run unit | ✅ CONN-05 cofre sem access token

**C49** - Erros guardam só o tipo, nunca token nem trecho do arquivo (ERR-01, AC 1; flag 9)
Proof: run unit | ✅ ERR-01 erro guardado sem token nem conteúdo

**C50** - `google_ids.json` fica fora do git (CONN-07, AC 7; flag 11)
Proof: `git check-ignore -q google_ids.json`

**C51** - Retorno do login só em `127.0.0.1` com `state` e PKCE conferidos (CONN-01, AC 1; flag 3)
Proof: run unit | ✅ CONN-01 retorno local confere state e PKCE

**C52** - No Linux, conectar com a conta real, ver "Conectado ao Google Drive como …", "Sincronizar agora" cria o arquivo, e a `version` sobe a cada gravação (CONN-01, CONN-02, SYNC-03, FIRST-04, ERR-05)
Proof: walk - Linux com `google_ids.json`: conectar, sincronizar duas vezes com uma revisão no meio, conferir a `version` pela API, desconectar e ver o app sumir de myaccount.google.com/permissions

**C53** - Android e Windows com a mesma conta: revisão num aparelho aparece no outro (Independent Tests, CONN-09, SYNC-01, MRG-01)
Proof: walk - no PC com Windows: build do APK e do EXE, conectar os dois, revisar no Android, abrir no Windows e ver a agenda; escrever 日 nos dois e ver a soma

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4 → Phase 5

Phase 1: T01 → T02 → T03 → T04 → T05 → T06 → T07
Phase 2: T08 → T09 → T10 → T11 → T12
Phase 3: T13 → T14 → T15 → T16
Phase 4: T17 → T18 → T19 → T20 → T21
Phase 5: T22 → T23 → T24 → T25 → T26 → T27
```

Execution is strictly sequential. Lotes previstos: fase 1 (7), fases 2-3 (9), fases 4-5 (11) → 3 sub-agentes, se o usuário aceitar.
