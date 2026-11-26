# 012 Estatísticas e lembrete verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at f25dbf5
**Verifier**: independent sub-agent (author != verifier)

Os 33 testes das checks seguram o que afirmam: valores exatos, cortes nos dois lados (20/21 dias, hoje+6/hoje+7, hoje-29/hoje-30, 19:59/20:00), filtro de deck nos três números e arredondamento (66,67→67, 12,5→13, 71,4→71). As falhas estão no lembrete: o toque na notificação com o app vivo, o aviso diário que acaba em 30 dias e o aviso de hoje que não sai enquanto o app fica aberto.

Exemplos próprios rodados em `HEAD` (teste descartável, apagado): banco vazio (previsão 7 zeros, `cardStatesByDeck` vazio, sequência 0/0, deck inexistente com 30 dias zerados); revisão em hoje-30 às 23:59:59 fica fora e hoje às 23:59:59 entra; "De novo" hoje vence amanhã na previsão; só ontem estudado dá sequência 1 sem hoje; lembrete às 00:00 pedido às 23:59 começa amanhã com 29 horários. Todos passaram.

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/domain/stats/study_days_test.dart` `SEQ-01 cada fonte conta o dia uma vez` | yes - cada fonte em dia próprio dá os 7 dias exatos; todas no mesmo dia dão 1; ouvir/fala/escrita pela UI ficam em C2, C3 e no teste T10 |
| C2 | `test/ui/speaking_page_test.dart` `SEQ-02 fala grava só o dia` | yes - dia exato gravado, nenhuma revisão, `study_days` só com o dia; T08 prova que falha não grava |
| C3 | `test/ui/listening_page_test.dart` `SEQ-03 ouvir fora da data grava o dia sem revisão` | yes |
| C4 | `test/domain/stats/streak_test.dart` `SEQ-04 sequência atual termina hoje ou ontem` | yes - hoje, ontem, nem hoje nem ontem (=0) e buraco |
| C5 | `test/domain/stats/streak_test.dart` `SEQ-05 recorde é a maior sequência` | yes - recorde antigo, atual como recorde, atual 0, buraco de um dia |
| C6 | `test/ui/lobby_streak_flow_test.dart` `SEQ-06 cartão do Início com sequência e recorde` | yes - texto exato dentro do cartão, Android e Windows |
| C7 | `test/ui/lobby_streak_flow_test.dart` `SEQ-07 aviso de manter só sem estudo hoje` | yes - os três casos (sem hoje com sequência, com hoje, sequência 0) |
| C8 | `test/ui/lobby_streak_flow_test.dart` `SEQ-08 volta ao Início atualiza a sequência` | yes - faz a revisão pela UI e volta; 3→4 e aviso some |
| C9 | `test/ui/lobby_streak_flow_test.dart` `SEQ-09 toque no cartão abre as estatísticas` | yes - toca o cartão no app |
| C10 | `test/l10n/stats_l10n_test.dart` `SEQ-10 plural de dias em pt e en` | yes - 0, 1 e N nas duas línguas |
| C11 | `test/ui/stats_page_test.dart` `STAT-01 seletor começa em Todos os decks` | yes - valor inicial e ordem dos itens |
| C12 | `test/ui/stats_page_test.dart` `STAT-02 deck escolhido filtra os números` | yes - total, acerto, estados, previsão e barras mudam por deck pela UI |
| C13 | `test/ui/stats_page_test.dart` `STAT-03 sequência da tela igual à do Início` | yes - mesmo valor no Início e na tela, com deck escolhido |
| C14 | `test/ui/stats_chart_test.dart` `STAT-04 30 barras proporcionais às respostas` | yes - 30 barras, alturas 1, 1/2, 1/5 e 0, ordem hoje-29→hoje |
| C15 | `test/ui/stats_chart_test.dart` `STAT-05 total e acerto dos 30 dias` | yes - 71% e 67% arredondados; contagem sem "De novo" também em T04 |
| C16 | `test/ui/stats_chart_test.dart` `STAT-06 toque na barra mostra o dia` | yes - texto completo com data, respostas e % |
| C17 | `test/domain/stats/stats_service_test.dart` `STAT-07 novos aprendendo e maduros com corte em 21` | yes - intervalos 20, 21 e 1 conferidos antes; só treino é novo |
| C18 | `test/ui/stats_page_test.dart` `STAT-08 estados por deck em Todos os decks` | yes - por deck com nome, deck vazio, some com deck escolhido |
| C19 | `test/domain/stats/stats_service_test.dart` `STAT-09 previsão de 7 dias com atrasados em hoje` | yes - atrasado, hoje, +1, +6 dentro, +7 fora, novos fora |
| C20 | `test/domain/stats/stats_service_test.dart` `STAT-10 treino não muda intervalo nem data` | yes - mesma resposta como agenda muda, como treino não |
| C21 | `test/domain/stats/stats_service_test.dart` `STAT-11 serviço calcula sem tela` | yes |
| C22 | `test/ui/stats_page_test.dart` `STAT-12 sem estudo mostra zeros e travessão` | yes |
| C23 | `test/domain/stats/stats_service_test.dart` `STAT-13 deck vazio com zeros` | yes - filtro e por deck; tela em C18 |
| C24 | `test/ui/stats_chart_test.dart` `STAT-14 dia vazio sem porcentagem` | yes - barra 0, "17 de novembro · 0 respostas", só uma % na tela |
| C25 | `test/ui/stats_page_test.dart` `STAT-15 deck apagado volta para Todos os decks` | yes |
| C26 | `test/ui/settings_reminder_test.dart` `LEMB-01 Android mostra lembrete desligado às 20:00` | yes |
| C27 | `test/ui/settings_reminder_test.dart` `LEMB-02 Windows sem lembrete` | yes |
| C28 | `test/ui/settings_reminder_test.dart` `LEMB-03 ligar pede permissão e agenda` | yes - pedido contado, 30 horários exatos, gravado |
| C29 | `test/ui/settings_reminder_test.dart` `LEMB-04 permissão negada desliga e avisa` | yes - texto exato, nada agendado, nada gravado |
| C30 | `test/ui/settings_reminder_test.dart` `LEMB-05 novo horário reagenda` | yes - pelo seletor real; troca, não soma |
| C31 | `test/ui/settings_reminder_test.dart` `LEMB-06 desligar cancela os avisos` | yes |
| C32 | walk - emulador Android, lembrete para 2 minutos à frente (Walked 2026-11-23) | yes - título e texto vistos na notificação |
| C33 | `test/domain/stats/reminder_plan_test.dart` `LEMB-08 estudado hoje começa amanhã` | yes no plano; o app só refaz o plano ao abrir, voltar, sair e voltar ao Início (F3) |
| C34 | `test/ui/reminder_lifecycle_test.dart` `LEMB-09 toque na notificação volta ao Início` | yes - app em Decks com uma tela por cima, `FakeNotifier.tap()`; sem o ouvinte de `taps` no `HomeShell` a tela por cima fica e `expectHome` falha (round 2, `HEAD` 6cf198f) |
| C35 | walk - emulador reiniciado sem abrir o app (Walked 2026-11-23) | yes |
| C36 | `test/ui/reminder_settings_test.dart` `LEMB-11 configuração do lembrete persiste` | yes |
| C37 | `test/ui/reminder_lifecycle_test.dart` `LEMB-08 estudo fora do Início reagenda o lembrete` | yes - lembrete ligado, aba Decks, revisão gravada sem trocar de aba nem de ciclo; sem o ouvinte de `tableUpdates` no `HomeShell` os horários seguem a partir de hoje e o teste falha. Prova pela tabela de revisões; as outras tabelas de estudo estão na mesma lista ouvida (round 2, `HEAD` 6cf198f) |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 (LEMB-09) Tocar a notificação com o app vivo em segundo plano (em Decks, Lições ou numa revisão) volta para onde estava, não para o Início; `launchedFromNotification` nunca é chamado e o plugin é iniciado sem `onDidReceiveNotificationResponse`. O teste `T20 aberto pela notificação o app mostra o Início` passa sem exercitar nada: o app já abre no Início e `FakeNotifier.launched` nunca é lido | `lib/data/notifier.dart:51` (initialize sem callback); `lib/ui/home_shell.dart` (sem tratamento); `test/ui/reminder_lifecycle_test.dart:116` | Expor no `Notifier` um fluxo/callback de toque (via `onDidReceiveNotificationResponse`) e checar `launchedFromNotification` no início; `HomeShell` volta à primeira rota e seleciona `HomeTab.home`. Teste: app em Decks com uma tela por cima, o `FakeNotifier` dispara o toque, `expectHome` - e falha sem o tratamento | 813bddb |
| F2 (LEMB-07) O aviso não é diário: são 30 avisos avulsos refeitos só quando o app abre. Sem abrir o app por 30 dias, o lembrete para - justamente quando a usuária abandonou o hábito | `lib/domain/stats/reminder_plan.dart:12` (`days: 30`); `lib/data/notifier.dart:71` (`zonedSchedule` sem `matchDateTimeComponents`) | Hoje como aviso avulso (quando não estudado e antes do horário) e, a partir de amanhã, um aviso repetido com `matchDateTimeComponents: DateTimeComponents.time`; ou levar à usuária o limite de 30 dias como decisão. Teste no plano/sync: o agendamento cobre todo dia depois de hoje+29 | 7892b72 (limite aceito pela usuária no Design) |
| F3 (LEMB-08) Com o app em primeiro plano o aviso de hoje não é refeito depois de estudar fora do Início: estudar às 19:50 numa revisão aberta por Decks, ou nas abas Lições/Kana/Escrita, e continuar no app às 20:00 mostra "Você ainda não estudou japonês hoje." | `lib/ui/home_shell.dart:138` e `:160` - `_refreshReminder` só ao abrir, `resumed`/`paused` e na volta à aba Início | Refazer o lembrete quando um dia é gravado (após `StudyDays.mark`, revisão, lição, quiz) ou a cada `controller.load`/volta de rota. Teste: lembrete ligado, aba Decks, estuda sem trocar de aba nem de ciclo, `scheduled` passa a começar amanhã | d5516ca |
