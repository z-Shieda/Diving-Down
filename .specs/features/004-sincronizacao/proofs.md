# 004-sincronizacao proofs

> **Revisão 3 (2026-11-28)**: este arquivo registra a revisão 2 (Google Drive com login OAuth), implementada e depois retirada pelo AD-017. A revisão em vigor está em `spec.md` e `design.md`; as regras de junção registradas aqui continuam valendo.

**HEAD**: 62224d0
**Tree**: clean
**Shell**: /bin/sh
**Result**: 56 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ CONN-01 conectar abre o login do Google` | pass |
| C2 | `run unit / ✅ CONN-02 login ok mostra a conta e sincroniza` | pass |
| C3 | `run unit / ✅ CONN-03 login cancelado mostra o aviso e não muda dados` | pass |
| C4 | `run unit / ✅ CONN-04 desconectar mantém dados e arquivo` | pass |
| C5 | `run unit / ✅ CONN-05 reabrir continua conectado` | pass |
| C6 | `run unit / ✅ CONN-06 acesso recusado pede novo login e não sincroniza` | pass |
| C7 | `run unit / ✅ CONN-07 desconectado oferece só as nuvens disponíveis` | pass |
| C8 | `run unit / ✅ CONN-08 sincroniza só com a nuvem conectada` | pass |
| C9 | `run unit / ✅ CONN-09 conexão no Android, Windows e Linux` | pass |
| C10 | `run unit / ✅ SYNC-01 abrir o app sincroniza` | pass |
| C11 | `run unit / ✅ SYNC-02 revisão, lição e atividades pedem sincronização` | pass |
| C12 | `run unit / ✅ SYNC-03 sincronizar agora mostra Sincronizado.` | pass |
| C13 | `run unit / ✅ SYNC-04 última sincronização com data e hora local` | pass |
| C14 | `run unit / ✅ SYNC-05 tela aberta mostra o deck vindo da nuvem` | pass |
| C15 | `run unit / ✅ SYNC-06 revisão durante a sincronização é mantida` | pass |
| C16 | `run unit / ✅ SYNC-07 pedidos durante a execução não sobrepõem` | pass |
| C17 | `run unit / ✅ SYNC-08 arquivo único versionado na pasta do app` | pass |
| C18 | `run unit / ✅ MRG-01 revisões dos dois aparelhos sem perda nem duplicata` | pass |
| C19 | `run unit / ✅ MRG-02 agenda igual com o histórico juntado` | pass |
| C20 | `run unit / ✅ MRG-03 edição mais recente vence inteira` | pass |
| C21 | `run unit / ✅ MRG-04 apagar vence editar` | pass |
| C22 | `run unit / ✅ MRG-05 apagar deck leva cartões e revisões` | pass |
| C23 | `run unit / ✅ MRG-06 item criado num aparelho aparece no outro` | pass |
| C24 | `run unit / ✅ MRG-07 lição concluída nos dois` | pass |
| C25 | `run unit / ✅ MRG-08 juntar de novo não muda nada` | pass |
| C26 | `run unit / ✅ MRG-09 arquivo sem configurações nem lembrete` | pass |
| C27 | `run unit / ✅ DATA-01 escrita soma os aparelhos sem contar duas vezes` | pass |
| C28 | `run unit / ✅ DATA-02 Frases juntadas e apagadas nos dois` | pass |
| C29 | `run unit / ✅ DATA-03 sequência com os dias dos dois aparelhos` | pass |
| C30 | `run unit / ✅ DATA-04 quiz de kana dos dois sem duplicar` | pass |
| C31 | `run unit / ✅ DATA-05 Continuar com a última lição de qualquer aparelho` | pass |
| C32 | `run unit / ✅ FIRST-01 decks com mesmo nome e idioma viram um` | pass |
| C33 | `run unit / ✅ FIRST-02 cartões iguais viram um com as revisões` | pass |
| C34 | `run unit / ✅ FIRST-03 lições importadas iguais viram uma` | pass |
| C35 | `run unit / ✅ FIRST-04 cria o arquivo com os dados do aparelho` | pass |
| C36 | `run unit / ✅ ERR-01 sem conexão mantém os dados e avisa` | pass |
| C37 | `run unit / ✅ ERR-02 falha no meio não muda o banco` | pass |
| C38 | `run unit / ✅ ERR-03 versão nova do arquivo pede atualizar o app` | pass |
| C39 | `run unit / ✅ ERR-04 arquivo danificado não muda nada` | pass |
| C40 | `run unit / ✅ ERR-05 arquivo mudou antes de gravar e nada se perde` | pass |
| C41 | `run unit / ✅ ERR-06 Drive sem espaço avisa e mantém os dados` | pass |
| C42 | `run unit / ✅ ERR-07 nome repetido ganha cópia` | pass |
| C43 | `run unit / ✅ ERR-08 textos da sincronização em pt e en` | pass |
| C44 | `run unit / ✅ ERR-09 backup antes de apagar muito` | pass |
| C45 | `run unit / ✅ ERR-10 arquivo acima de 50 MB não é baixado` | pass |
| C46 | `run unit / ✅ MRG-06 migração 7 para 8 mantém dados e cria uuid` | pass |
| C47 | `run unit / ✅ CONN-04 desconectar no PC revoga no Google` | pass |
| C48 | `run unit / ✅ CONN-05 cofre sem access token` | pass |
| C49 | `run unit / ✅ ERR-01 erro guardado sem token nem conteúdo` | pass |
| C50 | `git check-ignore -q google_ids.json` | pass |
| C51 | `run unit / ✅ CONN-01 retorno local confere state e PKCE` | pass |
| C52 | `walk - Linux com google_ids.json: conectar, sincronizar duas vezes com uma revisão no meio, conferir a version` | pass (Walked) |
| C53 | `walk - no PC com Windows: build do APK e do EXE, conectar os dois, revisar no Android, abrir no Windows e ver ` | pass (Walked) |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build linux --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-11 sem voz japonesa mostra aviso com passos
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-03 voz ja-JP é escolhida e fala o texto
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-03 locale ja_JP também vale
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-11 sem voz japonesa não fala
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-11 getVoices que lança ou volta nulo conta como sem voz
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-12 speak que devolve 0 ou lança falha
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-13 nova fala para a anterior
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-04 devagar usa metade da velocidade normal
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-10 voz japonesa que exige rede não é escolhida
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-25 voz japonesa sem dados instalados conta como sem voz
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-26 erro de síntese depois do início mostra aviso
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-10 fala sem pedido à internet
::endgroup::

🎉 1057 tests passed.
```

`git check-ignore -q google_ids.json` - exit 0

```
(no output)
```
