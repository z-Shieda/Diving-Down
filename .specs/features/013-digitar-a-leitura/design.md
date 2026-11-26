# 013 Digitar a leitura Design

**Spec**: `.specs/features/013-digitar-a-leitura/spec.md`
**Status**: Approved
**Approved**: 2026-11-24 - user: "sim"

---

## Architecture Overview

Segue a rodada de ouvir (011) peça por peça: regras puras no domínio (`lib/domain/typing/`), uma tela que só mostra e grava, um lançador em `deck_actions.dart`, o botão na lista de decks e o 7º atalho do Início. A parte nova é a conversão de romaji para kana enquanto se digita, que fica num `TextInputFormatter` fino sobre uma função pura testada. Tudo offline; sem pacote novo.

```mermaid
flowchart TD
    D[Botão no deck / atalho Digitar] --> L[startTyping]
    L --> CS[CardService.typeableCards]
    CS --> RA[ReadingAnswers.forCard]
    L --> Q[DailyQueueService.dueCardIds]
    L --> TR[TypingRound.start]
    TR --> P[TypingPage]
    P --> F[RomajiKanaFormatter]
    F --> RK[RomajiKana.convert]
    P -->|Conferir / Não sei| TR
    TR -->|grade Bom/De novo se na data| RS[ReviewService.record]
    P -->|fora da data| SD[StudyDays.mark]
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `ListeningRound` | `lib/domain/speech/listening_round.dart` | Mesmo formato: `start(eligible, dueIds, random, size)`, `current`, `answer`, `next`, `finished`, `correctCount`, `wrongCards` (DIG-01, DIG-03, DIG-13, DIG-14) |
| `DailyQueueService.dueCardIds` | `lib/domain/daily_queue_service.dart` | Cartões na data (DIG-03, DIG-16..18) |
| `CardService.speakableCards` | `lib/domain/card_service.dart:27` | Mesmo filtro de "pelo menos uma revisão"; `typeableCards` ao lado |
| `catalogKanjiOf` | `lib/ui/deck_actions.dart:167` | Leituras on/kun do kanji do catálogo (DIG-26) |
| `Romaji.toHiragana`, `Romaji` tabelas | `lib/domain/lessons/romaji.dart` | Katakana → hiragana na comparação (DIG-27); tabelas de sílabas como base da conversão inversa |
| `ListeningPage` | `lib/ui/listening_page.dart` | Layout, cores certo/errado, resultado, `studyDays.mark`, `reviews.record` |
| `startListening`, `pickJapaneseDeck` | `lib/ui/deck_actions.dart` | Lançador e escolha de deck do atalho (DIG-20..22) |
| `lobby_activities.dart` | `lib/ui/lobby_activities.dart` | 7º atalho e grade 2-2-2-1 (DIG-23) |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Banco | Só leitura de cartões e revisões; grava pela `ReviewService` e `StudyDays` existentes. Sem migração |
| Lembrete (012) | Revisões e `study_days` já disparam `ReminderSync` via `tableUpdates` |

---

## Components

### RomajiKana

- **Purpose**: Converter romaji em hiragana no estilo do teclado japonês (DIG-05, DIG-08).
- **Location**: `lib/domain/typing/romaji_kana.dart`
- **Interfaces**:
  - `static String convert(String text)` - troca cada sílaba completa por hiragana e deixa o resto como está; kana já digitado passa igual.
  - `static String finish(String text)` - `convert` e um `n` final vira ん.
- **Rules**: Hepburn e Kunrei; `nn`/`n'` = ん; `n` antes de consoante que não seja `y` = ん; consoante dobrada (menos `n`) = っ; `-` = ー; `x`/`l` + vogal ou `ya/yu/yo/tsu` = kana pequeno; maiúsculas viram minúsculas.

### RomajiKanaFormatter

- **Purpose**: Aplicar `RomajiKana.convert` no campo enquanto se digita, com o cursor no fim (DIG-05, DIG-06).
- **Location**: `lib/ui/romaji_kana_formatter.dart`
- **Interfaces**: `TextInputFormatter.formatEditUpdate` - não mexe enquanto há composição ativa do teclado (`composing` válido), para não brigar com teclados japoneses.

### ReadingAnswers

- **Purpose**: Leituras aceitas de um cartão, em hiragana (DIG-02, DIG-07, DIG-26, DIG-27).
- **Location**: `lib/domain/typing/reading_answers.dart`
- **Interfaces**:
  - `static List<String> forCard({required String reading, KanjiEntry? kanji})` - kanji do catálogo: on (em hiragana) + kun, sem `.` e `-`, sem repetir; senão a leitura dividida em `、 。 ・ , / ;` e espaços, cada parte sem `.` e `-`; só partes que são kana; ordem mantida.
  - `static bool matches(String typed, List<String> answers)` - `RomajiKana.finish`, `Romaji.toHiragana`, sem espaços, igual a alguma.
  - `static bool hasKanji(String front)`.

### CardService.typeableCards

- **Purpose**: Cartões elegíveis (DIG-02).
- **Location**: `lib/domain/card_service.dart`
- **Interfaces**: `Future<List<Card>> typeableCards(int deckId, {Map<String, KanjiEntry> kanji = const {}})` - deck `ja`, pelo menos uma revisão, frente com kanji, `ReadingAnswers.forCard` não vazio.

### TypingRound

- **Purpose**: Estado da rodada (DIG-01, 03, 07, 11, 13, 14, 16, 17, 25).
- **Location**: `lib/domain/typing/typing_round.dart`
- **Interfaces**: `TypingRound.start(List<Card> eligible, Set<int> dueIds, Map<int, List<String>> answers, {Random? random, int size = 10})`; `index`, `total`, `current`, `answersFor(card)`, `TypingAnswer? check(String typed)`, `TypingAnswer giveUp()`, `next()`, `finished`, `correctCount`, `wrongCards`; `TypingAnswer{correct, typed, readings, Grade? grade}` com `grade` só para cartão na data.

### TypingPage

- **Purpose**: Tela da rodada (DIG-04, 09..15, 18).
- **Location**: `lib/ui/typing_page.dart`
- **Interfaces**: `TypingPage({deck, round, reviews, studyDays})`; campo com `RomajiKanaFormatter`, `autofocus`, Enter = "Conferir"; "Conferir" desativado com campo vazio; "Não sei"; depois de conferir: cor, leituras, significado, "Continuar"; grava `reviews.record` quando há `grade`, senão `studyDays.mark`; resultado no fim.

### Entradas

- `startTyping(context, deck, {db, random, now})` e `pickJapaneseDeckAndType` em `lib/ui/deck_actions.dart` (DIG-01, 20, 21, 22).
- Botão `Icons.keyboard` com tooltip "Rodada de digitar" em `lib/ui/decks_page.dart` (DIG-19).
- 7º atalho "Digitar" em `lib/ui/lobby_activities.dart` e `onType` no `lobby_page.dart`, recarregando o Início na volta (DIG-21, DIG-23).
- Textos pt/en (DIG-24).

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Deck sem elegíveis | Lançador mostra aviso e não abre | DIG-20 |
| Sem deck em japonês | Atalho mostra aviso | DIG-22 |
| Teclado japonês compondo | Formatter não converte durante a composição | Kana do teclado fica como digitado (DIG-06) |
| Leitura com romaji ou texto misto | Parte não-kana é ignorada; sem partes kana o cartão não é elegível | Cartão fica de fora |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Formatter mudando o texto pode mover o cursor ou brigar com teclados de sugestão do Android | `lib/ui/romaji_kana_formatter.dart` | Letras duplicadas ou cursor no meio | Cursor sempre no fim; não converter com `composing` ativo; teclado com `autocorrect: false`, `enableSuggestions: false`, `TextInputType.visiblePassword` no Android para desligar sugestões; walk no emulador e no Windows |
| Teste OUVIR-21 exige "Meus decks" sem rolar em 390×844 | `test/ui/` (OUVIR-21) | Fica vermelho com o 7º atalho | Spec troca o OUVIR-21 pelo DIG-23 (decisão da usuária); a tarefa do atalho atualiza esse teste para 2-2-2-1 e registra a troca |
| Leituras de decks importados com formatos variados | `ReadingAnswers.forCard` | Cartão elegível com leitura estranha | Só partes 100% kana viram resposta; teste com formatos do Anki (`にち、じつ`, `た.べる`, `-ほん`, romaji) |

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Conversão romaji → kana | Código próprio no domínio, sem pacote | Regras pequenas e testáveis; reaproveita as tabelas de `Romaji` |
| Saída da conversão | Sempre hiragana | Comparação normaliza katakana (DIG-27) |
| Teclado no Android | `visiblePassword`, sem sugestões | Sugestões do teclado trocam o texto e quebram a conversão |
