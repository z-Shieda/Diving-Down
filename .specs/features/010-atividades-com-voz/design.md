# 010 Atividades com voz Design

**Spec**: `.specs/features/010-atividades-com-voz/spec.md`
**Status**: Approved - 2026-11-16 - user: "Sim" (abordagem A)

---

## Architecture Overview

Abordagem recomendada (A): o plugin `speech_to_text` 7.5.0 atrás de uma interface `Hearer`, como a 009 fez com `Speaker`. As regras (sorteio, %, tentativas, média) ficam em Dart puro no domínio, testadas sem plugin; a tela só mostra o estado.

```mermaid
sequenceDiagram
    participant U as Usuária
    participant P as SpeakingPage
    participant R as SpeakingRound (domínio)
    participant H as Hearer (SttHearer)
    participant S as speech_to_text
    U->>P: toca "Falar" no deck
    P->>R: SpeakingRound.start(cartões elegíveis, Random)
    U->>P: toca no microfone
    P->>H: hear()
    H->>S: listen(ja-JP, onDevice: true)
    alt sem modelo offline (Android)
        S-->>H: error_language_unavailable / not_supported
        H->>S: listen(ja-JP, onDevice: false)
    end
    S-->>H: resultado final + alternates
    H-->>P: Heard(alternativas, onlineOnly) ou HearFailure
    P->>R: record(alternativas)
    R-->>P: % da tentativa (PronunciationScore), melhor %, tentativas
```

Alternativas consideradas:

| Abordagem | Prós | Contras |
| --- | --- | --- |
| **A. `speech_to_text` (Android + Windows pelo `speech_to_text_windows`)** - recomendada | Um plugin, mantido (7.5.0), mesmo código; `onDevice` no Android | Windows marcado beta no changelog (7.3.0); sem API para saber de antemão se o japonês é offline |
| B. `speech_to_text` no Android + canal próprio WinRT no Windows | Controle total no Windows | Código C++ nosso para manter |
| C. Modelo embutido (Whisper/Vosk via sherpa-onnx) | Offline garantido nos dois | +100 MB ou mais; rejeitado pelo mesmo motivo do AD-009 |

A interface `Hearer` deixa trocar A por B só no Windows se a T01 mostrar que o beta não serve.

**Mudança depois da T01 (2026-11-16)**: o `speech_to_text_windows` 1.0.1 usa SAPI, devolve só en-GB/en-US em `locales()` e ignora `localeId` (`speech_to_text_windows_plugin.cpp:369-377`). No Windows o app usa a **abordagem B**: um canal próprio `diving_down/speech_recognition` no runner (C++, SAPI in-process com o reconhecedor japonês do sistema, idioma 411, offline) e o `WinHearer` em Dart. O Android segue com o `speech_to_text`. User: "Código próprio p/ Windows (Recomendado)". AD-011.

### WinHearer + canal nativo (Windows)

- **Purpose**: `Hearer` do Windows sobre o reconhecedor SAPI japonês, sem internet.
- **Location**: `lib/data/win_hearer.dart`; `windows/runner/speech_recognition_channel.cpp`
- **Interfaces**: canal `diving_down/speech_recognition`: `hear` → `{alternatives: List<String>}` ou `PlatformException` com código `no_speech`, `unavailable`, `permission`, `failed`; `stop`
- **Dependencies**: SAPI (`sapi.h`, `ole32`), reconhecedor de idioma 411 instalado
- **Reuses**: registro de canal em `flutter_window.cpp`

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --- | --- | --- |
| `SpeechText.forCard` / `hasJapanese` | `lib/domain/speech/speech_text.dart` | Elegibilidade do cartão (texto não nulo) |
| `Romaji.toHiragana`, catálogo `KanjiEntry` | `lib/domain/lessons/romaji.dart`, `lib/domain/catalog/catalog.dart` | Textos-alvo de kanji (on em hiragana, kun) |
| `ListenButtons` + `SpeechScope` | `lib/ui/listen_buttons.dart` | Botões Ouvir/Ouvir devagar depois da tentativa (FALA-08) |
| `ReadingSettings` (`showKana`, `romajiVisible`, toque para revelar) | `lib/ui/settings_page.dart:58`, padrão de `lesson_page.dart:53` | Leitura da palavra (FALA-06) |
| Aviso de voz sem instalação | `listen_buttons.dart` (diálogo com passos por plataforma) | Mesmo formato para FALA-21/22 |
| Botões da linha do deck | `lib/ui/decks_page.dart` | Botão "Falar" ao lado de Revisar |
| `FakeSpeaker` | `test/support/fake_speaker.dart` | Modelo para `FakeHearer` |

### Integration Points

| System | Integration Method |
| --- | --- |
| Banco (drift) | Só leitura: cartões do deck com pelo menos uma linha em `Reviews` (inclui `isPractice`); nenhuma escrita (FALA-18) |
| Android | `RECORD_AUDIO` e `<queries>` com `android.speech.RecognitionService` no manifest; a internet do modo online é do serviço do sistema, o app não pede `INTERNET` |
| Windows | `speech_to_text_windows` (UWP SpeechRecognizer) com o idioma de fala japonês do Windows |

---

## Components

### PronunciationScore

- **Purpose**: A % de uma tentativa (FALA-09, FALA-10).
- **Location**: `lib/domain/speech/pronunciation_score.dart`
- **Interfaces**:
  - `static String normalize(String s)` - NFKC, katakana → hiragana, sem espaços e pontuação
  - `static int score(List<String> heard, List<String> targets)` - maior `round(100 × (1 − lev / maxLen))`; 0 se algum lado vazio
  - `static List<String> targetsFor(Card card, KanjiEntry? kanji)` - frente, leitura e, para kanji do catálogo, on (hiragana) e kun
- **Dependencies**: nenhuma de plataforma
- **Reuses**: `Romaji.toHiragana`, `KanjiEntry`

### SpeakingRound

- **Purpose**: Estado da rodada: sorteio, tentativas, melhor %, média (FALA-03, 04, 12-17).
- **Location**: `lib/domain/speech/speaking_round.dart`
- **Interfaces**:
  - `SpeakingRound.start(List<Card> eligible, {Random? random, int size = 10})`
  - `int? recordAttempt(List<String> heard)` - devolve a % ou `null` se a palavra já usou 3 tentativas
  - `bool get canTry`, `int? get best`, `void next()`, `bool get finished`
  - `List<int?> get results`, `int? get average`
- **Dependencies**: `PronunciationScore`
- **Reuses**: -

### Hearer / SttHearer

- **Purpose**: Ouvir uma fala em ja-JP e devolver as alternativas ou uma falha classificada (FALA-07, 20-25).
- **Location**: `lib/domain/speech/hearer.dart` (interface), `lib/data/stt_hearer.dart` (plugin)
- **Interfaces**:
  - `Future<HearResult> hear()` - `Heard(List<String> alternatives)` ou `HearFailure(kind)` com `kind` em `noSpeech`, `permissionDenied`, `unavailable`, `noInternet`, `failed`
  - `bool get onlineOnly` - verdade depois que o offline falhou e o online funcionou (FALA-23)
  - `Future<void> stop()` - para de ouvir (FALA-25)
- **Dependencies**: `speech_to_text`
- **Reuses**: padrão do `TtsSpeaker` (canal simulado em teste)

### SpeakingPage

- **Purpose**: Tela da rodada e do resultado.
- **Location**: `lib/ui/speaking_page.dart`
- **Interfaces**: `SpeakingPage({required SpeakingRound round, required Hearer hearer})`
- **Dependencies**: `HearerScope` (como `SpeechScope`), `ReadingSettings`, `ListenButtons`
- **Reuses**: layout de palavra de `lesson_page.dart`

### Botão "Falar"

- **Location**: `lib/ui/decks_page.dart`; consulta `CardService.studiedCards(deckId)` em `lib/domain/card_service.dart`
- Mensagem da FALA-05 num SnackBar quando não há elegível.

---

## Data Models

Nada novo no banco. Em memória:

```dart
sealed class HearResult {}
class Heard extends HearResult { final List<String> alternatives; }
class HearFailure extends HearResult { final HearFailureKind kind; }
enum HearFailureKind { noSpeech, permissionDenied, unavailable, noInternet, failed }
```

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| --- | --- | --- |
| `error_no_match`, `error_speech_timeout`, texto vazio | `noSpeech`; tentativa não conta | "Não ouvi nada. Tente de novo." (FALA-20) |
| Permissão negada (`initialize` falso / erro de permissão) | `permissionDenied` | Aviso do microfone com passos (FALA-21) |
| `error_language_unavailable` / `not_supported` com `onDevice: true` | Tenta de novo com `onDevice: false`; se funcionar, `onlineOnly = true` | Linha "Usando o reconhecimento online…" (FALA-23) |
| O mesmo com `onDevice: false`, ou `ja` fora de `locales()` | `unavailable` | Aviso de reconhecimento indisponível com passos (FALA-22) |
| `error_network`, `error_network_timeout`, `error_server_disconnected` | `noInternet`; tentativa não conta | "Sem internet…" (FALA-24) |
| Qualquer outro erro | `failed`; tentativa não conta | Mesma mensagem da FALA-20 |
| Sair da tela ouvindo | `dispose` chama `stop()` | Para de ouvir (FALA-25) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Windows do plugin é beta (changelog 7.3.0) e o uploader de `speech_to_text_windows` não é verificado | `pubspec.yaml` | Pode não ouvir japonês no Windows | T01 é um teste real no Windows antes de qualquer tela; se falhar, a usuária decide entre B e deixar o Windows para depois |
| O ditado do Windows (UWP) pode exigir "Reconhecimento de fala online" ligado nas configurações de privacidade | sistema | Funciona só online no Windows | Tratar como `onlineOnly` (FALA-23) e pôr o passo no aviso da FALA-22; confirmar na T01 |
| Não há API para saber antes se o japonês é offline | plugin | O app só descobre ao tentar | Tentar `onDevice: true` primeiro e cair para online (tabela acima) |
| NFKC não existe no SDK do Dart | `pronunciation_score.dart` | Kana de meia largura com dakuten (ｶﾞ) não junta | Tabela própria só para U+FF61-FF9F (com ﾞ/ﾟ combinando) e ASCII de largura total, testada; sem dependência nova |
| Os códigos de erro do plugin variam por fabricante | `stt_hearer.dart` | Falha classificada errada | Erro desconhecido cai em `failed`, que não gasta tentativa |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| --- | --- | --- |
| Plugin | `speech_to_text` 7.5.0 (traz `speech_to_text_windows` 1.0.1) | Único plugin com Android e Windows; Flutter 3.47.9 atende o mínimo 3.44 |
| Exceção ao AD-002 | AD-010: a rodada de fala pode usar o reconhecimento online do sistema | User: "Usa com internet (Recomendado)" |
| Normalização | Tabela própria em vez de pacote NFKC | Só meia largura e largura total importam aqui |
| Cartão estudado | Qualquer linha em `Reviews`, inclusive `isPractice` | "Revisado pelo menos uma vez" sem distinguir prática |

### T01: o plugin por dentro (pub cache, versões travadas no `pubspec.lock`)

Versões: `speech_to_text` 7.5.0, `speech_to_text_platform_interface` 2.5.0, `speech_to_text_windows` 1.0.1. Caminhos relativos a `%LOCALAPPDATA%\Pub\Cache\hosted\pub.dev\`.

**Canal e métodos (Android; o canal que a T09 simula)**

| Item | Valor | Fonte |
| --- | --- | --- |
| Canal | `plugin.csdcorp.com/speech_to_text` | `speech_to_text_platform_interface-2.5.0/lib/method_channel_speech_to_text.dart:8-9` |
| `initialize` | `invokeMethod<bool>('initialize', {'debugLogging': bool, ...opções})`; devolve `true` só com a permissão `RECORD_AUDIO`; sem reconhecedor no aparelho dá `PlatformException` `recognizerNotAvailable` | idem `:47-57`; `speech_to_text-7.5.0/android/src/main/kotlin/com/csdcorp/speech_to_text/SpeechToTextPlugin.kt:523-568` (erro em `:537` e `:547`) |
| `listen` | `invokeMethod<bool>('listen', {partialResults, onDevice, listenMode, sampleRate, enableHaptics, autoPunctuation, pauseFor, listenFor, localeId?})`; `PlatformException` vira `ListenFailedException` | `method_channel_speech_to_text.dart:115-139`; `speech_to_text-7.5.0/lib/speech_to_text.dart:498-506` |
| `onDevice` | Argumento `onDevice` do `listen`. `true` no Android 12+ usa `createOnDeviceSpeechRecognizer`, e põe `RecognizerIntent.EXTRA_PREFER_OFFLINE` | `SpeechToTextPlugin.kt:208-220`, `:623-626`, `:687-688` |
| `stop` / `cancel` | `invokeMethod('stop')` / `invokeMethod('cancel')`, sem argumentos | `method_channel_speech_to_text.dart:73`, `:88` |
| `locales` | `invokeMethod<List>('locales')`; cada item `"<id>:<nome>"`; no Android o id é `língua_PAÍS` (ex.: `ja_JP`), da lista do reconhecedor do aparelho | `method_channel_speech_to_text.dart:146`; `SpeechToTextPlugin.kt:866-868`; `speech_to_text.dart:611-619` |
| Nativo → Dart | `textRecognition` (JSON), `notifyError` (JSON), `notifyStatus` (string), `soundLevelChange` (double) | `method_channel_speech_to_text.dart:13-16` |
| Alternativas | JSON `{"resultType": 0/1/2, "alternates": [{"recognizedWords": "...", "confidence": x}, ...]}`, uma entrada por hipótese do Android | `SpeechToTextPlugin.kt:449-476` |
| Erro | JSON `{"errorMsg": "<código>", "permanent": true}` | `SpeechToTextPlugin.kt:790-797` |

**Strings de erro do Android** (`SpeechToTextPlugin.kt:761-776`): `error_audio_error`, `error_client`, `error_permission`, `error_network`, `error_network_timeout`, `error_no_match`, `error_busy`, `error_server`, `error_speech_timeout`, `error_language_not_supported`, `error_language_unavailable`, `error_server_disconnected`, `error_too_many_requests`, `error_unknown (<código>)`. `error_no_match` com volume abaixo do limite vira `error_speech_timeout` (`:757-759`).

**Windows (`speech_to_text_windows` 1.0.1)**

| Item | Valor | Fonte |
| --- | --- | --- |
| Canal | `speech_to_text_windows` (outro canal; o plugin troca `SpeechToTextPlatform.instance`) | `speech_to_text_windows-1.0.1/lib/speech_to_text_windows.dart:11-14` |
| Motor | SAPI 5 (`CLSID_SpInprocRecognizer` + `LoadDictation`), não o UWP `SpeechRecognizer` que o design supôs; usa o reconhecedor padrão do sistema, sem escolher idioma | `speech_to_text_windows-1.0.1/windows/speech_to_text_windows_plugin.cpp:165`, `:207` |
| `listen` | Envia `localeId` e `onDevice`; o C++ ignora os dois | `speech_to_text_windows.dart:79-87`; `speech_to_text_windows_plugin.cpp:224-343` |
| `locales` | Lista fixa: `en-US:English (United States)`, `en-GB:English (United Kingdom)` | `speech_to_text_windows_plugin.cpp:369-377` |
| Alternativas | Sempre uma, com `confidence` 0.85 | `speech_to_text_windows_plugin.cpp:379-388` |
| Erros | `SendError` existe e nunca é chamado; falhas de `initialize`/`listen` voltam como `false` e as exceções são engolidas no Dart | `speech_to_text_windows_plugin.cpp:399`; `speech_to_text_windows.dart` (`try/catch` de cada método) |
| Estado | Changelog: "first draft ... not yet working properly" | `speech_to_text-7.5.0/CHANGELOG.md:21-23` |

**Teste real no Windows (2026-11-16)**: app de rascunho em `%TEMP%\stt_probe` (fora do repo; `flutter create` + `speech_to_text` 7.5.0; `flutter build windows --debug`), chamando `SpeechToText().initialize()` e `locales()`:

```
SAPI speech recognition initialized successfully!
PROBE initialize=true
PROBE locales=[en-GB|English (United Kingdom), en-US|English (United States)]
PROBE hasJa=false
PROBE systemLocale=en-US
```

Esta máquina tem o reconhecedor SAPI japonês instalado (`HKLM\SOFTWARE\Microsoft\Speech\Recognizers\Tokens\MS-1041-80-DESK`, "Microsoft Speech Recognizer 8.0 for Windows (Japanese - Japan)"), mas o plugin não o lista nem o seleciona.

**Resultado**: `initialize()` = verdadeiro; nenhum `ja` em `locales()`. Pela regra da T01, a abordagem A não ouve japonês no Windows. A execução parou depois da T01 para a usuária decidir entre B (canal próprio no Windows) e deixar o Windows para depois. No Android nada muda: canal, `onDevice` e erros acima valem.
