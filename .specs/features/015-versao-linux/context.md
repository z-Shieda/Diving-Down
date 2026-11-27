# 015 Versão Linux - Context

## Decisions (rodada 1, 2026-11-26)

- Pedido: portar o app para Linux.
- Voz (009, 011) no Linux: Open JTalk offline.
- Reconhecimento de fala (010) no Linux: fica de fora por ora; as atividades de falar mostram um aviso.
- Fluxo: feature 015 no tlc-spec.
- Downloads: liberado baixar o que o projeto precisar.


## Research (2026-11-27)

- Máquina: Zorin OS 18.1 (base Ubuntu 24.04 noble), GNOME em Wayland, Flutter 3.47.9 em `~/development/flutter`.
- Plugins sem Linux: só `flutter_tts` 4.2.5 (android, ios, macos, windows, web) e `speech_to_text` 7.5.0 (android, ios, web, macos, windows). `flutter_local_notifications`, `flutter_timezone`, `file_picker`, `url_launcher`, `shared_preferences` e `sqlite3` têm Linux.
- `flutter analyze` limpo e `flutter test`: 879 testes verdes no Linux, sem mudar código.
- Falta para compilar (`flutter build linux`): `clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev`. O agente não tem sudo; o usuário roda o `apt install`.
- Open JTalk 1.11 do apt (`open-jtalk`, `open-jtalk-mecab-naist-jdic` 19,9 MB, `hts-voice-nitech-jp-atr503-m001` 0,8 MB, `libhtsengine1`) extraído numa pasta local gerou WAV 48 kHz mono de "こんにちは、今日はいい天気ですね。"; `-r 0.5` dobra a duração (metade da velocidade). Tocar: `pw-play` e `aplay` existem na máquina. Áudio não foi ouvido (o usuário dormia).
- Fonte serifada japonesa instalada: Noto Serif CJK JP.
- Pontos do código que testam `TargetPlatform.windows`: `usesSideNavigation` (home_shell, lobby_*), `kanjiSerif` (app.dart), escolha do Hearer (app.dart), passos dos avisos de voz e de microfone (listen_buttons, speaking_page), `SpeechRates.forPlatform` (tts_speaker).

## Decisions (rodada 2, 2026-11-27)

- As 4 recomendações da spec: barra lateral no Linux; Open JTalk dos pacotes do sistema, com o comando no aviso; entrega `.tar.gz` com `instalar.sh`; aviso "O reconhecimento de fala ainda não funciona no Linux."
