# 009 Ouvir a pronúncia Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/009-ouvir-a-pronuncia/design.md`
**Status**: In Progress
**Approved**: 2026-11-16 - user: "Aprovo, sub-agentes por lote (Recomendado)"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus `CLAUDE.md`, `.specs/STATE.md` e o padrão da 008 (`test/domain`, `test/data`, `test/ui`, `test/l10n`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras (`lib/domain/speech/`, `romaji.dart`) | unit | Todos os ramos; 1:1 com os critérios; todo caso de borda listado; catálogo real lido do asset para o kanji | `test/domain/speech/*_test.dart` | `flutter test -r github` |
| Fala real (`lib/data/tts_speaker.dart`) | integration | Canal `flutter_tts` simulado no teste: ordem das chamadas, voz `ja`, sem voz, falha, velocidade | `test/data/tts_speaker_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: caminho feliz + sem botão + erro; texto exato falado no `FakeSpeaker` | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |
| Config (`pubspec.yaml`, `AndroidManifest.xml`) | none | build gate only | - | Build |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`. Teste de tela confere o texto exato que chegou ao `FakeSpeaker` e o `slow`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com o canal simulado | `flutter test -r github` |
| Build | Pacote novo, manifesto e fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Base da fala

```
T01 → T02 → T03 → T04 → T05 → T06
```

### Phase 2: Botões

```
T07 → T08 → T09 → T10
```

### Phase 3: Telas

```
T11 → T12 → T13 → T14 → T15 → T16
```

### Phase 4: Correções do walk

```
T17 → T18 → T19
```

---

## Task Breakdown

### T01: Pacote flutter_tts

**What**: Adicionar `flutter_tts: 4.2.5` (versão fixa) e confirmar no código do plugin (pub cache) o nome do canal e o valor "normal" de `setSpeechRate` no Android e no Windows, anotando em `design.md` Tech Decisions.
**Where**: `pubspec.yaml`
**Depends on**: None
**Reuses**: Versões fixas como as demais dependências
**Requirement**: VOZ-10

**Done when**:

- [x] `flutter pub get` sem erro; `pubspec.lock` atualizado
- [x] Nome do canal e velocidade normal no Android e no Windows anotados em `design.md`, com o arquivo do plugin de onde vieram
- [x] Gate check passes: Build
- [x] Test count: 413 (nenhum muda) (413)

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `build(deps): flutter_tts 4.2.5 para a voz (T01)`

---

### T02: Consulta ao serviço de voz no Android

**What**: `<queries><intent><action android:name="android.intent.action.TTS_SERVICE"/></intent></queries>` no manifesto.
**Where**: `android/app/src/main/AndroidManifest.xml`
**Depends on**: T01
**Reuses**: Bloco `<queries>` existente, se houver (url_launcher)
**Requirement**: VOZ-03

**Done when**:

- [x] Manifesto com a ação `TTS_SERVICE` em `<queries>`
- [x] Gate check passes: Build (`flutter build apk --debug`)
- [x] Test count: 413

**Status**: ✅ Complete

**Tests**: none
**Gate**: build

**Commit**: `build(android): consulta ao serviço de voz (T02)`

---

### T03: Romaji.toHiragana público

**What**: Tornar pública a conversão katakana→hiragana (`Romaji.toHiragana`).
**Where**: `lib/domain/lessons/romaji.dart`
**Depends on**: T02
**Reuses**: `_toHiragana` existente
**Requirement**: VOZ-06

**Done when**:

- [x] Teste em `test/domain/lessons/romaji_test.dart`: ニチ → にち, ジツ → じつ, ひ fica ひ, ー fica ー
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 413 + pelo menos 1 (414)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `refactor(domain): conversão para hiragana pública (T03)`

---

### T04: SpeechText

**What**: `SpeechText.forCard`, `forKanji`, `hasJapanese`, `kanaHasSound`.
**Where**: `lib/domain/speech/speech_text.dart`
**Depends on**: T03
**Reuses**: `Romaji.toHiragana`, `KanjiEntry`, `Catalog.parse` com o asset real nos testes
**Requirement**: VOZ-05, VOZ-06, VOZ-08, VOZ-09, VOZ-20

**Done when**:

- [x] Testes em `test/domain/speech/speech_text_test.dart`: cartão com leitura → leitura; sem leitura → frente; leitura vazia → frente; deck `en` e `pt` → null; texto só com latim/números → null; 日 do catálogo real → `にち、じつ。ひ、か。きょう`; kanji sem kun do catálogo real → sem o trecho kun (sem `。。`); っ, ッ, ー sem som; あ, ファ, きゃ com som
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 6 (420)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): texto falado de cartões, kanji e kana (T04)`

---

### T05: Speaker e dono da fala

**What**: `SpeakResult`, `Speaker` (abstrato) e o mixin `SpeechOwnership` que guarda o dono da última fala e implementa `stopIfOwner`; `FakeSpeaker` em `test/support/fake_speaker.dart`.
**Where**: `lib/domain/speech/speaker.dart`
**Depends on**: T04
**Reuses**: —
**Requirement**: VOZ-14

**Done when**:

- [x] Testes em `test/domain/speech/speaker_test.dart`: `stopIfOwner` do dono da última fala para; de outro dono não para; depois de `stop`, nenhum dono
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 2 (423)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(domain): interface de fala com dono (T05)`

---

### T06: TtsSpeaker

**What**: `Speaker` real sobre `flutter_tts` com `findJapaneseVoice`, `setVoice`, `stop` antes de falar, velocidade normal/metade e resultado `noJapaneseVoice`/`failed`.
**Where**: `lib/data/tts_speaker.dart`
**Depends on**: T05
**Reuses**: Canal confirmado na T01
**Requirement**: VOZ-03, VOZ-04, VOZ-10, VOZ-11, VOZ-12, VOZ-13

**Done when**:

- [x] Testes em `test/data/tts_speaker_test.dart` com o canal simulado: vozes com `ja-JP` → `setVoice` com essa voz e `speak` com o texto, resultado `spoken`; `ja_JP` também vale; sem voz `ja` → `noJapaneseVoice` e nenhum `speak`; `getVoices` lança → `noJapaneseVoice`; `speak` devolve 0 ou lança → `failed`; cada fala chama `stop` antes de `speak`; `slow` usa metade da velocidade normal; nenhum arquivo em `lib/domain/speech/` e `lib/data/tts_speaker.dart` importa `http`, `dart:io` HttpClient ou pacote de rede
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 7 (432)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `feat(data): fala com a voz japonesa do sistema (T06)`

---

### T07: Textos da voz

**What**: Chaves pt/en: `listen` ("Ouvir"/"Listen"), `listenSlow` ("Ouvir devagar"/"Listen slowly"), `speechNoVoiceTitle` ("A voz em japonês não está instalada neste aparelho."/"The Japanese voice is not installed on this device."), `speechStepsAndroid`, `speechStepsWindows`, `ok` se faltar.
**Where**: `lib/l10n/app_pt.arb` (e `app_en.arb`, mesma mudança)
**Depends on**: None
**Reuses**: `test/l10n/l10n_test.dart`
**Requirement**: VOZ-15

**Done when**:

- [x] Teste em `test/l10n/speech_l10n_test.dart` compara cada valor novo em pt e en
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (433)

**Status**: ✅ Complete

**Tests**: unit
**Gate**: quick

**Commit**: `feat(l10n): textos de ouvir a pronúncia (T07)`

---

### T08: SpeechScope

**What**: InheritedWidget que entrega o `Speaker`.
**Where**: `lib/ui/speech_scope.dart`
**Depends on**: T07
**Reuses**: —
**Requirement**: VOZ-03

**Done when**:

- [x] Teste em `test/ui/speech_scope_test.dart`: `SpeechScope.of` devolve o speaker dado
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (434)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): escopo da fala (T08)`

---

### T09: App com o Speaker

**What**: `App` recebe `Speaker speaker` (padrão `TtsSpeaker()`) e envolve o `MaterialApp` com `SpeechScope`; `app_harness.dart` passa `FakeSpeaker`.
**Where**: `lib/ui/app.dart`
**Depends on**: T08
**Reuses**: Padrão de dependências injetáveis do `App`
**Requirement**: VOZ-03

**Done when**:

- [x] Teste em `test/ui/speech_scope_test.dart`: dentro do `App` do harness, `SpeechScope.of` é o `FakeSpeaker`
- [x] Todos os testes anteriores passam sem mudança de asserção
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (435)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): app entrega a fala às telas (T09)`

---

### T10: ListenButtons

**What**: Botões "Ouvir" e "Ouvir devagar" com tooltip, aviso com os passos do sistema e parada ao sair.
**Where**: `lib/ui/listen_buttons.dart`
**Depends on**: T09
**Reuses**: `SpeechScope`, textos da T07
**Requirement**: VOZ-03, VOZ-04, VOZ-07, VOZ-11, VOZ-12, VOZ-13, VOZ-14

**Done when**:

- [x] Testes em `test/ui/listen_buttons_test.dart`: "Ouvir" → `speak(texto, slow: false)`; "Ouvir devagar" → `slow: true`; montar sem tocar não fala; `noJapaneseVoice` → aviso com título exato e passos do Android (plataforma Android) e do Windows (plataforma Windows); `failed` → mesmo aviso e, fechado, os botões seguem tocáveis; dois toques → duas chamadas, cada uma pedindo parada da anterior (via `FakeSpeaker`); retirar o widget → `stopIfOwner` com o dono dele; tooltips em pt e en
- [x] Gate check passes: `flutter test -r github` (e o Build, fim da fase)
- [x] Test count: anterior + pelo menos 8 (444)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): botões de ouvir com aviso sem voz (T10)`

---

### T11: Ouvir na revisão

**What**: `ListenButtons` no verso da revisão, só com a resposta à mostra; kanji do catálogo pelo `KanjiEntry`.
**Where**: `lib/ui/review_page.dart`
**Depends on**: None
**Reuses**: `SpeechText.forCard`, `loadBundledCatalog`
**Requirement**: VOZ-01, VOZ-02, VOZ-05, VOZ-06, VOZ-08, VOZ-09

**Done when**:

- [x] Testes em `test/ui/review_listen_test.dart`: antes de mostrar a resposta, sem botões; depois, os dois botões; cartão com leitura fala a leitura; sem leitura fala a frente; deck Kanji básicos fala `にち、じつ。ひ、か。きょう` no 日; deck `en` sem botões; cartão `ja` com frente "dog" sem leitura sem botões
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 6 (450)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): ouvir o cartão na revisão (T11)`

---

### T12: Ouvir na lista de cartões

**What**: `ListenButtons` em cada linha de deck `ja` com texto japonês.
**Where**: `lib/ui/cards_page.dart`
**Depends on**: T11
**Reuses**: `SpeechText.forCard`, `loadBundledCatalog`
**Requirement**: VOZ-23, VOZ-24

**Done when**:

- [x] Testes em `test/ui/cards_listen_test.dart`: deck `ja` com 2 cartões → botões nas 2 linhas, cada uma falando o seu texto; 日 do Kanji básicos fala as leituras e o exemplo; linha "dog" sem botões; deck `pt` sem botões
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 3 (454)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): ouvir cada cartão na lista (T12)`

---

### T13: Ouvir na lição

**What**: `ListenButtons` ao lado da palavra mostrada, falando `word.kana`.
**Where**: `lib/ui/lesson_page.dart`
**Depends on**: T12
**Reuses**: `ListenButtons`
**Requirement**: VOZ-16

**Done when**:

- [x] Testes em `test/ui/lesson_listen_test.dart`: primeira palavra fala o kana dela; depois de "Próxima", fala o kana da segunda
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (456)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): ouvir a palavra da lição (T13)`

---

### T14: Ouvir no exercício

**What**: `ListenButtons` depois da resposta, até "Continuar".
**Where**: `lib/ui/exercise_page.dart`
**Depends on**: T13
**Reuses**: `ListenButtons`
**Requirement**: VOZ-17, VOZ-18

**Done when**:

- [x] Testes em `test/ui/exercise_listen_test.dart`: antes de responder, sem botões; depois, botões falam o kana da palavra da pergunta; depois de "Continuar", sem botões na pergunta nova
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 2 (459)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): ouvir a palavra no exercício (T14)`

---

### T15: Ouvir no quadro de kana

**What**: `ListenButtons` no detalhe do kana, exceto っ/ッ/ー.
**Where**: `lib/ui/kana_board.dart`
**Depends on**: T14
**Reuses**: `SpeechText.kanaHasSound`
**Requirement**: VOZ-19, VOZ-20

**Done when**:

- [x] Testes em `test/ui/kana_board_listen_test.dart`: tocar あ → detalhe com botões que falam "あ"; ファ no Katakana fala "ファ"; っ e ー sem botões
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 2 (462)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): ouvir o kana no quadro (T15)`

---

### T16: Ouvir no quiz de kana

**What**: `ListenButtons` depois da resposta, até "Continuar", falando o kana ou a palavra da pergunta.
**Where**: `lib/ui/kana_quiz_page.dart`
**Depends on**: T15
**Reuses**: `ListenButtons`, `Random` injetado do quiz
**Requirement**: VOZ-21, VOZ-22

**Done when**:

- [x] Testes em `test/ui/kana_quiz_listen_test.dart`: antes de responder, sem botões; depois, falam o kana da pergunta; pergunta de っ fala a palavra (ex.: きって)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 2 (465)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: quick

**Commit**: `feat(ui): ouvir o kana no quiz (T16)`

---

### T17: Voz sem dados conta como sem voz

**What**: `findJapaneseVoice` ignora voz cujos `features` contêm `notInstalled`.
**Where**: `lib/data/tts_speaker.dart`
**Depends on**: None
**Reuses**: `findJapaneseVoice` e o canal simulado de `test/data/tts_speaker_test.dart`
**Requirement**: VOZ-25

**Done when**:

- [x] Teste `VOZ-25 voz japonesa sem dados instalados conta como sem voz`: vozes com só `ja-jp-x-jad-local` com `features` "...notInstalled..." → `noJapaneseVoice` e nenhum `speak`; com outra voz `ja` instalada, essa é escolhida
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: 465 + pelo menos 1 (466)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `fix(data): voz japonesa sem dados conta como sem voz (T17)`

---

### T18: Erro de síntese depois do início mostra o aviso

**What**: Erro informado pelo mecanismo depois de `speak` (Android: `speak.onError`/`setErrorHandler`, ou `speak` aguardado com `awaitSpeakCompletion` devolvendo falha) chega ao `ListenButtons` como `failed`, que mostra o aviso.
**Where**: `lib/data/tts_speaker.dart`
**Depends on**: T17
**Reuses**: Código do plugin no pub cache (confirmar como o erro chega); `ListenButtons`
**Requirement**: VOZ-26

**Done when**:

- [x] Teste `VOZ-26 erro de síntese depois do início mostra aviso`: com o canal simulado, `speak` aceita e o mecanismo informa erro em seguida → o resultado que chega à tela é `failed` e o aviso aparece (teste no nível que o design permitir: TtsSpeaker + ListenButtons, ou TtsSpeaker devolvendo `failed`)
- [x] VOZ-13 e VOZ-14 seguem verdes (tocar de novo e sair da tela não viram aviso)
- [x] Gate check passes: `flutter test -r github`
- [x] Test count: anterior + pelo menos 1 (467)

**Status**: ✅ Complete

**Tests**: integration
**Gate**: full

**Commit**: `fix(data): erro de síntese mostra o aviso de sem voz (T18)`

---

### T19: Última linha da lista alcançável

**What**: Espaço no fim da lista de cartões para o botão flutuante "Adicionar cartão" não cobrir a última linha.
**Where**: `lib/ui/cards_page.dart`
**Depends on**: T18
**Reuses**: `test/ui/cards_listen_test.dart`
**Requirement**: VOZ-27

**Done when**:

- [x] Teste `VOZ-27 última linha da lista fica tocável`: deck com cartões suficientes para rolar, rola até o fim, toca "Ouvir" do último cartão (sem `warnIfMissed` desligado) e o `FakeSpeaker` recebe o texto dele
- [x] Gate check passes: Build
- [x] Test count: anterior + pelo menos 1 (468)

**Status**: ✅ Complete

**Tests**: widget
**Gate**: build

**Commit**: `fix(ui): última linha da lista de cartões alcançável (T19)`

---

## Checks

**C1** - Com a resposta à mostra num deck `ja`, a revisão mostra "Ouvir" e "Ouvir devagar" (VOZ-01, AC 1)
Proof: run unit | ✅ VOZ-01 revisão mostra os botões com a resposta

**C2** - Antes de mostrar a resposta, a revisão não tem botões de ouvir (VOZ-02, AC 2)
Proof: run unit | ✅ VOZ-02 revisão sem botões antes da resposta

**C3** - "Ouvir" fala o texto com a voz japonesa na velocidade normal (VOZ-03, AC 3)
Proof: run unit | ✅ VOZ-03 ouvir fala com a voz japonesa na velocidade normal

**C4** - "Ouvir devagar" fala na metade da velocidade normal (VOZ-04, AC 4)
Proof: run unit | ✅ VOZ-04 devagar usa metade da velocidade normal

**C5** - Texto falado é a leitura; sem leitura, a frente (VOZ-05, AC 5)
Proof: run unit | ✅ VOZ-05 texto falado é a leitura ou a frente

**C6** - 日 do Kanji básicos fala `にち、じつ。ひ、か。きょう` (VOZ-06, AC 6)
Proof: run unit | ✅ VOZ-06 kanji fala on, kun e exemplo

**C7** - Nada fala sem toque num botão de ouvir (VOZ-07, AC 7)
Proof: run unit | ✅ VOZ-07 nada fala sem toque

**C8** - Deck que não é `ja` não tem botões (VOZ-08, AC 8)
Proof: run unit | ✅ VOZ-08 deck que não é japonês sem botões

**C9** - Texto sem kana nem kanji não tem botões (VOZ-09, AC 9)
Proof: run unit | ✅ VOZ-09 texto sem japonês sem botões

**C10** - A fala não usa rede (VOZ-10, AC 10)
Proof: run unit | ✅ VOZ-10 fala sem pedido à internet

**C11** - Sem voz japonesa, aviso com o título exato e os passos do sistema, sem som (VOZ-11, AC 1)
Proof: run unit | ✅ VOZ-11 sem voz japonesa mostra aviso com passos

**C12** - Falha do mecanismo mostra o mesmo aviso e a tela segue utilizável (VOZ-12, AC 2)
Proof: run unit | ✅ VOZ-12 falha da fala mostra aviso e tela segue

**C13** - Toque durante uma fala para a atual antes da nova (VOZ-13, AC 3)
Proof: run unit | ✅ VOZ-13 nova fala para a anterior

**C14** - Sair da tela para a fala dela (VOZ-14, AC 4)
Proof: run unit | ✅ VOZ-14 sair da tela para a fala

**C15** - Textos de ouvir e do aviso em pt e en, valor a valor (VOZ-15, AC 5)
Proof: run unit | ✅ VOZ-15 textos da voz em pt e en

**C16** - Na lição, a palavra mostrada fala o seu kana (VOZ-16, AC 1)
Proof: run unit | ✅ VOZ-16 lição fala o kana da palavra

**C17** - No exercício respondido, os botões falam o kana da pergunta (VOZ-17, AC 2)
Proof: run unit | ✅ VOZ-17 exercício respondido fala o kana

**C18** - No exercício sem resposta, sem botões (VOZ-18, AC 3)
Proof: run unit | ✅ VOZ-18 exercício sem resposta sem botões

**C19** - Detalhe do kana com som fala o kana, inclusive ファ (VOZ-19, AC 1)
Proof: run unit | ✅ VOZ-19 detalhe do kana fala o kana

**C20** - っ, ッ e ー sem botões no detalhe (VOZ-20, AC 2)
Proof: run unit | ✅ VOZ-20 sinais sem som não têm botões

**C21** - Quiz respondido fala o kana ou a palavra da pergunta (VOZ-21, AC 3)
Proof: run unit | ✅ VOZ-21 quiz respondido fala a pergunta

**C22** - Quiz sem resposta, sem botões (VOZ-22, AC 4)
Proof: run unit | ✅ VOZ-22 quiz sem resposta sem botões

**C23** - Lista de cartões `ja`: cada linha com texto japonês fala o seu texto (VOZ-23, AC 1)
Proof: run unit | ✅ VOZ-23 lista fala o texto de cada cartão

**C24** - Lista de deck que não é `ja`, sem botões (VOZ-24, AC 2)
Proof: run unit | ✅ VOZ-24 lista de deck não japonês sem botões


**C25** - Voz japonesa listada sem dados instalados conta como sem voz (VOZ-25, AC 1)
Proof: run unit | ✅ VOZ-25 voz japonesa sem dados instalados conta como sem voz

**C26** - Erro de síntese depois do início mostra o aviso (VOZ-26, AC 2)
Proof: run unit | ✅ VOZ-26 erro de síntese depois do início mostra aviso

**C27** - O último cartão da lista fica tocável com o botão "Adicionar cartão" (VOZ-27, AC 3)
Proof: run unit | ✅ VOZ-27 última linha da lista fica tocável

---

## Handoff

**Settled mid-build:** 2026-11-16, a usuária ouviu a voz no Windows, user: "Consegui ouvir, deu certo." / "Ouvi no windows"
**Dispatched:** Lote 1 (T01-T06) a partir de 077e8b9 (2026-11-16); returned (T01-T06, 432 testes); Lote 2 (T07-T10) a partir de 3470007; returned (T07-T10, 444 testes); Lote 3 (T11-T16) a partir de ee84e02; returned (T11-T16, 465 testes, HEAD 27db8c0); walk helper a partir de 7ddf16e, returned; Lote 4 (T17-T19, correções do walk) a partir de 7ddf16e; lote 4 returned (T17-T19, 468 testes, HEAD 9928958; re-walk no emulador: aviso sem voz aparece e último cartão tocável); Verifier a partir de 7d48f43 (proofs.md 31 pass, 2026-11-16)
**Walked:** 2026-11-16, HEAD 7ddf16e, por helper sub-agent via adb (uiautomator dump + input tap/swipe; screenshots só para layout), emulador Android Medium_Phone_API_37.0, APK debug por cima (`adb install -r`, dados da 005/008 mantidos), modo avião ligado (`airplane_mode_on` = 1; ping "Network is unreachable") e desligado no fim. Voz: só o Google TTS (`com.google.android.tts`); ele lista `ja-jp-x-jad-local` mas sem os dados: cada "Ouvir" dá no logcat "Synthesis failure ... -4", sem som e SEM aviso (falha → VOZ-25/VOZ-26). Lista: "Kanji básicos" → cada linha (日, 一, 国…) com "Ouvir", "Ouvir devagar" e "Apagar"; tocar no 日 faz um pedido de fala ja-JP (VOZ-23); "Japones N5" (só romaji) sem botões (VOZ-09); deck "Fila" (Inglês) sem botões na lista e na revisão (VOZ-08, VOZ-24); rolar até o fim: "Adicionar cartão" cobre os botões do último cartão 学 (falha → VOZ-27). Revisão: Kanji básicos → "Revisar" → "一" e "Mostrar verso", sem botões (VOZ-02); "Mostrar verso" → ícones "Ouvir"/"Ouvir devagar" entre o kanji e o verso, acima de Errei/Difícil/Bom/Fácil; nada toca sem toque (VOZ-01, VOZ-07). Lições: "Lições" → "Lição 2 - Desculpas e respostas" → "Palavra 1 de 10 / すみません" com os dois botões; palavra 3 申し訳ありません também (VOZ-16). Exercício: "すみません / Qual é a tradução?" sem botões (VOZ-18); ao responder aparece "Continuar | Ouvir | Ouvir devagar" (VOZ-17); "Continuar" → próxima pergunta sem botões. Aba Kana: あ → folha "あ / Ouvir / Ouvir devagar / a / Aprendendo"; ぴゃ e ファ (Katakana) com botões (VOZ-19); っ, ッ e ー sem botões (VOZ-20). Quiz: "Quiz" → カ行 → "Começar" → "ku" sem botões (VOZ-22); ao acertar ク, "Certo! / Continuar | Ouvir | Ouvir devagar" (VOZ-21). Sem voz: Google TTS desligado (`pm disable-user`, reativado no fim) → "Ouvir" no 日 abre "A voz em japonês não está instalada neste aparelho." com os passos do Android e "OK"; na revisão o mesmo; depois de OK a tela segue tocável (VOZ-11). Windows: vozes ja-JP instaladas (Microsoft Ayumi, Haruka, Ichiro); `flutter build windows --debug` passou e `diving_down.exe` abriu; a fala audível (VOZ-04, VOZ-06, VOZ-13, VOZ-14) e o app em inglês ficam para a usuária conferir no Windows. Dados deixados: nenhum cartão avaliado; lição 2 aberta até a pergunta 2 do exercício; quiz de カ行 com 1 acerto (ク).

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3 → Phase 4

Phase 1:  T01 → T02 → T03 → T04 → T05 → T06
Phase 2:  T07 → T08 → T09 → T10
Phase 3:  T11 → T12 → T13 → T14 → T15 → T16
Phase 4:  T17 → T18 → T19
```

Lotes (~7 tarefas, fases inteiras): Lote 1 = Fase 1 (6), Lote 2 = Fase 2 (4), Lote 3 = Fase 3 (6), Lote 4 = Fase 4 (3, correções do walk).
