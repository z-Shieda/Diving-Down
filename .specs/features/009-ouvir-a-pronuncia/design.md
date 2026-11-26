# 009 Ouvir a pronúncia Design

**Spec**: `.specs/features/009-ouvir-a-pronuncia/spec.md`
**Status**: Approved (2026-11-16 - user: "aprovado mestre")

Abordagem escolhida (2026-11-16), user: "Voz do sistema (Recomendado)" — pacote `flutter_tts`, que usa a voz japonesa do Android (TextToSpeech) e do Windows (WinRT `SpeechSynthesizer`). Rejeitada: voz embutida (sherpa-onnx + modelo japonês, ~100 MB no APK).

---

## Architecture Overview

As regras (o que falar, quando há botão) ficam em Dart puro em `lib/domain/speech/`, testadas sem aparelho. A fala passa por uma interface `Speaker`; no app ela é o `TtsSpeaker` (flutter_tts), nos testes um `FakeSpeaker` que grava as chamadas. Um `SpeechScope` (InheritedWidget) acima do `MaterialApp` entrega o `Speaker` a todas as telas, sem passar parâmetro por cada construtor. Um widget `ListenButtons` desenha "Ouvir" e "Ouvir devagar" e mostra o aviso quando não há voz.

```mermaid
flowchart TD
    P[Tela: revisão / lista / lição / exercício / kana] -->|texto| ST[SpeechText - regras VOZ-05, 06, 09]
    ST -->|null: sem botão| P
    ST -->|texto| LB[ListenButtons]
    LB -->|speak texto, slow, owner| SP{Speaker}
    SP -->|app| TTS[TtsSpeaker - flutter_tts]
    SP -->|testes| FK[FakeSpeaker]
    TTS -->|getVoices sem 'ja'| R1[SpeakResult.noJapaneseVoice]
    TTS -->|exceção / retorno 0| R2[SpeakResult.failed]
    R1 --> AV[Aviso com passos do sistema - VOZ-11/12]
    R2 --> AV
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Romaji.isKana` / conversão para hiragana | `lib/domain/lessons/romaji.dart` | `_toHiragana` vira público (`Romaji.toHiragana`) para as leituras on (ニチ → にち) em VOZ-06 |
| `Catalog` / `KanjiEntry` / `loadBundledCatalog` | `lib/domain/catalog/catalog.dart`, `lib/ui/catalog_page.dart:19` | On, kun e exemplo do kanji; o cartão é achado por `deck.catalogId == 'kanji-basicos'` e `card.front == entry.kanji` |
| `DeckLanguage.ja` | `lib/data/database.dart:7` | VOZ-08/VOZ-24: só deck `ja` tem botão |
| `KanaItem` e grupos do quadro | `lib/domain/kana/kana_chart.dart` | VOZ-19/20: os extras っ/ッ/ー não têm botão |
| Padrão de dependência injetável | `lib/ui/app.dart` (`openUrl`, `readApkg`, `now`) | `App` recebe `Speaker speaker` com padrão `TtsSpeaker()`; os testes passam `FakeSpeaker` |
| `app_harness.dart` | `test/ui/app_harness.dart` | Ganha o `FakeSpeaker` |
| ARB pt/en | `lib/l10n/` | VOZ-15 |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Revisão | `review_page.dart`: `ListenButtons` no verso, só com a resposta à mostra |
| Lista de cartões | `cards_page.dart`: `ListenButtons` em cada linha (deck `ja`) |
| Lição | `lesson_page.dart`: ao lado da palavra mostrada, fala `word.kana` |
| Exercício | `exercise_page.dart`: depois da resposta, até "Continuar", fala o kana da palavra |
| Quadro de kana | `kana_board.dart` `_showDetail`: no detalhe, exceto extras sem som |
| Quiz de kana | `kana_quiz_page.dart`: depois da resposta, fala o kana ou a palavra da pergunta |
| Android | `AndroidManifest.xml`: `<queries><intent><action android:name="android.intent.action.TTS_SERVICE"/></intent></queries>` (exigido pelo flutter_tts para Android 11+) |
| Banco | Nada muda; a feature só lê |

---

## Components

### SpeechText (regras)

- **Purpose**: Decidir o texto falado de cada coisa, ou `null` quando não há botão.
- **Location**: `lib/domain/speech/speech_text.dart`
- **Interfaces**:
  - `static String? forCard({required DeckLanguage language, required String front, String? reading, KanjiEntry? kanji})` — `null` se a língua não é `ja` (VOZ-08); com `kanji`, `forKanji` (VOZ-06); senão `reading` se não vazia, senão `front` (VOZ-05); `null` se o texto não tem kana nem kanji (VOZ-09)
  - `static String forKanji(KanjiEntry k)` — `[on em hiragana].join('、')` + `。` + `[kun].join('、')` + `。` + `exemplo.kana`; sem kun, o trecho do kun some: 日 → `にち、じつ。ひ、か。きょう`
  - `static bool hasJapanese(String s)` — tem hiragana, katakana ou kanji (CJK)
  - `static bool kanaHasSound(String kana)` — falso para っ, ッ e ー (VOZ-20)
- **Dependencies**: `Romaji`, `KanjiEntry`
- **Reuses**: `Romaji` (conversão katakana→hiragana)

### Speaker

- **Purpose**: Falar um texto em japonês, normal ou devagar, e parar.
- **Location**: `lib/domain/speech/speaker.dart`
- **Interfaces**:
  - `enum SpeakResult { spoken, noJapaneseVoice, failed }`
  - `abstract class Speaker { Future<SpeakResult> speak(String text, {required bool slow, Object? owner}); Future<void> stop(); Future<void> stopIfOwner(Object owner); }`
  - `class FakeSpeaker implements Speaker` — em `test/support/fake_speaker.dart`; grava `(text, slow)`, resultado configurável, conta `stop`
- **Reuses**: —

### TtsSpeaker

- **Purpose**: `Speaker` real sobre `flutter_tts` 4.2.5.
- **Location**: `lib/data/tts_speaker.dart`
- **Comportamento**:
  - Primeira fala: `getVoices`; procura voz com `locale` que começa com `ja` (ignora caixa e `-`/`_`). Sem voz → `noJapaneseVoice` (não usa `isLanguageAvailable`, que não existe no Windows).
  - Escolhe a voz com `setVoice({'name', 'locale'})` — não `setLanguage`, que no Windows (WinRT) devolve sucesso mesmo sem voz da língua.
  - Cada `speak`: `stop()` antes (VOZ-13), `setSpeechRate(normal)` ou `setSpeechRate(normal / 2)` (VOZ-04), `speak(text)`. Retorno diferente de 1 ou exceção → `failed` (VOZ-12). O `setErrorHandler` não é usado para o resultado: o código Windows do plugin nunca o chama.
  - `stopIfOwner(o)`: para só se a última fala foi pedida por `o` (VOZ-14).
  - `normal = 0.5`: no Windows o plugin soma 0.5 ao valor (WinRT `SpeakingRate(rate + 0.5)` → 1.0 = normal). No Android, a T1 confirma no código do plugin (pub cache) qual valor é o normal antes de fixar a constante.
- **Dependencies**: `flutter_tts`
- **Testes**: não roda em teste de widget (canal nativo); é coberto pelo walk no emulador e no Windows. As regras ficam fora dele.

### SpeechScope

- **Purpose**: Entregar o `Speaker` às telas.
- **Location**: `lib/ui/speech_scope.dart`
- **Interfaces**: `SpeechScope({required Speaker speaker, required Widget child})`; `static Speaker of(BuildContext)`
- **Reuses**: padrão `InheritedWidget` do Flutter; o `App` envolve o `MaterialApp` com ele.

### ListenButtons

- **Purpose**: Os dois botões e o aviso.
- **Location**: `lib/ui/listen_buttons.dart`
- **Interfaces**: `ListenButtons({required String text, TargetPlatform? platform})`
- **Comportamento**: `IconButton` "Ouvir" (`Icons.volume_up`) e "Ouvir devagar" (`Icons.slow_motion_video`), com tooltip e `Key('listen-normal')`/`Key('listen-slow')`. Toque → `speaker.speak(text, slow:, owner: this)`. Resultado `noJapaneseVoice` ou `failed` → `AlertDialog` com `speechNoVoiceTitle` e os passos de `platform` (Android ou Windows; padrão `defaultTargetPlatform`). `dispose` → `speaker.stopIfOwner(this)` (VOZ-14), assim rolar a lista não corta a fala de outra linha.

---

## Data Models

Nenhum. Nada é gravado (exportação e banco intactos, AD-003 sem impacto).

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Sem voz japonesa | `getVoices` sem `ja` → `noJapaneseVoice` | Aviso "A voz em japonês não está instalada neste aparelho." + passos do sistema (VOZ-11) |
| Sem mecanismo de voz (Android sem TTS) | `getVoices` lança ou volta vazio → `noJapaneseVoice` | Mesmo aviso |
| Fala falha | `speak` ≠ 1 ou exceção → `failed` | Mesmo aviso; tela segue (VOZ-12) |
| Toque durante fala | `stop()` antes de `speak` | Só a última fala (VOZ-13) |
| Sair da tela | `ListenButtons.dispose` → `stopIfOwner` | Som para (VOZ-14) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| `setLanguage` do plugin no Windows/WinRT devolve sucesso sempre (bug no laço) | flutter_tts `windows/flutter_tts_plugin.cpp` | Falaria com voz inglesa sem avisar | Detectar por `getVoices` e escolher com `setVoice` |
| Valor "normal" de velocidade no Android não confirmado | flutter_tts Android | "Devagar" poderia ficar rápido ou lento demais | T1 lê o código do plugin no pub cache e fixa a constante; walk confere de ouvido |
| Plugin nativo novo no build Windows (CMake/WinRT) | `windows/` | Build pode quebrar | T1 roda o `**Build**` completo logo após adicionar o pacote |
| Emulador Android pode não ter voz japonesa | walk | Walk não ouve a voz | Instalar dados de voz japonesa no Google TTS do emulador; senão, conferir o aviso e ouvir no aparelho da usuária |
| TtsSpeaker sem teste automatizado | `lib/data/tts_speaker.dart` | Regressão silenciosa | Lógica mínima ali; detecção de voz `ja` extraída em função pura `findJapaneseVoice(List<Map>)` testada |
| `KanjiEntry` precisa do catálogo carregado nas telas de revisão e lista | `review_page.dart`, `cards_page.dart` | Mais uma leitura de asset | Carregar uma vez (`loadBundledCatalog`) só quando o deck tem `catalogId == 'kanji-basicos'` |

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Pacote de voz | `flutter_tts` 4.2.5 (versão fixa, como os demais) | Android e Windows no mesmo código; voz do sistema, offline |
| Entrega do Speaker | `SpeechScope` (InheritedWidget) | Seis telas em níveis diferentes; evita passar parâmetro por toda a cadeia |
| Detectar voz japonesa | `getVoices` + `locale` começando com `ja` | `isLanguageAvailable` não existe no Windows |
| Parar ao sair | dono da fala (`owner`) | Parar ao descartar só os botões que falaram |
| Ícone de "devagar" | `Icons.slow_motion_video` | O Material não tem tartaruga; tooltip diz "Ouvir devagar" |
| Canal e métodos do plugin (T01) | `MethodChannel('flutter_tts')`; métodos `getVoices`, `setVoice`, `setSpeechRate`, `speak`, `stop`, `awaitSpeakCompletion` | Confirmado no pub cache 4.2.5: `lib/flutter_tts.dart:330` (canal), `android/src/main/kotlin/com/eyedeadevelopment/fluttertts/FlutterTtsPlugin.kt:70` e `windows/flutter_tts_plugin.cpp:66`. `getVoices` devolve lista de mapas com `name` e `locale` (`ja-JP` em BCP 47 nos dois: Android `voice.locale.toLanguageTag()`, `FlutterTtsPlugin.kt:620`; Windows `voice.Language()`, `flutter_tts_plugin.cpp:152`); no Android devolve `null` sem mecanismo (`FlutterTtsPlugin.kt:564`). `setVoice` recebe `{name, locale}` e devolve 1 ou 0. `speak` devolve 1 ao começar; devolve 0 se já está falando (Windows `flutter_tts_plugin.cpp:575`), daí o `stop` antes. No Android `speak` manda `{text, focus}`; nas outras plataformas, só o texto (`lib/flutter_tts.dart:354`) |
| Velocidade normal e devagar (T01) | Valor do plugin: normal = 0.5 nas duas plataformas; devagar = 0.25 no Android e 0.0 no Windows | Android: `setSpeechRate(rate * 2)` no `TextToSpeech` (`FlutterTtsPlugin.kt:394`; `getSpeechRateValidRange` diz `normal = "0.5"`, `:659`), logo 0.5 → 1.0 e 0.25 → 0.5 (metade). Windows (ramo WinRT, ativo porque `windows.h` define `WINAPI_FAMILY_DESKTOP_APP`): `SpeakingRate(rate + 0.5)` (`flutter_tts_plugin.cpp:145`), logo 0.5 → 1.0 e 0.0 → 0.5 (metade). Como o plugin soma no Windows e multiplica no Android, `normal / 2` só dá metade no Android; o `TtsSpeaker` recebe os valores por plataforma (injetáveis no teste) |
| Esperar o fim da fala | Não: `awaitSpeakCompletion` fica desligado (padrão `false`) | Com ele ligado, `speak` só responde no fim da fala e, no Android, um segundo `speak` durante a fala devolve 0 (`FlutterTtsPlugin.kt:304`). Desligado, `speak` responde 1 ao começar, e o botão volta a tocar na hora |
| Voz listada sem dados (T17, VOZ-25) | `findJapaneseVoice` ignora voz cujo `features` tem `notInstalled` | Android: `features` é `voice.features` unido por tab (`FlutterTtsPlugin.kt:624`); o Google TTS lista `ja-jp-x-jad-local` com `notInstalled` quando os dados não foram baixados, e falar com ela cai em `ja-jp-x-jad-server`, que falha offline (walk de 2026-11-16). O próprio plugin usa a mesma chave em `isLanguageInstalled` (`:491`). No Windows não há `features`, e nada muda |
| Erro de síntese depois do início (T18, VOZ-26) | `setErrorHandler` do flutter_tts chama `reportFailure()` do `SpeechOwnership`, que avisa o `onFailure` passado por quem pediu a fala (`Speaker.speak(..., onFailure:)`); `ListenButtons` mostra o mesmo aviso. `stop` e uma fala nova trocam/limpam o `onFailure`; um resultado não `spoken` também | O erro chega só como evento `speak.onError` (`FlutterTtsPlugin.kt:196`), depois de `speak` devolver 1. Ligar `awaitSpeakCompletion` não serve: no `onError` o plugin só zera `speaking` e não completa o `speak` pendente, que fica parado até o próximo `stop` e então devolve 0 (`:367`), o que faria um toque novo ou a saída da tela virarem aviso. Com o callback, `speak` continua respondendo na hora (VOZ-13) e uma fala parada (novo toque ou sair, VOZ-14) não avisa |
