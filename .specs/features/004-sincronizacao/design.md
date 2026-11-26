# 004 — Sincronização Design

**Spec**: `.specs/features/004-sincronizacao/spec.md`
**Status**: Draft

---

## Abordagens

Duas decisões grandes: como fazer o login nos dois sistemas e como guardar os dados no OneDrive. A recomendação vem primeiro em cada uma. Todas entregam o mesmo escopo do spec.

### Login Microsoft no Android e no Windows

| | A. `oauth2` + navegador do sistema + retorno próprio (**recomendada**) | B. `flutter_web_auth_2` | C. Device code flow |
|---|---|---|---|
| Como funciona | `oauth2` 2.0.5 monta a URL com PKCE, troca o código e renova o token. `url_launcher` (já no projeto) abre o navegador. Windows: o app escuta em `http://localhost:<porta>` (`dart:io` `HttpServer`). Android: um esquema próprio no `MainActivity` e `app_links` 7.2.2 entrega o retorno | O pacote abre o navegador e devolve a URL de retorno. Windows com `useWebview: false` exige `http://localhost:{porta}`; Android usa um `CallbackActivity` | O app mostra um código; a usuária abre `microsoft.com/devicelogin` e digita o código |
| Windows | Confirmado: `oauth2`, `app_links` e `url_launcher` listam Windows no pub.dev | Confirmado na versão 5.1.0 | Sem retorno ao app, funciona em qualquer sistema |
| Android | `app_links` lista Android e esquema próprio | **Risco**: o pub.dev diz que AGP 9+ precisa da 6.x, que só existe como `6.0.0-alpha.10`; o projeto usa AGP 9.1.0 | Funciona |
| Código nosso | ~150 linhas: servidor de retorno no Windows e leitura do retorno no Android | Menos código | Chamadas HTTP próprias: o `oauth2` não tem device code |
| Experiência | Abre o login e volta sozinho (CONN-01) | Igual à A | Pior: digitar um código. Também não confirmei na documentação se `/consumers` aceita device code |

**Recomendação: A.** Evita depender de uma versão alfa por causa do AGP 9.1, e as peças são pacotes estáveis ou do próprio Dart (`oauth2` é do publicador `tools.dart.dev`). B vira plano reserva se o retorno no Android der trabalho no walk.

### Granularidade do arquivo na nuvem

| | A. Um arquivo único com tudo (**recomendada**) | B. Um registro de mudanças por aparelho | C. Arquivo único + registro de mudanças recentes |
|---|---|---|---|
| Como funciona | `diving_down_sync.json` com o estado inteiro (decks, cartões, revisões, lições, conclusões, marcas de apagado). Ler, juntar, gravar com `If-Match` | Cada aparelho grava só o próprio arquivo `aparelho-<id>.json` com as mudanças; cada um lê os arquivos dos outros | Um arquivo-base reescrito de vez em quando e arquivos pequenos de mudanças entre eles |
| Conflito de gravação | Pode acontecer: resolve com `If-Match` → 412 → ler e juntar de novo (ERR-05) | Não acontece: cada aparelho só escreve no seu | Raro |
| Legível fora do app (AD-003) | Sim: um arquivo, igual ao exportado | Precisa juntar vários arquivos para entender | Médio |
| Tamanho por sincronização | O arquivo inteiro sobe a cada gravação (ver Riscos: estimativa de alguns MB) | Só as mudanças | Só as mudanças, na maioria das vezes |
| Complexidade | Uma função de junção pura e um arquivo | Compactação, ordem de aplicação, limpeza de registros antigos | A soma das duas |
| Spec | Atende SYNC-08 como está | **Muda o spec**: SYNC-08 diz "um único arquivo" | **Muda o spec** |

**Recomendação: A.** Para uma usuária com dois aparelhos, o tamanho do arquivo é o único custo, e ele é medido numa tarefa com os dados reais dela (Riscos). Se um dia passar do limite, a versão 2 do formato pode compactar o arquivo sem mudar o desenho.

---

## Architecture Overview

As regras moram em `lib/domain/sync/`: a junção é uma função pura, o serviço conversa com o banco e com duas interfaces (login e arquivo na nuvem) que os testes trocam por falsos. As telas só chamam o `SyncController` e mostram o estado dele.

```mermaid
flowchart LR
  UI[Configurações → Sincronização] --> C[SyncController\numa de cada vez]
  T[Gatilhos: abrir o app, fim da revisão, lição concluída] --> C
  C --> S[SyncService.syncOnce]
  S --> A[MicrosoftAuth\noauth2 + PKCE]
  S --> F[CloudFile\nGraph approot]
  S --> St[SyncStore\nler e aplicar no banco]
  S --> M[SyncMerge.merge\nfunção pura]
  S --> P[SyncFile\nler e escrever o formato]
  St --> DB[(AppDatabase v4)]
  A --> K[TokenStore\nflutter_secure_storage]
  C -. dataRevision .-> Pages[Decks, Cartões, Lições recarregam]
```

### Fluxo de uma sincronização

```mermaid
sequenceDiagram
  participant C as SyncController
  participant S as SyncService
  participant A as MicrosoftAuth
  participant F as CloudFile
  participant DB as Banco
  C->>S: syncOnce()
  S->>A: accessToken()
  A-->>S: token (renova se preciso)
  S->>F: stat(arquivo)
  F-->>S: eTag ou "não existe"
  S->>DB: lerSnapshot()
  alt eTag igual ao da última sincronização
    Note over S: a nuvem não mudou: o banco já contém a junção
  else eTag diferente
    S->>F: download()
    S->>S: SyncFile.parse (ERR-03, ERR-04)
  end
  S->>S: SyncMerge.merge(local, remoto)
  S->>DB: aplicar mudanças numa transação (ERR-02)
  alt documento novo diferente do último enviado
    S->>F: upload(bytes, If-Match: eTag)
    alt 412 ou 409
      S->>S: volta ao stat (até 3 vezes)
    end
  end
  S->>DB: guardar eTag, hash, data (SYNC-04)
  S-->>C: resultado (mudou dados? erro?)
```

---

## Identidade estável e schema 4

### IDs entre aparelhos

Os IDs inteiros continuam sendo a chave local (as telas e as relações não mudam). Cada linha sincronizável ganha um `uuid` (texto, único, UUID v4) que é a identidade entre aparelhos. O arquivo da nuvem só usa `uuid`.

| Tabela | Colunas novas | Observação |
|---|---|---|
| `Decks` | `uuid`, `updatedAt` (inteiro, ms UTC), `updatedBy` (id do aparelho) | `updatedAt` muda ao criar, renomear e mudar o limite de novos |
| `Cards` | `uuid`, `updatedAt`, `updatedBy` | muda ao criar e editar |
| `Reviews` | `uuid` | revisões nunca são editadas; só criadas ou apagadas junto com o cartão |
| `Lessons` | `uuid`, `updatedAt`, `updatedBy` | as palavras (`LessonWords`) viajam dentro da lição |
| `CompletedLessons` | — | a chave `imported:<id>` passa a ser `imported:<uuid>`; `pack:<n>` não muda |
| `Tombstones` (nova) | `entity` (`deck`/`card`), `uuid`, `deletedAt` (ms) | chave (`entity`, `uuid`) |
| `SyncState` (nova) | `key`, `value` | `deviceId`, `lastEtag`, `lastUploadHash`, `lastSyncAt`, `lastError` |

- `updatedAt` é inteiro em milissegundos, não `DateTimeColumn`: o drift do projeto grava datas em segundos (não há `build.yaml`), e um empate de segundo entre aparelhos ficaria comum.
- Os inserts recebem `uuid` e `updatedAt` por `clientDefault` no drift, então nenhum caminho de criação esquece. As edições escrevem `updatedAt` explicitamente.
- O deck "Lições de japonês" e os cartões que a conclusão de lição cria usam UUID v5 (`uuid` 4.6.0, `Uuid.v5`): deck = v5(`dd:licoes:ja`), cartão = v5(`<uuid do deck>|<frente>|<leitura>`). Assim dois aparelhos que concluem lições antes de sincronizar criam o mesmo deck e os mesmos cartões, sem "(cópia)".
- Apagar deck ou cartão grava a marca em `Tombstones` na mesma transação da `DeckService.delete` / `CardService.delete`.

### Migração 3 → 4

Segue o padrão de `_migrateTo2`: cada tabela é recriada com `m.alterTable(TableMigration(...))` dentro de uma transação, com `columnTransformer`:

- `uuid` ← expressão SQL que gera um UUID v4 por linha: `lower(hex(randomblob(4)) || '-' || hex(randomblob(2)) || '-4' || substr(hex(randomblob(2)), 2) || '-' || substr('89ab', 1 + (abs(random()) % 4), 1) || substr(hex(randomblob(2)), 2) || '-' || hex(randomblob(6)))`
- `updatedAt` ← `createdAt * 1000` (revisões: não têm)
- `updatedBy` ← `'migracao'`
- `CompletedLessons`: `UPDATE completed_lessons SET lesson_key = 'imported:' || (SELECT uuid FROM lessons WHERE id = CAST(substr(lesson_key, 10) AS INTEGER)) WHERE lesson_key LIKE 'imported:%'`
- Cria `Tombstones`, `SyncState` e um índice único em cada `uuid`.

Teste: um banco real no schema 3 (como `test/data/migration_v3_test.dart`) com decks, cartões, revisões, lição importada concluída; depois da migração, todas as linhas continuam, cada `uuid` é único e no formato v4, e `imported:<uuid>` aponta para a lição certa.

### Marcas de apagado

- Só decks e cartões têm marca. Revisões somem com o cartão; lições importadas não podem ser apagadas no app hoje.
- A marca de um deck cobre os cartões e as revisões dele (MRG-05), inclusive cartões criados no outro aparelho depois.
- **Limpeza**: sem um registro de aparelhos não há como saber quando todos viram a marca, então ela fica no arquivo. A única limpeza é a compactação: uma marca de cartão cujo deck também tem marca é descartada. Custo estimado: ~80 bytes por marca. Desconectar não apaga as marcas.

---

## Formato do arquivo na nuvem (versão 1)

`Aplicativos/Diving Down/diving_down_sync.json`. JSON aberto como o exportado (AD-003), com `tipo` para não ser confundido com um deck ou lição. Listas ordenadas por `id` e chaves em ordem fixa: o mesmo conteúdo gera os mesmos bytes (MRG-08).

```json
{
  "tipo": "sincronizacao",
  "versao_formato": 1,
  "gravado_por": "6b1f…",
  "decks": [
    { "id": "0f8c…", "nome": "Japonês N5", "idioma": "ja", "limite_novos": 20,
      "criado_em": "2026-11-01T12:00:00Z", "alterado_em": 1762000000000, "alterado_por": "6b1f…" }
  ],
  "cartoes": [
    { "id": "a1d2…", "deck": "0f8c…", "frente": "今日", "verso": "hoje", "leitura": "きょう",
      "criado_em": "2026-11-01T12:00:00Z", "alterado_em": 1762000000000, "alterado_por": "6b1f…" }
  ],
  "revisoes": [
    { "id": "77e0…", "cartao": "a1d2…", "resposta": "bom", "treino": false, "data": "2026-11-02T08:15:00Z" }
  ],
  "licoes": [
    { "id": "c3b4…", "titulo": "Lição do Claude", "idioma": "ja", "criado_em": "…", "alterado_em": 1762000000000,
      "alterado_por": "6b1f…", "palavras": [ { "escrita": "今日", "kana": "きょう", "traducao": "hoje" } ] }
  ],
  "licoes_concluidas": [ { "licao": "pack:3", "em": "2026-11-05T20:00:00Z" },
                         { "licao": "imported:c3b4…", "em": "…" } ],
  "apagados": [ { "tipo": "deck", "id": "9e9e…", "em": 1762100000000 } ]
}
```

- `resposta` usa os nomes de `gradeFileNames` (`errei`, `dificil`, `bom`, `facil`), como o exportado.
- Configurações não entram (MRG-09): o teste confere que as chaves do arquivo são só as listadas acima.
- **Validação** (`SyncFile.parse`, mesmas regras da `ImportService._parse`): não é JSON, não é objeto, `tipo` diferente, campo obrigatório ausente, `id` repetido, cartão apontando para deck inexistente e sem marca, revisão apontando para cartão inexistente e sem marca, resposta desconhecida, data inválida → `SyncFileError.damaged` (ERR-04). `versao_formato` maior que 1 → `SyncFileError.newerVersion` (ERR-03). Nada é gravado em nenhum dos dois casos.

---

## Junção (`SyncMerge.merge`)

Função pura: `MergeResult merge(SyncDocument local, SyncDocument? remote, {required bool firstSync})`. Não lê relógio nem banco. `remote == null` quando o arquivo não existe (FIRST-04) ou não mudou desde a última sincronização.

Regras, na ordem:

1. **Primeira sincronização** (`firstSync`: este aparelho nunca gravou neste arquivo, ou desconectou e conectou de novo). Só para itens locais cujo `uuid` não está no remoto nem nas marcas remotas:
   - deck local com o mesmo nome normalizado (`DeckService.normalizeName`) e o mesmo idioma de um deck remoto → o local passa a usar o `uuid` remoto (FIRST-01);
   - nos decks juntados, cartão com frente, verso e leitura exatamente iguais → usa o `uuid` remoto; as revisões passam para ele (FIRST-02). Duas revisões desse cartão com a mesma data (ao segundo), resposta e marca de treino viram uma: é o caso do mesmo arquivo exportado importado nos dois aparelhos, e sem isso MRG-01 duplicaria revisões;
   - lição importada com o mesmo título normalizado e a mesma lista de palavras (escrita, kana, tradução, na ordem) → usa o `uuid` remoto, e `imported:<uuid local>` vira `imported:<uuid remoto>` (FIRST-03).
2. **Marcas**: junta as marcas dos dois lados (a mais antiga fica). Apagar vence editar, sem olhar data (MRG-04): some todo deck marcado, todo cartão marcado ou de deck marcado, e toda revisão de cartão que sumiu (MRG-05).
3. **Decks, cartões, lições**: mesmo `uuid` nos dois lados → fica a versão inteira com o maior `alterado_em`; empate → o maior `alterado_por` (MRG-03). Só de um lado → entra (MRG-06).
4. **Revisões**: união por `uuid` (MRG-01).
5. **Lições concluídas**: união por chave; fica a data mais antiga (MRG-07).
6. **Nome repetido** (ERR-07): se ficaram dois decks vivos com o mesmo nome normalizado, o de `criado_em` mais recente (empate: maior `uuid`) recebe o nome de `ImportService.freeNameBy` (" (cópia)", " (cópia 2)"…), com `alterado_em` = maior `alterado_em` do par + 1, para o outro aparelho aceitar.
7. **Compactação** das marcas (ver acima).

`MergeResult` traz o documento final e a lista de mudanças para o banco local: `upserts` (por entidade), `deletes` (por `uuid`), `remaps` (uuid local → remoto). Juntar o resultado de novo com ele mesmo devolve o mesmo documento e nenhuma mudança (MRG-08, teste de propriedade com exemplos fixos).

**Agenda (MRG-02)**: nada é guardado; a agenda continua saindo do histórico. Para dar o mesmo resultado nos dois aparelhos, o desempate de `Scheduler.fromHistory` passa de `id` (local) para `uuid` (`lib/domain/scheduler.dart:55`).

---

## Aplicar no banco (`SyncStore`)

- `readSnapshot()` lê tudo numa transação e devolve um `SyncDocument`.
- `apply(MergeResult)` roda **uma** transação (ERR-02). Cada mudança é condicional ao estado atual da linha, não ao snapshot, porque a usuária pode estudar durante a sincronização (SYNC-06):
  - upsert: grava só se a linha não existe e não tem marca local, ou se o `updatedAt` que chega é maior que o atual;
  - delete: apaga a linha, os filhos e grava a marca;
  - remap: troca o `uuid` da linha local (os inteiros e as relações não mudam) e a chave em `CompletedLessons`;
  - revisões: insere as que não existem pelo `uuid`, se o cartão existir.
- Uma mudança local feita durante a sincronização não entra no arquivo enviado nesta rodada; entra na próxima, porque o `SyncController` roda de novo quando houve pedido durante a execução.

## Serviço (`SyncService.syncOnce`)

1. Sem conta conectada → nada. Token recusado (`invalid_grant`, ou 401 depois de renovar) → `SyncOutcome.needsLogin` (CONN-06).
2. `stat` do arquivo. Não existe → remoto vazio, criação (FIRST-04). eTag igual ao `lastEtag` → não baixa (o banco já tem a junção). Senão baixa e valida.
3. Junta, aplica, codifica.
4. Se o hash dos bytes é igual ao `lastUploadHash` e o eTag não mudou → não envia.
5. Envia com `If-Match: <eTag lido>`; na criação, com `conflictBehavior: fail`. 412 ou 409 → volta ao passo 2, até 3 tentativas (ERR-05); na quarta, erro de conexão.
6. Sucesso → grava `lastEtag`, `lastUploadHash`, `lastSyncAt`, limpa `lastError` (SYNC-04).

**Falha da nuvem depois de gravar no banco**: o banco já tem a junção, que é válida por si só; a nuvem fica com a versão antiga. A próxima sincronização refaz a junção e envia, e como a junção não duplica nada (MRG-08), repetir é seguro. A tela mostra o erro da nuvem (ERR-01 ou ERR-06).

## Controle (`SyncController`)

- `ChangeNotifier` com `status` (`disconnected`, `idle`, `running`, `needsLogin`), `account` (e-mail), `lastSyncAt`, `lastError`, `dataRevision`.
- `request()` (SYNC-07): se nada roda, roda. Se já roda, marca "mais uma" e devolve o mesmo `Future`; ao terminar roda **uma** vez mais. Teste: três pedidos durante uma execução → exatamente duas execuções, nunca sobrepostas (o falso da nuvem conta chamadas simultâneas).
- Gatilhos: `main.dart` chama `request()` depois de restaurar a conta (SYNC-01, CONN-05); `ReviewPage` quando a sessão termina e `ExercisePage` depois de `complete` (SYNC-02); o botão (SYNC-03) espera o resultado e mostra "Sincronizado.".
- **SYNC-05**: quando `apply` muda alguma linha, `dataRevision` sobe. `DecksPage`, `CardsPage` e `LessonsPage` escutam e chamam o `load()` que já têm. É explícito e testável com widget test (o falso traz um deck novo → a lista mostra o deck sem reabrir a tela). O stream `tableUpdates` do drift foi descartado porque também dispara com as escritas da própria tela.

---

## Login e token

### Endpoints e escopos

- Autorização: `https://login.microsoftonline.com/consumers/oauth2/v2.0/authorize`; token: `.../consumers/oauth2/v2.0/token`.
- Escopos: `Files.ReadWrite.AppFolder offline_access User.Read`. `offline_access` traz o refresh token.
- `oauth2` 2.0.5: `AuthorizationCodeGrant(clientId, authorizeUri, tokenUri, basicAuth: false, codeVerifier: <gerado>, onCredentialsRefreshed: salvar)`. Cliente público, sem segredo. O pacote gera o `code_verifier` se não passarmos um (documentado).
- O refresh token dura 90 dias e é trocado a cada uso (doc. Microsoft): o callback `onCredentialsRefreshed` grava o novo e apaga o velho.
- E-mail para "Conectado como …": `GET https://graph.microsoft.com/v1.0/me`, campo `userPrincipalName` (cai para `mail`). **Incerto** para contas pessoais: confirmar no walk.

### Retorno do navegador

| Plataforma | Redirect URI | Como o app recebe |
|---|---|---|
| Windows | `http://localhost` (a porta é ignorada pela Microsoft para localhost, doc. "Redirect URI best practices") | `HttpServer.bind` em `127.0.0.1` porta 0 (e `::1` na mesma porta); a URL usa `http://localhost:<porta>`; responde uma página "Pode voltar ao app"; fecha o servidor |
| Android | `msal<CLIENT_ID>://auth` (esquema próprio, minúsculas, como pede a RFC 3986) | `intent-filter` `VIEW`/`BROWSABLE` com esse esquema no `MainActivity` (já é `singleTop`); `app_links` entrega a URL |

- O `state` é conferido; `error=access_denied` ou a usuária tocar "Cancelar" na espera → CONN-03, nada muda. A espera tem limite de 5 minutos.
- Interface `AuthRedirect` com `Future<Uri> waitFor(Uri authorizeUrl)`; duas implementações (loopback e app_links) e um falso nos testes.

### Onde fica o token

`flutter_secure_storage` 11.2.0 (Android, Windows confirmados no pub.dev). Android: RSA OAEP + AES-GCM por padrão, minSdk 23. Windows: segundo a página do `flutter_secure_storage_windows`, AES-GCM com a chave no Gerenciador de Credenciais e o valor num arquivo `.secure` na pasta de suporte do app; o build exige as bibliotecas ATL do C++ no Visual Studio Build Tools. Guarda um JSON com `accessToken`, `refreshToken`, `expiration` e o e-mail. Interface `TokenStore` com falso em memória.

---

## OneDrive (Microsoft Graph)

Interface `CloudFile`, implementação `GraphCloudFile` com `http` 1.6.0:

| Método | Chamada | Confirmado |
|---|---|---|
| `stat()` | `GET /me/drive/special/approot:/diving_down_sync.json` → `eTag`, `@microsoft.graph.downloadUrl`; 404 → não existe | Endereçamento por caminho no approot: doc. "App Folder" |
| `download()` | `GET` no `downloadUrl` | sim |
| `upload(bytes, ifMatch)` | `POST /me/drive/special/approot:/diving_down_sync.json:/createUploadSession` com `If-Match` (ou `item.@microsoft.graph.conflictBehavior: fail` na criação), depois um `PUT` único no `uploadUrl` **sem** `Authorization` | `if-match` → 412 documentado em createUploadSession; `PUT` em partes < 60 MiB |

- O `PUT .../content` simples aceitaria até 250 MB, mas a página dele não lista `If-Match`; por isso o envio usa a sessão, onde o cabeçalho está documentado.
- A pasta do app é criada na primeira chamada e recebe o nome do registro no Azure ("Diving Down").
- Erros (página "Error responses" do OneDrive): 401 → renova o token uma vez; 412 / 409 `nameAlreadyExists` → ERR-05; 507 ou `quotaLimitReached` → ERR-06; 429, 503, 5xx, sem rede, tempo esgotado → ERR-01 (sem nova tentativa agora, como o spec pede); outros → ERR-01.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
|---|---|---|
| `ImportService.freeNameBy` | `lib/domain/import_service.dart` | " (cópia)" do ERR-07 |
| `DeckService.normalizeName` | `lib/domain/deck_service.dart` | Comparar nomes no FIRST-01 e ERR-07 |
| `gradeFileNames` | `lib/domain/export_service.dart` | Nome das respostas no arquivo |
| Validação do `_parse` | `lib/domain/import_service.dart` | Mesmo estilo de motivos para `SyncFile.parse` |
| `RuleError` / `rule_messages.dart` | `lib/domain/rule_error.dart`, `lib/l10n/` | Mensagens traduzidas (ERR-08) |
| Padrão de migração | `lib/data/database.dart` `_migrateTo2` | `alterTable` com `columnTransformer` |
| Injeção de dependências pela raiz | `lib/ui/app.dart` (`files`, `openUrl`, `now`) | Passar `SyncController` às telas e trocar por falsos nos testes |
| `url_launcher` | `pubspec.yaml` | Abrir o login |
| `test/ui/app_harness.dart` | testes | Montar o app com falsos |

### Integration Points

| System | Integration Method |
|---|---|
| Banco | Schema 4; todos os caminhos de escrita carimbam `uuid`/`updatedAt`; apagar grava marca |
| Telas | `SettingsPage` ganha a seção "Sincronização"; `DecksPage`, `CardsPage`, `LessonsPage` escutam `dataRevision`; `ReviewPage` e `ExercisePage` pedem sincronização |
| Android | `intent-filter` do esquema `msal<CLIENT_ID>` no `AndroidManifest.xml`; permissão `INTERNET` no manifest principal (hoje não aparece no `src/main`) |
| Windows | Nada no `runner`; o servidor de retorno é Dart |

---

## Components

### SyncFile
- **Purpose**: Ler e escrever o formato versão 1.
- **Location**: `lib/domain/sync/sync_file.dart`
- **Interfaces**: `SyncDocument parse(String text)` (lança `SyncFileError`), `String encode(SyncDocument doc)` (ordem fixa)
- **Reuses**: `gradeFileNames`, estilo do `ImportService._parse`

### SyncMerge
- **Purpose**: Juntar local e remoto (MRG, FIRST, ERR-07).
- **Location**: `lib/domain/sync/sync_merge.dart`
- **Interfaces**: `MergeResult merge(SyncDocument local, SyncDocument? remote, {required bool firstSync})`
- **Reuses**: `DeckService.normalizeName`, `ImportService.freeNameBy` (versão síncrona ou pré-calculada, porque a função é pura)

### SyncStore
- **Purpose**: Ler o banco como `SyncDocument` e aplicar `MergeResult` numa transação.
- **Location**: `lib/domain/sync/sync_store.dart`
- **Interfaces**: `Future<SyncDocument> readSnapshot()`, `Future<bool> apply(MergeResult r)` (true se mudou alguma linha), `SyncState` get/set

### CloudFile / GraphCloudFile
- **Purpose**: O arquivo no approot.
- **Location**: `lib/domain/sync/cloud_file.dart` (interface), `lib/data/graph_cloud_file.dart`
- **Interfaces**: `Future<CloudStat?> stat()`, `Future<String> download(CloudStat s)`, `Future<String> upload(List<int> bytes, {String? ifMatch})` → novo eTag; lança `CloudError(kind: conflict | noSpace | unauthorized | offline)`
- **Teste**: `test/support/fake_cloud_file.dart` em memória, com eTag que muda a cada gravação, gancho para "outro aparelho grava entre a leitura e a gravação" e falhas programadas

### MicrosoftAuth
- **Purpose**: Login, token válido, sair.
- **Location**: `lib/domain/sync/microsoft_auth.dart` (interface), `lib/data/oauth_microsoft_auth.dart`, `lib/data/auth_redirect.dart` (loopback e app_links)
- **Interfaces**: `Future<Account?> restore()`, `Future<Account> signIn()` (lança `AuthCancelled`/`AuthFailed`), `Future<String> accessToken()` (lança `AuthExpired`), `Future<void> signOut()`
- **Dependencies**: `oauth2`, `http`, `url_launcher`, `app_links`, `TokenStore`

### SyncService
- **Purpose**: Uma rodada completa (fluxo acima).
- **Location**: `lib/domain/sync/sync_service.dart`
- **Interfaces**: `Future<SyncOutcome> syncOnce()`

### SyncController
- **Purpose**: Uma de cada vez, estado para a tela, gatilhos.
- **Location**: `lib/domain/sync/sync_controller.dart`
- **Interfaces**: `connect()`, `disconnect()`, `request()`, getters de estado, `dataRevision`

### Seção Sincronização
- **Location**: `lib/ui/settings_page.dart` (modifica) ou `lib/ui/sync_section.dart`
- **Mostra**: "Conectar ao OneDrive" / "Conectado como <e-mail>", "Sincronizar agora", "Última sincronização: <data e hora local>", o último erro, "Desconectar" com confirmação, "Entre de novo no OneDrive."
- Textos em `app_pt.arb` e `app_en.arb` (ERR-08).

---

## Onde cada critério é provado

| Critérios | Camada | Teste |
|---|---|---|
| MRG-01..08, FIRST-01..03, ERR-07 | `SyncMerge` (puro) | `test/domain/sync/sync_merge_test.dart` |
| SYNC-08, MRG-09, ERR-03, ERR-04 | `SyncFile` | `test/domain/sync/sync_file_test.dart` |
| ERR-01, ERR-02, ERR-05, ERR-06, FIRST-04, CONN-06 | `SyncService` com banco em memória + falsos | `test/domain/sync/sync_service_test.dart` |
| Dois aparelhos (Independent Tests) | dois `AppDatabase` em memória e **um** `FakeCloudFile` | `test/domain/sync/two_devices_test.dart` |
| SYNC-06, SYNC-07 | `SyncController` | `test/domain/sync/sync_controller_test.dart` |
| MRG-02 | `Scheduler` com revisões de dois aparelhos | `test/domain/scheduler_test.dart` |
| Migração | banco real no schema 3 | `test/data/migration_v4_test.dart` |
| CONN-01..06, SYNC-03, SYNC-04, SYNC-05, ERR-08 | widget tests com `FakeAuth`/`FakeCloudFile` | `test/ui/sync_settings_test.dart`, `test/ui/sync_refresh_test.dart` |
| SYNC-01, SYNC-02 | widget tests: abrir o app, terminar revisão, concluir lição → o falso conta um pedido | `test/ui/sync_triggers_test.dart` |
| URL de login, PKCE, escopos, leitura do retorno | `OAuthMicrosoftAuth` com `http` falso e `AuthRedirect` falso | `test/data/oauth_microsoft_auth_test.dart` |

O login real e o Graph real só passam no walk, nos dois aparelhos.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
|---|---|---|
| Login cancelado, negado ou tempo esgotado | `AuthCancelled` / `AuthFailed`; nada gravado | "Não foi possível conectar ao OneDrive." (CONN-03) |
| Refresh recusado ou 401 depois de renovar | `status = needsLogin`; sem sincronizar | "Entre de novo no OneDrive." (CONN-06) |
| Sem rede, 429, 5xx, tempo esgotado | Para; dados locais intactos | "Sem conexão. Tenta de novo na próxima vez." (ERR-01) |
| Arquivo com versão maior | `SyncFileError.newerVersion`; nada aplicado | "O arquivo do OneDrive é de uma versão mais nova do app. Atualize o app." (ERR-03) |
| Arquivo inválido | `SyncFileError.damaged`; nada aplicado | "O arquivo do OneDrive está danificado." (ERR-04) |
| 412 / 409 | Lê, junta e grava de novo, até 3 vezes | Nada (ERR-05) |
| 507 / `quotaLimitReached` | Banco já tem a junção; nuvem fica como estava | "Seu OneDrive está sem espaço." (ERR-06) |
| Falha no meio da transação | Rollback | Dados como antes (ERR-02) |
| Revisão de um cartão que a sincronização acabou de apagar | `ReviewService.record` não grava se o cartão não existe | A sessão segue |

---

## Registro no Azure (passo a passo da usuária)

**Mudança desde o spec**: desde junho de 2024 a Microsoft só aceita registros de app dentro de um diretório (tenant). Uma conta pessoal precisa criar um diretório antes, "entrando no Microsoft 365 Developer Program ou fazendo a inscrição no Azure" (doc. "Updates and breaking changes", junho de 2024). Não confirmei se a inscrição gratuita no Azure pede cartão de crédito; o registro de app em si não cobra.

1. Entrar em https://portal.azure.com com a conta Microsoft pessoal. Se aparecer o diretório "Microsoft Services" e o registro falhar, criar um diretório pela inscrição gratuita no Azure (https://aka.ms/signUpForAzure).
2. **Microsoft Entra ID → Registros de aplicativo → Novo registro.**
   - Nome: `Diving Down` (vira o nome da pasta no OneDrive).
   - Tipos de conta: **Somente contas pessoais da Microsoft**.
   - URI de redirecionamento: plataforma **Cliente público/nativo (celular e desktop)**, valor `http://localhost`.
3. Copiar o **ID do aplicativo (cliente)** e passar ao agente.
4. **Autenticação → Adicionar plataforma → Aplicativos móveis e de desktop** → URI personalizado `msal<ID copiado>://auth`.
5. **Autenticação → Permitir fluxos de cliente público: Sim.**
6. **Permissões de API**: Microsoft Graph, delegadas: `Files.ReadWrite.AppFolder`, `User.Read` (`offline_access` vem pelo escopo pedido no login). Sem consentimento de administrador.

O ID do cliente não é segredo (cliente público com PKCE) e fica numa constante do app.

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
|---|---|---|---|
| Registro exige um diretório; a inscrição no Azure pode pedir cartão | Pré-requisito da usuária | Bloqueia o walk | Passo a passo acima; perguntar à usuária antes das tarefas; alternativa: Microsoft 365 Developer Program |
| AGP 9.1 e plugins novos (`app_links`, `flutter_secure_storage`) | `android/settings.gradle.kts:22` | Build do APK quebra | Primeira tarefa só adiciona os pacotes e roda `flutter build apk --debug` e `flutter build windows --debug` |
| `flutter_secure_storage` no Windows precisa das ATL do C++ | Build do Windows | Build quebra na máquina da usuária | Mesma primeira tarefa; se faltar, instalar o componente "C++ ATL" no Visual Studio Installer |
| Tamanho do arquivo: ~130 bytes por revisão; 50 mil revisões ≈ 6,5 MB enviados a cada sincronização com mudança | `diving_down_sync.json` | Lento no celular | Medir com os dados reais (deck do Anki importado) numa tarefa; envio só quando o hash muda; acima de 10 MB, versão 2 compacta |
| Desempate da agenda pelo `id` local | `lib/domain/scheduler.dart:55` | Agenda diferente entre aparelhos num empate de data | Desempatar por `uuid` |
| Chave `imported:<id>` presa ao inteiro local | `lib/domain/lessons/lesson_repository.dart:84`, `lesson_import_service.dart:45` | Lição concluída errada no outro aparelho | `imported:<uuid>` e migração das chaves |
| Deck das lições achado pelo nome | `lib/domain/lessons/lesson_completion_service.dart:57` | Dois decks "Lições de japonês" | UUID v5 fixo para o deck e os cartões |
| Muitos caminhos de escrita (7 serviços, incluindo `anki_import_service.dart:103`) | `lib/domain/**` | Um caminho sem `updatedAt` ou sem marca não sincroniza | `clientDefault` para `uuid`/`updatedAt` nos inserts; um teste por serviço que edita ou apaga |
| Revisão gravada num cartão apagado pela sincronização | `lib/domain/review_service.dart:14` | Erro de chave estrangeira na revisão | `record` confere o cartão na mesma instrução |
| `If-Match` no `PUT .../content` não documentado | Graph | ERR-05 sem garantia | Envio por sessão de upload, onde está documentado |
| `localhost` resolvido para IPv6 | Retorno no Windows | Login não volta | Escutar em `127.0.0.1` e `::1` na mesma porta |
| Relógios diferentes entre aparelhos | MRG-03 | Empate apertado decidido pelo relógio errado | Aceito no spec |
| Marcas de apagado nunca expiram | arquivo | Arquivo cresce ~80 bytes por item apagado | Compactação de marcas de cartão sob deck apagado |

---

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Login | `oauth2` 2.0.5 + `url_launcher` + `app_links` 7.2.2 + loopback em Dart | Funciona em Android e Windows sem versão alfa |
| Token | `flutter_secure_storage` 11.2.0 | Android e Windows confirmados |
| HTTP | `http` 1.6.0 | Já é dependência do `oauth2`; versão fixa como as outras |
| IDs | `uuid` 4.6.0, v4 e v5 | v5 dá o mesmo ID ao deck das lições nos dois aparelhos |
| Identidade | `uuid` ao lado do inteiro local | As telas e relações continuam iguais |
| `updatedAt` | inteiro em ms | O drift do projeto grava datas em segundos |
| Envio | Sessão de upload com `If-Match` | Escrita condicional documentada |
| Atualizar telas | `dataRevision` no `SyncController` | Só dispara quando a sincronização muda dados |
| Pedido durante uma execução | Junta numa execução seguinte | Uma revisão terminada durante a sincronização ainda sobe |

> Candidata a decisão de projeto (AD-009) na aprovação: "Itens sincronizáveis têm `uuid` estável e `updatedAt` em ms; apagar grava marca". Toda feature futura que cria tabela de dados da usuária precisa seguir.

---

## Sources

- pub.dev: `flutter_appauth` 13.0.0 (só Android, iOS, macOS); `flutter_web_auth_2` 5.1.0 (Windows com `http://localhost:{port}`; AGP 9+ só na 6.x alfa); `oauth2` 2.0.5 (`codeVerifier` PKCE); `app_links` 7.2.2; `flutter_secure_storage` 11.2.0; `flutter_secure_storage_windows` 4.2.2; `uuid` 4.6.0; `http` 1.6.0
- https://learn.microsoft.com/en-us/entra/identity-platform/reply-url — porta ignorada em localhost; `http` só em localhost; sem query em redirect de conta pessoal
- https://learn.microsoft.com/en-us/entra/identity-platform/reference-breaking-changes — registro só em diretório (junho de 2024)
- https://learn.microsoft.com/en-us/entra/identity-platform/refresh-tokens — 90 dias, troca a cada uso
- https://learn.microsoft.com/en-us/onedrive/developer/rest-api/concepts/special-folders-appfolder — approot, criação na primeira chamada, nome da pasta
- https://learn.microsoft.com/en-us/graph/api/driveitem-put-content — 250 MB, sem `If-Match` na página
- https://learn.microsoft.com/en-us/graph/api/driveitem-createuploadsession — `if-match` → 412, `conflictBehavior`, `PUT` sem `Authorization`
- https://learn.microsoft.com/en-us/onedrive/developer/rest-api/concepts/errors — 412, 429, 507, `quotaLimitReached`, `resourceModified`
