# 004 Sincronização verification

> **Revisão 3 (2026-11-28)**: este arquivo registra a revisão 2 (Google Drive com login OAuth), implementada e depois retirada pelo AD-017. A revisão em vigor está em `spec.md` e `design.md`; as regras de junção registradas aqui continuam valendo.

**Verdict**: FAIL
**Proofs**: `proofs.md` at abd430f (HEAD 5b5713e só acrescenta `.specs/`; suíte inteira rodada de novo pelo Verifier em 5b5713e: 1054 testes verdes)
**Verifier**: independent sub-agent (author != verifier)

Sondas temporárias (apagadas, nada commitado): MRG-08 com banco real (baixar de novo o mesmo arquivo e reconectar não mudam nenhuma linha: segura), DATA-02 (Frase salva de novo depois de apagada volta e some ao ser apagada de novo: segura), FIRST-01 com o mesmo nome e outro idioma (não junta: segura), ERR-10 com exatamente 50 MB (baixa: segura), MRG-04 entre dois bancos (cartão apagado num e editado no outro some nos dois: segura), ERR-01 com a rede caindo no envio (os dados do aparelho mudam: F1) e download cujo corpo para no meio (fica esperando para sempre: F2). Segurança: nenhum `print`/`log` novo em `lib/`, `git ls-files` sem `google_ids.json`, segredo ou token, só `google_ids.example.json` com campos vazios; cofre só com refresh token, e-mail e revogação pendente; access token só na memória; `state` e PKCE S256 conferidos com servidor local real; revogação no Google ao desconectar e na abertura seguinte quando offline.

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/sync_settings_test.dart` `CONN-01 conectar abre o login do Google` | yes - toque chega ao `signIn` da nuvem; a URL real do Google é provada em `google_auth_desktop_test.dart` e `google_auth_android_test.dart` |
| C2 | `test/ui/sync_settings_test.dart` `CONN-02 login ok mostra a conta e sincroniza` | yes - texto exato com o e-mail, `create` na nuvem com o deck, `cloud = google` |
| C3 | `test/ui/sync_settings_test.dart` `CONN-03 login cancelado mostra o aviso e não muda dados` | yes - texto exato, cancelado e falha, nenhuma chamada à nuvem, deck intacto |
| C4 | `test/domain/sync/sync_controller_test.dart` `CONN-04 desconectar mantém dados e arquivo` | yes - deck, arquivo byte a byte, sem `delete`, gatilho depois não chama a nuvem; confirmação no widget test `CONN-04 desconectar pede confirmação` |
| C5 | `test/domain/sync/sync_controller_test.dart` `CONN-05 reabrir continua conectado` | yes - controlador novo sobre o mesmo banco, `signIns` continua 1 |
| C6 | `test/domain/sync/sync_service_test.dart` `CONN-06 acesso recusado pede novo login e não sincroniza` | yes - `needsLogin`, nenhuma chamada à nuvem, também no 401 depois de renovar; texto no widget test |
| C7 | `test/ui/sync_settings_test.dart` `CONN-07 desconectado oferece só as nuvens disponíveis` | yes - só "Conectar ao Google Drive", nada de OneDrive; sem IDs, o aviso |
| C8 | `test/domain/sync/sync_service_test.dart` `CONN-08 sincroniza só com a nuvem conectada` | yes - a outra nuvem com zero chamadas; sem nuvem, nenhuma |
| C9 | `test/ui/sync_platform_test.dart` `CONN-09 conexão no Android, Windows e Linux` | yes - tipo de login por sistema e o botão na tela de cada um |
| C10 | `test/ui/sync_triggers_test.dart` `SYNC-01 abrir o app sincroniza` | yes - app montado inteiro, `create` sem login; o pedido mora no `initState` do `HomeShell` (desvio do design, não da spec: o `HomeShell` é montado uma vez por abertura e a troca de idioma ou tema não recria o estado) |
| C11 | `test/ui/sync_triggers_test.dart` `SYNC-02 revisão, lição e atividades pedem sincronização` | no - fala, ouvir e digitar pedem a cada resposta e o teste fixa isso (1 pedido depois da 1ª resposta de 10); a revisão usa deck de 1 cartão, então um pedido por resposta passaria igual (F3, F4) |
| C12 | `test/ui/sync_settings_test.dart` `SYNC-03 sincronizar agora mostra Sincronizado.` | yes |
| C13 | `test/ui/sync_settings_test.dart` `SYNC-04 última sincronização com data e hora local` | yes - `27/11/2026 14:05` exato em pt e `11/27/2026 14:05` em en; troca depois de sincronizar |
| C14 | `test/ui/sync_refresh_test.dart` `SYNC-05 tela aberta mostra o deck vindo da nuvem` | yes - lista de Decks aberta mostra o deck do outro banco sem reabrir |
| C15 | `test/domain/sync/sync_store_test.dart` `SYNC-06 revisão durante a sincronização é mantida` | yes - revisão e edição entre leitura e aplicação ficam, e sobem na rodada seguinte |
| C16 | `test/domain/sync/sync_controller_test.dart` `SYNC-07 pedidos durante a execução não sobrepõem` | yes - `maxActive` 1, 4 pedidos viram 2 rodadas |
| C17 | `test/domain/sync/sync_file_test.dart` `SYNC-08 arquivo único versionado na pasta do app` | no - prova nome, `tipo`, `versao_formato` e ida e volta, mas não a `appDataFolder`; essa parte só está em `drive_cloud_file_test.dart` (`SYNC-08 stat procura…`, `SYNC-08 create grava…`), fora da prova (F5) |
| C18 | `test/domain/sync/sync_merge_test.dart` `MRG-01 revisões dos dois aparelhos sem perda nem duplicata` | yes - uuids exatos `r1 r2 r3` nos dois sentidos |
| C19 | `test/domain/scheduler_test.dart` `MRG-02 agenda igual com o histórico juntado` | yes - mesma agenda com ordem e ids locais diferentes, desempate por `uuid` com valor esperado; banco a banco em `two_devices_test.dart` |
| C20 | `test/domain/sync/sync_merge_test.dart` `MRG-03 edição mais recente vence inteira` | yes - cartão inteiro de lá, nos dois sentidos, e empate por `alterado_por` |
| C21 | `test/domain/sync/sync_merge_test.dart` `MRG-04 apagar vence editar` | yes - edição posterior à marca some, cartão e deck; sonda com dois bancos também |
| C22 | `test/domain/sync/sync_merge_test.dart` `MRG-05 apagar deck leva cartões e revisões` | yes - inclui cartão criado depois da marca; banco em `sync_store_test.dart` |
| C23 | `test/domain/sync/sync_merge_test.dart` `MRG-06 item criado num aparelho aparece no outro` | yes - deck, cartão, lição e revisão nos dois sentidos |
| C24 | `test/domain/sync/sync_merge_test.dart` `MRG-07 lição concluída nos dois` | yes - chaves e datas exatas (a mais antiga) |
| C25 | `test/domain/sync/sync_merge_test.dart` `MRG-08 juntar de novo não muda nada` | yes - documento igual byte a byte; o banco é coberto só pelo atalho de `version` igual, mas a sonda com download forçado e com reconexão não mudou nenhuma linha |
| C26 | `test/domain/sync/sync_file_test.dart` `MRG-09 arquivo sem configurações nem lembrete` | yes - lista fechada de chaves de cada seção |
| C27 | `test/domain/writing/writing_history_sync_test.dart` `DATA-01 escrita soma os aparelhos sem contar duas vezes` | yes - `日` 3 com a data mais recente, cópia velha da linha daqui ignorada |
| C28 | `test/domain/sync/sync_merge_data_test.dart` `DATA-02 Frases juntadas e apagadas nos dois` | yes |
| C29 | `test/domain/writing/writing_history_sync_test.dart` `DATA-03 sequência com os dias dos dois aparelhos` | yes - atual 2 e recorde 2 |
| C30 | `test/domain/sync/sync_merge_data_test.dart` `DATA-04 quiz de kana dos dois sem duplicar` | yes |
| C31 | `test/domain/sync/sync_merge_data_test.dart` `DATA-05 Continuar com a última lição de qualquer aparelho` | yes - a de maior `em` vence nos dois sentidos |
| C32 | `test/domain/sync/sync_merge_first_test.dart` `FIRST-01 decks com mesmo nome e idioma viram um` | yes - normaliza nome; outro idioma não junta |
| C33 | `test/domain/sync/sync_merge_first_test.dart` `FIRST-02 cartões iguais viram um com as revisões` | yes - leitura diferente não junta; revisão igual não duplica |
| C34 | `test/domain/sync/sync_merge_first_test.dart` `FIRST-03 lições importadas iguais viram uma` | yes - palavras em outra ordem não juntam; chave `imported:` e Continuar acompanham |
| C35 | `test/domain/sync/sync_service_test.dart` `FIRST-04 cria o arquivo com os dados do aparelho` | yes |
| C36 | `test/domain/sync/sync_service_test.dart` `ERR-01 sem conexão mantém os dados e avisa` | no - só falha em `stat` e `download`; com a rede caindo no `update` o banco já recebeu a junção e muda (sonda), contra "manter os dados do aparelho sem mudança" (F1); corpo que para no meio nunca termina (F2) |
| C37 | `test/domain/sync/sync_store_test.dart` `ERR-02 falha no meio não muda o banco` | yes - falha em cada um dos 4 passos, banco igual byte a byte |
| C38 | `test/domain/sync/sync_service_test.dart` e `sync_file_test.dart` `ERR-03 versão nova do arquivo pede atualizar o app` | yes - banco e arquivo iguais, sem gravar; texto exato em `sync_l10n_test.dart` |
| C39 | `test/domain/sync/sync_service_test.dart` e `sync_file_test.dart` `ERR-04 arquivo danificado não muda nada` | yes - 24 casos de arquivo inválido |
| C40 | `test/domain/sync/sync_service_test.dart` `ERR-05 arquivo mudou antes de gravar e nada se perde` | yes - outro aparelho grava entre a leitura e a gravação, os 3 decks ficam no arquivo e no banco; limite de 4 leituras no teste vizinho. A conferência de `version` deixa uma janela entre o 2º `stat` e o `PATCH` (Drive v3 sem gravação condicional, risco aceito no design); o aparelho sobrescrito reenvia na rodada seguinte porque o banco dele guarda tudo |
| C41 | `test/domain/sync/sync_service_test.dart` `ERR-06 Drive sem espaço avisa e mantém os dados` | yes - texto e nuvem intacta; o banco fica com a junção, leitura do design ("Banco tem a junção") que não perde estudo |
| C42 | `test/domain/sync/sync_merge_test.dart` `ERR-07 nome repetido ganha cópia` | yes - o de `criado_em` mais novo, `(cópia 2)`, mesmo resultado no outro aparelho |
| C43 | `test/l10n/sync_l10n_test.dart` `ERR-08 textos da sincronização em pt e en` | yes - valor a valor |
| C44 | `test/domain/sync/sync_backup_test.dart` `ERR-09 backup antes de apagar muito` | yes - 2 de 5 grava, 1 de 5 não (fronteira de 20%), restaura pelo Importar; data na tela no widget test |
| C45 | `test/domain/sync/sync_service_test.dart` `ERR-10 arquivo acima de 50 MB não é baixado` | yes - `max + 1` sem download e banco igual; parada durante o download em `drive_cloud_file_test.dart`; exatamente 50 MB baixa (sonda) |
| C46 | `test/data/migration_v8_test.dart` `MRG-06 migração 7 para 8 mantém dados e cria uuid` | yes - cada coluna de cada tabela, uuid v4/v5 únicos |
| C47 | `test/data/google_auth_desktop_test.dart` `CONN-04 desconectar no PC revoga no Google` | yes - POST exato ao `revoke`; offline guarda e revoga na abertura seguinte |
| C48 | `test/data/google_auth_desktop_test.dart` `CONN-05 cofre sem access token` | yes - mapa exato do cofre |
| C49 | `test/domain/sync/sync_service_test.dart` `ERR-01 erro guardado sem token nem conteúdo` | yes - cada tipo de erro com token e conteúdo na exceção, nenhuma linha do `SyncState` os contém |
| C50 | `git check-ignore -q google_ids.json` | yes - e `git ls-files` sem o arquivo nem segredo |
| C51 | `test/data/google_auth_desktop_test.dart` `CONN-01 retorno local confere state e PKCE` | yes - servidor local real, `code_challenge` = S256 do `code_verifier`, state errado não troca o código |
| C52 | walk - Linux com a conta real | teste manual em 2026-11-27 no Linux |
| C53 | walk - Android e Windows com a mesma conta | walk pendente - `**Walked:** none`, não aprovado |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 - ERR-01: rede que cai no envio muda os dados do aparelho | `sync_service.dart` aplica a junção (`store.apply`) antes de `update`/`create`; sonda com `fail['update'] = offline` deu banco diferente do de antes; C36 só falha `stat` e `download`. O design ("Falha da nuvem depois de gravar no banco") aceita isso, a spec ERR-01 diz "sem mudança" e não há desvio aprovado | decidir com o usuário: ou registrar o desvio na spec (novo ID, a junção fica no banco quando o envio falha) com teste do `update` offline, ou adiar o `apply` para depois do envio | 7407b35 |
| F2 - ERR-01: download que para no meio nunca termina e trava as sincronizações seguintes | `drive_cloud_file.dart` põe `timeout(60 s)` só no `send` (cabeçalhos); o `await for` do corpo não tem prazo. Sonda: corpo parado continua esperando; com o `_running` do `SyncController` preso, todo pedido seguinte (SYNC-07) espera o mesmo Future | prazo também na leitura do corpo (ex.: `stream.timeout`) virando `CloudError(offline)`, com teste de corpo parado | 4f5e289 |
| F3 - SYNC-02: fala, ouvir e digitar sincronizam a cada resposta, não quando a atividade termina | `speaking_page.dart`, `listening_page.dart`, `typing_page.dart` chamam `StudiedScope.notify` junto do `markToday`; o teste espera 1 pedido depois da 1ª resposta. A spec diz "quando … uma atividade … termina" e não lista o desvio | levar ao usuário: aprovar e registrar na spec, ou pedir no fim da rodada e o teste exigir 0 pedidos até a última resposta e 1 no fim | 3909792 |
| F4 - SYNC-02: o caso da revisão não distingue "fim" de "cada resposta" | `sync_triggers_test.dart`: deck com um cartão só, a primeira resposta já é o fim | revisar um deck de 2+ cartões e exigir 0 pedidos depois da 1ª resposta e 1 no fim | bbda126 |
| F5 - C17 não prova a pasta oculta do app | o teste citado só confere `syncFileName`, `tipo` e `versao_formato`; `spaces=appDataFolder` e `parents:["appDataFolder"]` estão em testes de `drive_cloud_file_test.dart` que nenhuma prova seleciona | pôr esses testes na prova de C17 (linha própria no `Run unit`) ou fazer o teste citado conferir a `appDataFolder` | 172b09c |
