# 013 Digitar a leitura Tasks

## Execution Protocol (MANDATORY -- do not skip)

Implement these tasks with the `tlc-spec-driven` skill: **activate it by name and follow its Execute flow and Critical Rules.** Do not search for skill files by filesystem path. The skill is the source of truth for the full flow (per-task cycle, sub-agent delegation, the walk, check_proofs, the Verifier and the screens sub-agent).

**If the skill cannot be activated, STOP and tell the user - do not proceed without it.**

---

**Design**: `.specs/features/013-digitar-a-leitura/design.md`
**Status**: Done
**Approved**: 2026-11-24 - user: "aprovado"
**Build**: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`
**Run unit**: `flutter test -r github`

---

## Test Coverage Matrix

> Generated from the repo's existing tests and the spec. Guidelines found: none - strong defaults applied, plus o padrão das features 011/012 (`test/domain`, `test/ui`, `test/l10n`).

| Code Layer | Required Test Type | Coverage Expectation | Location Pattern | Run Command |
| ---------- | ------------------ | -------------------- | ---------------- | ----------- |
| Regras puras (`lib/domain/typing/`) | unit | Todos os ramos; 1:1 com os critérios; tabela de sílabas (Hepburn e Kunrei, っ, ん, ー, pequenos, maiúsculas, incompletos); formatos de leitura (`、`, `。`, `・`, `.`, `-`, romaji misturado); `Random` com semente | `test/domain/typing/*_test.dart` | `flutter test -r github` |
| Cartões (`lib/domain/card_service.dart`) | integration | Banco drift em memória: revisado/não revisado, com/sem kanji, leitura kana/romaji/vazia, kanji do catálogo, deck não `ja` | `test/domain/*_test.dart` | `flutter test -r github` |
| Telas (`lib/ui/`) | widget | Cada gesto: digitar, Enter, Conferir, Não sei, Continuar, sair; textos exatos; banco em memória e relógio fixo; `Random` com semente | `test/ui/*_test.dart` | `flutter test -r github` |
| Traduções (`lib/l10n/`) | unit | Chaves novas em pt e en, valor a valor | `test/l10n/*_test.dart` | `flutter test -r github` |

Todo teste tem no nome o ID do requisito que prova, e o nome é exatamente o da linha de prova em `## Checks`.

## Gate Check Commands

> Generated from the repo - confirm before Execute.

| Gate Level | When to Use | Command |
| ---------- | ----------- | ------- |
| Quick | Tarefas só com testes unit/widget | `flutter test -r github` |
| Full | Tarefa com banco | `flutter test -r github` |
| Build | Fim de fase | `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter test -r github; flutter build windows --debug; flutter build apk --debug` |

---

## Execution Plan

### Phase 1: Regras

```
T01 → T02 → T03 → T04
```

### Phase 2: Tela da rodada

```
T05 → T06 → T07 → T08
```

### Phase 3: Entradas

```
T09 → T10 → T11 → T12 → T13
```

---

## Task Breakdown

### T01: Romaji para kana

**What**: `RomajiKana.convert(text)` e `RomajiKana.finish(text)` conforme o design.
**Where**: `lib/domain/typing/romaji_kana.dart`
**Depends on**: None
**Reuses**: tabelas de `lib/domain/lessons/romaji.dart`
**Requirement**: DIG-05, DIG-06, DIG-08

**Done when**:

- [x] Testes: ka→か, kya→きゃ, shi/si→し, chi/ti→ち, tsu/tu→つ, fu/hu→ふ, ji/zi→じ, sha/sya→しゃ, kka→っか, nn→ん, n'a→んあ, kon'nichiha→こんにちは, nka→んか, nya→にゃ, `-`→ー, xa/la→ぁ, xtsu→っ, maiúsculas, "ky" fica "ky", kana passa igual; `finish("kan")` = かん
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T02: Leituras aceitas

**What**: `ReadingAnswers.forCard`, `matches` e `hasKanji` conforme o design.
**Where**: `lib/domain/typing/reading_answers.dart`
**Depends on**: T01
**Reuses**: `Romaji.toHiragana`, `KanjiEntry`
**Requirement**: DIG-02, DIG-07, DIG-26, DIG-27, DIG-28

**Done when**:

- [x] Testes: `にち、じつ` → 2; `た.べる` → たべる; `-ほん` → ほん; romaji ignorado; leitura vazia → []; kanji do catálogo on (katakana → hiragana) + kun; `matches`: "kyou" = きょう, "kyo" ≠ きょう, katakana = hiragana, espaços ignorados, "n" final = ん
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T03: Cartões para digitar

**What**: `CardService.typeableCards(deckId, {kanji})`.
**Where**: `lib/domain/card_service.dart`
**Depends on**: T02
**Reuses**: `speakableCards`
**Requirement**: DIG-02

**Done when**:

- [x] Testes com banco em memória: entra revisado com kanji e leitura kana; fica fora não revisado, só kana, leitura só romaji, leitura vazia, deck não `ja`; kanji do catálogo sem leitura no cartão entra pelas leituras do KANJIDIC
- [x] Gate check passes: `flutter test -r github`

**Tests**: integration
**Gate**: full

---

### T04: Rodada de digitar

**What**: `TypingRound` e `TypingAnswer` conforme o design.
**Where**: `lib/domain/typing/typing_round.dart`
**Depends on**: T03
**Reuses**: `ListeningRound`
**Requirement**: DIG-01, DIG-03, DIG-07, DIG-11, DIG-13, DIG-14, DIG-16, DIG-17, DIG-25

**Done when**:

- [x] Testes com `Random` de semente: até 10 sem repetir; na data primeiro; menos de 10 → total = elegíveis; `check` certo/errado com `grade` Bom/De novo só na data e nulo fora; `giveUp` = errado; `next` e `finished`; `correctCount` e `wrongCards`
- [x] Gate check passes: build gate (fim da fase)

**Tests**: unit
**Gate**: build

---

### T05: Campo que converte romaji

**What**: `RomajiKanaFormatter` (`TextInputFormatter`) com cursor no fim e sem converter durante composição.
**Where**: `lib/ui/romaji_kana_formatter.dart`
**Depends on**: None
**Reuses**: `RomajiKana.convert`
**Requirement**: DIG-05, DIG-06

**Done when**:

- [x] Testes de widget num `TextField`: digitar "kyou" letra a letra mostra きょう; "k" sozinho fica "k"; texto com composição ativa não muda; kana colado fica igual
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T06: Textos da 013

**What**: Chaves pt e en: rodada de digitar, "Palavra N de T" (reusa se existir), campo, "Conferir", "Não sei", "Continuar", "Você digitou", "Leitura", "Significado", resultado, avisos DIG-20 e DIG-22, atalho "Digitar".
**Where**: `lib/l10n/app_pt.arb`
**Depends on**: T05
**Reuses**: chaves da 011
**Requirement**: DIG-24

**Done when**:

- [x] Teste: cada chave nova em pt e en, valor a valor, com os textos exatos da spec
- [x] Gate check passes: `flutter test -r github`

**Tests**: unit
**Gate**: quick

---

### T07: Tela da rodada: perguntar e conferir

**What**: `TypingPage` com a frente, "Palavra N de T", campo com o formatter, "Conferir" (desativado vazio, Enter), "Não sei", correção certa/errada e "Continuar".
**Where**: `lib/ui/typing_page.dart`
**Depends on**: T06
**Reuses**: `ListeningPage`
**Requirement**: DIG-04, DIG-07, DIG-09, DIG-10, DIG-11, DIG-12, DIG-13, DIG-27, DIG-28

**Done when**:

- [x] Testes de widget: frente sem leitura nem significado; "Conferir" desativado vazio; "kyou" + Enter certo em verde com leituras e significado; "kyo" errado em vermelho com o digitado; "Não sei"; "Continuar" limpa o campo e avança
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T08: Tela da rodada: gravar e resultado

**What**: Grava `reviews.record` com a nota quando o cartão está na data e `studyDays.mark` fora dela; resultado no fim; sair sem confirmação.
**Where**: `lib/ui/typing_page.dart`
**Depends on**: T07
**Reuses**: `ListeningPage` (resultado e gravação)
**Requirement**: DIG-14, DIG-15, DIG-16, DIG-17, DIG-18, DIG-26

**Done when**:

- [x] Testes de widget com banco em memória: acerto na data grava Bom; erro e "Não sei" na data gravam De novo; fora da data não grava revisão e grava o dia; resultado "N de T acertos" e erradas com leituras; voltar no meio fecha e mantém as gravadas; kanji com várias leituras mostra todas
- [x] Gate check passes: build gate (fim da fase)

**Tests**: widget
**Gate**: build

---

### T09: Abrir a rodada

**What**: `startTyping(context, deck, {db, random, now})`: busca elegíveis (com kanji do catálogo), aviso sem elegíveis, monta `TypingRound` e abre `TypingPage`.
**Where**: `lib/ui/deck_actions.dart`
**Depends on**: None
**Reuses**: `startListening`, `catalogKanjiOf`
**Requirement**: DIG-01, DIG-20

**Done when**:

- [x] Testes de widget: deck com elegíveis abre a rodada com até 10; deck sem elegíveis mostra o aviso exato e não abre
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T10: Escolher o deck para digitar

**What**: `pickJapaneseDeckAndType` sobre `pickJapaneseDeck`, com o aviso próprio sem deck em japonês.
**Where**: `lib/ui/deck_actions.dart`
**Depends on**: T09
**Reuses**: `pickJapaneseDeckAndListen`
**Requirement**: DIG-21, DIG-22

**Done when**:

- [x] Testes de widget: dois decks → escolha e rodada do escolhido; um → abre direto; nenhum → aviso exato
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T11: Botão no deck

**What**: Botão "Atividades" na linha do deck em japonês com menu "Rodada de fala", "Rodada de ouvir" e "Rodada de digitar", no lugar dos botões separados de fala e de ouvir (AD-014); testes antigos que tocam o microfone ou o fone do deck passam a abrir pelo menu, sem mudar o que afirmam.
**Where**: `lib/ui/decks_page.dart`
**Depends on**: T10
**Reuses**: `_speak`, `_listen` de `decks_page.dart`
**Requirement**: DIG-19

**Done when**:

- [x] Testes de widget: "Atividades" aparece em deck `ja` e não em outro idioma; o menu tem as 3 rodadas na ordem; cada item abre a sua rodada; tocar no nome do deck em 360 px abre o deck (ANS-01, KANJI-03 seguem verdes)
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T12: Atalho Digitar

**What**: 7º atalho "Digitar" depois de "Ouvir" com `onType`; no Android grade 2-2-2-1; o teste do OUVIR-21 passa a afirmar 2-2-2-1 (DIG-23 substitui o OUVIR-21).
**Where**: `lib/ui/lobby_activities.dart`
**Depends on**: T11
**Reuses**: atalho "Ouvir"
**Requirement**: DIG-23

**Done when**:

- [x] Testes de widget: 7 atalhos na ordem, último sozinho na 4ª linha no Android; tocar chama `onType`
- [x] Gate check passes: `flutter test -r github`

**Tests**: widget
**Gate**: quick

---

### T13: Atalho abre a rodada

**What**: `LobbyPage` liga `onType` a `pickJapaneseDeckAndType` e recarrega o Início na volta.
**Where**: `lib/ui/lobby_page.dart`
**Depends on**: T12
**Reuses**: `onListen`
**Requirement**: DIG-21

**Done when**:

- [x] Teste de widget: tocar "Digitar" no Início com dois decks pede o deck e abre a rodada; na volta o Início recarrega
- [x] Gate check passes: build gate (fim da fase)

**Tests**: widget
**Gate**: build

---

## Checks

**C1** - "Rodada de digitar" num deck em japonês abre até 10 cartões elegíveis sem repetir (DIG-01, AC 1)
Proof: run unit | ✅ DIG-01 rodada de digitar com até 10 cartões sem repetir

**C2** - Elegível = revisado, com kanji na frente e leitura aceita só de kana (DIG-02, AC 2)
Proof: run unit | ✅ DIG-02 só cartões revisados com kanji e leitura em kana

**C3** - Cartões na data primeiro, completando até 10 (DIG-03, AC 3)
Proof: run unit | ✅ DIG-03 na data primeiro e completa até 10

**C4** - A palavra aparece com "Palavra N de T", sem leitura nem significado (DIG-04, AC 4)
Proof: run unit | ✅ DIG-04 mostra a frente sem leitura nem significado

**C5** - Romaji vira hiragana sílaba a sílaba; incompleto fica como digitado (DIG-05, AC 5)
Proof: run unit | ✅ DIG-05 romaji vira hiragana ao digitar

**C6** - Kana digitado direto fica como foi digitado (DIG-06, AC 6)
Proof: run unit | ✅ DIG-06 kana digitado fica igual

**C7** - "Conferir" ou Enter dá certo quando o kana é igual a uma leitura aceita (DIG-07, AC 7)
Proof: run unit | ✅ DIG-07 conferir compara com as leituras aceitas

**C8** - "n" sozinho no fim conta como ん (DIG-08, AC 8)
Proof: run unit | ✅ DIG-08 n final vira ん

**C9** - Certo: verde, leituras, significado e "Continuar" (DIG-09, AC 9)
Proof: run unit | ✅ DIG-09 resposta certa em verde com leituras

**C10** - Errado: vermelho, o digitado, as leituras, o significado e "Continuar" (DIG-10, AC 10)
Proof: run unit | ✅ DIG-10 resposta errada em vermelho com o digitado

**C11** - "Não sei" conta como errada e mostra a resposta (DIG-11, AC 11)
Proof: run unit | ✅ DIG-11 não sei conta como erro

**C12** - "Conferir" fica desativado com o campo vazio (DIG-12, AC 12)
Proof: run unit | ✅ DIG-12 conferir desativado sem texto

**C13** - "Continuar" mostra a próxima com o campo vazio, ou o resultado (DIG-13, AC 13)
Proof: run unit | ✅ DIG-13 continuar limpa o campo e avança

**C14** - Fim: "N de T acertos" e as erradas com as leituras (DIG-14, AC 14)
Proof: run unit | ✅ DIG-14 resultado com acertos e erradas

**C15** - Sair no meio fecha sem confirmação e mantém as respostas gravadas (DIG-15, AC 15)
Proof: run unit | ✅ DIG-15 sair no meio mantém as respostas

**C16** - Acerto num cartão na data grava "Bom" (DIG-16, AC 1)
Proof: run unit | ✅ DIG-16 acerto na data grava Bom

**C17** - Erro ou "Não sei" num cartão na data grava "De novo" (DIG-17, AC 2)
Proof: run unit | ✅ DIG-17 erro na data grava De novo

**C18** - Fora da data: sem revisão e o dia fica estudado (DIG-18, AC 3)
Proof: run unit | ✅ DIG-18 fora da data só grava o dia

**C19** - Deck em japonês tem o botão "Atividades" com Rodada de fala, de ouvir e de digitar, e cada item abre a sua rodada (DIG-19, AC 1)
Proof: run unit | ✅ DIG-19 menu Atividades com as três rodadas

**C20** - Sem elegíveis: "Este deck não tem palavras com kanji já revisadas para digitar." e não abre (DIG-20, AC 2)
Proof: run unit | ✅ DIG-20 deck sem elegíveis avisa

**C21** - O atalho "Digitar" pede o deck (ou usa o único) e abre a rodada (DIG-21, AC 3)
Proof: run unit | ✅ DIG-21 atalho Digitar pede o deck e abre a rodada

**C22** - Sem deck em japonês: "Crie ou importe um deck em japonês para usar a rodada de digitar." (DIG-22, AC 4)
Proof: run unit | ✅ DIG-22 sem deck japonês o atalho avisa

**C23** - No Android, 7 atalhos em 2-2-2-1 (DIG-23, AC 5)
Proof: run unit | ✅ DIG-23 celular com 7 atalhos em 2-2-2-1

**C24** - Textos novos em pt e en (DIG-24, AC 6)
Proof: run unit | ✅ DIG-24 textos da rodada de digitar em pt e en

**C25** - Menos de 10 elegíveis: T = número de elegíveis (DIG-25, edge 1)
Proof: run unit | ✅ DIG-25 menos de 10 usa todos

**C26** - Kanji com várias leituras aceita qualquer uma e mostra todas (DIG-26, edge 2)
Proof: run unit | ✅ DIG-26 várias leituras aceita qualquer uma

**C27** - Katakana e hiragana do mesmo kana valem igual (DIG-27, edge 3)
Proof: run unit | ✅ DIG-27 katakana igual a hiragana

**C28** - Vogal longa faltando dá errado ("kyo" para きょう) (DIG-28, edge 4)
Proof: run unit | ✅ DIG-28 vogal longa faltando é erro

**C29** - Com o teclado real do Android e do Windows, digitar "kyou" mostra きょう e confere certo (DIG-05, AC 5)
Proof: walk - emulador Android (teclado Gboard) e Windows (teclado físico): rodada de um deck com 今日 revisado, digitar "kyou", o campo mostra きょう e "Conferir" dá certo

**C30** - No Windows, os 7 atalhos do Início não quebram palavra no meio em 1280×720 e 1920×1080; sem caber numa linha, ficam em 4 e 3 (DIG-29, AC 7)
Proof: run unit | ✅ DIG-29 Windows atalhos sem quebrar palavra

---

## Handoff

**Settled mid-build:** botões do deck viram um botão "Atividades" com menu (AD-014), user: "Um botão Atividades (Recomendado)"; publicar no fim (push, tag e Release v0.20.0 com zip do Windows e APKs), pergunta feita junto com a das tarefas: user: "aprovado"
**Dispatched:** lote 1 (Fases 1-2, T01-T08) em 0b85cc4, returned (6955cc6, 868 testes); lote 2 (Fase 3, T09-T13) em 6955cc6, parou no T11 (decisão AD-014) e foi retomado; returned (657da3a, 877 testes); correção DIG-29 por sub-agente em b0d8117, returned (ec27d1f, 878 testes); Verifier em ec27d1f (provas 34/34), returned FAIL 3 findings (0fa56ab); correções F1-F3 por sub-agente em 0fa56ab, returned (4972685, 29f1a5a, 4b2293d; 879 testes)
**Walked:** 2026-11-24. Android (emulador Medium_Phone_API_37.0, APK release de 657da3a, Gboard): Início mostra os 7 atalhos em 2-2-2-1; "Digitar" → "Escolha o deck"; "Japones N5" mostra o aviso do DIG-20; "Kanji básicos" abre "Palavra 1 de 1" com 十; tocar j-u-u no Gboard mostrou じゅう; ✓ do teclado conferiu em verde com as leituras e o significado (C29). Windows (release de 657da3a, janela 1280×720, teclas enviadas pelo sistema): atalho "Digitar" → "Lições de japonês" abre 気をつける; "kiwotsukeru" mostrou きをつける; Enter conferiu em verde (C29). Achado no walk: a 1280 px os nomes dos 7 atalhos quebram no meio da palavra ("Rodad a de fala", "Escrev er", "Digita r") → DIG-29 / C30.

---

## Phase Execution Map

```
Phase 1 → Phase 2 → Phase 3

Phase 1:  T01 → T02 → T03 → T04
Phase 2:  T05 → T06 → T07 → T08
Phase 3:  T09 → T10 → T11 → T12 → T13
```
