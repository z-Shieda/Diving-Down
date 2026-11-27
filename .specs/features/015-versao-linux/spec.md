# 015 Versão Linux Specification

**Approved**: 2026-11-27 -

## Problem Statement

O Diving Down roda no Android e no Windows. O usuário usa Linux (Zorin OS) e quer o app nele, com os mesmos dados e telas do PC. Dois plugins não existem no Linux: a voz (`flutter_tts`) e o reconhecimento de fala (`speech_to_text`).

## Goals

- [ ] `flutter build linux` gera um app que abre no Zorin OS 18.1 com todas as abas do Windows.
- [ ] "Ouvir" e "Ouvir devagar" falam japonês offline pelo Open JTalk.
- [ ] A Release do GitHub traz o app do Linux junto do EXE e do APK.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Reconhecimento de fala no Linux | |
| Lembrete diário no Linux | O lembrete é só do Android (LEMB-02) |
| Pressão da caneta | Fora também no Windows (007, Deferred Ideas) |
| Linux ARM (aarch64) e 32 bits | A máquina do usuário é x86_64 |
| Loja (Flathub, Snap Store) | Uso pessoal; a entrega é pela Release do GitHub |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Navegação no Linux | Barra lateral, como no Windows (AD-012 passa a valer para PC: Windows e Linux) | Janela larga, mesmo motivo do AD-012 | y - |
| Onde fica o Open JTalk | Pacotes do sistema (`apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001`); sem eles, o aviso de "sem voz" mostra esse comando | Igual ao Windows e ao Android, onde a voz japonesa é do sistema (AD-009); o app não cresce 21 MB | y - |
| Formato da entrega | `diving_down-linux-x64.tar.gz` com a pasta do build e um `instalar.sh` que cria o atalho no menu de apps (`~/.local/share/applications`) | Sem sudo para instalar; funciona em qualquer distro com GTK 3 | y - |
| Velocidade da voz | Normal `-r 1.0`; devagar `-r 0.5` (duração dobrada) | Mesma relação normal/metade do 009 (VOZ-04) | y |
| Tocar o áudio | `pw-play`, depois `paplay`, depois `aplay` (o primeiro que existir); o WAV vai para uma pasta temporária do app | São os tocadores do PipeWire/PulseAudio/ALSA; o Zorin tem `pw-play` e `aplay` | y |
| Onde a voz roda | No Dart, chamando o `open_jtalk` e o tocador como processos (`Process`), atrás do `Speaker` | Testável com processo falso; sem código C++ no runner (o runner do Windows precisou por causa do SAPI) | y |
| Fala no Linux | O `Hearer` do Linux responde "indisponível"; ao tocar no microfone aparece o aviso que o 010 já mostra (título "O reconhecimento de fala em japonês não está disponível neste aparelho.", FALA-22) com o texto "O reconhecimento de fala ainda não funciona no Linux." e a rodada segue aberta | Reaproveita o aviso FALA-22 que já existe; atende "as atividades de falar mostram um aviso" | y - |
| Fonte do kanji grande | `Noto Serif CJK JP`, com `serif` de reserva | É a serifada japonesa instalada no Zorin (fonts-noto-cjk) | y |
| Pasta dos dados | A padrão do `drift_flutter` no Linux (pasta de suporte do app em `~/.local/share`) | Mesmo código do AD-007; nada a migrar | y |
| Importar arquivo | Seletor com filtro `.json` e `.apkg`, como no Windows | O `file_picker` do Linux usa o zenity, que filtra por extensão | y |

**Open questions:** none - as 4 perguntas foram respondidas em 2026-11-27.

---

## User Stories

### P1: O app no Linux ⭐ MVP

**User Story**: Como estudante que usa Linux, quero abrir o Diving Down no meu PC, para estudar como faço no Windows.

**Why P1**: É o pedido da feature.

**Acceptance Criteria**:

1. WHEN `flutter build linux --release` roda no Zorin OS 18.1 x86_64 THEN o build SHALL terminar sem erro e gerar `build/linux/x64/release/bundle/diving_down`. <!-- LNX-01 -->
2. WHEN o usuário abre `diving_down` no Linux THEN o app SHALL mostrar a aba Início com o título de janela "Diving Down". <!-- LNX-02 -->
3. WHEN o usuário fecha e abre o app de novo no Linux THEN o app SHALL mostrar os decks e as revisões gravados antes. <!-- LNX-03 -->
4. WHILE o app roda no Linux, the app SHALL mostrar a navegação principal na barra lateral à esquerda, como no Windows. <!-- LNX-04 -->
5. WHILE o app roda no Linux, the app SHALL mostrar o kanji grande na fonte `Noto Serif CJK JP`, com `serif` de reserva. <!-- LNX-05 -->
6. WHEN o usuário toca "Importar" no Linux THEN o app SHALL abrir o seletor do sistema filtrando arquivos `.json` e `.apkg`. <!-- LNX-06 -->
7. WHILE o app roda no Linux, the app SHALL esconder o "Lembrete diário" das Configurações, como no Windows. <!-- LNX-07 -->
8. WHEN o usuário escreve com o mouse ou a caneta na aba Escrever no Linux THEN o app SHALL desenhar os traços e reconhecer o kanji como no Windows, e `Ctrl+Z` SHALL desfazer o último traço. <!-- LNX-08 -->

**Independent Test**: Compilar, abrir, criar um deck, fechar, abrir de novo e ver o deck; trocar de aba pela barra lateral.

---

### P1: Ouvir em japonês no Linux ⭐ MVP

**User Story**: Como estudante, quero ouvir a pronúncia no Linux, para usar "Ouvir" e o exercício de ouvir.

**Why P1**: A voz é usada em quatro features (009, 011, 013, 014).

**Acceptance Criteria**:

1. WHEN o usuário toca "Ouvir" no Linux com o Open JTalk instalado THEN o app SHALL falar o texto em japonês pelo Open JTalk com `-r 1.0`. <!-- LNX-10 -->
2. WHEN o usuário toca "Ouvir devagar" no Linux THEN o app SHALL falar o texto pelo Open JTalk com `-r 0.5`. <!-- LNX-11 -->
3. WHEN o usuário pede uma fala enquanto outra toca THEN o app SHALL parar a anterior antes de começar a nova. <!-- LNX-12 -->
4. WHEN o usuário sai da tela que fala THEN o app SHALL parar a fala em curso. <!-- LNX-13 -->
5. IF o `open_jtalk`, o dicionário `naist-jdic` ou a voz `nitech_jp_atr503_m001` não estão instalados THEN o app SHALL mostrar o aviso "sem voz japonesa" com o passo `sudo apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001`. <!-- LNX-14 -->
6. IF nenhum tocador (`pw-play`, `paplay`, `aplay`) existe ou o Open JTalk sai com código diferente de 0 THEN o app SHALL mostrar o aviso de falha da voz que o 009 já mostra (VOZ-26). <!-- LNX-15 -->
7. WHEN o usuário instala o Open JTalk com o app aberto THEN o próximo "Ouvir" SHALL falar, sem reabrir o app. <!-- LNX-16 -->
8. The voz no Linux SHALL funcionar sem internet. <!-- LNX-17 -->
9. WHEN o usuário faz uma rodada do exercício de ouvir (011) no Linux THEN o app SHALL falar cada palavra pelo Open JTalk. <!-- LNX-18 -->

**Independent Test**: Com o Open JTalk instalado, tocar "Ouvir" num cartão e ouvir; desinstalar e ver o aviso com o comando.

---

### P1: Fala no Linux avisa ⭐ MVP

**User Story**: Como estudante, quero saber por que a atividade de falar não funciona no Linux, para não achar que é defeito.

**Why P1**: Decisão do usuário ("as atividades de falar mostram um aviso").

**Acceptance Criteria**:

1. WHEN o usuário toca no microfone de uma rodada de fala no Linux THEN o app SHALL mostrar o aviso que o 010 já mostra (título "O reconhecimento de fala em japonês não está disponível neste aparelho.", FALA-22) com o texto "O reconhecimento de fala ainda não funciona no Linux." <!-- LNX-20 -->
2. WHEN o usuário fecha esse aviso THEN o app SHALL manter a rodada aberta na mesma palavra. <!-- LNX-21 -->
3. The app SHALL não marcar o dia como estudado por um toque no microfone que deu esse aviso. <!-- LNX-22 -->

**Independent Test**: Abrir uma rodada de fala pelo deck, tocar no microfone e ver o aviso.

---

### P2: App do Linux na Release

**User Story**: Como usuário, quero baixar o app do Linux na Release, como baixo o EXE e o APK.

**Why P2**: Sem isso só roda compilando.

**Acceptance Criteria**:

1. WHEN uma Release é publicada THEN ela SHALL trazer `diving_down-linux-x64.tar.gz` com a pasta `bundle` do build release. <!-- LNX-30 -->
2. WHEN o usuário roda `./instalar.sh` da pasta extraída THEN o script SHALL criar `~/.local/share/applications/diving-down.desktop` apontando para o `diving_down` da pasta, com o ícone do app. <!-- LNX-31 -->
3. WHEN o usuário abre "Diving Down" pelo menu de apps THEN o app SHALL abrir. <!-- LNX-32 -->

**Independent Test**: Baixar o `.tar.gz`, extrair, rodar `./instalar.sh` e abrir pelo menu.

---

## Edge Cases

- IF o texto a falar tem só espaços THEN o app SHALL falar a frente, como no 009 (F1 da 009). <!-- LNX-40 -->
- IF a pasta temporária não aceita gravar o WAV THEN o app SHALL mostrar o aviso de falha da voz (VOZ-26). <!-- LNX-41 -->
- WHEN o app roda em Wayland ou em X11 THEN o app SHALL abrir igual nos dois. <!-- LNX-42 -->
- IF o texto a falar tem quebras de linha THEN o app SHALL juntar as linhas não vazias com `、` antes de passar ao Open JTalk (achado F3 do Verifier: o `open_jtalk` lê só a primeira linha e sai com 1 se ela é vazia). <!-- LNX-43 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| LNX-01 | P1: O app no Linux | Tasks | Implementing |
| LNX-02 | P1: O app no Linux | Tasks | Implementing |
| LNX-03 | P1: O app no Linux | Tasks | Implementing |
| LNX-04 | P1: O app no Linux | Tasks | Implementing |
| LNX-05 | P1: O app no Linux | Tasks | Implementing |
| LNX-06 | P1: O app no Linux | Tasks | Implementing |
| LNX-07 | P1: O app no Linux | Tasks | Implementing |
| LNX-08 | P1: O app no Linux | Tasks | Implementing |
| LNX-10 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-11 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-12 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-13 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-14 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-15 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-16 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-17 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-18 | P1: Ouvir em japonês no Linux | Tasks | Implementing |
| LNX-20 | P1: Fala no Linux avisa | Tasks | Implementing |
| LNX-21 | P1: Fala no Linux avisa | Tasks | Implementing |
| LNX-22 | P1: Fala no Linux avisa | Tasks | Implementing |
| LNX-30 | P2: App do Linux na Release | Tasks | Implementing |
| LNX-31 | P2: App do Linux na Release | Tasks | Implementing |
| LNX-32 | P2: App do Linux na Release | Tasks | Implementing |
| LNX-40 | Edge Cases | Tasks | Implementing |
| LNX-41 | Edge Cases | Tasks | Implementing |
| LNX-42 | Edge Cases | Tasks | Implementing |
| LNX-43 | Edge Cases | Tasks | Implementing |

**Coverage:** 27 total, 27 mapped to tasks, 0 unmapped

---

## Implicit-requirement dimensions

| Dimension | Requirement |
| --------- | ----------- |
| Input validation & bounds | LNX-40 (texto vazio) |
| Failure / partial-failure states | LNX-14, LNX-15, LNX-41 |
| Idempotency / retry / duplicate handling | LNX-12 (fala nova para a anterior) |
| Auth boundaries & rate limits | N/A because o app não tem login nem servidor |
| Concurrency / ordering | LNX-12, LNX-13 |
| Data lifecycle / expiry | LNX-03; o WAV temporário é sobrescrito a cada fala |
| Observability | N/A because o app é pessoal e offline, sem logs remotos (igual às outras features) |
| External-dependency failure | LNX-14, LNX-15, LNX-16 (Open JTalk e tocador são programas do sistema) |
| State-transition integrity | LNX-21, LNX-22 |

## Sources

- Pedido do usuário nesta conversa (2026-11-26) e decisões em `context.md`.
- AD-009 (voz do sistema), AD-011 (código próprio quando o plugin não serve), AD-012 (barra lateral no PC).

## Success Criteria

- [ ] O usuário abre o app no Zorin OS, estuda e ouve a pronúncia sem internet.
- [ ] Os 879 testes de hoje seguem verdes e os novos do Linux passam.
