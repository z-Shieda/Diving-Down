# 015-versao-linux proofs

**HEAD**: c5ceabb
**Tree**: clean
**Shell**: /bin/sh
**Result**: 31 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `flutter build linux --release && test -x build/linux/x64/release/bundle/diving_down` | pass |
| C2 | `walk - abrir bundle/diving_down, ver a aba Início e o título da janela` | pass (Walked) |
| C3 | `walk - criar um deck, revisar um cartão, fechar, abrir, ver o deck e a revisão` | pass (Walked) |
| C4 | `run unit / ✅ LNX-04 Linux usa a barra lateral` | pass |
| C5 | `run unit / ✅ LNX-05 kanji serifado no Linux` | pass |
| C6 | `walk - tocar Importar e ver o filtro de .json e .apkg no seletor` | pass (Walked) |
| C7 | `run unit / ✅ LNX-07 Linux sem lembrete diário` | pass |
| C8 | `walk - desenhar 日 com o mouse, ver o candidato, Ctrl+Z e ver o último traço sumir` | pass (Walked) |
| C9 | `run unit / ✅ LNX-10 Ouvir chama o Open JTalk na velocidade normal` | pass |
| C10 | `run unit / ✅ LNX-11 Ouvir devagar usa -r 0.5` | pass |
| C11 | `run unit / ✅ LNX-12 fala nova para a anterior` | pass |
| C12 | `run unit / ✅ LNX-13 stop mata o tocador em curso` | pass |
| C13 | `run unit / ✅ LNX-14 falta do Open JTalk vira sem voz japonesa` | pass |
| C14 | `run unit / ✅ LNX-15 sem tocador ou erro do Open JTalk vira falha` | pass |
| C15 | `run unit / ✅ LNX-16 Open JTalk instalado depois fala no pedido seguinte` | pass |
| C16 | `run unit / ✅ LNX-17 voz do Linux só chama open_jtalk e o tocador` | pass |
| C17 | `run unit / ✅ LNX-18 Linux usa o JTalkSpeaker` | pass |
| C18 | `run unit / ✅ LNX-20 Linux avisa que a fala não funciona` | pass |
| C19 | `run unit / ✅ LNX-21 rodada segue na mesma palavra depois do aviso` | pass |
| C20 | `run unit / ✅ LNX-22 aviso do Linux não marca o dia` | pass |
| C21 | `bash tool/linux/package.sh && tar tzf build/diving_down-linux-x64.tar.gz / grep -q 'diving_down-linux-x64/bund` | pass |
| C22 | `run unit / ✅ LNX-31 instalar.sh cria o atalho no menu` | pass |
| C23 | `walk - rodar ./instalar.sh, procurar "Diving Down" no menu do Zorin e abrir` | pass (Walked) |
| C24 | `run unit / ✅ LNX-40 texto em branco não chama o Open JTalk vazio` | pass |
| C25 | `run unit / ✅ LNX-41 erro ao gravar o texto vira falha` | pass |
| C26 | `walk - abrir normal (Wayland) e com GDK_BACKEND=x11, ver a aba Início nos dois` | pass (Walked) |
| C27 | `run unit / ✅ LNX-14 LNX-20 textos do Linux em pt e en` | pass |
| C28 | `run unit / ✅ LNX-43 quebra de linha vira 、 antes do Open JTalk` | pass |
| C29 | `walk - na publicação autorizada pelo usuário, gh release view <tag> lista diving_down-linux-x64.tar.gz` | pass (Walked) |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |

## Output

`Run unit` - exit 0

```
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/jtalk_speaker_test.dart: LNX-40 texto em branco não chama o Open JTalk vazio
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-11 getVoices que lança ou volta nulo conta como sem voz
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/jtalk_speaker_test.dart: LNX-41 erro ao gravar o texto vira falha
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-12 speak que devolve 0 ou lança falha
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-13 nova fala para a anterior
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/jtalk_speaker_test.dart: LNX-43 quebra de linha vira 、 antes do Open JTalk
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-04 devagar usa metade da velocidade normal
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-10 voz japonesa que exige rede não é escolhida
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-25 voz japonesa sem dados instalados conta como sem voz
✅ /home/shieda/Claude_projetos/Diving-Down/test/ui/lessons_page_test.dart: PACK2-05 lição 1 continua concluída e a 31 não
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-26 erro de síntese depois do início mostra aviso
✅ /home/shieda/Claude_projetos/Diving-Down/test/data/tts_speaker_test.dart: VOZ-10 fala sem pedido à internet
::endgroup::

🎉 906 tests passed.
```

`flutter build linux --release && test -x build/linux/x64/release/bundle/diving_down` - exit 0

```
Building Linux application.
✓ Built build/linux/x64/release/bundle/diving_down
```

`bash tool/linux/package.sh && tar tzf build/diving_down-linux-x64.tar.gz / grep -q 'diving_down-linux-x64/bund` - exit 0

```
Building Linux application.
✓ Built build/linux/x64/release/bundle/diving_down
Pacote gerado em /home/shieda/Claude_projetos/Diving-Down/build/diving_down-linux-x64.tar.gz
```
