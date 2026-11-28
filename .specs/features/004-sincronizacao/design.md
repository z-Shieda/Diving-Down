# 004 — Sincronização Design

**Spec**: `.specs/features/004-sincronizacao/spec.md` (revisão aprovada em 2026-11-27)
**Status**: Approved - 2026-11-27 - (revisão para Google Drive, Linux, dados novos e segurança; o rascunho de 2026-11-12 para o OneDrive está em 14114c4)

---

## Abordagens

Duas decisões novas, porque o Google não funciona como a Microsoft: o login no Android e a gravação sem conflito. A recomendação vem primeiro. Todas entregam o mesmo escopo do spec.

### Login do Google

| | A. `google_sign_in` no Android + `oauth2` com retorno local no PC (**recomendada**) | B. `oauth2` com navegador em todos os sistemas | C. Código de dispositivo (digitar um código) |
|---|---|---|---|
| Android | `google_sign_in` 7.2.0 (do flutter.dev, usa o Credential Manager do Android): o usuário escolhe a conta numa folha do sistema; o app pede o escopo `drive.appdata` com `authorizationClient` | Navegador + esquema próprio: o Google está desativando o retorno por esquema próprio e por `127.0.0.1` nos clientes do tipo Android (guia "Loopback IP Address flow Migration") | Funciona, mas digitar código é pior (CONN-01 pede "abrir o login") |
| Windows e Linux | `oauth2` 2.0.5 com PKCE; o app escuta em `http://127.0.0.1:<porta>` (`dart:io`) e o Google volta para ele; cliente do tipo "App para computador", que o Google mantém com retorno local | Igual à A | Funciona |
| Cadastro no Google | 3 IDs: cliente Android (pacote + SHA-1 da assinatura), cliente Web (exigido pelo `google_sign_in` como `serverClientId`) e cliente de computador | 1 ou 2 IDs | 1 ID; **não confirmei** se o fluxo de dispositivo aceita `drive.appdata` |
| Risco | SHA-1 errado faz o Android responder "cancelado" sem dizer o motivo (README do `google_sign_in_android`) | Política do Google contra; pode parar de funcionar | Escopo incerto |

**Recomendação: A.** É o caminho que o Google mantém em cada sistema. O risco do SHA-1 fica no passo a passo e no walk.

### Gravar sem apagar o que o outro aparelho gravou (ERR-05)

A Drive API v3 não tem gravação condicional: o `etag` e o `If-Match` da v2 sumiram na v3 (pesquisa abaixo). O desenho de 2026-11-12 contava com `If-Match` do OneDrive.

| | A. Arquivo único + conferir a versão antes de gravar (**recomendada**) | B. Um arquivo por aparelho |
|---|---|---|
| Como funciona | Lê o `version` do arquivo logo antes de gravar; mudou → baixa, junta e confere de novo (até 3 vezes) | Cada aparelho grava só `aparelho-<id>.json` com o estado inteiro dele e lê os dos outros |
| Janela de corrida | Fração de segundo entre a conferência e a gravação | Nenhuma |
| Se a corrida acontecer | Nada se perde de vez: o aparelho sobrescrito ainda tem tudo no banco e manda de novo na sincronização seguinte (a junção é idempotente, MRG-08) | — |
| Spec | Atende SYNC-08 como está | **Muda o spec**: SYNC-08 diz "um único arquivo" |
| Tamanho | Um arquivo | N arquivos quase iguais, baixados todos a cada vez |

**Recomendação: A.** Uma usuário com dois ou três aparelhos quase nunca sincroniza dois na mesma fração de segundo, e mesmo assim o dado volta na rodada seguinte. B fica de reserva se o walk mostrar o contrário.

---

## Architecture Overview

As regras moram em `lib/domain/sync/`: a junção é uma função pura, o serviço conversa com o banco e com duas interfaces (`CloudAuth` e `CloudFile`) que os testes trocam por falsos. O Google Drive é a primeira implementação delas; o OneDrive entra depois com outra implementação das mesmas interfaces, sem mudar a junção nem o formato (CONN-07, SYNC-08). As telas só chamam o `SyncController`.

```mermaid
flowchart LR
 UI[Configurações → Sincronização] --> C[SyncController\numa de cada vez]
 T[Gatilhos: abrir o app, fim de revisão, lição ou atividade] --> C
 C --> S[SyncService.syncOnce]
 S --> A[CloudAuth\nGoogleAuth: google_sign_in no Android, oauth2 no PC]
 S --> F[CloudFile\nDriveCloudFile: appDataFolder]
 S --> St[SyncStore\nler e aplicar no banco]
 S --> M[SyncMerge.merge\nfunção pura]
 S --> P[SyncFile\nler e escrever o formato]
 St --> DB[(AppDatabase v8)]
 A --> K[TokenStore\nflutter_secure_storage, só no PC]
 C -. dataRevision .-> Pages[telas recarregam]
```

### Fluxo de uma sincronização

```mermaid
sequenceDiagram
 participant C as SyncController
 participant S as SyncService
 participant A as CloudAuth
 participant F as CloudFile
 participant DB as Banco
 C->>S: syncOnce
 S->>A: accessToken
 A-->>S: token (renova se preciso)
 S->>F: stat
 F-->>S: id + version, ou "não existe"
 S->>DB: lerSnapshot
 alt version igual à da última sincronização
 Note over S: a nuvem não mudou: o banco já contém a junção
 else version diferente
 S->>F: download
 S->>S: SyncFile.parse (ERR-03, ERR-04)
 end
 S->>S: SyncMerge.merge(local, remoto)
 alt documento novo diferente do último enviado
 S->>F: stat de novo
 alt version mudou desde a leitura
 S->>S: volta ao download (até 3 vezes, ERR-05)
 else igual
 S->>F: upload(bytes)
 end
 end
 Note over S,DB: só depois do envio dar certo (ou sem nada a enviar), ERR-01
 S->>DB: aplicar mudanças numa transação (ERR-02)
 S->>DB: guardar version, hash, data (SYNC-04)
 S-->>C: resultado (mudou dados? erro?)
```

---

## Identidade estável e schema 8

### IDs entre aparelhos

Os IDs inteiros continuam sendo a chave local. Cada linha sincronizável ganha um `uuid` (texto, único, UUID v4). O arquivo da nuvem só usa `uuid`.

| Tabela | Colunas novas | Observação |
|---|---|---|
| `Decks` | `uuid`, `updatedAt` (inteiro, ms UTC), `updatedBy` (id do aparelho) | muda ao criar, renomear e mudar o limite de novos; `catalogId` viaja junto |
| `Cards` | `uuid`, `updatedAt`, `updatedBy` | muda ao criar e editar |
| `Reviews` | `uuid` | nunca editadas; só criadas ou apagadas com o cartão |
| `Lessons` | `uuid`, `updatedAt`, `updatedBy` | as palavras (`LessonWords`, com exemplo e tradução do exemplo) viajam dentro da lição |
| `CompletedLessons` | — | `imported:<id>` passa a `imported:<uuid>`; `pack:<n>` não muda |
| `KanaQuizAttempts` | `uuid` | só criadas (DATA-04) |
| `WrittenKanji` | — | continua sendo a contagem **deste** aparelho; a escrita da 007 não muda |
| `OtherWrittenKanji` (nova) | `kanji`, `deviceId`, `count`, `lastWrittenAt` | chave (`kanji`, `deviceId`); contagens dos outros aparelhos, vindas da nuvem (DATA-01) |
| `WrittenSentences` | `uuid` | a identidade entre aparelhos é o texto (`body` já é único): Frases iguais viram uma só (DATA-02) |
| `StudyDays` | — | identidade é o dia; só união (DATA-03) |
| `Tombstones` (nova) | `entity` (`deck`/`card`/`frase`), `uuid`, `deletedAt` (ms) | chave (`entity`, `uuid`); frase usa o texto como `uuid` |
| `SyncState` (nova) | `key`, `value` | `deviceId`, `cloud` (`google`), `lastVersion`, `lastFileId`, `lastUploadHash`, `lastSyncAt`, `lastError` |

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

## Formato do arquivo na nuvem (versão 1)

`diving_down_sync.json` na `appDataFolder` do Drive. JSON aberto como o exportado (AD-003), com `tipo`. Listas ordenadas pela identidade e chaves em ordem fixa: o mesmo conteúdo gera os mesmos bytes (MRG-08). É o mesmo arquivo para qualquer nuvem.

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
- `apply(MergeResult)` roda **uma** transação (ERR-02), cada mudança condicional ao estado atual da linha (o usuário pode estudar durante a sincronização, SYNC-06): upsert só se a linha não existe e não tem marca, ou se o `updatedAt` que chega é maior; delete apaga filhos e grava marca; remap troca o `uuid` e a chave em `CompletedLessons`; revisões e quiz entram se não existem; `OtherWrittenKanji` é substituída pelas linhas dos outros aparelhos.
- Mudança local durante a sincronização sobe na próxima rodada (o `SyncController` roda de novo quando houve pedido durante a execução).

## Serviço (`SyncService.syncOnce`)

1. Sem conta → nada. Token recusado → `SyncOutcome.needsLogin` (CONN-06).
2. `stat`. Não existe → remoto vazio, criação (FIRST-04). `version` igual a `lastVersion` → não baixa. Senão baixa e valida.
3. Junta e codifica. O banco ainda não muda.
4. Hash igual a `lastUploadHash` e `version` sem mudança → não envia: backup (ERR-09), aplica e vai ao passo 7.
5. `stat` de novo; `version` mudou → volta ao passo 2, até 3 vezes (ERR-05); na quarta, erro de conexão. Igual → envia (`create` ou `update`) e apaga os arquivos repetidos.
6. Envio deu certo → backup (ERR-09) e aplica a junção numa transação (ERR-02).
7. Grava `lastVersion` (a que o upload devolve), `lastUploadHash`, `lastSyncAt`, limpa `lastError` (SYNC-04).

**Dois arquivos com o mesmo nome**: o Drive aceita nomes repetidos, e dois aparelhos podem criar o arquivo ao mesmo tempo na primeira vez. O `stat` lista todos; o serviço junta os conteúdos, grava no de `createdTime` mais antigo e apaga os outros.

**Falha da nuvem antes de gravar no banco**: a junção só entra no banco depois que o envio deu certo (decisão do usuário no F1: "Só aplicar depois de enviar"). Sem conexão ou sem espaço em qualquer etapa (`stat`, `download`, `create`/`update`), o banco do aparelho fica exatamente como estava e a tela mostra ERR-01 ou ERR-06. Se o envio dá certo e o `apply` falha, `lastVersion` não muda: a rodada seguinte baixa o arquivo enviado, junta de novo e aplica (MRG-08 torna isso seguro).

## Controle (`SyncController`)

- `ChangeNotifier` com `status` (`disconnected`, `idle`, `running`, `needsLogin`), `cloud`, `account` (e-mail), `lastSyncAt`, `lastError`, `dataRevision`.
- `request` (SYNC-07): se nada roda, roda; se roda, marca "mais uma" e devolve o mesmo `Future`; ao terminar roda **uma** vez mais.
- Gatilhos: `main.dart` depois de restaurar a conta (SYNC-01, CONN-05); fim da revisão, conclusão de lição e o fim de cada atividade - fala, ouvir, digitar, escrita, quiz de kana (SYNC-02). As atividades já chamam `StudyDays.markToday` (012) a cada resposta; o gatilho não vai nesse ponto, e sim no fim (decisão do usuário no F3: "No fim da atividade"): fala, ouvir e digitar pedem **uma** vez quando a rodada termina, depois de gravada a última resposta; a escrita pede uma vez quando a sessão termina (a aba Escrever deixa de ser a atual, ou a tela fecha) e só se algum kanji entrou no histórico. O callback `onStudied` chega pela raiz do app (`StudiedScope`). O botão (SYNC-03) espera e mostra "Sincronizado.".
- **SYNC-05**: quando `apply` muda alguma linha, `dataRevision` sobe; as telas que mostram dados (Início, Decks, Cartões, Lições, Kana, Escrever/histórico, Estatísticas) escutam e chamam o `load` que já têm.

---

## Login e token

**Sem senha do app**: o usuário nunca cria nem digita senha no Diving Down. Ela entra uma vez por aparelho com a conta Google (no Android, só toca na conta), e depois o app fica conectado sozinho (CONN-05); estudar não ganha nenhum passo. O `client_secret` abaixo é um dado fixo do cadastro do app, dentro do código, invisível para ela, e o token fica guardado em silêncio no cofre do sistema.

### Escopos e cliente

- Escopos: `https://www.googleapis.com/auth/drive.appdata`, `openid`, `email`. Os três são não sensíveis: o projeto pode ir "Em produção" sem verificação, e o login não expira a cada 7 dias (pesquisa de 2026-11-12 em `context.md`).
- E-mail para "Conectado ao Google Drive como …": no Android vem do `GoogleSignInAccount.email`; no PC, do `id_token` (campo `email`) devolvido na troca do código.

### Android (`google_sign_in` 7.2.0)

- `GoogleSignIn.instance.initialize(serverClientId: <ID do cliente Web>)`; `authenticate` no toque de "Conectar" (CONN-01); depois `authorizationClient.authorizeScopes([drive.appdata])` (precisa vir de um toque do usuário, doc. do pacote).
- `accessToken`: `authorizationClient.authorizationForScopes(.)` sem interface; nulo → `needsLogin` (CONN-06). O Android guarda a sessão; o app guarda só que está conectado.
- CONN-05: `attemptLightweightAuthentication` ao abrir.
- Desconectar: `disconnect`, que já revoga o acesso deste app no Google.
- Cancelar ou erro de configuração chegam como `GoogleSignInException` (`canceled`) → CONN-03.

### Windows e Linux (`oauth2` 2.0.5)

- `AuthorizationCodeGrant(clientId, https://accounts.google.com/o/oauth2/v2/auth, https://oauth2.googleapis.com/token, secret: <segredo do cliente de computador>, codeVerifier: <gerado>)`. O Google trata app de computador como cliente público e pede PKCE; relatos no fórum do Google dizem que a troca falha sem o `client_secret` mesmo com PKCE, então ele vai junto (não é segredo de verdade num app instalado, doc. "OAuth 2.0 for Desktop Apps").
- Retorno: `HttpServer.bind` em `127.0.0.1` porta 0; URL de retorno `http://127.0.0.1:<porta>`; a página responde "Pode voltar ao app"; o `state` é conferido; `access_type=offline` e `prompt=consent` para vir o refresh token. Espera de até 5 minutos; "Cancelar" na tela → CONN-03.
- Token: `flutter_secure_storage` 11.2.0 (Windows: arquivo cifrado com a chave no Gerenciador de Credenciais; Linux: `libsecret`, o chaveiro do GNOME). Guarda `refreshToken`, `accessToken`, `expiration` e o e-mail. Refresh recusado (`invalid_grant`) → `needsLogin`.
- Interface `AuthRedirect` (`Future<Uri> waitFor(Uri authorizeUrl)`) com o servidor local e um falso nos testes.
- **Desconectar revoga** (CONN-04): `signOut` chama `POST https://oauth2.googleapis.com/revoke` com o refresh token, para o Google invalidar a chave e qualquer cópia dela, e só então apaga o token do cofre. Sem internet: apaga o token do aparelho, guarda o refresh token num item `pendingRevoke` do cofre e tenta revogar na próxima vez que o app abrir com conexão; a desconexão não espera. Teste: o `http` falso recebe o `revoke` com o token certo; offline, o `revoke` sai na abertura seguinte.

---

## Google Drive (REST v3, `http` 1.6.0)

Interface `CloudFile`, implementação `DriveCloudFile`:

| Método | Chamada |
|---|---|
| `stat` | `GET https://www.googleapis.com/drive/v3/files?spaces=appDataFolder&q=name='diving_down_sync.json' and trashed=false&fields=files(id,version,createdTime,size)` |
| `download(id)` | `GET ./drive/v3/files/<id>?alt=media` |
| `create(bytes)` | `POST https://www.googleapis.com/upload/drive/v3/files?uploadType=multipart&fields=id,version` com metadados `{name, parents:["appDataFolder"]}` |
| `update(id, bytes)` | `PATCH https://www.googleapis.com/upload/drive/v3/files/<id>?uploadType=media&fields=id,version` |
| `delete(id)` | `DELETE ./drive/v3/files/<id>` (só para duplicados) |

- `version` é o número que o Drive aumenta a cada mudança do arquivo; é a base da conferência do ERR-05. **A confirmar na tarefa da Drive**: que ele sobe a cada `PATCH` de conteúdo (teste contra a API real no walk).
- Erros: 401 → renova o token uma vez; 403 `storageQuotaExceeded` → ERR-06; 403 `rateLimitExceeded`/`userRateLimitExceeded`, 429, 5xx, sem rede, tempo esgotado → ERR-01; outros → ERR-01.
- Pasta oculta: a `appDataFolder` não aparece no Drive do usuário; ele vê o espaço usado em Drive → Configurações → Gerenciar apps. O arquivo só é legível fora do app baixando pela API — aceito: SYNC-08 pede o formato aberto, e o mesmo conteúdo é o arquivo exportado (001).

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
|---|---|---|
| `ImportService.freeNameBy` | `lib/domain/import_service.dart` | " (cópia)" do ERR-07 |
| `DeckService.normalizeName` | `lib/domain/deck_service.dart` | Comparar nomes no FIRST-01 e ERR-07 |
| `gradeFileNames` | `lib/domain/export_service.dart` | Nome das respostas no arquivo |
| Validação do `_parse` | `lib/domain/import_service.dart` | Estilo de `SyncFile.parse` |
| `StudyDays` | `lib/domain/stats/study_days.dart` | Sequência e recorde a partir dos dias juntados; ponto do gatilho das atividades |
| `WritingHistoryService` | `lib/domain/writing/writing_history_service.dart` | Passa a somar `WrittenKanji` + `OtherWrittenKanji` |
| `LastLessonStore` | `lib/data/last_lesson_store.dart` | Passa a ler e gravar em `SyncState` |
| `isDesktop` | `lib/ui/platform_kind.dart` (015) | Escolher login do Android ou do PC |
| `RuleError` / l10n | `lib/domain/rule_error.dart`, `lib/l10n/` | Textos em pt e en (ERR-08) |
| Padrão de migração | `lib/data/database.dart:147` | `alterTable` com `columnTransformer` |
| Injeção pela raiz | `lib/ui/app.dart` | `SyncController` e falsos nos testes |
| `test/ui/app_harness.dart` | testes | Montar o app com falsos |

### Integration Points

| System | Integration Method |
|---|---|
| Banco | Schema 8; inserts carimbam `uuid`/`updatedAt`; apagar grava marca |
| Telas | `SettingsPage` ganha "Sincronização"; telas de dados escutam `dataRevision`; revisão, lição e atividades pedem sincronização |
| Android | `google_sign_in`; permissão `INTERNET` no manifest principal (hoje só no debug) |
| Windows | Nada no `runner`; retorno local em Dart; build pede as ATL do C++ (`flutter_secure_storage`) |
| Linux | `libsecret-1-dev` no build (apt, o usuário roda com sudo) e um chaveiro na sessão (GNOME já tem) |

---

## Components

### SyncFile
- **Purpose**: Ler e escrever o formato versão 1.
- **Location**: `lib/domain/sync/sync_file.dart`
- **Interfaces**: `SyncDocument parse(String text)` (lança `SyncFileError`), `String encode(SyncDocument doc)`

### SyncMerge
- **Purpose**: Juntar local e remoto (MRG, FIRST, DATA, ERR-07).
- **Location**: `lib/domain/sync/sync_merge.dart`
- **Interfaces**: `MergeResult merge(SyncDocument local, SyncDocument? remote, {required String deviceId, required bool firstSync})`

### SyncStore
- **Purpose**: Ler o banco como `SyncDocument` e aplicar `MergeResult` numa transação.
- **Location**: `lib/domain/sync/sync_store.dart`
- **Interfaces**: `readSnapshot`, `apply(MergeResult)` → `bool` (mudou algo), get/set de `SyncState`

### SyncBackup
- **Purpose**: Backup do ERR-09 antes de uma junção que apaga muito.
- **Location**: `lib/domain/sync/sync_backup.dart`
- **Interfaces**: `Future<bool> beforeApply(MergeResult r)` (grava se passar do limite; mantém 3 pastas)
- **Reuses**: `ExportService.exportDeck`

### CloudFile / DriveCloudFile
- **Purpose**: O arquivo na pasta do app.
- **Location**: `lib/domain/sync/cloud_file.dart` (interface), `lib/data/drive_cloud_file.dart`
- **Interfaces**: `stat` → `List<CloudStat>` (id, version, createdTime, size), `download(id)`, `create(bytes)` / `update(id, bytes)` → nova `version`, `delete(id)`; lança `CloudError(kind: noSpace | unauthorized | offline)`
- **Teste**: `test/support/fake_cloud_file.dart` em memória, `version` que sobe a cada gravação, gancho "outro aparelho grava entre a leitura e a gravação", duplicados e falhas programadas

### CloudAuth / GoogleAuth
- **Purpose**: Login, token válido, sair.
- **Location**: `lib/domain/sync/cloud_auth.dart` (interface), `lib/data/google_auth_android.dart`, `lib/data/google_auth_desktop.dart`, `lib/data/auth_redirect.dart`
- **Interfaces**: `restore` → `Account?`, `signIn` (lança `AuthCancelled`/`AuthFailed`), `accessToken` (lança `AuthExpired`), `signOut`
- **Dependencies**: `google_sign_in` (Android), `oauth2` + `http` + `url_launcher` + `flutter_secure_storage` (PC)

### SyncService
- **Location**: `lib/domain/sync/sync_service.dart`
- **Interfaces**: `Future<SyncOutcome> syncOnce`

### SyncController
- **Location**: `lib/domain/sync/sync_controller.dart`
- **Interfaces**: `connect(cloud)`, `disconnect`, `request`, getters de estado, `dataRevision`

### Seção Sincronização
- **Location**: `lib/ui/sync_section.dart`, usada por `lib/ui/settings_page.dart`
- **Mostra**: desconectado → um botão por nuvem disponível (nesta versão só "Conectar ao Google Drive", CONN-07); conectado → "Conectado ao Google Drive como <e-mail>", "Sincronizar agora", "Última sincronização: …", último erro, "Desconectar" com confirmação, "Entre de novo no Google Drive.". A lista de nuvens disponíveis é uma constante (`availableClouds`); o OneDrive entra nela quando houver o registro no Azure.

---

## Onde cada critério é provado

| Critérios | Camada | Teste |
|---|---|---|
| MRG-01.08, FIRST-01.03, DATA-01.05, ERR-07 | `SyncMerge` (puro) | `test/domain/sync/sync_merge_test.dart` |
| SYNC-08, MRG-09, ERR-03, ERR-04 | `SyncFile` | `test/domain/sync/sync_file_test.dart` |
| ERR-01, ERR-02, ERR-05, ERR-06, ERR-09, ERR-10, FIRST-04, CONN-06, CONN-08 | `SyncService` com banco em memória + falsos | `test/domain/sync/sync_service_test.dart` |
| Dois aparelhos (Independent Tests) | dois `AppDatabase` em memória e **um** `FakeCloudFile` | `test/domain/sync/two_devices_test.dart` |
| SYNC-06, SYNC-07 | `SyncController` | `test/domain/sync/sync_controller_test.dart` |
| MRG-02 | `Scheduler` com revisões de dois aparelhos | `test/domain/scheduler_test.dart` |
| Migração 7 → 8 | banco real no schema 7 | `test/data/migration_v8_test.dart` |
| CONN-01.07, CONN-09, SYNC-03.05, ERR-08 | widget tests com `FakeCloudAuth`/`FakeCloudFile` e `TargetPlatform` de cada sistema | `test/ui/sync_settings_test.dart`, `test/ui/sync_refresh_test.dart` |
| SYNC-01, SYNC-02 | widget tests: abrir, terminar revisão, lição e cada atividade → o falso conta um pedido | `test/ui/sync_triggers_test.dart` |
| URL de login, PKCE, escopos, retorno, troca com segredo | `GoogleAuthDesktop` com `http` e `AuthRedirect` falsos | `test/data/google_auth_desktop_test.dart` |
| Chamadas da Drive (URLs, campos, erros) | `DriveCloudFile` com `http` falso | `test/data/drive_cloud_file_test.dart` |

O login real e a Drive real só passam no walk: Linux (aqui), Windows e Android.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
|---|---|---|
| Login cancelado, negado, erro de configuração ou tempo esgotado | `AuthCancelled` / `AuthFailed`; nada gravado | "Não foi possível conectar ao Google Drive." (CONN-03) |
| Refresh recusado, ou sem autorização silenciosa no Android | `status = needsLogin` | "Entre de novo no Google Drive." (CONN-06) |
| Sem rede, 429, 5xx, limite de chamadas, tempo esgotado | Para; dados locais intactos | "Sem conexão. Tenta de novo na próxima vez." (ERR-01) |
| Arquivo com versão maior | `SyncFileError.newerVersion` | "O arquivo na nuvem é de uma versão mais nova do app. Atualize o app." (ERR-03) |
| Arquivo inválido | `SyncFileError.damaged` | "O arquivo na nuvem está danificado." (ERR-04) |
| `version` mudou antes de gravar | Lê, junta e confere de novo, até 3 vezes | Nada (ERR-05) |
| 403 `storageQuotaExceeded` | Banco e nuvem ficam como estavam | "Seu Google Drive está sem espaço." (ERR-06) |
| Arquivo da nuvem acima de 50 MB | Não baixa; nada aplicado | "O arquivo na nuvem está danificado." (ERR-10) |
| Junção apaga um deck ou mais de 20% dos cartões | `SyncBackup` grava antes o exportado de cada deck afetado | "Backup salvo antes de sincronizar: …" (ERR-09) |
| Falha no meio da transação | Rollback | Dados como antes (ERR-02) |
| Revisão de um cartão que a sincronização acabou de apagar | `ReviewService.record` não grava se o cartão não existe | A sessão segue |

---

## Segurança

Flags levantadas em 2026-11-27 e aceitas pelo usuário. O repositório vai ser aberto no GitHub como open source (AD-015), o que pesa nos itens 11 e 13.

| # | Flag | Correção | Prova |
|---|---|---|---|
| 1 | Segredo do cliente de computador vai dentro do app | Aceito: o Google trata app de computador como cliente público; PKCE + escopo mínimo | — |
| 2 | Acesso roubado | Escopo mínimo: só `drive.appdata`, `openid`, `email`; não lê o resto do Drive | teste confere os escopos da URL de login |
| 3 | Retorno do login interceptado no PC | Escuta só em `127.0.0.1`, porta sorteada, `state` conferido, PKCE | `google_auth_desktop_test.dart` |
| 4 | Arquivo adulterado ou corrompido | Validação do `SyncFile.parse` (ERR-03, ERR-04) | `sync_file_test.dart` |
| 5 | Desconectar sem revogar | `signOut` revoga no Google; offline, `pendingRevoke` (seção Login) | `google_auth_desktop_test.dart` |
| 6 | Cofre do Linux/Windows legível por qualquer programa do usuário | O access token (1 h) fica só na memória; o cofre guarda só refresh token, e-mail e `pendingRevoke`. O resto do risco fica limitado por 2 e 5 | teste: depois do login, o `TokenStore` falso não contém o access token |
| 7 | Arquivo que apaga tudo (adulterado ou bug) | Antes de `apply`, se a junção apaga um deck ou mais de 20% dos cartões de um deck, `SyncBackup` grava `ExportService.exportDeck` de cada deck afetado em `<suporte do app>/backups_sincronizacao/<data>/`; ficam as 3 pastas mais novas; `SyncState.lastBackupAt` aparece na tela (ERR-09). Restaurar = Importar o arquivo | `sync_service_test.dart` (backup existe antes do apagamento; abaixo do limite não grava) |
| 8 | Arquivo gigante trava o celular | `stat` pede `size`; acima de 50 MB não baixa → `SyncFileError.damaged` (ERR-10); o download também para se passar do limite | `sync_service_test.dart`, `drive_cloud_file_test.dart` |
| 9 | Token ou conteúdo em mensagens e logs | `lastError` guarda só o tipo (`offline`, `noSpace`, `damaged`, `newerVersion`, `needsLogin`); `CloudError` não carrega corpo da resposta nem cabeçalhos; nenhum `print`/`debugPrint` no código de sync | teste provoca cada erro e confere que `SyncState` não contém o token nem trechos do arquivo; `grep` de `print(` em `lib/domain/sync` e `lib/data/*google*`/`drive*` vazio |
| 11 | IDs e segredo do Google no repositório aberto | `google_ids.json` fora do git (`.gitignore`), lido no build com `--dart-define-from-file=google_ids.json`; `google_ids.example.json` versionado com campos vazios; sem os valores, a seção mostra a nuvem como indisponível em vez de quebrar. Quem clonar cria o próprio projeto no Google Cloud (passo a passo no README) | teste: sem `--dart-define`, `availableClouds` vem vazio e a tela mostra o aviso; `git check-ignore google_ids.json` |
| 12 | Arquivo legível na conta Google, sem criptografia | Aceito: só dados de estudo e formato aberto (AD-003); criptografar traria uma senha, que o usuário não quer | — |
| 13 | Repositório aberto: outras pessoas usando o mesmo cadastro | Quem baixa a Release usa o cadastro do usuário (é o normal de app instalado); a cota da Drive é por usuário final, não por app. Antes de abrir o repositório: conferir o histórico do git sem segredos (os IDs nunca entram, item 11) | walk antes de tornar público |

---

## Cadastro no Google Cloud (passo a passo do usuário)

Sem cartão. O agente escreve o passo a passo detalhado antes do walk; resumo:

1. Em https://console.cloud.google.com, criar o projeto "Diving Down" com a conta Google dela.
2. **APIs e serviços → Biblioteca → Google Drive API → Ativar.**
3. **Google Auth Platform → Branding**: nome "Diving Down", e-mail de suporte do mantenedor. **Público: Externo.** **Acesso a dados**: escopos `drive.appdata`, `openid`, `email`.
4. **Clientes → Criar cliente**, três vezes:
 - "App para computador" → copiar ID e segredo (Windows e Linux).
 - "Aplicativo da Web" → copiar ID (vira o `serverClientId` do Android).
 - "Android" → pacote `dev.shieda.diving_down` (conferir no `android/app/build.gradle.kts`) e o SHA-1 da chave que assina o APK (`keytool -list -v -keystore ~/.android/debug.keystore`, senha `android`, no PC com Windows onde os APKs são gerados).
5. **Público → Publicar app** ("Em produção"), para o login não expirar a cada 7 dias.

Os IDs e o segredo do computador ficam fora do git (flag 11, abaixo): o repositório vai virar open source.

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
|---|---|---|---|
| Drive v3 sem gravação condicional | Drive REST | Corrida entre dois aparelhos na mesma fração de segundo | Conferir `version` antes de gravar; o aparelho sobrescrito manda de novo na rodada seguinte (abordagem A) |
| `version` pode não subir como esperado | Drive REST | ERR-05 sem base | Confirmar contra a API real na tarefa da Drive; se falhar, usar `md5Checksum` + `modifiedTime` |
| SHA-1 da assinatura: o APK "release" é assinado com a chave de debug da máquina onde é gerado | `android/app/build.gradle.kts` | Login no Android responde "cancelado" sem motivo | Registrar o SHA-1 do PC com Windows; se gerar APK em outra máquina, registrar outro cliente Android |
| Troca de código no PC exige `client_secret` (relato do fórum, sem doc. oficial) | `GoogleAuthDesktop` | Login no PC falha | Mandar o segredo do cliente de computador; teste do `http` falso confere |
| Linux precisa de `libsecret-1-dev` para compilar | `linux/` build | Build do Linux quebra | Primeira tarefa adiciona os pacotes e roda os 3 builds; o usuário roda o `sudo apt install libsecret-1-dev` |
| `flutter_secure_storage` no Windows precisa das ATL do C++ | Build do Windows | Build quebra no PC dela | Mesma primeira tarefa no Windows; instalar o componente no Visual Studio Installer se faltar |
| Não dá para gerar APK nem EXE nesta máquina Linux | ambiente | Walk do Android e do Windows depende do PC com Windows | Lote do código aqui; walks do Android e do Windows no PC com Windows |
| Tamanho do arquivo: ~130 bytes por revisão | `diving_down_sync.json` | Lento no celular com dezenas de milhares de revisões | Medir com os dados reais numa tarefa; envio só quando o hash muda; acima de 10 MB, versão 2 compacta |
| Desempate da agenda pelo `id` local | `lib/domain/scheduler.dart:55` | Agenda diferente entre aparelhos | Desempatar por `uuid` |
| Chave `imported:<id>` presa ao inteiro local | `lib/domain/lessons/lesson_repository.dart`, `lesson_import_service.dart` | Lição concluída errada no outro aparelho | `imported:<uuid>` e migração |
| Muitos caminhos de escrita (decks, cartões, Anki, catálogo, lições, quiz, escrita, Frases) | `lib/domain/**` | Um caminho sem `updatedAt` ou marca não sincroniza | `clientDefault` nos inserts; um teste por serviço que edita ou apaga |
| Última lição no `SharedPreferences`, junto das Configurações | `lib/data/last_lesson_store.dart:7` | Não sincronizaria (MRG-09 exclui as preferências) | Mover para `SyncState` com migração |
| Revisão gravada num cartão apagado pela sincronização | `lib/domain/review_service.dart` | Erro de chave estrangeira | `record` confere o cartão na mesma instrução |
| Desconectar só apagando o token deixa a chave válida no Google (até ~6 meses sem uso) | `GoogleAuthDesktop.signOut` | Cópia antiga do refresh token continua abrindo a pasta do app | Revogar no `signOut`; offline, `pendingRevoke` tenta na abertura seguinte |
| Relógios diferentes entre aparelhos | MRG-03 | Empate apertado decidido pelo relógio | Aceito no spec |

---

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Login Android | `google_sign_in` 7.2.0 | Caminho que o Google mantém no Android |
| Login PC | `oauth2` 2.0.5 + retorno em `127.0.0.1` + PKCE + segredo | O Google mantém o retorno local para app de computador |
| Token no PC | `flutter_secure_storage` 11.2.0 | Windows e Linux confirmados no pub.dev |
| HTTP | `http` 1.6.0 | Já é dependência do `oauth2` |
| IDs | `uuid` 4.6.0, v4 e v5 | v5 dá o mesmo ID ao deck das lições e aos decks do catálogo |
| Nuvem atrás de interface | `CloudAuth` + `CloudFile` | OneDrive entra depois sem mexer na junção (resposta "Só Google por agora") |
| Conflito de gravação | Conferir `version` antes de gravar | Drive v3 não tem `If-Match` |
| Escrita por aparelho | Linha por aparelho, soma na tela | Soma sem contar duas vezes (DATA-01) |
| Atualizar telas | `dataRevision` no `SyncController` | Só dispara quando a sincronização muda dados |

> Registrada como AD-016 na aprovação: "Itens sincronizáveis têm `uuid` estável e `updatedAt` em ms; apagar grava marca; dados de estudo não ficam no `SharedPreferences`". Toda feature futura que cria dados do usuário segue.

---

## Sources

- pub.dev (consultado em 2026-11-27): `google_sign_in` 7.2.0 (android, ios, macos, web); `google_sign_in_android` 7.2.19 (README: `serverClientId` com o ID do cliente Web; SHA errado aparece como `canceled`); `oauth2` 2.0.5; `flutter_secure_storage` 11.2.0 (android, ios, macos, linux, web, windows); `uuid` 4.6.0; `http` 1.6.0
- https://developers.google.com/identity/protocols/oauth2/native-app — app de computador é cliente público; PKCE sempre; retorno local
- https://developers.google.com/identity/protocols/oauth2/resources/loopback-migration — retorno local desativado para clientes Android, iOS e Chrome, mantido para app de computador
- https://discuss.google.dev/t/desktop-oauth-pkce-exchange-returns-invalid-request-after-successful-loopback-callback-with-no-client-secret/390526 — relato: troca sem `client_secret` falha
- https://developers.google.com/workspace/drive/api/reference/rest/v3/files/update — `PATCH` de conteúdo
- https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/41307155/google-drive-file-etag-in-v3 — `etag` não existe na v3
- https://kiwix.lema.org/stackoverflow.com_en_all_2023-11/questions/21793871/detect-conflict-when-uploading-document-to-google-drive — `If-Match` e 412 só na v2
- `.specs/features/004-sincronizacao/context.md` — `drive.appdata` não sensível, modo Teste expira em 7 dias
