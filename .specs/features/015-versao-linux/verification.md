# 015 Versão Linux verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 3200750 (diff julgado: `5205308.2a46ac1`)
**Verifier**: independent sub-agent (author != verifier)

Walks de 2026-11-27 registrados em `**Walked:**` de tasks.md: C2, C3, C8, C23 e C26 feitos pelo usuário; C6 aceito sem walk; C29 espera a publicação. Todos os findings fechados.

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `flutter build linux --release && test -x build/linux/x64/release/bundle/diving_down` | yes |
| C2 | walk - abrir `bundle/diving_down`, aba Início e título | teste manual em 2026-11-27 (abriu, telas ok) |
| C3 | walk - criar deck, revisar, fechar, abrir | teste manual em 2026-11-27 |
| C4 | `test/ui/home_shell_test.dart` `LNX-04 Linux usa a barra lateral` | yes - `NavigationRail` na borda esquerda, sem `NavigationBar` |
| C5 | `test/ui/kanji_serif_test.dart` `LNX-05 kanji serifado no Linux` | yes - família e reserva exatas |
| C6 | walk - Importar com filtro `.json`/`.apkg` | walk não feito; aceito sem teste manual |
| C7 | `test/ui/settings_reminder_test.dart` `LNX-07 Linux sem lembrete diário` | yes |
| C8 | walk - desenhar 日 com o mouse, `Ctrl+Z` | teste manual em 2026-11-27 |
| C9 | `test/data/jtalk_speaker_test.dart` `LNX-10 Ouvir chama o Open JTalk na velocidade normal` | yes - argumentos exatos; conferi com o `open_jtalk` real: os mesmos argumentos saem 0 e geram WAV |
| C10 | `test/data/jtalk_speaker_test.dart` `LNX-11 Ouvir devagar usa -r 0.5` | yes - real: `-r 0.5` dobra o WAV (116204 → 232844 bytes) |
| C11 | `test/data/jtalk_speaker_test.dart` `LNX-12 fala nova para a anterior` | parcial - só cobre a anterior já tocando; pedido novo durante a síntese da anterior não é testado e quebra (F1) |
| C12 | `test/data/jtalk_speaker_test.dart` `LNX-13 stop mata o tocador em curso` | parcial - cobre tocando e durante a síntese; stop durante o `start` do tocador deixa o tocador vivo (F2) |
| C13 | `test/data/jtalk_speaker_test.dart` `LNX-14 falta do Open JTalk vira sem voz japonesa` | yes - cada uma das 3 faltas, o `/usr/bin` fora do PATH e o comando no aviso |
| C14 | `test/data/jtalk_speaker_test.dart` `LNX-15 sem tocador ou erro do Open JTalk vira falha` | yes - inclui tocador saindo ≠0 depois de começar; tocador morto por nós não avisa (C11) |
| C15 | `test/data/jtalk_speaker_test.dart` `LNX-16 Open JTalk instalado depois fala no pedido seguinte` | yes |
| C16 | `test/data/jtalk_speaker_test.dart` `LNX-17 voz do Linux só chama open_jtalk e o tocador` | yes - o speaker só faz E/S pelo `ProcessRunner`; o teste confere os dois programas |
| C17 | `test/ui/app_platform_test.dart` `LNX-18 Linux usa o JTalkSpeaker` | parcial - tipos certos, mas o exercício confere só a 1ª palavra; LNX-18 diz "cada palavra" (F4) |
| C18 | `test/ui/speaking_page_test.dart` `LNX-20 Linux avisa que a fala não funciona` | yes - título e texto exatos; o `LinuxHearer` real é provado em `linux_hearer_test.dart` e ligado em C17 |
| C19 | `test/ui/speaking_page_test.dart` `LNX-21 rodada segue na mesma palavra depois do aviso` | yes |
| C20 | `test/ui/speaking_page_test.dart` `LNX-22 aviso do Linux não marca o dia` | yes |
| C21 | `bash tool/linux/package.sh && tar tzf. \| grep -q 'diving_down-linux-x64/bundle/diving_down$'` | yes para o pacote (conferi `instalar.sh` e o ícone no tar); a Release em si não é provada (F7) |
| C22 | `test/tool/instalar_test.dart` `LNX-31 instalar.sh cria o atalho no menu` | parcial - caminho sem espaço só; o ramo de aspas não tem teste e `%`/`$` no caminho geram `.desktop` inválido (F5) |
| C23 | walk - `./instalar.sh` e abrir pelo menu do Zorin | teste manual em 2026-11-27 |
| C24 | `test/data/jtalk_speaker_test.dart` `LNX-40 texto em branco não chama o Open JTalk vazio` | yes - as duas partes do SPEC_DEVIATION |
| C25 | `test/data/jtalk_speaker_test.dart` `LNX-41 erro ao gravar o texto vira falha` | yes |
| C26 | walk - Wayland e `GDK_BACKEND=x11` | teste manual em 2026-11-27 (normal e X11) |
| C27 | `test/l10n/linux_l10n_test.dart` `LNX-14 LNX-20 textos do Linux em pt e en` | yes - valores exatos nas duas línguas |
| C28 | `test/data/jtalk_speaker_test.dart` `LNX-43 quebra de linha vira 、 antes do Open JTalk` | yes - julgado pelo orquestrador depois do Verifier: 4 entradas com `\n`/`\r\n` no início, no meio e no fim gravam texto sem quebra e um só `open_jtalk`; só quebras não roda nada |
| C29 | walk - `gh release view <tag>` lista o `.tar.gz` | walk feito em 2026-11-27: `gh release view v0.21.0` lista `DivingDown-v0.21.0-linux-x64.tar.gz`; EXE e APK entram depois, do PC com Windows |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 (C11, LNX-12) Pedido novo durante a síntese da anterior roda dois `open_jtalk` gravando o mesmo `fala.wav`; o tocador de B pode tocar o áudio de A ou um WAV pela metade | Sonda com `pendingRun`: eventos `run open_jtalk, run open_jtalk, start pw-play` com o mesmo `-ow /tmp/diving_down/fala.wav`; o `open_jtalk` de A termina depois que B já toca | Nome de arquivo por pedido (`fala-<turn>.txt/.wav`) ou rodar o `open_jtalk` com `start` e matá-lo no `stopSpeaking`; teste: B pedido durante a síntese de A usa outro `-ow` (ou mata A) | 06694fe |
| F2 (C12, LNX-13) `stop` entre a checagem do turno e o fim do `_runner.start` não para nada: o tocador começa depois e nunca é morto | Sonda com `start` que espera: `killed=[false]` depois de `stop` | Depois do `await _runner.start(.)`, se `turn != _turn`, `kill` e sair; teste com runner falso cujo `start` espera um Completer | 06694fe |
| F3 (LNX-10, sem check) Texto com quebra de linha: o `open_jtalk` fala só a 1ª linha; quebra no início sai 1 e vira falha. O import do Anki transforma `<br>` em `\n` (`anki_text.dart:100`) | Real: `ねこ\nいぬ` gera WAV idêntico (cmp) ao de `ねこ`; `\nねこ` → "waveform cannot be synthesized", rc=1 | Trocar quebras por espaço ou `、` antes do `writeText`; teste: `speak('ねこ\nいぬ')` grava texto sem `\n` | 411d82e (LNX-43, C28) |
| F4 (C17, LNX-18) O teste confere só a 1ª palavra do exercício de ouvir; LNX-18 diz "cada palavra" | `app_platform_test.dart`: `expect(runner.written.values, ['せんせい'])` e para | Avançar para a 2ª palavra e conferir `['せんせい', 'みず']` nas chamadas do runner | 5c67fc8 |
| F5 (C22, LNX-31) O ramo do caminho com espaço não tem teste; caminho com `%` ou `$` gera `.desktop` que o `desktop-file-validate` recusa | Sonda: "Meus Apps" ok; `cem%` → "invalid field code"; `a$b` → "reserved character '$' outside of a quote" | Sempre pôr aspas e escapar `\ " \` $` e `%`→`%%` no `Exec`; teste com pasta "Meus Apps" que confere `Exec="…"` e roda `desktop-file-validate` quando existir | 2036d7c |
| F6 (C2, C3, C6, C8, C23, C26) `proofs.md` marca os 6 walks como "pass (Walked)", mas `**Walked:** none` | `proofs.md` linhas C2.C26 vs. `## Handoff` de tasks.md | Usuário faz os walks, preenche `**Walked:**` e o `check_proofs.py` roda de novo; ver por que o script marcou walk não feito como pass | 8f11394 |
| F7 (C21, LNX-30) A prova mostra o `.tar.gz`, não que a Release o traz; publicar é manual (CLAUDE.md, "Release no fim de cada lote") | Nenhum workflow em `.github`; C21 só roda `package.sh` | Pôr o `.tar.gz` no passo da Release (CLAUDE.md ou script) e um walk/check que confere o asset na Release | c5ceabb |

Sondado sem finding: `which` com PATH sem `open_jtalk` mas `/usr/bin` com ele (vale o `/usr/bin`, testado em C13); tocador que sai ≠0 depois de morto (não avisa); `isDesktop`/passos para macOS, iOS e fuchsia caem em barra de baixo e passos do Android — fora de escopo (sem pasta `macos/`), sem efeito no Linux. Testes temporários apagados; árvore limpa.
