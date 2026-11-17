# 010 Atividades com voz Design

**Spec**: `.specs/features/010-atividades-com-voz/spec.md`
**Status**: Approved - 2026-11-16 - (abordagem A)

---

## Architecture Overview

Abordagem recomendada (A): o plugin `speech_to_text` 7.5.0 atrás de uma interface `Hearer`, como a 009 fez com `Speaker`. As regras (sorteio, %, tentativas, média) ficam em Dart puro no domínio, testadas sem plugin; a tela só mostra o estado.

```mermaid
sequenceDiagram
 participant U as Usuário
 participant P as SpeakingPage
 participant R as SpeakingRound (domínio)
 participant H as Hearer (SttHearer)
 participant S as speech_to_text
 U->>P: toca "Falar" no deck
 P->>R: SpeakingRound.start(cartões elegíveis, Random)
 U->>P: toca no microfone
 P->>H: hear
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
 - `bool get canTry`, `int? get best`, `void next`, `bool get finished`
 - `List<int?> get results`, `int? get average`
- **Dependencies**: `PronunciationScore`
- **Reuses**: -

### Hearer / SttHearer

- **Purpose**: Ouvir uma fala em ja-JP e devolver as alternativas ou uma falha classificada (FALA-07, 20-25).
- **Location**: `lib/domain/speech/hearer.dart` (interface), `lib/data/stt_hearer.dart` (plugin)
- **Interfaces**:
 - `Future<HearResult> hear` - `Heard(List<String> alternatives)` ou `HearFailure(kind)` com `kind` em `noSpeech`, `permissionDenied`, `unavailable`, `noInternet`, `failed`
 - `bool get onlineOnly` - verdade depois que o offline falhou e o online funcionou (FALA-23)
 - `Future<void> stop` - para de ouvir (FALA-25)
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
| O mesmo com `onDevice: false`, ou `ja` fora de `locales` | `unavailable` | Aviso de reconhecimento indisponível com passos (FALA-22) |
| `error_network`, `error_network_timeout`, `error_server_disconnected` | `noInternet`; tentativa não conta | "Sem internet…" (FALA-24) |
| Qualquer outro erro | `failed`; tentativa não conta | Mesma mensagem da FALA-20 |
| Sair da tela ouvindo | `dispose` chama `stop` | Para de ouvir (FALA-25) |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| --- | --- | --- | --- |
| Windows do plugin é beta (changelog 7.3.0) e o uploader de `speech_to_text_windows` não é verificado | `pubspec.yaml` | Pode não ouvir japonês no Windows | T01 é um teste real no Windows antes de qualquer tela; se falhar, o usuário decide entre B e deixar o Windows para depois |
| O ditado do Windows (UWP) pode exigir "Reconhecimento de fala online" ligado nas configurações de privacidade | sistema | Funciona só online no Windows | Tratar como `onlineOnly` (FALA-23) e pôr o passo no aviso da FALA-22; confirmar na T01 |
| Não há API para saber antes se o japonês é offline | plugin | O app só descobre ao tentar | Tentar `onDevice: true` primeiro e cair para online (tabela acima) |
| NFKC não existe no SDK do Dart | `pronunciation_score.dart` | Kana de meia largura com dakuten (ｶﾞ) não junta | Tabela própria só para U+FF61-FF9F (com ﾞ/ﾟ combinando) e ASCII de largura total, testada; sem dependência nova |
| Os códigos de erro do plugin variam por fabricante | `stt_hearer.dart` | Falha classificada errada | Erro desconhecido cai em `failed`, que não gasta tentativa |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| --- | --- | --- |
| Plugin | `speech_to_text` 7.5.0 (traz `speech_to_text_windows` 1.0.1) | Único plugin com Android e Windows; Flutter 3.47.9 atende o mínimo 3.44 |
| Exceção ao AD-002 | AD-010: a rodada de fala pode usar o reconhecimento online do sistema | |
| Normalização | Tabela própria em vez de pacote NFKC | Só meia largura e largura total importam aqui |
| Cartão estudado | Qualquer linha em `Reviews`, inclusive `isPractice` | "Revisado pelo menos uma vez" sem distinguir prática |
