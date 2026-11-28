# 004 — Sincronização Design

**Spec**: `.specs/features/004-sincronizacao/spec.md` (revisão 3, 2026-11-28)
**Status**: Approved - 2026-11-28. Sincronização manual por arquivo (AD-017). A revisão 2, pelo Google Drive com login OAuth, foi implementada e retirada; o código dela fica no histórico do git (commit `a119581`).

---

## Abordagem

O app não conversa com nenhuma nuvem. Ele gera um arquivo com todo o estudo e lê um arquivo escolhido pelo usuário, juntando os dois lados. O transporte fica com o sistema: a pasta do Google Drive ou do OneDrive já sincronizada no PC, o seletor do Android (que mostra esses apps como locais), um pendrive.

| Opção | Prós | Contras | Escolha |
|---|---|---|---|
| A. Arquivo manual, junção no app | Sem login, sem cadastro em serviço externo, sem segredo no build; funciona offline e em qualquer sistema | O usuário lembra de gerar e ler | **Escolhida** (AD-017) |
| B. Google Drive com OAuth (revisão 2) | Sincroniza sozinho | Cadastro no Google Cloud, IDs fora do git, login em três sistemas, cofre de token, API que pode mudar; quem compila o app precisa do próprio cadastro | Retirada |
| C. Ler e substituir tudo | Mais simples | Perde o que o outro aparelho fez desde o último arquivo | Rejeitada |

A junção, o formato e o banco da revisão 2 continuam: só muda quem lê e grava o arquivo.

---

## Architecture Overview

As regras moram em `lib/domain/sync/`: a junção é uma função pura, `ManualSync` lê o banco, junta e aplica. A tela só chama o `SyncController`, e o seletor de arquivos fica atrás da interface `DeckFiles` (a mesma da importação de decks), que os testes trocam por um falso.

```mermaid
flowchart LR
 UI[Configurações → Sincronização] --> C[SyncController\nestado e dataRevision]
 UI --> FP[DeckFiles\nseletor do sistema]
 C --> MS[ManualSync\nexportFile / importFile]
 MS --> P[SyncFile\nler e escrever o formato]
 MS --> M[SyncMerge.merge\nfunção pura]
 MS --> B[SyncBackup\nantes de apagar muito]
 MS --> St[SyncStore\nler e aplicar no banco]
 St --> DB[(AppDatabase v8)]
 C -. dataRevision .-> Pages[telas recarregam]
```

### Gerar

1. `SyncStore.readSnapshot` lê todo o estudo numa transação.
2. `SyncFile.encode` gera o JSON (mesmo conteúdo, mesmos bytes).
3. Grava `lastExportAt`; a tela abre o seletor para salvar `diving_down_sync.json`.

### Ler

```mermaid
sequenceDiagram
 participant U as Seção
 participant C as SyncController
 participant S as ManualSync
 participant DB as Banco
 U->>U: seletor do sistema (cancelado: nada muda, SYNC-03)
 U->>C: importFile(bytes)
 C->>S: importFile(bytes)
 S->>S: acima de 50 MB? (ERR-10)
 S->>S: SyncFile.parse (ERR-03, ERR-04)
 S->>DB: readSnapshot
 S->>S: SyncMerge.merge(local, arquivo, firstSync: true)
 S->>DB: SyncBackup.beforeApply (ERR-09)
 S->>DB: apply numa transação (ERR-02)
 S->>DB: lastImportAt (SYNC-04)
 S-->>C: SyncOutcome (mudou? erro?)
 C-->>U: dataRevision sobe se mudou (SYNC-05)
```

Toda leitura usa `firstSync: true`. Sem uma conexão fixa entre dois aparelhos, cada leitura pode ser a primeira entre eles, e as regras FIRST-01 a FIRST-03 só juntam itens que o arquivo não tem com o mesmo `uuid` nem marcou como apagados. Os itens que já se conhecem seguem a regra normal.

---

## Identidade estável e schema 8

### IDs entre aparelhos

Os IDs inteiros continuam sendo a chave local. Cada linha sincronizável ganha um `uuid` (texto, único, UUID v4). O arquivo de sincronização só usa `uuid`.

| Tabela | Colunas novas | Observação |
|---|---|---|
| `Decks` | `uuid`, `updatedAt` (inteiro, ms UTC), `updatedBy` (id do aparelho) | muda ao criar, renomear e mudar o limite de novos; `catalogId` viaja junto |
| `Cards` | `uuid`, `updatedAt`, `updatedBy` | muda ao criar e editar |
| `Reviews` | `uuid` | nunca editadas; só criadas ou apagadas com o cartão |
| `Lessons` | `uuid`, `updatedAt`, `updatedBy` | as palavras (`LessonWords`, com exemplo e tradução do exemplo) viajam dentro da lição |
| `CompletedLessons` | — | `imported:<id>` passa a `imported:<uuid>`; `pack:<n>` não muda |
| `KanaQuizAttempts` | `uuid` | só criadas (DATA-04) |
| `WrittenKanji` | — | continua sendo a contagem **deste** aparelho; a escrita da 007 não muda |
| `OtherWrittenKanji` (nova) | `kanji`, `deviceId`, `count`, `lastWrittenAt` | chave (`kanji`, `deviceId`); contagens dos outros aparelhos, vindas do arquivo (DATA-01) |
| `WrittenSentences` | `uuid` | a identidade entre aparelhos é o texto (`body` já é único): Frases iguais viram uma só (DATA-02) |
| `StudyDays` | — | identidade é o dia; só união (DATA-03) |
| `Tombstones` (nova) | `entity` (`deck`/`card`/`frase`), `uuid`, `deletedAt` (ms) | chave (`entity`, `uuid`); frase usa o texto como `uuid` |
| `SyncState` (nova) | `key`, `value` | `deviceId`, `lastExportAt`, `lastImportAt`, `lastBackupAt`, `lastLesson`, `lastLessonAt` |

- `updatedAt` em ms, não `DateTimeColumn`: o drift do projeto grava datas em segundos.
- Inserts recebem `uuid` e `updatedAt` por `clientDefault`; edições escrevem `updatedAt` explicitamente.
- Deck "Lições de japonês" e cartões criados por lição usam UUID v5 (`dd:licoes:ja`; `<uuid do deck>|<frente>|<leitura>`), para dois aparelhos criarem os mesmos.
- Decks do catálogo (005) com o mesmo `catalogId` são o mesmo deck: UUID v5 de `dd:catalogo:<catalogId>`.
- Apagar deck, cartão ou Frase grava a marca na mesma transação.

### Lição do Continuar (DATA-05)

Hoje fica no `SharedPreferences` (`LastLessonStore`, chave `lastOpenedLesson`) junto das Configurações. Passa para `SyncState` como `lastLesson` (chave da lição) e `lastLessonAt` (ms); o `LastLessonStore` lê e grava ali, e a migração copia o valor que estiver nas preferências. Vale o de maior `lastLessonAt`.

### Migração 7 → 8

Segue o padrão de `_migrateTo2` (`alterTable` com `columnTransformer`, `lib/data/database.dart:147`): `uuid` ← expressão SQL que gera UUID v4 por linha (randomblob), `updatedAt` ← `createdAt * 1000`, `updatedBy` ← `'migracao'`, chaves `imported:<id>` → `imported:<uuid>`, decks do catálogo recebem o UUID v5 do `catalogId`. Cria `OtherWrittenKanji`, `Tombstones`, `SyncState` e índices únicos nos `uuid`. Teste com um banco real no schema 7.

### Marcas de apagado

- Decks, cartões e Frases. Revisões somem com o cartão; lições importadas não se apagam no app hoje.
- A marca de deck cobre os cartões e revisões dele (MRG-05), inclusive os criados depois no outro aparelho.
- Frase salva de novo depois de apagada (`savedAt` > `deletedAt`) volta: é uma criação nova, não uma edição.
- As marcas ficam no arquivo; a única limpeza é descartar marca de cartão cujo deck também tem marca (~80 bytes por marca).

---

## Formato do arquivo (versão 1)

`diving_down_sync.json`, salvo onde o usuário escolher. JSON aberto como o exportado (AD-003), com `tipo`. Listas ordenadas pela identidade e chaves em ordem fixa: o mesmo conteúdo gera os mesmos bytes (MRG-08).

```json
{
 "tipo": "sincronizacao",
 "versao_formato": 1,
 "gravado_por": "6b1f…",
 "decks": [ { "id": "0f8c…", "nome": "Japonês N5", "idioma": "ja", "limite_novos": 20, "catalogo": null,
 "criado_em": "2026-11-01T12:00:00Z", "alterado_em": 1762000000000, "alterado_por": "6b1f…" } ],
 "cartoes": [ { "id": "a1d2…", "deck": "0f8c…", "frente": "今日", "verso": "hoje", "leitura": "きょう",
 "criado_em": "…", "alterado_em": 1762000000000, "alterado_por": "6b1f…" } ],
 "revisoes": [ { "id": "77e0…", "cartao": "a1d2…", "resposta": "bom", "treino": false, "data": "2026-11-02T08:15:00Z" } ],
 "licoes": [ { "id": "c3b4…", "titulo": "Lição do Claude", "idioma": "ja", "criado_em": "…", "alterado_em": 1762000000000,
 "alterado_por": "6b1f…", "palavras": [ { "escrita": "今日", "kana": "きょう", "traducao": "hoje",
 "exemplo": null, "traducao_exemplo": null } ] } ],
 "licoes_concluidas": [ { "licao": "pack:3", "em": "2026-11-05T20:00:00Z" } ],
 "escrita": [ { "kanji": "日", "aparelho": "6b1f…", "vezes": 2, "ultima": "2026-11-20T10:00:00Z" } ],
 "frases": [ { "texto": "今日はいい天気", "salva_em": "2026-11-21T09:00:00Z" } ],
 "dias_estudados": [ "2026-11-20", "2026-11-21" ],
 "quiz_kana": [ { "id": "5d1e…", "kana": "あ", "certo": true, "em": "2026-11-13T18:00:00Z" } ],
 "ultima_licao": { "licao": "pack:3", "em": 1762000000000 },
 "apagados": [ { "tipo": "deck", "id": "9e9e…", "em": 1762100000000 } ]
}
```

- `resposta` usa `gradeFileNames` (`errei`, `dificil`, `bom`, `facil`), como o exportado.
- Configurações e lembrete não entram (MRG-09): o teste confere que as chaves do arquivo são só as acima.
- **Validação** (`SyncFile.parse`, mesmo estilo do `ImportService._parse`): JSON inválido, `tipo` diferente, campo obrigatório ausente, `id` repetido, referência a item inexistente e sem marca, resposta desconhecida, data inválida → `SyncFileError.damaged` (ERR-04). `versao_formato` > 1 → `SyncFileError.newerVersion` (ERR-03). Nada é gravado.

---

## Junção (`SyncMerge.merge`)

Função pura: `MergeResult merge(SyncDocument local, SyncDocument? remote, {required String deviceId, required bool firstSync})`. Não lê relógio nem banco.

1. **Primeira sincronização** (este aparelho nunca gravou neste arquivo, ou conectou de novo): para itens locais cujo `uuid` não está no remoto nem nas marcas remotas — deck com o mesmo nome normalizado (`DeckService.normalizeName`) e idioma usa o `uuid` remoto (FIRST-01); nesses decks, cartão com frente, verso e leitura iguais usa o `uuid` remoto e leva as revisões; revisões desse cartão com mesma data ao segundo, resposta e treino viram uma (o mesmo arquivo exportado importado nos dois) (FIRST-02); lição importada com o mesmo título normalizado e as mesmas palavras na ordem usa o `uuid` remoto e a chave `imported:` acompanha (FIRST-03).
2. **Marcas**: união (fica a mais antiga). Apagar vence editar (MRG-04); some deck marcado, cartão marcado ou de deck marcado, revisão de cartão que sumiu (MRG-05), Frase marcada salva antes da marca.
3. **Decks, cartões, lições**: mesmo `uuid` → versão inteira com maior `alterado_em`; empate → maior `alterado_por` (MRG-03). Só de um lado → entra (MRG-06).
4. **Revisões e quiz de kana**: união por `uuid` (MRG-01, DATA-04).
5. **Lições concluídas**: união por chave, data mais antiga (MRG-07).
6. **Escrita** (DATA-01): a linha do próprio aparelho vem sempre do banco local; as dos outros aparelhos vêm do remoto (por `aparelho`, maior `vezes` vence se repetida). O histórico mostra, por kanji, a soma de `vezes` de todos os aparelhos e a maior `ultima`. Como cada aparelho só escreve a própria linha, nada é contado duas vezes.
7. **Frases** (DATA-02): união por texto, menor `salva_em`.
8. **Dias estudados** (DATA-03): união. A sequência e o recorde continuam saindo de `StudyDays` (`lib/domain/stats/study_days.dart`).
9. **Última lição** (DATA-05): maior `em`.
10. **Nome repetido** (ERR-07): o deck de `criado_em` mais recente (empate: maior `uuid`) recebe `ImportService.freeNameBy` (" (cópia)"), com `alterado_em` = maior do par + 1.
11. **Compactação** das marcas.

`MergeResult` traz o documento final e as mudanças para o banco: `upserts`, `deletes`, `remaps`. Juntar o resultado com ele mesmo não muda nada (MRG-08).

**Agenda (MRG-02)**: a agenda continua saindo do histórico; o desempate de `Scheduler.fromHistory` passa de `id` para `uuid` (`lib/domain/scheduler.dart:55`).

---

## Aplicar no banco (`SyncStore`)

- `readSnapshot` lê tudo numa transação e devolve um `SyncDocument`.
- `apply(MergeResult)` roda **uma** transação (ERR-02), cada mudança condicional ao estado atual da linha (o usuário pode estudar enquanto o arquivo é lido): upsert só se a linha não existe e não tem marca, ou se o `updatedAt` que chega é maior; delete apaga filhos e grava marca; remap troca o `uuid` e a chave em `CompletedLessons`; revisões e quiz entram se não existem; `OtherWrittenKanji` é substituída pelas linhas dos outros aparelhos.
- Mudança local feita durante a leitura entra no próximo arquivo gerado.

## Controle (`SyncController`)

- `ChangeNotifier` com `busy`, `lastExportAt`, `lastImportAt`, `lastBackupAt` e `dataRevision`.
- `exportFile` e `importFile` marcam `busy` enquanto rodam; a seção desliga os dois botões nesse tempo.
- **SYNC-05**: quando `apply` muda alguma linha, `dataRevision` sobe; as telas que mostram dados (Início, Decks, Cartões, Lições, Kana, Escrever/histórico, Estatísticas) escutam pelo `DataRevisionScope` e chamam o `load` que já têm.

---

## Code Reuse Analysis

| Component | Location | How to Use |
|---|---|---|
| `DeckFiles` / `FilePickerDeckFiles` | `lib/ui/decks_page.dart` | Seletor para salvar e abrir, igual à importação de decks |
| `ImportService.freeNameBy` | `lib/domain/import_service.dart` | " (cópia)" do ERR-07 |
| `DeckService.normalizeName` | `lib/domain/deck_service.dart` | Comparar nomes no FIRST-01 e ERR-07 |
| `ExportService.exportDeck` | `lib/domain/export_service.dart` | Backup do ERR-09 |
| `gradeFileNames` | `lib/domain/export_service.dart` | Nome das respostas no arquivo |
| `StudyDays` | `lib/domain/stats/study_days.dart` | Sequência e recorde a partir dos dias juntados |
| `WritingHistoryService` | `lib/domain/writing/writing_history_service.dart` | Soma `WrittenKanji` + `OtherWrittenKanji` |
| `test/ui/app_harness.dart` | testes | Monta o app com o `SyncController` real e banco em memória |

---

## Components

### SyncFile
- **Purpose**: Ler e escrever o formato versão 1.
- **Location**: `lib/domain/sync/sync_file.dart`
- **Interfaces**: `SyncDocument parse(String text)` (lança `SyncFileError`), `String encode(SyncDocument doc)`

### SyncMerge
- **Purpose**: Juntar o aparelho e o arquivo (MRG, FIRST, DATA, ERR-07).
- **Location**: `lib/domain/sync/sync_merge.dart`
- **Interfaces**: `MergeResult merge(SyncDocument local, SyncDocument? remote, {required String deviceId, required bool firstSync})`

### SyncStore
- **Purpose**: Ler o banco como `SyncDocument` e aplicar `MergeResult` numa transação.
- **Location**: `lib/domain/sync/sync_store.dart`
- **Interfaces**: `readSnapshot`, `apply(MergeResult)` → `bool` (mudou algo), get/set de `SyncState`

### SyncBackup
- **Purpose**: Backup do ERR-09 antes de uma junção que apaga muito.
- **Location**: `lib/domain/sync/sync_backup.dart`
- **Interfaces**: `Future<bool> beforeApply(MergeResult r)` (grava em `<suporte do app>/backups_sincronizacao/<data>/`; mantém 3 pastas)

### ManualSync
- **Purpose**: Gerar e ler o arquivo.
- **Location**: `lib/domain/sync/manual_sync.dart`
- **Interfaces**: `Future<String> exportFile()`, `Future<SyncOutcome> importFile(List<int> bytes)`; `SyncError.damaged | newerVersion`

### SyncController
- **Location**: `lib/domain/sync/sync_controller.dart`
- **Interfaces**: `restore`, `exportFile`, `importFile`, getters de estado, `dataRevision`

### Seção Sincronização
- **Location**: `lib/ui/sync_section.dart`, usada por `lib/ui/settings_page.dart`
- **Mostra**: o título, um texto curto de como levar o arquivo (SYNC-06), "Gerar arquivo de sincronização" com "Último arquivo gerado: …", "Ler arquivo de sincronização" com "Último arquivo lido: …", o resultado da última ação e "Backup salvo antes de sincronizar: …".

---

## Onde cada critério é provado

| Critérios | Camada | Teste |
|---|---|---|
| MRG-01..08, FIRST-01..03, DATA-01..05, ERR-07 | `SyncMerge` (puro) | `test/domain/sync/sync_merge_test.dart`, `sync_merge_first_test.dart`, `sync_merge_data_test.dart` |
| SYNC-08, MRG-09 | `SyncFile` | `test/domain/sync/sync_file_test.dart` |
| ERR-02 | `SyncStore` | `test/domain/sync/sync_store_test.dart` |
| SYNC-01, FIRST-04, MRG-08, ERR-03, ERR-04, ERR-09, ERR-10 | `ManualSync` com banco em memória | `test/domain/sync/manual_sync_test.dart` |
| Dois aparelhos (Independent Tests) | dois `AppDatabase` em memória e uma pasta compartilhada falsa | `test/domain/sync/two_devices_test.dart` |
| MRG-02 | `Scheduler` com revisões de dois aparelhos | `test/domain/scheduler_test.dart` |
| SYNC-01..04, ERR-04, ERR-08 | widget tests com seletor falso | `test/ui/sync_settings_test.dart` |
| SYNC-05 | widget tests com a tela aberta | `test/ui/sync_refresh_test.dart` |
| SYNC-06, ERR-08 | textos em pt e en | `test/l10n/sync_l10n_test.dart` |

O seletor real de cada sistema só passa no teste manual: Linux, Windows e Android.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
|---|---|---|
| Seletor cancelado | Nada é lido nem gravado | Nenhuma mensagem (SYNC-03) |
| Arquivo com versão maior | `SyncFileError.newerVersion` | "O arquivo é de uma versão mais nova do app. Atualize o app." (ERR-03) |
| Arquivo inválido, de outro tipo ou bytes que não são UTF-8 | `SyncFileError.damaged` | "Este arquivo não é um arquivo de sincronização válido." (ERR-04) |
| Arquivo acima de 50 MB | Não é lido | Mesma mensagem do ERR-04 (ERR-10) |
| Junção apaga um deck ou mais de 20% dos cartões | `SyncBackup` grava antes o exportado de cada deck afetado | "Backup salvo antes de sincronizar: …" (ERR-09) |
| Falha no meio da transação | Rollback | Dados como antes (ERR-02) |
| Revisão de um cartão que a leitura acabou de apagar | `ReviewService.record` não grava se o cartão não existe | A sessão segue |

---

## Segurança

| # | Risco | Tratamento | Prova |
|---|---|---|---|
| 1 | Arquivo adulterado ou corrompido | Validação completa do `SyncFile.parse` antes de mudar qualquer dado (ERR-03, ERR-04) | `sync_file_test.dart`, `manual_sync_test.dart` |
| 2 | Arquivo que apaga tudo | Backup do ERR-09 antes de aplicar; restaurar = Importar o exportado | `manual_sync_test.dart`, `sync_backup_test.dart` |
| 3 | Arquivo gigante trava o celular | Acima de 50 MB não é lido (ERR-10) | `manual_sync_test.dart` |
| 4 | Conteúdo em mensagens e logs | O resultado guarda só o tipo do erro; nenhum `print` no código de sincronização | `grep` de `print(` em `lib/domain/sync` vazio |
| 5 | Arquivo legível na pasta da nuvem do usuário | Aceito: só dados de estudo em formato aberto (AD-003) | — |
| 6 | Segredos no repositório aberto | Não há: o app não usa login nem chave de serviço para sincronizar (AD-015, AD-017) | — |

---

## Risks & Concerns

| Concern | Impact | Mitigation |
|---|---|---|
| O usuário esquece de gerar ou de ler | Aparelhos desatualizados | A seção mostra a data do último arquivo gerado e lido; ler é sempre seguro (junta, não substitui) |
| Ler um arquivo antigo | Nada se perde: a versão mais recente de cada item vence e as revisões se somam | Junção por `updatedAt` e marcas de apagado |
| Relógios diferentes entre aparelhos | Empate apertado decidido pelo relógio | Aceito na spec |
| Tamanho do arquivo: ~130 bytes por revisão | Lento no celular com dezenas de milhares de revisões | Limite de 50 MB; acima de 10 MB, versão 2 compacta do formato |

---

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Transporte | Arquivo escolhido pelo usuário | AD-017 |
| Seletor | `file_picker` atrás de `DeckFiles` | Já usado na importação; Android mostra Drive e OneDrive como locais |
| IDs | `uuid` 4.6.0, v4 e v5 | v5 dá o mesmo ID ao deck das lições e aos decks do catálogo |
| Escrita por aparelho | Linha por aparelho, soma na tela | Soma sem contar duas vezes (DATA-01) |
| Atualizar telas | `dataRevision` no `SyncController` | Só dispara quando a leitura muda dados |

> AD-016: itens sincronizáveis têm `uuid` estável e `updatedAt` em ms; apagar grava marca; dados de estudo não ficam no `SharedPreferences`. Toda feature futura que cria dados do usuário segue.
