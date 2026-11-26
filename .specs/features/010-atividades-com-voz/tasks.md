# 010 Atividades com voz Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/010-atividades-com-voz/design.md`
**Status**: In Progress
**Approved**: 2026-11-16 - user: "pode aprovar tudo"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `.specs/STATE.md` e o padrão da 009 (`test/domain`, `test/data`, `test/ui`, `test/l10n`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/speech/`) | unit | Todos os ramos; 1:1 com os critérios; todo exemplo da FALA-09/10 com o valor exato; bordas (vazio, alternativas, arredondamento); catálogo real lido do asset para o kanji | `test/domain/speech/*_test.dart` | `flutter test -r github` |
| Consulta de cartões (`lib/domain/card_service.dart`) | integration | Banco drift em memória: com/sem revisão, prática, sem japonês, outro deck | `test/domain/card_service*_test.dart` | `flutter test -r github` |
| Reconhecimento real (`lib/data/stt_hearer.dart`, `lib/data/win_hearer.dart`) | integration | Canal do `speech_to_text` simulado: offline, queda para online, cada erro mapeado, sem permissão, parar | `test/data/stt_hearer_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + cada falha + texto exato; `FakeHearer` com resultados roteirizados; `Random` com semente | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |
| Código nativo do Windows (`windows/runner/`) | none | build gate + walk (C32) | - | Build |
| Config (`pubspec.yaml`, `AndroidManifest.xml`) | none | build gate only | - | Build |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`. Teste que prova uma % confere o número exato.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco ou canal simulado | `flutter test -r github` |
| Build | Pacote novo, manifesto e fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Regras

```
T01 → T02 → T03 → T04 → T05 → T06 → T07
```

### Phase 2: Ouvir

```
T08 → T09 → T10 → T11
```

### Phase 3: Telas

```
T12 → T13 → T14 → T15 → T16 → T17
```

---

## Task Breakdown

### T01: Pacote speech_to_text e permissões

**What**: Adicionar `speech_to_text: 7.5.0` (versão fixa), `RECORD_AUDIO` e `<queries>` com `android.speech.RecognitionService` no manifest; no código do plugin (pub cache) confirmar o nome do canal, os métodos e as strings de erro, e num app de rascunho no Windows (não commitado) confirmar que `initialize()` dá verdadeiro e que `locales()` lista `ja-JP`; anotar tudo em `design.md` Tech Decisions.
**Where**: `pubspec.yaml`
**Depends on**: None
**Reuses**: Versões fixas como as demais dependências
**Requirement**: FALA-07

**Done when**:

- [x] `flutter pub get` sem erro; `pubspec.lock` atualizado
- [x] Canal, métodos e strings de erro anotados em `design.md`, com o arquivo do plugin de onde vieram
- [x] Windows: resultado de `initialize()` e de `locales()` anotado; se o japonês não aparecer, PARAR e perguntar à usuária (abordagem B ou Windows depois) (`initialize()` verdadeiro; `locales()` só en-US e en-GB, sem `ja`: execução parada, decisão da usuária pendente)
- [x] Gate check passes: Build (o `flutter build windows --debug` rodou numa cópia da árvore em `%TEMP%`, porque o `diving_down.exe` do repo estava aberto e travado)
- [x] Test count: 470 (nenhum muda) (470)

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `build(deps): speech_to_text 7.5.0 e microfone (T01)`

---

### T02: Normalizar o texto falado

**What**: `PronunciationScore.normalize`: katakana de meia largura (com ﾞ/ﾟ combinando) e ASCII de largura total para a forma normal, katakana → hiragana, sem espaços e pontuação.
**Where**: `lib/domain/speech/pronunciation_score.dart`
**Depends on**: T01
**Reuses**: -
**Requirement**: FALA-09

**Done when**:

- [x] Teste `FALA-09 normaliza o texto antes de comparar`: センセイ → せんせい; ｾﾝｾｲ → せんせい; ｶﾞｯｺｳ → がっこう; ﾊﾟﾝ → ぱん; `せん せい。` → せんせい; `ＡＢＣ` → `abc` ou `ABC` fixo pelo teste; ー mantido (`ABC`, o resultado do NFKC)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 470 + pelo menos 1 (471)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): normaliza o texto falado (T02)`

---

### T03: A % de uma tentativa

**What**: `PronunciationScore.score(heard, targets)`: maior `round(100 × (1 − lev / maxLen))` entre cada alternativa e cada alvo normalizados; 0 quando algum lado fica vazio.
**Where**: `lib/domain/speech/pronunciation_score.dart`
**Depends on**: T02
**Reuses**: -
**Requirement**: FALA-09

**Done when**:

- [x] Teste `FALA-09 calcula a porcentagem pela distância de edição`: せんせい→100; せんせ→75; センセイ→100; 先生 com alvo 先生→100; ねこ com alvo せんせい→0; arredondamento (ex.: 2 de 3 → 67); alternativas [ねこ, せんせい] → 100; lista vazia ou texto vazio → 0
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (472)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): porcentagem de acerto da fala (T03)`

---

### T04: Textos-alvo do cartão

**What**: `PronunciationScore.targetsFor(card, kanji)`: frente, leitura (quando não em branco) e, para kanji do catálogo, cada on em hiragana e cada kun.
**Where**: `lib/domain/speech/pronunciation_score.dart`
**Depends on**: T03
**Reuses**: `Romaji.toHiragana`, `KanjiEntry`, catálogo real (asset)
**Requirement**: FALA-10

**Done when**:

- [x] Teste `FALA-10 alvos incluem frente leitura e leituras do kanji`: 先生/せんせい → [先生, せんせい]; leitura ' ' → só a frente; 日 do catálogo real → ひ dá 100 e にち dá 100
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (473)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): textos-alvo da pronúncia (T04)`

---

### T05: Sorteio da rodada

**What**: `SpeakingRound.start(eligible, random:, size: 10)`: 10 cartões distintos sorteados, ou todos quando há menos de 10.
**Where**: `lib/domain/speech/speaking_round.dart`
**Depends on**: T04
**Reuses**: `Random` injetado como no quiz de kana
**Requirement**: FALA-03, FALA-04

**Done when**:

- [x] Teste `FALA-03 rodada sorteia 10 cartões distintos`: 25 elegíveis, semente fixa → ordem exata esperada, 10 distintos, todos do conjunto
- [x] Teste `FALA-04 rodada com menos de 10 usa todos`: 1 e 9 elegíveis → 1 e 9 cartões, todos presentes
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 2 (475)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): sorteio da rodada de fala (T05)`

---

### T06: Tentativas, melhor % e média

**What**: `recordAttempt`, `canTry`, `best`, `next`, `finished`, `results`, `average` do `SpeakingRound`.
**Where**: `lib/domain/speech/speaking_round.dart`
**Depends on**: T05
**Reuses**: `PronunciationScore`
**Requirement**: FALA-12, FALA-13, FALA-14, FALA-15, FALA-16, FALA-17

**Done when**:

- [x] Teste `FALA-12 permite até 3 tentativas por palavra`: depois de 1 e 2, `canTry` verdadeiro
- [x] Teste `FALA-13 terceira tentativa encerra a palavra`: depois de 3, `canTry` falso e `recordAttempt` devolve `null`
- [x] Teste `FALA-14 vale a maior porcentagem da palavra`: 40, 90, 60 → 90
- [x] Teste `FALA-15 próxima segue com ou sem tentativa`
- [x] Teste `FALA-16 média das palavras com tentativa`: [90, —, 75] → resultados [90, null, 75], média 83 (82,5 arredondado)
- [x] Teste `FALA-17 todas puladas sem média`: média `null`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 6 (481)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): tentativas e resultado da rodada (T06)`

---

### T07: Cartões elegíveis do deck

**What**: `CardService.speakableCards(deckId)`: cartões do deck com pelo menos uma linha em `Reviews` (inclusive prática) e `SpeechText.forCard` não nulo.
**Where**: `lib/domain/card_service.dart`
**Depends on**: T06
**Reuses**: `SpeechText.forCard`, padrão dos testes de `CardService` com banco em memória
**Requirement**: FALA-03, FALA-05

**Done when**:

- [x] Teste `FALA-05 elegível é revisado e tem japonês`: cartão sem revisão fora; com revisão de prática dentro; com revisão mas só romaji fora; cartão de outro deck fora
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (482)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(domain): cartões elegíveis para falar (T07)`

---

### T08: Interface Hearer e FakeHearer

**What**: `Hearer` (`hear`, `stop`, `onlineOnly`), `HearResult` (`Heard`, `HearFailure` com `HearFailureKind`), `HearerScope` e `FakeHearer` de teste com resultados roteirizados.
**Where**: `lib/domain/speech/hearer.dart`
**Depends on**: None (fase 2 começa depois da fase 1)
**Reuses**: `SpeechScope`, `FakeSpeaker`
**Requirement**: FALA-07, FALA-19

**Done when**:

- [x] `HearerScope` em `lib/ui/hearer_scope.dart` e `FakeHearer` em `test/support/fake_hearer.dart`
- [x] Teste `FALA-19 nada escuta sem toque`: montar um widget sob `HearerScope` com `FakeHearer` e conferir zero chamadas a `hear`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (483)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): interface para ouvir a fala (T08)`

---

### T09: SttHearer sobre o plugin

**What**: `SttHearer` com `speech_to_text`: `ja-JP`, `onDevice: true` primeiro e queda para online, mapeamento de erros e `stop`.
**Where**: `lib/data/stt_hearer.dart`
**Depends on**: T08
**Reuses**: padrão de `TtsSpeaker` e do teste com canal simulado
**Requirement**: FALA-07, FALA-20, FALA-21, FALA-22, FALA-23, FALA-24, FALA-25

**Done when**:

- [x] Teste `FALA-07 ouve em japonês e devolve as alternativas`: `listen` com `localeId` ja-JP e `onDevice` verdadeiro; resultado final com alternates → `Heard` com todas
- [x] Teste `FALA-20 silêncio vira sem fala`: `error_no_match`, `error_speech_timeout` e texto vazio → `noSpeech`
- [x] Teste `FALA-21 sem permissão vira aviso do microfone`: `initialize` falso por permissão → `permissionDenied`
- [x] Teste `FALA-22 sem japonês vira indisponível`: erro de idioma offline e online, ou `ja` fora de `locales()` → `unavailable`
- [x] Teste `FALA-23 sem modelo offline usa o online`: erro de idioma com `onDevice` verdadeiro, sucesso com falso → `Heard` e `onlineOnly` verdadeiro
- [x] Teste `FALA-24 erro de rede vira sem internet`: `error_network`, `error_network_timeout`, `error_server_disconnected` → `noInternet`
- [x] Teste `FALA-25 parar interrompe a escuta`: `stop` chama o método de parar do plugin
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 7 (490)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): reconhecimento de fala em japonês (T09)`

---

### T10: WinHearer sobre um canal próprio

**What**: `WinHearer` (Windows) sobre o canal `diving_down/speech_recognition` (`hear` → `{alternatives: [...]}` ou erro com código `no_speech`, `unavailable`, `permission`, `failed`; `stop`), devolvendo `HearResult`; `onlineOnly` sempre falso.
**Where**: `lib/data/win_hearer.dart`
**Depends on**: T09
**Reuses**: padrão do teste com canal simulado de `stt_hearer_test.dart`
**Requirement**: FALA-07, FALA-20, FALA-21, FALA-22, FALA-25

**Done when**:

- [x] Teste `FALA-07 Windows ouve em japonês e devolve as alternativas`: canal simulado devolve duas alternativas → `Heard` com as duas, na ordem
- [x] Teste `FALA-20 Windows silêncio vira sem fala`, `FALA-21 Windows sem microfone vira aviso`, `FALA-22 Windows sem reconhecedor japonês vira indisponível`, `FALA-25 Windows parar interrompe a escuta`
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 5 (495)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): reconhecimento no Windows pelo canal próprio (T10)`

---

### T11: Reconhecedor japonês SAPI no runner do Windows

**What**: Handler C++ do canal `diving_down/speech_recognition` no runner do Windows: SAPI in-process com o reconhecedor de idioma 411 (japonês, ex.: MS-1041-80-DESK), gramática de ditado, uma frase por `hear` com alternativas, erros nos códigos da T10, `stop` cancela; fora da thread da UI.
**Where**: `windows/runner/speech_recognition_channel.cpp`
**Depends on**: T10
**Reuses**: `windows/runner/flutter_window.cpp` (registro do canal), `CMakeLists.txt` do runner
**Requirement**: FALA-07, FALA-22

**Done when**:

- [x] Registrado em `flutter_window.cpp` e no `CMakeLists.txt` do runner
- [x] Sem reconhecedor 411 → erro `unavailable` (conferido num build de rascunho com o filtro trocado para `Language=999`: `unavailable` em 107 ms)
- [x] Gate check passes: Build (fim de fase) (`flutter build windows --debug` numa cópia da árvore em `%TEMP%`, porque o `diving_down.exe` do repo estava aberto: LNK1168. Teste de fumaça sem falar, num app de rascunho no Windows chamando o canal: `hear` em silêncio → `no_speech` em 10,6 s; `hear` + `stop` depois de 2 s → `noSpeech` em 2,0 s; um segundo `hear` → `noSpeech` em 10,5 s. A fala de verdade fica para o walk C32)
- [x] Test count: igual ao anterior (código nativo; prova pelo walk C32) (495)

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `feat(windows): reconhecedor japonês SAPI no runner (T11)`

---

### T12: Textos da rodada em pt e en

**What**: Todas as chaves novas da rodada de fala em `app_pt.arb` e `app_en.arb` (botão, contador, Ouvindo, mensagens das FALA-05 e 20-24, resultado, Próxima).
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: None (fase 3 começa depois da fase 2)
**Reuses**: padrão do `test/l10n` que compara valor a valor
**Requirement**: FALA-26

**Done when**:

- [x] `app_en.arb` com as mesmas chaves traduzidas (19 chaves)
- [x] Teste `FALA-26 textos da fala em pt e en`: cada chave nova existe nas duas línguas, valores diferentes entre si e iguais aos textos da spec em pt
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (496)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos da rodada de fala (T12)`

---

### T13: Botão Falar na lista de decks

**What**: Botão "Falar" na linha de cada deck `ja`, que abre a rodada com os elegíveis ou mostra a mensagem da FALA-05; `HearerScope` com `SttHearer` no Android e `WinHearer` no Windows, no `app.dart`.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T12
**Reuses**: botões de linha existentes, `CardService.speakableCards`
**Requirement**: FALA-01, FALA-02, FALA-05

**Done when**:

- [x] Teste `FALA-01 deck japonês mostra Falar`
- [x] Teste `FALA-02 deck que não é japonês sem Falar`: decks `en` e `pt`
- [x] Teste `FALA-05 sem cartão elegível mostra a mensagem`: texto exato e nenhuma rodada aberta
- [x] Gate check passes: Build (toca `app.dart`) (`flutter build windows --debug` numa cópia da árvore em `%TEMP%`, porque o `diving_down.exe` do repo estava aberto)
- [x] Test count: anterior + pelo menos 3 (499)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): botão Falar nos decks japoneses (T13)`

---

### T14: Tela da palavra e do microfone

**What**: `SpeakingPage` mostrando frente, leitura conforme `ReadingSettings`, "Palavra N de M", sem o verso, e o microfone que mostra "Ouvindo…" enquanto `hear` não volta.
**Where**: `lib/ui/speaking_page.dart`
**Depends on**: T13
**Reuses**: layout de palavra de `lesson_page.dart`, `ReadingSettings`
**Requirement**: FALA-06, FALA-07

**Done when**:

- [x] Teste `FALA-06 palavra mostra frente leitura e contador sem o verso`: 先生/せんせい com kana ligado e desligado; "Palavra 1 de 10"; verso ausente
- [x] Teste `FALA-07 microfone mostra Ouvindo até o fim`: `FakeHearer` com `Completer`; "Ouvindo…" visível antes de completar e ausente depois
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 2 (501)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): tela da rodada de fala (T14)`

---

### T15: Resultado da tentativa

**What**: Depois de `Heard`: a % com a cor da faixa, o texto reconhecido, `ListenButtons` da palavra e o microfone desativado após a terceira tentativa.
**Where**: `lib/ui/speaking_page.dart`
**Depends on**: T14
**Reuses**: `ListenButtons`, `SpeakingRound`
**Requirement**: FALA-08, FALA-11, FALA-13, FALA-14

**Done when**:

- [x] Teste `FALA-08 tentativa mostra porcentagem texto ouvido e botões de ouvir`: ouvido せんせい → "100%", "せんせい" e as chaves `listen-normal`/`listen-slow`
- [x] Teste `FALA-11 cor da porcentagem por faixa`: 100, 80 verde; 79, 50 amarelo; 49, 0 vermelho (cores do tema fixadas no teste)
- [x] Teste `FALA-13 microfone desativado depois da terceira tentativa` (tela)
- [x] Teste `FALA-14 tela mostra a melhor porcentagem da palavra`: 40, 90, 60 → "90%" como melhor
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 4 (505)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): resultado de cada tentativa (T15)`

---

### T16: Falhas na tela

**What**: Mensagens e avisos de `HearFailure` (FALA-20 a 24), linha de reconhecimento online e `stop` ao sair.
**Where**: `lib/ui/speaking_page.dart`
**Depends on**: T15
**Reuses**: diálogo com passos por plataforma de `listen_buttons.dart`
**Requirement**: FALA-20, FALA-21, FALA-22, FALA-23, FALA-24, FALA-25

**Done when**:

- [x] Teste `FALA-20 tela mostra não ouvi nada e não gasta tentativa`: texto exato; depois de 3 `noSpeech` ainda dá para tentar
- [x] Teste `FALA-21 tela mostra o aviso do microfone`: texto exato, passos Android e Windows, rodada segue aberta
- [x] Teste `FALA-22 tela mostra reconhecimento indisponível`: texto exato e passos por plataforma
- [x] Teste `FALA-23 tela avisa o reconhecimento online`: com `onlineOnly` verdadeiro, texto exato; com falso, ausente
- [x] Teste `FALA-24 tela mostra sem internet e não gasta tentativa`: texto exato
- [x] Teste `FALA-25 sair da rodada para de ouvir`: sair com `hear` pendente → `stop` chamado
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 6 (511)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): falhas do reconhecimento na rodada (T16)`

---

### T17: Próxima e resultado final

**What**: "Próxima" avança com ou sem tentativa; depois da última, a tela de resultado com cada palavra, sua % ou "—", e a média; nada gravado no banco.
**Where**: `lib/ui/speaking_page.dart`
**Depends on**: T16
**Reuses**: `SpeakingRound.results/average`
**Requirement**: FALA-15, FALA-16, FALA-17, FALA-18

**Done when**:

- [x] Teste `FALA-15 próxima mostra a palavra seguinte` (tela, com e sem tentativa)
- [x] Teste `FALA-16 resultado mostra cada palavra e a média`: 3 palavras [90, pulada, 75] → "90%", "—", "75%" e média "83%"
- [x] Teste `FALA-17 resultado sem média quando tudo foi pulado`: média "—"
- [x] Teste `FALA-18 rodada não grava nada`: banco em memória; contagem de `Reviews` e conteúdo de `Cards` iguais antes e depois de uma rodada inteira
- [x] Gate check passes: Build (fim de fase) (`flutter build windows --debug` numa cópia da árvore em `%TEMP%`, porque o `diving_down.exe` do repo estava aberto)
- [x] Test count: anterior + pelo menos 4 (515)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `feat(ui): próxima palavra e resultado da rodada (T17)`

---

## Checks

**C1** - Deck `ja` mostra o botão "Falar" (FALA-01, AC 1)
Proof: run unit | ✅ FALA-01 deck japonês mostra Falar

**C2** - Deck que não é `ja` não mostra "Falar" (FALA-02, AC 2)
Proof: run unit | ✅ FALA-02 deck que não é japonês sem Falar

**C3** - Com 10 ou mais elegíveis, a rodada tem 10 cartões distintos sorteados (FALA-03, AC 3)
Proof: run unit | ✅ FALA-03 rodada sorteia 10 cartões distintos

**C4** - Com 1 a 9 elegíveis, a rodada tem todos (FALA-04, AC 4)
Proof: run unit | ✅ FALA-04 rodada com menos de 10 usa todos

**C5** - Sem elegível, a mensagem exata da FALA-05 e nenhuma rodada (FALA-05, AC 5)
Proof: run unit | ✅ FALA-05 sem cartão elegível mostra a mensagem

**C6** - Elegível é cartão revisado (inclusive prática) com japonês (FALA-05, AC 5; FALA-03)
Proof: run unit | ✅ FALA-05 elegível é revisado e tem japonês

**C7** - A palavra mostra frente, leitura conforme as opções e "Palavra N de M", sem o verso (FALA-06, AC 6)
Proof: run unit | ✅ FALA-06 palavra mostra frente leitura e contador sem o verso

**C8** - O microfone ouve em ja-JP e mostra "Ouvindo…" até terminar (FALA-07, AC 7)
Proof: run unit | ✅ FALA-07 microfone mostra Ouvindo até o fim

**C9** - O reconhecimento pede ja-JP offline primeiro e devolve todas as alternativas (FALA-07, AC 7)
Proof: run unit | ✅ FALA-07 ouve em japonês e devolve as alternativas

**C10** - Depois de falar: %, texto reconhecido e botões de ouvir (FALA-08, AC 8)
Proof: run unit | ✅ FALA-08 tentativa mostra porcentagem texto ouvido e botões de ouvir

**C11** - A normalização junta katakana, meia largura, espaços e pontuação (FALA-09, AC 9)
Proof: run unit | ✅ FALA-09 normaliza o texto antes de comparar

**C12** - A % segue a fórmula com os exemplos da spec (FALA-09, AC 9)
Proof: run unit | ✅ FALA-09 calcula a porcentagem pela distância de edição

**C13** - Alvos: frente, leitura e leituras do kanji; 日 com ひ e にち dá 100 (FALA-10, AC 10)
Proof: run unit | ✅ FALA-10 alvos incluem frente leitura e leituras do kanji

**C14** - Cor: 80-100 verde, 50-79 amarelo, 0-49 vermelho (FALA-11, AC 11)
Proof: run unit | ✅ FALA-11 cor da porcentagem por faixa

**C15** - Com menos de 3 tentativas dá para tentar de novo (FALA-12, AC 12)
Proof: run unit | ✅ FALA-12 permite até 3 tentativas por palavra

**C16** - Depois da terceira tentativa o microfone fica desativado (FALA-13, AC 13)
Proof: run unit | ✅ FALA-13 microfone desativado depois da terceira tentativa

**C17** - A % da palavra é a maior das tentativas (FALA-14, AC 14)
Proof: run unit | ✅ FALA-14 vale a maior porcentagem da palavra

**C18** - "Próxima" mostra a palavra seguinte com ou sem tentativa (FALA-15, AC 15)
Proof: run unit | ✅ FALA-15 próxima mostra a palavra seguinte

**C19** - O resultado mostra cada palavra com a %, "—" nas puladas e a média arredondada (FALA-16, AC 16)
Proof: run unit | ✅ FALA-16 resultado mostra cada palavra e a média

**C20** - Tudo pulado: média "—" (FALA-17, AC 17)
Proof: run unit | ✅ FALA-17 resultado sem média quando tudo foi pulado

**C21** - A rodada não grava nada no banco (FALA-18, AC 18)
Proof: run unit | ✅ FALA-18 rodada não grava nada

**C22** - Nada escuta sem toque no microfone (FALA-19, AC 19)
Proof: run unit | ✅ FALA-19 nada escuta sem toque

**C23** - Sem texto: "Não ouvi nada. Tente de novo." e a tentativa não conta (FALA-20, P2 AC 1)
Proof: run unit | ✅ FALA-20 tela mostra não ouvi nada e não gasta tentativa

**C24** - Permissão negada: aviso do microfone com passos e rodada aberta (FALA-21, P2 AC 2)
Proof: run unit | ✅ FALA-21 tela mostra o aviso do microfone

**C25** - Sem japonês: aviso de reconhecimento indisponível com passos (FALA-22, P2 AC 3)
Proof: run unit | ✅ FALA-22 tela mostra reconhecimento indisponível

**C26** - Só online: a linha "Usando o reconhecimento online: precisa de internet." (FALA-23, P2 AC 4)
Proof: run unit | ✅ FALA-23 tela avisa o reconhecimento online

**C27** - Sem offline, o reconhecimento cai para o online e marca `onlineOnly` (FALA-23, P2 AC 4)
Proof: run unit | ✅ FALA-23 sem modelo offline usa o online

**C28** - Sem internet: a mensagem exata e a tentativa não conta (FALA-24, P2 AC 5)
Proof: run unit | ✅ FALA-24 tela mostra sem internet e não gasta tentativa

**C29** - Sair da rodada enquanto ouve para a escuta (FALA-25, P2 AC 6)
Proof: run unit | ✅ FALA-25 sair da rodada para de ouvir

**C30** - Todos os textos da rodada em pt e en (FALA-26, P3 AC 1)
Proof: run unit | ✅ FALA-26 textos da fala em pt e en

**C32** - No Windows, o reconhecedor japonês do sistema ouve sem internet: falar せんせい na rodada dá 80% ou mais (FALA-07, AC 7)
Proof: walk - no Windows com o reconhecedor MS-1041, "Falar" num deck com 先生 revisado, falar せんせい e ver a % verde, com o Wi-Fi desligado

**C31** - Uma rodada de verdade no Android e no Windows: falar せんせい dá 80% ou mais (Success Criteria)
Proof: walk - no emulador/aparelho Android e no Windows, "Falar" num deck com 先生 revisado, falar せんせい e ver a % verde

---

## Handoff

**Settled mid-build:** 2026-11-17, seguir sem o teste offline no Windows e sem o Android, user: "pode continuar com os testes mesmo assim"; lobby fica para a próxima feature. 2026-11-16, Windows com código próprio sobre o reconhecedor japonês do sistema (SAPI), user: "Código próprio p/ Windows (Recomendado)"
**Dispatched:** Lote 1 (fase 1, T01-T07) a partir de 75b2421 (2026-11-16); returned BLOCKED depois da T01 (6dde5e9): no Windows o speech_to_text_windows 1.0.1 usa SAPI e `locales()` devolve só en-GB/en-US fixos (speech_to_text_windows_plugin.cpp:369-377), ignora localeId; o aparelho tem o reconhecedor SAPI japonês MS-1041-80-DESK. usuária escolheu abordagem B (T10, T11); Lote 1b (T02-T07) a partir de 0482962; returned (T02-T07, 482 testes, HEAD 1678fd9; `SpeakingRound.start` ganhou `kanji: Map<String, KanjiEntry>`, `index`, `current`, `maxAttempts`; a tela deve passar o mapa via `catalogKanjiOf`); Lote 2 (T08-T11) a partir de 1678fd9; returned (T08-T11, 495 testes, HEAD 6d056a2; T11 smoke: silêncio → no_speech em 10,6 s, stop → 2,0 s, Language=999 → unavailable; risco: no Android `locales()` não vazio sem ja → unavailable pode bloquear a queda para o online, conferir no walk C31); Lote 3 (T12-T17) a partir de 6d056a2; returned (T12-T17, 515 testes, HEAD e4efcac; "Falar" é IconButton de microfone com tooltip; cores 0xFF388E3C/0xFFB26A00/0xFFE53935; failed usa a mensagem da FALA-20; Próxima desativada enquanto ouve); Verifier a partir de 3329aee (proofs.md 36 pass, 2026-11-17)
**Walked:** 2026-11-17, HEAD f5bda7b, pela usuária no Windows (build release `build\windows\x64\runner\Release\diving_down.exe`; o Debug antigo não tinha a 010). Lista de decks → ícone de microfone de um deck japonês já revisado → microfone → falou a palavra: certo deu 100% verde, errado deu 20% vermelho; user: "No windows funcionou, o wifi tava ligado, mas pode continuar com os testes mesmo assim. Quando eu errei a porcentagem foi baixa, 20% e foi vermelha, Mas quando acertei foi 100% e ficou verde." C32 sem internet NÃO conferido (Wi-Fi ligado; o reconhecedor SAPI é local, mas ficou sem prova); a usuária autorizou seguir. Android (C31) NÃO testado em aparelho: APK de teste enviado; o risco de `locales()` sem ja bloquear a queda para o online segue aberto. Retomado em 2026-11-22 com a Release v0.17.0 (8a7960c): a usuária fez a rodada de fala no Windows com o Wi-Fi desligado (C32) e no Android com o APK v0.17.0 (C31), falando せんせい; user: "Ok, ta tudo funcionando" (a % exata não foi informada).

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T01 → T02 → T03 → T04 → T05 → T06 → T07
Phase 2:  T08 → T09 → T10 → T11
Phase 3:  T12 → T13 → T14 → T15 → T16 → T17
```

Execution is strictly sequential - there is no intra-phase parallelism.
