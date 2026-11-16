# 009 Ouvir a pronúncia verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 7d48f43
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/review_listen_test.dart` `VOZ-01 revisão mostra os botões com a resposta` | sim - com a resposta à mostra acha os dois botões e as falas exatas `[('みず', false), ('みず', true)]` |
| C2 | `test/ui/review_listen_test.dart` `VOZ-02 revisão sem botões antes da resposta` | sim - frente à mostra, nenhum botão e nenhuma fala; o C1 no mesmo harness mostra que a carga do deck termina, então a ausência não vem de carga pendente |
| C3 | `test/ui/listen_buttons_test.dart` `VOZ-03 ouvir fala com a voz japonesa na velocidade normal` | parcial - prova texto e `slow: false` até o `Speaker` falso; a escolha da voz japonesa e o valor 0.5 só aparecem em `tts_speaker_test.dart` `VOZ-03 voz ja-JP é escolhida e fala o texto`, que a prova não seleciona |
| C4 | `test/data/tts_speaker_test.dart` `VOZ-04 devagar usa metade da velocidade normal` | sim - Android e Windows, efetivo 1.0 e 0.5; a conversão `effectiveRate` do teste confere com o plugin 4.2.5 (Android `rate * 2`, `FlutterTtsPlugin.kt:394`; Windows ramo WinRT `newRate + 0.5`, `flutter_tts_plugin.cpp:145`, o compilado no desktop porque `windows.h` vem antes do `#if WINAPI_FAMILY`) |
| C5 | `test/domain/speech/speech_text_test.dart` `VOZ-05 texto falado é a leitura ou a frente` | sim - leitura, sem leitura e leitura vazia, valores exatos; não cobre leitura só com espaços (ver Findings) |
| C6 | `test/domain/speech/speech_text_test.dart` `VOZ-06 kanji fala on, kun e exemplo` | sim - string exata `にち、じつ。ひ、か。きょう` do catálogo real, por `forKanji` e por `forCard` |
| C7 | `test/ui/listen_buttons_test.dart` `VOZ-07 nada fala sem toque` | sim - botões montados, `calls` vazio e sem dono; nas telas, as listas exatas de falas de C1, C16, C23 pegariam uma fala automática |
| C8 | `test/domain/speech/speech_text_test.dart` `VOZ-08 deck que não é japonês sem botões` | sim - `en` e `pt` dão `null`, inclusive com `犬`/`いぬ` |
| C9 | `test/domain/speech/speech_text_test.dart` `VOZ-09 texto sem japonês sem botões` | sim - `dog`, `123`, leitura `inu` dão `null`; `Tシャツ` conta como japonês |
| C10 | `test/data/tts_speaker_test.dart` `VOZ-10 fala sem pedido à internet` | parcial - varre os fontes por imports de rede; passaria com uma voz `network_required: '1'` escolhida. Isso só está em `VOZ-10 voz japonesa que exige rede não é escolhida`, que a prova não seleciona |
| C11 | `test/ui/listen_buttons_test.dart` `VOZ-11 sem voz japonesa mostra aviso com passos` | parcial - título exato e passos de Android e Windows, um sem o outro; "não tocar som" não é afirmado aqui (o falso só devolve o resultado), só em `tts_speaker_test.dart` `VOZ-11 sem voz japonesa não fala` |
| C12 | `test/ui/listen_buttons_test.dart` `VOZ-12 falha da fala mostra aviso e tela segue` | sim - aviso com título e passos, fecha, e o toque seguinte fala sem aviso |
| C13 | `test/data/tts_speaker_test.dart` `VOZ-13 nova fala para a anterior` | sim - exige `stop` no canal entre o primeiro e o segundo `speak` |
| C14 | `test/ui/listen_buttons_test.dart` `VOZ-14 sair da tela para a fala` | sim - ao retirar os botões, dono `null` e `stops == 1`; o teste irmão garante que retirar outros botões não para |
| C15 | `test/l10n/speech_l10n_test.dart` `VOZ-15 textos da voz em pt e en` | sim - os cinco textos, valor a valor, nas duas línguas |
| C16 | `test/ui/lesson_listen_test.dart` `VOZ-16 lição fala o kana da palavra` | sim - `今日` fala `きょう` (o kana, não a frente) nas duas velocidades; a palavra seguinte fala `ありがとう` |
| C17 | `test/ui/exercise_listen_test.dart` `VOZ-17 exercício respondido fala o kana` | sim - depois de responder, falas exatas do kana da pergunta |
| C18 | `test/ui/exercise_listen_test.dart` `VOZ-18 exercício sem resposta sem botões` | sim - sem botões e sem falas antes de responder; o irmão cobre a pergunta nova após "Continuar" |
| C19 | `test/ui/kana_board_listen_test.dart` `VOZ-19 detalhe do kana fala o kana` | sim - `あ` nas duas velocidades e `ファ`; `が` e `きゃ` no irmão |
| C20 | `test/ui/kana_board_listen_test.dart` `VOZ-20 sinais sem som não têm botões` | sim - `っ`, `ッ` e `ー` abrem o detalhe sem botões, sem falas |
| C21 | `test/ui/kana_quiz_listen_test.dart` `VOZ-21 quiz respondido fala a pergunta` | sim - duas perguntas, kana da pergunta em qualquer sentido, botões somem após "Continuar"; palavra com `っ` no irmão |
| C22 | `test/ui/kana_quiz_listen_test.dart` `VOZ-22 quiz sem resposta sem botões` | sim |
| C23 | `test/ui/cards_listen_test.dart` `VOZ-23 lista fala o texto de cada cartão` | sim - linha com leitura fala `みず`, sem leitura fala `火`; 日 do catálogo no irmão |
| C24 | `test/ui/cards_listen_test.dart` `VOZ-24 lista de deck não japonês sem botões` | sim - deck `pt` com `水`/`みず` sem botões e sem falas |
| C25 | `test/data/tts_speaker_test.dart` `VOZ-25 voz japonesa sem dados instalados conta como sem voz` | sim - `features` com `notInstalled` dá `noJapaneseVoice` sem `setVoice` nem `speak`; formato confere com `FlutterTtsPlugin.kt:624` |
| C26 | `test/data/tts_speaker_test.dart` `VOZ-26 erro de síntese depois do início mostra aviso` | sim - `speak.onError` real pelo canal mostra o título; erro depois de parar não mostra |
| C27 | `test/ui/cards_listen_test.dart` `VOZ-27 última linha da lista fica tocável` | sim - rola até `と` e exige `calls == ['と']`; um toque que caísse no "Adicionar cartão" deixaria `calls` vazio |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| Leitura só com espaços tira os botões de um cartão com frente japonesa | Exemplo próprio em `HEAD`: `SpeechText.forCard(language: ja, front: '水', reading: ' ')` dá `null`. `CardService._reading` (`lib/domain/card_service.dart:59`) e o import Anki (`anki_import_service.dart:112`) só tratam `''` como sem leitura, então `' '` fica gravado como leitura; `speech_text.dart` usa `reading.isNotEmpty` | Em `SpeechText.forCard`, tratar leitura com `trim().isEmpty` como sem leitura (VOZ-05), e somar o caso `' '` ao teste de C5 | 297564a - C5 (`VOZ-05 texto falado é a leitura ou a frente` agora com `reading: ' '`) |
| Kana de meia largura não conta como japonês | Exemplo próprio em `HEAD`: `forCard(language: ja, front: 'ﾈｺ')` dá `null`; o regex de `SpeechText.hasJapanese` cobre `぀-ヿ`, mas não `ｦ-ﾟ` (U+FF66-FF9F). VOZ-09/VOZ-23 dão botões a todo texto com kana | Incluir `ｦ-ﾟ` no regex de `hasJapanese` e um caso `ﾈｺ` no teste de C9 (baixa gravidade: aparece em decks Anki importados) | 297564a - C9 (`VOZ-09 texto sem japonês sem botões` agora com `ﾈｺ`) |
| C3, C10 e C11 selecionam um teste que prova só parte do critério | C3: `listen_buttons_test.dart:47` não afirma a voz japonesa nem a velocidade enviada ao plugin; C10: `tts_speaker_test.dart:222` só varre imports e passaria com voz `network_required: '1'`; C11: `listen_buttons_test.dart:78` não afirma que nada soou. As metades que faltam estão em testes irmãos (`tts_speaker_test.dart:67`, `:145`, `:90`) que as provas não rodam pelo nome | Juntar cada par num teste com o nome que a prova seleciona (ou apontar o `Proof:` de C3, C10 e C11 para um nome que case os dois), para que a prova falhe se a voz, a rede ou o som estiverem errados | e5352db - C3, C10 e C11 (os nomes dos Proofs agora são testes de ponta a ponta com o TtsSpeaker real) |
