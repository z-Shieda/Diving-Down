# 015 Versão Linux Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/015-versao-linux/design.md`
**Status**: Approved
**Approved**: 2026-11-27 -
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze`

O `flutter build linux` não entra no Build: antes da T11 a pasta `linux/` não existe e o build é vermelho por definição. Ele é provado pelo C1 (prova própria) e é o gate da T11 em diante.
**Run unit**: `flutter test -r github`

Ambiente desta feature: Linux (Zorin OS 18.1), `export PATH=~/development/flutter/bin:$PATH` antes dos comandos. `flutter build windows` e `flutter build apk` não rodam nesta máquina; o Build do Windows e do Android fica para a próxima vez no Windows (os testes cobrem os ramos de cada sistema com `TargetPlatform` passado).

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus o padrão das features 009-013 (`test/data`, `test/ui`, `test/l10n`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras puras (`lib/ui/platform_kind.dart`) | unit | Os 3 sistemas (android, windows, linux) em cada função | `test/ui/platform_kind_test.dart` | `flutter test -r github` |
| Dados (`lib/data/jtalk_speaker.dart`, `process_runner.dart`, `linux_hearer.dart`) | unit | Com `ProcessRunner` falso: argumentos exatos do `open_jtalk` (normal e devagar), ordem dos tocadores, cada arquivo faltando, código ≠ 0, tocador ausente, fala nova mata a anterior, stop, instalar com o app aberto, texto só de espaços, pasta sem gravar | `test/data/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Linux passado como `platform`: barra lateral, avisos com os textos exatos, rodada aberta depois do aviso, dia não marcado | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |
| Scripts (`tool/linux/`) | integration | `instalar.sh` com `HOME` temporário: conteúdo do `.desktop` | `test/tool/*_test.dart` | `flutter test -r github` |
| `tool/linux/package.sh` | none | prova própria C21 (gera e confere o `.tar.gz`) | - | `bash tool/linux/package.sh` |
| Pasta `linux/` (gerada) | none | build gate + walk | - | `flutter build linux --debug` |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com script | `flutter test -r github` |
| Build | Fim de fase e tarefas da pasta `linux/` | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build linux --debug` |

---

## Execution Plan

### Phase 1: Sistema e textos

```
T01 → T02 → T03 → T04 → T05 → T06
```

### Phase 2: Voz e fala

```
T07 → T08 → T09 → T10
```

### Phase 3: Plataforma e entrega

```
T11 → T12 → T13
```

---

## Task Breakdown

### T01: Textos do Linux

**What**: Chaves `speechStepsLinux`, `speakRecognizerStepsLinux` e `speakMicStepsLinux` em pt e en, com os textos do design.
**Where**: `lib/l10n/` (as duas línguas, AD-005)
**Depends on**: None
**Reuses**: chaves `speechStepsWindows`/`speakRecognizerStepsWindows`
**Requirement**: LNX-14, LNX-20

**Done when**:

- [x] Teste de l10n confere os 3 valores em pt e en
- [x] Gate quick passa; contagem de testes ≥ 879 + novos

**Tests**: unit
**Gate**: quick

---

### T02: PlatformKind

**What**: `isDesktop(TargetPlatform)` e os passos de voz, de reconhecedor e de microfone por sistema.
**Where**: `lib/ui/platform_kind.dart`
**Depends on**: T01
**Reuses**: -
**Requirement**: LNX-04, LNX-14, LNX-20

**Done when**:

- [x] Testes para android, windows e linux em cada função
- [x] Gate quick passa

**Tests**: unit
**Gate**: quick

---

### T03: Barra lateral no PC

**What**: `usesSideNavigation` passa a usar `isDesktop(defaultTargetPlatform)`.
**Where**: `lib/ui/home_shell.dart`
**Depends on**: T02
**Reuses**: AD-012
**Requirement**: LNX-04, LNX-07

**Done when**:

- [x] Teste widget com `debugDefaultTargetPlatformOverride = linux` mostra o `NavigationRail` e não a `NavigationBar`
- [x] Testes do Windows e do Android seguem verdes
- [x] Teste widget das Configurações com override linux sem "Lembrete diário" (C7, LNX-07). O código já escondia o lembrete fora do Android; faltava só o teste, posto aqui por ser a tarefa mais próxima

**Tests**: widget
**Gate**: quick

---

### T04: Fonte do kanji no Linux

**What**: `kanjiSerif` devolve `Noto Serif CJK JP` com reserva `serif` no Linux.
**Where**: `lib/ui/app.dart` (só `kanjiSerif`)
**Depends on**: T03
**Reuses**: -
**Requirement**: LNX-05

**Done when**:

- [x] Teste unit com o override de plataforma linux confere `fontFamily` e `fontFamilyFallback`

**Tests**: unit
**Gate**: quick

---

### T05: Aviso de voz com passos do Linux

**What**: `showNoVoiceDialog` usa `voiceSteps` do PlatformKind.
**Where**: `lib/ui/listen_buttons.dart`
**Depends on**: T04
**Reuses**: VOZ-11
**Requirement**: LNX-14

**Done when**:

- [x] Teste widget com `platform: linux` mostra o título de "sem voz" e o comando do `apt install` exato

**Tests**: widget
**Gate**: quick

---

### T06: Aviso de fala com passos do Linux

**What**: `SpeakingPage` usa `recognizerSteps`/`micSteps` do PlatformKind.
**Where**: `lib/ui/speaking_page.dart`
**Depends on**: T05
**Reuses**: FALA-22
**Requirement**: LNX-20, LNX-21, LNX-22

**Done when**:

- [x] Teste widget com `platform: linux` e Hearer "indisponível": aviso com título e texto exatos; ao fechar, a mesma palavra; `study_days` sem o dia

**Tests**: widget
**Gate**: quick

---

### T07: ProcessRunner

**What**: Costura sobre `Process.run`, `Process.start`, `File.exists` e procura no PATH, com um falso para testes.
**Where**: `lib/data/process_runner.dart`
**Depends on**: None
**Reuses**: padrão de `lib/data/http.dart` (costura com falso)
**Requirement**: LNX-10, LNX-15

**Done when**:

- [x] Teste do `which` com PATH temporário (achado e não achado)

**Tests**: unit
**Gate**: quick

---

### T08: JTalkSpeaker

**What**: `Speaker` do Linux pelo Open JTalk, como no design.
**Where**: `lib/data/jtalk_speaker.dart`
**Depends on**: T07
**Reuses**: `SpeechOwnership`
**Requirement**: LNX-10.17, LNX-40, LNX-41

**Done when**:

- [x] Testes com runner falso, um por critério LNX-10.17, LNX-40, LNX-41
- [x] Gate quick passa
- [x] SPEC_DEVIATION (LNX-40): a troca de leitura em branco pela frente já fica acima do speaker, em `SpeechText.forCard`; o `JTalkSpeaker` só garante que o `open_jtalk` nunca recebe texto em branco (não chama nada e devolve `spoken`, como o flutter_tts). O teste do C24 prova as duas partes

**Tests**: unit
**Gate**: quick

---

### T09: LinuxHearer

**What**: `Hearer` que devolve `HearFailure(unavailable)`.
**Where**: `lib/data/linux_hearer.dart`
**Depends on**: T08
**Reuses**: `Hearer`
**Requirement**: LNX-20

**Done when**:

- [x] Teste unit: `hear` devolve `unavailable`, `onlineOnly` falso

**Tests**: unit
**Gate**: quick

---

### T10: Ligar voz e fala do Linux no app

**What**: `DivingDownApp` escolhe `JTalkSpeaker` e `LinuxHearer` no Linux.
**Where**: `lib/ui/app.dart` (só o construtor)
**Depends on**: T09
**Reuses**: escolha atual do `WinHearer`
**Requirement**: LNX-18, LNX-20

**Done when**:

- [x] Teste unit com override linux confere os tipos de `speaker` e `hearer`; android e windows sem mudança

**Tests**: unit
**Gate**: build

---

### T11: Pasta linux/

**What**: `flutter create --platforms=linux --org dev.shieda .`, `APPLICATION_ID dev.shieda.diving_down`, título "Diving Down", janela 1280x800, ícone.
**Where**: `linux/`
**Depends on**: None (fases anteriores concluídas)
**Reuses**: ícone `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`
**Requirement**: LNX-01, LNX-02

**Done when**:

- [x] `flutter build linux --release` termina e gera `build/linux/x64/release/bundle/diving_down`
- [x] Gate build passa

**Tests**: none
**Gate**: build

---

### T12: instalar.sh

**What**: Script que cria `~/.local/share/applications/diving-down.desktop` com `Exec` e `Icon` absolutos para a pasta dele.
**Where**: `tool/linux/instalar.sh`
**Depends on**: T11
**Reuses**: -
**Requirement**: LNX-31

**Done when**:

- [x] Teste roda o script com `HOME` temporário e confere `Name=Diving Down`, `Exec=` e `Icon=` com o caminho da pasta (o teste usa `skip:` só fora de Linux/macOS: no Windows não há bash garantido)

**Tests**: integration
**Gate**: full

---

### T13: package.sh

**What**: Script que faz o build release e gera `build/diving_down-linux-x64.tar.gz` com `bundle/`, ícone e `instalar.sh`.
**Where**: `tool/linux/package.sh`
**Depends on**: T12
**Reuses**: -
**Requirement**: LNX-30

**Done when**:

- [x] `bash tool/linux/package.sh` gera o `.tar.gz` com `diving_down-linux-x64/bundle/diving_down` e `diving_down-linux-x64/instalar.sh`

**Tests**: none
**Gate**: build

---

## Checks

**C1** - `flutter build linux --release` gera `build/linux/x64/release/bundle/diving_down` (LNX-01, AC 1)
Proof: `flutter build linux --release && test -x build/linux/x64/release/bundle/diving_down`

**C2** - O app abre no Linux na aba Início com o título "Diving Down" (LNX-02, AC 2)
Proof: walk - abrir `bundle/diving_down`, ver a aba Início e o título da janela

**C3** - Decks e revisões ficam depois de fechar e abrir (LNX-03, AC 3)
Proof: walk - criar um deck, revisar um cartão, fechar, abrir, ver o deck e a revisão

**C4** - No Linux a navegação fica na barra lateral (LNX-04, AC 4)
Proof: run unit | ✅ LNX-04 Linux usa a barra lateral

**C5** - No Linux o kanji grande usa `Noto Serif CJK JP` com reserva `serif` (LNX-05, AC 5)
Proof: run unit | ✅ LNX-05 kanji serifado no Linux

**C6** - "Importar" no Linux filtra `.json` e `.apkg` (LNX-06, AC 6)
Proof: walk - tocar Importar e ver o filtro de `.json` e `.apkg` no seletor

**C7** - No Linux as Configurações não mostram o "Lembrete diário" (LNX-07, AC 7)
Proof: run unit | ✅ LNX-07 Linux sem lembrete diário

**C8** - Escrever com o mouse desenha e reconhece; `Ctrl+Z` desfaz o último traço (LNX-08, AC 8)
Proof: walk - desenhar 日 com o mouse, ver o candidato, `Ctrl+Z` e ver o último traço sumir

**C9** - "Ouvir" chama o `open_jtalk` com `-r 1.0` e toca o WAV (LNX-10, AC 1)
Proof: run unit | ✅ LNX-10 Ouvir chama o Open JTalk na velocidade normal

**C10** - "Ouvir devagar" chama o `open_jtalk` com `-r 0.5` (LNX-11, AC 2)
Proof: run unit | ✅ LNX-11 Ouvir devagar usa -r 0.5

**C11** - Fala nova mata o tocador da anterior antes de começar (LNX-12, AC 3)
Proof: run unit | ✅ LNX-12 fala nova para a anterior

**C12** - Sair da tela para a fala em curso (LNX-13, AC 4)
Proof: run unit | ✅ LNX-13 stop mata o tocador em curso

**C13** - Sem `open_jtalk`, dicionário ou voz, o resultado é "sem voz" e o aviso mostra o `apt install` (LNX-14, AC 5)
Proof: run unit | ✅ LNX-14 falta do Open JTalk vira sem voz japonesa

**C14** - Sem tocador ou com `open_jtalk` saindo ≠ 0, o resultado é falha (LNX-15, AC 6)
Proof: run unit | ✅ LNX-15 sem tocador ou erro do Open JTalk vira falha

**C15** - Instalar o Open JTalk com o app aberto faz o próximo "Ouvir" falar (LNX-16, AC 7)
Proof: run unit | ✅ LNX-16 Open JTalk instalado depois fala no pedido seguinte

**C16** - A voz do Linux não chama nada de rede (LNX-17, AC 8)
Proof: run unit | ✅ LNX-17 voz do Linux só chama open_jtalk e o tocador

**C17** - No Linux o app usa o `JTalkSpeaker`, que fala as palavras do exercício de ouvir (LNX-18, AC 9)
Proof: run unit | ✅ LNX-18 Linux usa o JTalkSpeaker

**C18** - Microfone no Linux mostra o aviso com o texto "O reconhecimento de fala ainda não funciona no Linux." (LNX-20, AC 1)
Proof: run unit | ✅ LNX-20 Linux avisa que a fala não funciona

**C19** - Fechar o aviso mantém a rodada na mesma palavra (LNX-21, AC 2)
Proof: run unit | ✅ LNX-21 rodada segue na mesma palavra depois do aviso

**C20** - O toque com o aviso não marca o dia estudado (LNX-22, AC 3)
Proof: run unit | ✅ LNX-22 aviso do Linux não marca o dia

**C21** - `package.sh` gera `diving_down-linux-x64.tar.gz` com o `bundle` (LNX-30, AC 1)
Proof: `bash tool/linux/package.sh && tar tzf build/diving_down-linux-x64.tar.gz | grep -q 'diving_down-linux-x64/bundle/diving_down$'`

**C22** - `instalar.sh` cria o `.desktop` com `Exec` e `Icon` da pasta (LNX-31, AC 2)
Proof: run unit | ✅ LNX-31 instalar.sh cria o atalho no menu

**C23** - "Diving Down" no menu de apps abre o app (LNX-32, AC 3)
Proof: walk - rodar `./instalar.sh`, procurar "Diving Down" no menu do Zorin e abrir

**C24** - Texto só de espaços fala a frente (LNX-40)
Proof: run unit | ✅ LNX-40 texto em branco não chama o Open JTalk vazio

**C25** - Pasta temporária sem gravar vira falha (LNX-41)
Proof: run unit | ✅ LNX-41 erro ao gravar o texto vira falha

**C26** - O app abre igual em Wayland e em X11 (LNX-42)
Proof: walk - abrir normal (Wayland) e com `GDK_BACKEND=x11`, ver a aba Início nos dois

**C27** - Os 3 textos novos em pt e en (LNX-14, LNX-20)
Proof: run unit | ✅ LNX-14 LNX-20 textos do Linux em pt e en

**C28** - Quebras de linha viram `、` e o `open_jtalk` nunca recebe linha vazia no início (LNX-43)
Proof: run unit | ✅ LNX-43 quebra de linha vira 、 antes do Open JTalk

**C29** - A Release do GitHub traz o `diving_down-linux-x64.tar.gz` junto do EXE e do APK (LNX-30, AC 1; achado F7)
Proof: walk - na publicação autorizada pelo usuário, `gh release view <tag>` lista `diving_down-linux-x64.tar.gz`

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1: T01 → T02 → T03 → T04 → T05 → T06
Phase 2: T07 → T08 → T09 → T10
Phase 3: T11 → T12 → T13
```
