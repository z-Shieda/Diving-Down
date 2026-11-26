# 012 Estatísticas e lembrete Design

**Spec**: `.specs/features/012-estatisticas-e-lembrete/spec.md`
**Status**: Approved
**Approved**: 2026-11-23 - user: "aprovado"

---

## Architecture Overview

Todos os números saem do domínio (`lib/domain/stats/`), testado com banco em memória, como `DailyProgress`. Os dias estudados são a união dos dias que o banco já guarda com uma tabela nova `study_days`, gravada pelas atividades que não deixavam rastro por dia (fala, ouvir, escrita). O lembrete usa a abordagem escolhida pela usuária: avisos já agendados para os próximos 30 dias, recalculados quando o app abre, volta ao Início ou vai para o segundo plano; o dia já estudado fica sem aviso.

```mermaid
flowchart TD
    A[Atividades: revisão, lição, quiz, ouvir, fala, escrita] --> DB[(drift)]
    A2[fala / ouvir / escrita] -->|StudyDays.mark| SD[(study_days)]
    DB --> S[StudyDays.days]
    SD --> S
    S --> ST[Streak.from]
    ST --> L[Cartão da sequência no Início]
    L -->|toque| P[StatsPage]
    DB --> SS[StatsService]
    P --> SS
    S --> R[ReminderPlan.fireTimes]
    PR[ReminderSettings / shared_preferences] --> R
    R --> N[Notifier / flutter_local_notifications]
    H[HomeShell: início, voltar ao Início, segundo plano] --> RS[ReminderSync.refresh]
    RS --> R
```

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `DailyProgress` | `lib/domain/daily_progress.dart` | Mesmo padrão: serviço com `AppDatabase` e `now` injetável; dia local |
| `Scheduler.fromHistory` | `lib/domain/scheduler.dart:51` | Intervalo e próxima data de cada cartão (STAT-07, STAT-09, STAT-10) |
| `DecksController` / `LobbyPage` | `lib/ui/lobby_page.dart:84,91` | Recarrega na volta ao Início; carrega também a sequência (SEQ-08) |
| `HomeShellState.didChangeAppLifecycleState` | `lib/ui/home_shell.dart:104` | Chama `ReminderSync.refresh()` em `resumed` e `paused` |
| `ReadingSettings` / `WritingSettings` | `lib/ui/settings_page.dart` | Padrão de configuração em `SharedPreferences` para `ReminderSettings` |
| `WritingHistoryService.recordCandidate` | `lib/domain/writing/writing_history_service.dart:39` | Também marca o dia (SEQ-01) |
| `ListeningPage` resposta | `lib/ui/listening_page.dart:87` | Marca o dia em toda resposta (SEQ-03) |
| `SpeakingPage._hear` | `lib/ui/speaking_page.dart:85` | Marca o dia quando há `Heard` com alternativas (SEQ-02) |
| Parâmetro `platform` | telas da 009–011 | `SettingsPage` esconde o lembrete fora do Android (LEMB-02) |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Banco | Tabela nova `StudyDays`, `schemaVersion` 6 → 7 com `createTable` |
| Android | `flutter_local_notifications` 23.0.4, `timezone` 0.11.2, `flutter_timezone` 5.1.1; manifest com `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` e os receivers do plugin; desugaring se o plugin pedir |
| Exportação | Não muda (Out of Scope) |

---

## Components

### StudyDays

- **Purpose**: Conjunto de dias locais estudados (SEQ-01) e gravação dos dias de fala, ouvir e escrita.
- **Location**: `lib/domain/stats/study_days.dart`
- **Interfaces**:
  - `Future<void> mark(DateTime at)` - grava o dia local de `at` em `study_days` (insert or ignore).
  - `Future<Set<DateTime>> days()` - união dos dias de `reviews.reviewedAt` (agenda e treino), `completedLessons.completedAt`, `kanaQuizAttempts.answeredAt`, `writtenKanji.lastWrittenAt`, `writtenSentences.savedAt` e `study_days`, cada um como `DateTime(y, m, d)` local.
  - `Future<bool> studiedToday()`.
- **Dependencies**: `AppDatabase`, `now`.
- **Reuses**: conversão de dia local de `Scheduler.fromHistory`.

### Streak

- **Purpose**: Sequência atual e recorde a partir dos dias (SEQ-04, SEQ-05).
- **Location**: `lib/domain/stats/streak.dart`
- **Interfaces**: `static Streak from(Set<DateTime> days, DateTime today)` → `current`, `best`, `studiedToday`.
- **Dependencies**: nenhuma (puro).

### StatsService

- **Purpose**: Números da tela de estatísticas, com filtro de deck opcional (STAT-02..STAT-14).
- **Location**: `lib/domain/stats/stats_service.dart`
- **Interfaces**:
  - `Future<List<DayAnswers>> last30Days({int? deckId})` - 30 itens de hoje-29 a hoje; `DayAnswers{day, total, correct}`; `percent` nulo quando `total == 0`.
  - `Future<CardStates> cardStates({int? deckId})` - `{fresh, learning, mature}`.
  - `Future<Map<int, CardStates>> cardStatesByDeck()` - todos os decks, inclusive vazios (STAT-13).
  - `Future<List<int>> forecast({int? deckId})` - 7 contagens, índice 0 = hoje com atrasados.
- **Dependencies**: `AppDatabase`, `now`.
- **Reuses**: `Scheduler.fromHistory` (ignora treinos), join `reviews`→`cards` para o deck.

### ReminderPlan

- **Purpose**: Regra pura dos horários de aviso (LEMB-07, LEMB-08).
- **Location**: `lib/domain/stats/reminder_plan.dart`
- **Interfaces**: `static List<DateTime> fireTimes({required DateTime now, required int hour, required int minute, required bool studiedToday, int days = 30})` - um horário por dia de hoje a hoje+29; tira hoje quando já estudado ou quando o horário de hoje já passou.

### ReminderSettings

- **Purpose**: Ligado/desligado e horário em `SharedPreferences`, padrão desligado e 20:00 (LEMB-01, LEMB-11).
- **Location**: `lib/ui/settings_page.dart` (junto das outras configurações)
- **Interfaces**: `bool enabled`, `TimeOfDay time`, `setEnabled`, `setTime`; é `ChangeNotifier`.

### Notifier

- **Purpose**: Fronteira com as notificações do sistema, falsa nos testes.
- **Location**: `lib/data/notifier.dart` (interface + `LocalNotifier` com `flutter_local_notifications`)
- **Interfaces**: `Future<bool> requestPermission()`, `Future<void> replaceAll(List<DateTime> times, {required String title, required String body})`, `Future<void> cancelAll()`, `Future<bool> launchedFromNotification()`.
- **Dependencies**: `flutter_local_notifications`, `timezone`, `flutter_timezone`; agenda com modo inexato (assunção "Horário do lembrete").

### ReminderSync

- **Purpose**: Junta configurações, `StudyDays` e `ReminderPlan` e chama o `Notifier` (LEMB-03, 05, 06, 08, 10).
- **Location**: `lib/domain/stats/reminder_sync.dart`
- **Interfaces**: `Future<void> refresh()` - desligado: `cancelAll`; ligado: `replaceAll(fireTimes(...))`. Chamado no início do app, na volta ao Início, em `resumed`/`paused` e ao mudar a configuração. O boot receiver do plugin mantém os avisos já agendados (LEMB-10).

### UI

- `lib/ui/lobby_streak.dart` - cartão da sequência no Início (SEQ-06, 07, 09, 10); toca → `StatsPage`.
- `lib/ui/stats_page.dart` - seletor de deck, sequência, gráfico de 30 barras (widgets simples, sem pacote de gráfico), resumo, toque na barra, estados (total e por deck), próximos 7 dias.
- `lib/ui/settings_page.dart` - item "Lembrete diário" (switch + horário com `showTimePicker`) só no Android; aviso de permissão negada (LEMB-04).
- l10n pt/en para todos os textos novos (AD-005), com plural.

---

## Data Models

```dart
@DataClassName('StudyDayRow')
class StudyDays extends Table {
  DateTimeColumn get day => dateTime()(); // meia-noite local
  @override
  Set<Column<Object>> get primaryKey => {day};
}
```

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Permissão negada | Interruptor volta a desligado, `enabled` não grava | Aviso LEMB-04 |
| Fuso horário não identificado | `tz.local` cai em UTC e o horário é convertido do `DateTime` local | Aviso no horário local mesmo assim |
| Plugin falha ao agendar | `refresh` captura e não derruba a tela | Lembrete pode não aparecer; o app segue |
| Deck escolhido sumiu | Seletor volta a "Todos os decks" (STAT-15) | Nenhum |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| API do `flutter_local_notifications` 23 diferente da que conheço (19) | `pubspec.yaml` | Código que não compila ou manifest incompleto | T01 lê o README e o exemplo do pacote no pub cache antes de escrever o `LocalNotifier`; nada inventado |
| `writtenKanji` guarda só o último dia de cada kanji | `lib/data/database.dart:84` | Dias antigos de escrita podem sumir da sequência ao reescrever | Desde a 012, `recordCandidate` também grava em `study_days` |
| `days()` lê todas as datas de revisão | `lib/domain/stats/study_days.dart` | Lento com muitas revisões | Seleciona só a coluna de data; uso pessoal (milhares de linhas) |
| Notificação só testável no aparelho | `lib/data/notifier.dart` | Agendamento real sem teste automático | Regras em `ReminderPlan`/`ReminderSync` com `Notifier` falso; walk no emulador Android |
| 30+ dias sem abrir o app | `ReminderPlan` | Avisos acabam | Aceito pela usuária na escolha da abordagem |

---

## Tech Decisions

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| Mecanismo do lembrete | Avisos já agendados para 30 dias, recalculados | User: "Avisos já agendados (Recomendado)"; sem tarefa em segundo plano |
| Dias estudados | União dos dados existentes + `study_days` | Reconstrói o passado sem migrar e não exige mudar revisão, lição e quiz |
| Gráfico | Widgets simples (barras em `Row`) | Sem dependência para 30 barras |
| Pacotes | `flutter_local_notifications` 23.0.4, `timezone` 0.11.2, `flutter_timezone` 5.1.1 | Versões resolvidas por `flutter pub add --dry-run` em 2026-11-23 |
