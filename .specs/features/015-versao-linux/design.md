# 015 Versão Linux Design

**Spec**: `.specs/features/015-versao-linux/spec.md`
**Status**: Approved - 2026-11-27 -

---

## Architecture Overview

O Linux entra como terceiro sistema do mesmo código. O Dart passa a perguntar "é PC?" (Windows ou Linux) onde hoje pergunta "é Windows?" para layout, e "qual sistema?" onde o texto ou o mecanismo muda. A voz do Linux é um `Speaker` novo em Dart que chama o `open_jtalk` e um tocador como processos. A fala do Linux é um `Hearer` que sempre responde "indisponível". A pasta `linux/` vem do `flutter create --platforms=linux` e não ganha código nativo nosso.

```mermaid
graph TD
 A[Botão Ouvir] --> S{defaultTargetPlatform}
 S -->|android / windows| T[TtsSpeaker - flutter_tts]
 S -->|linux| J[JTalkSpeaker]
 J --> P[ProcessRunner]
 P --> O[open_jtalk -> WAV temporário]
 P --> Q[pw-play / paplay / aplay]
 M[Botão microfone] --> H{defaultTargetPlatform}
 H -->|windows| W[WinHearer]
 H -->|android| X[SttHearer]
 H -->|linux| U[LinuxHearer: unavailable] --> V[aviso FALA-22 com passos do Linux]
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Speaker`, `SpeechOwnership`, `SpeakResult` | `lib/domain/speech/speaker.dart` | `JTalkSpeaker` usa o mixin: ganha dono da fala (VOZ-14) e `reportFailure` (VOZ-26) |
| `Hearer`, `HearFailure(unavailable)` | `lib/domain/speech/hearer.dart` | `LinuxHearer` devolve `HearFailure(HearFailureKind.unavailable)` |
| Aviso de voz ausente | `lib/ui/listen_buttons.dart` `showNoVoiceDialog` | Ganha os passos do Linux |
| Aviso FALA-22 | `lib/ui/speaking_page.dart` `_warn` | Ganha os passos do Linux; o `studyDays.markToday` já só roda com `Heard` (LNX-22) |
| `usesSideNavigation` | `lib/ui/home_shell.dart:31` | Passa a ser verdade no Windows e no Linux |
| `kanjiSerif` | `lib/ui/app.dart:27` | Ramo do Linux com `Noto Serif CJK JP` |
| `FilePickerDeckFiles` | `lib/ui/decks_page.dart` | Já usa filtro de extensão fora do Android: nada a mudar (LNX-06) |
| `LocalNotifier` | `lib/data/notifier.dart` | Já não faz nada fora do Android (LNX-07) |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Open JTalk do sistema | `open_jtalk -x /var/lib/mecab/dic/open-jtalk/naist-jdic -m /usr/share/hts-voice/nitech-jp-atr503-m001/nitech_jp_atr503_m001.htsvoice -r <1.0|0.5> -ow <wav> <txt>` |
| Tocador | `pw-play <wav>`, senão `paplay <wav>`, senão `aplay -q <wav>` |
| Banco (drift) | Sem mudança; `drift_flutter` escolhe a pasta de suporte do app no Linux |

---

## Components

### PlatformKind (regra pura)

- **Purpose**: Uma pergunta só para "é PC?" e "qual texto de passos?", testável com o `TargetPlatform` passado.
- **Location**: `lib/ui/platform_kind.dart`
- **Interfaces**:
 - `bool isDesktop(TargetPlatform p)` - Windows ou Linux.
 - `String voiceSteps(AppLocalizations l, TargetPlatform p)` / `recognizerSteps(.)` / `micSteps(.)` - o texto de cada sistema.
- **Reuses**: substitui os `== TargetPlatform.windows` de `home_shell`, `listen_buttons`, `speaking_page` e `app.dart`.

### JTalkSpeaker

- **Purpose**: Fala japonês no Linux com o Open JTalk (LNX-10.17, 40, 41).
- **Location**: `lib/data/jtalk_speaker.dart`
- **Interfaces**:
 - `speakText(text, slow)` - confere os 3 arquivos (programa no PATH ou `/usr/bin`, dicionário, voz); falta algum → `noJapaneseVoice` (procura de novo a cada pedido, LNX-16). Para a fala anterior (mata o tocador), grava o texto num `.txt` e roda o `open_jtalk` para um `.wav` na pasta temporária do app; código ≠ 0 ou erro de arquivo → `failed`. Acha o tocador (primeiro que existir) → sem tocador → `failed`. Inicia o tocador e devolve `spoken` sem esperar o fim; saída ≠ 0 do tocador que não foi morto por nós → `reportFailure`.
 - `stopSpeaking` - mata o processo do tocador em curso, se houver.
- **Dependencies**: `ProcessRunner` (abaixo), `path_provider` só se já estiver no projeto; senão `Directory.systemTemp`.
- **Reuses**: `SpeechOwnership`.

### ProcessRunner

- **Purpose**: Costura fina sobre `Process.run`/`Process.start`/`File.exists` para os testes passarem um falso.
- **Location**: `lib/data/process_runner.dart`
- **Interfaces**:
 - `Future<int> run(String exe, List<String> args)`
 - `Future<RunningProcess> start(String exe, List<String> args)` com `exitCode` e `kill`
 - `Future<bool> exists(String path)` / `Future<String?> which(String exe)`

### LinuxHearer

- **Purpose**: Responder "indisponível" no Linux (LNX-20.22).
- **Location**: `lib/data/linux_hearer.dart`
- **Interfaces**: `hear` → `HearFailure(HearFailureKind.unavailable)`; `stop` não faz nada; `onlineOnly` = `false`.

### Textos (AD-005)

- `speechStepsLinux`: "Instale a voz no terminal: sudo apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001" (en: "Install the voice in a terminal: …").
- `speakRecognizerStepsLinux`: "O reconhecimento de fala ainda não funciona no Linux." (en: "Speech recognition does not work on Linux yet.").
- `speakMicStepsLinux`: igual ao anterior (o Linux nunca pede microfone, mas a chave existe para o `switch` ficar completo).

### Pasta `linux/`

- Gerada por `flutter create --platforms=linux --org <a mesma do Android> .`
- `linux/CMakeLists.txt`: `BINARY_NAME diving_down`, `APPLICATION_ID` igual ao `applicationId` do Android.
- `linux/runner/my_application.cc`: título "Diving Down", janela inicial 1280x800 (o tamanho das capturas do Windows na 014).
- Ícone: `linux/diving-down.png` a partir do `ic_launcher.png` xxxhdpi do Android.

### Pacote da Release (LNX-30.32)

- **Location**: `tool/linux/package.sh` e `tool/linux/instalar.sh`.
- `package.sh`: `flutter build linux --release`, copia `bundle/`, o ícone e o `instalar.sh` para `diving_down-linux-x64/` e gera `diving_down-linux-x64.tar.gz` em `build/`.
- `instalar.sh`: escreve `~/.local/share/applications/diving-down.desktop` com `Exec=` e `Icon=` absolutos para a pasta onde ele está; sem sudo.

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Voz no Dart, não no runner | `Process` em Dart | Testável com processo falso; o C++ do Windows existiu por causa do SAPI (AD-011), que aqui não há |
| `spoken` antes do fim | Devolve ao iniciar o tocador | Igual ao `TtsSpeaker` (`awaitSpeakCompletion` desligado) |
| Tocador | `pw-play` → `paplay` → `aplay` | Cobre PipeWire, PulseAudio e ALSA puro |
| Caminhos do Open JTalk | Fixos do pacote Debian/Ubuntu | É a fonte decidida (pacotes do sistema); outra distro com outros caminhos cai no aviso com o comando |
| Testes do runner nativo | Walk, não teste automático | Igual ao AD-011; a pasta `linux/` é gerada |

## Risks

| Risk | Mitigation |
| ---- | ---------- |
| `flutter build linux` precisa de `clang cmake ninja-build pkg-config libgtk-3-dev` | O usuário roda o `apt install` antes do Execute; o agente não tem sudo |
| `sqlite3` 3.x compila ou baixa a biblioteca no build (build hooks) | Primeiro build da T de plataforma confirma; se faltar, `libsqlite3-dev` vai no `apt install` |
| Atraso de síntese (~0,1-0,3 s por frase curta) | Aceito; frases do app são curtas |
