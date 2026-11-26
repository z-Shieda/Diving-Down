# 011 Exercício de ouvir Design

**Spec**: `.specs/features/011-exercicio-de-ouvir/spec.md`
**Status**: Approved
**Approved**: 2026-11-22 - user: "Pode continuar"

---

## Architecture Overview

A rodada de ouvir copia a forma da Rodada de fala (010): um lançador em `deck_actions.dart` monta a rodada, uma regra pura em `lib/domain/speech/` guarda o estado e uma página mostra uma palavra por vez. As regras que mudam o que a usuária vê (quais cartões entram, em que ordem, as opções, acerto, resultado, o que é gravado) ficam em `ListeningRound` e no lançador, alcançados pelos testes de domínio e de widget. A voz é o `Speaker` da 009 (AD-009); a gravação é o `ReviewService` da revisão normal.

```mermaid
sequenceDiagram
    participant U as Usuária
    participant L as startListening (deck_actions)
    participant C as CardService / DailyQueueService
    participant S as Speaker (009)
    participant P as ListeningPage
    participant R as ListeningRound
    participant DB as ReviewService

    U->>L: "Rodada de ouvir" (deck) ou "Ouvir" (Início → escolhe o deck)
    L->>C: speakableCards(deck), dueCardIds(deck)
    alt nenhum elegível / menos de 2 significados
        L-->>U: aviso (EDGE-01, EDGE-03), não abre
    end
    L->>R: ListeningRound.start(eligible, due, random)
    L->>S: speak(1ª palavra, slow: false)
    alt noJapaneseVoice
        L-->>U: aviso de voz da 009 (EDGE-04), não abre
    end
    L->>P: push(ListeningPage(round))
    U->>P: Ouvir de novo / Ouvir devagar
    P->>S: speak(palavra, slow)
    U->>P: toca uma opção
    P->>R: answer(opção) → ListeningAnswer(correct, grade?)
    alt cartão estava na data
        P->>DB: record(cardId, good | again)
    end
    U->>P: Continuar → R.next(); P fala a próxima (OUVIR-03)
    P-->>U: no fim, "N de T acertos" + erradas (OUVIR-12)
    P-->>L: pop → o Início recarrega (OUVIR-17)
```

### Abordagem

Escolhida: **regra nova `ListeningRound`**, ao lado da `SpeakingRound`, sem mexer nela. As duas rodadas têm estados diferentes (tentativas e % na fala; opções, resposta única e gravação na escuta), e juntá-las numa classe genérica mudaria código fechado da 010 sem ganho. O que é igual (sorteio com `Random`, cartões elegíveis, escolha de deck no Início) é reaproveitado chamando o código existente.

Rejeitada: generalizar `SpeakingRound` com um "modo". Mistura regras de duas features e reabre os testes da 010.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `CardService.speakableCards` | `lib/domain/card_service.dart:27` | Cartões elegíveis (assunção da spec: os mesmos da fala; cartão com ao menos uma revisão e texto japonês) |
| `DailyQueueService` | `lib/domain/daily_queue_service.dart` | Novo método `dueCardIds(deckId)`: os ids com `nextDate <= hoje`, pela mesma conta de `queueFor` (sem os novos) |
| `Scheduler.fromHistory` | `lib/domain/scheduler.dart` | Decide "na data"; já ignora revisões de treino (`isPractice`) |
| `ReviewService.record` | `lib/domain/review_service.dart` | Grava `Grade.good` / `Grade.again` sem `practice` (OUVIR-13, 14), como a revisão normal |
| `DailyProgress` | `lib/domain/daily_progress.dart` | Já conta revisões não-treino de hoje: OUVIR-17 sai sem mudança na regra, só recarregando o Início |
| `Speaker` / `SpeechOwnership` | `lib/domain/speech/speaker.dart` | `speak(texto, slow:)`; `slow: true` já é metade da velocidade normal (`SpeechRates`, 009) → OUVIR-06 |
| `SpeechText.forCard` | `lib/domain/speech/speech_text.dart` | O texto que a voz fala (o mesmo dos botões de ouvir) |
| Aviso de voz da 009 | `lib/ui/listen_buttons.dart:51` (`_showNoVoice`) | Extraído para função pública `showNoVoiceDialog(context, platform)` e usado pelo lançador (EDGE-04) e pela página |
| `startSpeaking` / `pickJapaneseDeckAndSpeak` | `lib/ui/deck_actions.dart:142,172` | Mesmo formato para `startListening`; a escolha do deck japonês vira função comum `pickJapaneseDeck` usada pelos dois atalhos (OUVIR-20) |
| `SpeakingPage` | `lib/ui/speaking_page.dart` | Modelo de layout (AppBar, "Palavra N de T", resultado no fim) e cores `speakGreen` / `speakRed` para certo/errado |
| `_optionsFor` da 003 | `lib/domain/lessons/exercise_session.dart:63` | Mesma regra de opções (certa + até 3 versos diferentes, sorteados); reescrita em `ListeningRound` sobre `Card` |
| `LobbyActivities` | `lib/ui/lobby_activities.dart` | Sexto atalho "Ouvir" (`Icons.headphones_outlined`); no celular 3 linhas de 2, no Windows uma linha de 6 |
| Botão de deck da fala | `lib/ui/decks_page.dart:302` | Ao lado do microfone, um botão com fone de ouvido "Rodada de ouvir", só em decks em japonês (OUVIR-18) |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Banco (drift) | Nenhuma tabela nova; só linhas em `reviews` pelo `ReviewService` |
| Agenda (SM-2, AD-008) | Revisões gravadas entram no histórico e mudam `nextDate` como as da revisão normal |
| Início (014) | `onListen` no `LobbyActivities`; ao voltar da rodada, `LobbyPage` recarrega decks e progresso, como já faz depois do Catálogo |
| Exportação (AD-003) | Sem mudança: revisões já são exportadas |
| Traduções (AD-005) | Chaves novas em `app_pt.arb` e `app_en.arb` |

---

## Components

### ListeningRound

- **Purpose**: Estado puro da rodada: cartões e ordem, opções por palavra, resposta, o que gravar e o resultado.
- **Location**: `lib/domain/speech/listening_round.dart`
- **Interfaces**:
  - `factory ListeningRound.start(List<Card> eligible, Set<int> dueIds, {Random? random, int size = 10})` - na data primeiro (sorteados entre si), depois os outros elegíveis sorteados, até `size`, sem repetir (OUVIR-01, 02, EDGE-05). As opções de cada palavra saem aqui: verso certo + até 3 versos diferentes dos outros elegíveis, em ordem sorteada (OUVIR-07, EDGE-02).
  - `static bool hasEnoughMeanings(List<Card> eligible)` - pelo menos 2 versos diferentes (EDGE-03).
  - `int get index`, `int get total`, `Card get current`, `List<String> get options`, `bool get finished`
  - `ListeningAnswer? answer(String option)` - marca a resposta; devolve `null` se a palavra já foi respondida (OUVIR-10). `ListeningAnswer { bool correct; String correctOption; Grade? grade }` com `grade` = `good`/`again` só para cartão na data, `null` para treino (OUVIR-13 a 15).
  - `ListeningAnswer? get currentAnswer`
  - `void next()` - só depois de responder (OUVIR-11).
  - `int get correctCount`, `List<Card> get wrongCards` (OUVIR-12).
- **Dependencies**: `Card`, `Grade` (database.dart), `dart:math`.
- **Reuses**: forma da `SpeakingRound`; regra de opções da 003.

### DailyQueueService.dueCardIds

- **Purpose**: Os cartões do deck que estão na data hoje.
- **Location**: `lib/domain/daily_queue_service.dart`
- **Interfaces**: `Future<Set<int>> dueCardIds(int deckId)` - cartões não novos com `nextDate` até hoje, a mesma regra que `queueFor` usa para os vencidos. `queueFor` passa a usar o mesmo laço para não haver duas contas.
- **Dependencies**: `Scheduler`, relógio `now` já injetado.

### startListening / pickJapaneseDeckAndListen

- **Purpose**: Montar e abrir a rodada a partir de um deck, ou pedir o deck no Início.
- **Location**: `lib/ui/deck_actions.dart`
- **Interfaces**:
  - `Future<void> startListening(BuildContext, Deck, {required AppDatabase db, required Speaker speaker, Random? random, DateTime Function()? now, TargetPlatform? platform})` - EDGE-01 (sem elegível → snackbar), EDGE-03 (menos de 2 significados → snackbar), monta a rodada, fala a 1ª palavra; `noJapaneseVoice` → aviso da 009 e não abre (EDGE-04); senão abre a `ListeningPage` com a 1ª já falada.
  - `Future<void> pickJapaneseDeckAndListen(...)` - mesma escolha de deck da fala (OUVIR-20), pela função comum `pickJapaneseDeck`.
- **Reuses**: `startSpeaking`, `pickJapaneseDeckAndSpeak`.

### ListeningPage

- **Purpose**: Uma palavra por vez: "Palavra N de T", "Ouvir de novo", "Ouvir devagar", 4 opções, revelação e "Continuar"; no fim, o resultado.
- **Location**: `lib/ui/listening_page.dart`
- **Interfaces**: `ListeningPage({required Deck deck, required ListeningRound round, required ReviewService reviews, bool firstSpoken = true, TargetPlatform? platform})`
  - Ao entrar numa palavra que ainda não foi falada, fala uma vez (OUVIR-03); a escrita fica escondida até responder.
  - Toque numa opção → `round.answer`; se `grade != null`, `reviews.record` na hora (OUVIR-16: sair não perde nem inventa revisão). Opção certa em verde, errada em vermelho; mostra frente, leitura (`card.reading`) e verso (OUVIR-08, 09).
  - Sair: `speaker.stopIfOwner(this)`, sem confirmação.
- **Dependencies**: `SpeechScope` (Speaker), `ReviewService`, `AppLocalizations`.
- **Reuses**: layout e cores da `SpeakingPage`, `showNoVoiceDialog`.

### Entradas

- **Purpose**: OUVIR-18 a 21.
- **Location**: `lib/ui/decks_page.dart` (botão `Icons.headphones` ao lado do microfone, só decks em japonês, tooltip "Rodada de ouvir"); `lib/ui/lobby_activities.dart` (6º atalho "Ouvir", `onListen`; celular: `row(0..2)`, `row(2..4)`, `row(4..6)`); `lib/ui/lobby_page.dart` (liga `onListen` e recarrega ao voltar).

---

## Data Models

Nenhum modelo persistido novo. Em memória:

```dart
class ListeningAnswer {
  final bool correct;
  final String chosen;
  final String correctOption; // o verso do cartão
  final Grade? grade;         // good/again só para cartão na data; null = treino
}
```

**Relationships**: `grade` não nulo vira uma linha em `reviews` (`isPractice = false`) do cartão atual.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Deck sem cartão elegível | Lançador não abre (EDGE-01) | Snackbar "Este deck não tem palavras para ouvir." |
| Menos de 2 versos diferentes | Lançador não abre (EDGE-03) | Snackbar "Este deck precisa de pelo menos 2 significados diferentes." |
| Voz japonesa ausente | 1ª fala devolve `noJapaneseVoice`; lançador mostra o aviso da 009 e não abre (EDGE-04) | Diálogo com os passos do sistema |
| Voz falha no meio da rodada (`failed` / `onFailure`) | Página mostra o mesmo aviso; a rodada segue e dá para responder | Diálogo; botões continuam |
| Falha ao gravar a revisão | Exceção do drift sobe como nas outras telas (banco local; não há caso esperado) | Erro genérico |
| Sair no meio | Revisões já gravadas ficam; nada é gravado para as não respondidas (OUVIR-16) | Sai sem perguntar |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| "Na data" calculado em dois lugares | `lib/domain/daily_queue_service.dart:31-42` | Rodada e revisão do dia discordariam | `dueCardIds` e `queueFor` usam o mesmo laço; teste compara os dois para o mesmo deck |
| Elegível exige revisão (prática conta), mas só revisão de agenda define "na data" | `lib/domain/card_service.dart:27` | Cartão só com treino entra como treino, nunca grava | Correto pela spec (OUVIR-15); teste cobre cartão só com treino |
| Início não recarrega depois da Rodada de fala | `lib/ui/lobby_page.dart:219` | OUVIR-17 não apareceria até trocar de aba | `onListen` aguarda a rodada e chama `_controller.load()` como `_openCatalog` |
| Capturas da 014 (celular) mostram 5 atalhos | `.specs/features/014-pagina-inicial/captures/` | Divergência visual ao mudar para 2-2-2 | OUVIR-21 prova o "sem rolar" em 390×844 por teste de widget; a 014 já está fechada, e a grade 2-2-2 foi decidida pela usuária na 011 |
| `_showNoVoice` é privado do `ListenButtons` | `lib/ui/listen_buttons.dart:51` | Copiar o diálogo duplicaria texto | Extrair `showNoVoiceDialog` sem mudar o comportamento da 009 (os testes da 009 seguem verdes) |
| Windows: `slow` = taxa 0.0 | `lib/data/tts_speaker.dart:19` | Nada novo; já provado na 009 | Reaproveita; OUVIR-06 provado pelo `slow: true` enviado ao `Speaker` falso |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Origem das opções erradas | Versos dos **outros elegíveis** do deck (não só os 10 da rodada) | Mesma base do EDGE-03 ("entre os elegíveis"); mais variedade |
| "Versos diferentes" | Comparação exata do texto do verso | Mesma regra das lições (003) |
| Onde testar a voz antes de abrir | O lançador fala a 1ª palavra; a página recebe `firstSpoken: true` e não repete | EDGE-04 pede não abrir; o `Speaker` não tem consulta prévia e não precisa de uma |
| Ícone | `Icons.headphones_outlined` no Início, `Icons.headphones` no deck | Par com o microfone da fala |
| Cores certo/errado | `speakGreen` / `speakRed` da 010 | Contraste já conferido nos dois temas |
