# 010 Atividades com voz verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 3329aee
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/speaking_decks_test.dart` `FALA-01 deck japonês mostra Falar` | sim - acha o botão na linha do deck `ja` e abre a `SpeakingPage` |
| C2 | `test/ui/speaking_decks_test.dart` `FALA-02 deck que não é japonês sem Falar` | sim - decks `en` e `pt` sem o tooltip "Falar" |
| C3 | `test/domain/speech/speaking_round_test.dart` `FALA-03 rodada sorteia 10 cartões distintos` | sim - ids exatos com semente, 10 distintos, subconjunto dos elegíveis |
| C4 | `test/domain/speech/speaking_round_test.dart` `FALA-04 rodada com menos de 10 usa todos` | sim - bordas 1 e 9, `unorderedEquals` |
| C5 | `test/ui/speaking_decks_test.dart` `FALA-05 sem cartão elegível mostra a mensagem` | sim - texto exato e nenhuma `SpeakingPage` |
| C6 | `test/domain/card_service_test.dart` `FALA-05 elegível é revisado e tem japonês` | sim - sem revisão, prática, romaji e outro deck, com a lista exata |
| C7 | `test/ui/speaking_page_test.dart` `FALA-06 palavra mostra frente leitura e contador sem o verso` | sim - frente, kana, romaji, contador, sem verso, com e sem "Mostrar kana" |
| C8 | `test/ui/speaking_page_test.dart` `FALA-07 microfone mostra Ouvindo até o fim` | sim - "Ouvindo…" ausente antes, presente durante, ausente depois |
| C9 | `test/data/stt_hearer_test.dart` `FALA-07 ouve em japonês e devolve as alternativas` | sim - `localeId` ja_JP, `onDevice` true e as 3 alternativas na ordem |
| C10 | `test/ui/speaking_page_test.dart` `FALA-08 tentativa mostra porcentagem texto ouvido e botões de ouvir` | sim - 100%, texto ouvido e as duas chaves dos botões |
| C11 | `test/domain/speech/pronunciation_score_test.dart` `FALA-09 normaliza o texto antes de comparar` | sim - katakana, meia largura com ﾞ/ﾟ, espaço, pontuação, ＡＢＣ, ー |
| C12 | `test/domain/speech/pronunciation_score_test.dart` `FALA-09 calcula a porcentagem pela distância de edição` | sim - os 5 exemplos da spec com o valor exato, 67 no arredondamento, alternativas e vazios |
| C13 | `test/domain/speech/pronunciation_score_test.dart` `FALA-10 alvos incluem frente leitura e leituras do kanji` | sim - lista exata de alvos do 日 do catálogo real, ひ e にち dão 100 |
| C14 | `test/ui/speaking_page_test.dart` `FALA-11 cor da porcentagem por faixa` | sim - bordas 100/80/79/50/49/0 e a cor na tela |
| C15 | `test/domain/speech/speaking_round_test.dart` `FALA-12 permite até 3 tentativas por palavra` | sim - `canTry` depois de 0, 1 e 2 tentativas |
| C16 | `test/ui/speaking_page_test.dart` `FALA-13 microfone desativado depois da terceira tentativa` | sim - habilitado após 1 e 2, `onPressed` nulo após 3, `hears` fica 3 |
| C17 | `test/domain/speech/speaking_round_test.dart` `FALA-14 vale a maior porcentagem da palavra` | sim - 40, 90, 60 → melhor 90 |
| C18 | `test/ui/speaking_page_test.dart` `FALA-15 próxima mostra a palavra seguinte` | sim - com e sem tentativa, contador e frente seguintes, % limpa |
| C19 | `test/ui/speaking_page_test.dart` `FALA-16 resultado mostra cada palavra e a média` | sim - 90%, "—", 75% e média 83% (82,5 arredondado) |
| C20 | `test/ui/speaking_page_test.dart` `FALA-17 resultado sem média quando tudo foi pulado` | sim - média "—" |
| C21 | `test/ui/speaking_page_test.dart` `FALA-18 rodada não grava nada` | sim - reviews, cards e decks iguais antes e depois de uma rodada pelo app |
| C22 | `test/ui/hearer_scope_test.dart` `FALA-19 nada escuta sem toque` | não - o teste nunca abre a `SpeakingPage`; só monta um `HearerScope` com um `Text`. Um `hear` no `initState` da rodada passaria nele (só o `FALA-07` pegaria por acaso) |
| C23 | `test/ui/speaking_page_test.dart` `FALA-20 tela mostra não ouvi nada e não gasta tentativa` | sim - 3 silêncios, texto exato, microfone ainda ativo |
| C24 | `test/ui/speaking_page_test.dart` `FALA-21 tela mostra o aviso do microfone` | sim - título e passos de Android e Windows, rodada aberta |
| C25 | `test/ui/speaking_page_test.dart` `FALA-22 tela mostra reconhecimento indisponível` | sim na tela - mas a decisão de quando é "indisponível" está errada na camada de dados (ver achados) |
| C26 | `test/ui/speaking_page_test.dart` `FALA-23 tela avisa o reconhecimento online` | sim - com `onlineOnly` mostra a linha exata, sem ele não |
| C27 | `test/data/stt_hearer_test.dart` `FALA-23 sem modelo offline usa o online` | não - só cobre `locales` com `ja_JP`; com `locales` sem `ja` (forma real do Android 13+) a queda para o online nunca acontece e nenhum teste falha |
| C28 | `test/ui/speaking_page_test.dart` `FALA-24 tela mostra sem internet e não gasta tentativa` | sim - texto exato 3 vezes, sem %, microfone ativo |
| C29 | `test/ui/speaking_page_test.dart` `FALA-25 sair da rodada para de ouvir` | sim - `stops` 0 → 1 ao voltar durante a escuta |
| C30 | `test/l10n/speaking_l10n_test.dart` `FALA-26 textos da fala em pt e en` | sim - chave a chave, valor exato em pt e en |
| C31 | walk - Android e Windows, せんせい ≥ 80% | não comprovado - `proofs.md` só traz `pass (Walked)`, sem saída que mostre o Android; a linha `**Walked:**` diz que o Android não foi testado |
| C32 | walk - Windows MS-1041 sem internet, せんせい verde | não comprovado - `proofs.md` só traz `pass (Walked)`; a linha `**Walked:**` diz que o Wi-Fi estava ligado |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| No Android, aparelho com `locales` não vazio e sem `ja` é dado como "indisponível" sem tentar o online (viola FALA-22 e FALA-23) | `lib/data/stt_hearer.dart:58` - `if (locales.isNotEmpty && ja.isEmpty) return unavailable`. No `speech_to_text` 7.5.0 (`SpeechToTextPlugin.kt:373-386`, `:849-862`) o Android 13+ responde `locales` com `supportedOnDeviceLanguages` (só o offline) e sempre põe o idioma do aparelho primeiro, então a lista nunca vem vazia: um aparelho pt-BR sem japonês offline recebe `[pt_BR]` e cai no aviso. Exemplo próprio a HEAD: `NativeStt(locales: ['pt_BR:…'], listens: [[error('error_language_unavailable')], [finalResult(['せんせい'])]])` → `hear` devolve `unavailable` e chama só `initialize` e `locales`, nunca `listen`. O teste `FALA-22 sem japonês vira indisponível` (`test/data/stt_hearer_test.dart`) fixa esse comportamento errado | Não usar `locales` para decidir "indisponível": achar `ja` só para o `localeId` (padrão `ja_JP`) e deixar a FALA-22 sair apenas quando offline e online devolvem erro de idioma; trocar o 2º caso do teste FALA-22 por um teste FALA-23 com `locales` `['pt_BR:…']` que ouve online e marca `onlineOnly` | a34c627 - C25 e C27 (`SttHearer` sem `locales`; FALA-23 cobre aparelho pt-BR) |
| No Android 13+ sem reconhecimento no aparelho, `locales` pode não responder nunca e a escuta fica em "Ouvindo…" | `SpeechToTextPlugin.kt:373-392`: com SDK ≥ 33 e permissão, se `isOnDeviceRecognitionAvailable` é falso (ou `checkRecognitionSupport` chama `onError`) o `result` nunca é enviado; `stt_hearer.dart:52` faz `await _stt.locales` sem prazo, antes de `_pending` existir, então nem o `stop` destrava | Mesma correção do achado anterior (não depender de `locales`), ou pôr `timeout` em `locales` tratando o estouro como "sem lista" e seguindo para ouvir | a34c627 - C27 (`locales` não é mais chamada; o teste confere que não há chamada) |
| C27 não prova a queda para o online no caso que importa | `test/data/stt_hearer_test.dart` `FALA-23 sem modelo offline usa o online` usa o `locales` padrão `['ja_JP:…', 'en_US:…']`; o caminho de `locales` sem `ja` não tem teste que exija o online | Acrescentar ao teste da C27 o caso `locales: ['pt_BR:…']` (offline sem idioma → online → `Heard` e `onlineOnly` true) | a34c627 - C27 (`FALA-23 sem modelo offline usa o online` com `locales` só `pt_BR`) |
| C22 não prova que a rodada não escuta sem toque | `test/ui/hearer_scope_test.dart` monta só `HearerScope` + `Text('先生')`, nunca a `SpeakingPage`; `expect(hearer.hears, 0)` vale para qualquer código da tela de fala | Abrir a `SpeakingPage` (e a lista de decks) com o `FakeHearer` e conferir `hearer.hears == 0` e nenhum "Ouvindo…" antes do toque | 30ba073 - C22 (`FALA-19 nada escuta sem toque` abre a `SpeakingPage`) |
| C31 e C32 marcados `pass (Walked)` sem prova do que afirmam | `proofs.md` linhas 40-41 só dizem `pass (Walked)`; a linha `**Walked:**` em tasks.md (vista sem querer numa busca por "walked") registra Wi-Fi ligado no Windows (C32 pede sem internet) e o Android (C31) não testado - justamente o caminho do 1º achado | Refazer a C32 com o Wi-Fi desligado e a C31 num Android real depois do 1º achado corrigido, registrando o resultado; até lá não contar os dois como verdes | teste manual em 2026-11-22 (Windows sem Wi-Fi e Android), registrado em tasks.md `**Walked:**` |

Exemplos próprios a HEAD (descartados, nada commitado): FALA-09 com valores não citados (87,5 → 88; 83; ouvido mais longo que o alvo → 80; meia largura com espaço e `!`; espaço ideográfico; katakana no alvo) - todos certos; FALA-03/04 com 10, 11, 100 e 1 elegíveis - sempre 10 distintos ou todos; FALA-16 com 70/70/60 → 67 - certo; FALA-23 com `locales` só `pt_BR` - falhou (1º achado).
