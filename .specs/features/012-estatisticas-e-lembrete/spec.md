# 012 Estatísticas e lembrete Specification

**Approved**: 2026-11-23 - user: "pode aprovar"

## Problem Statement

O app guarda cada revisão, lição, quiz e kanji escrito, mas não mostra o progresso ao longo dos dias nem ajuda a manter o hábito. A usuária quer ver a sequência de dias estudados, quanto revisou e acertou, em que estado estão os cartões e o que vem pela frente, e quer um lembrete diário no celular.

## Goals

- [ ] O Início mostra a sequência de dias estudados; a tela de estatísticas mostra revisões dos últimos 30 dias, estado dos cartões e revisões dos próximos 7 dias, com filtro por deck.
- [ ] No Android, um lembrete diário no horário escolhido, que não aparece no dia já estudado.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Notificação no Windows | User: "Notificação no Android (Recomendado)" |
| Guardar a % de pronúncia da rodada de fala | User: "Conta, só a data (Recomendado)" |
| Meta diária de revisões | A sequência conta qualquer atividade, user: "Qualquer atividade (Recomendado)" |
| Tempo de estudo | O app não mede tempo de estudo |
| Estatísticas de lições, kana e escrita além de contarem na sequência | Fora dos números escolhidos |
| Somar dias estudados entre celular e PC | Cada aparelho tem seus dados até a sincronização (004) |
| Levar os dias estudados no arquivo de exportação | Vai com a sincronização (004), como o histórico de escrita |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Dia | Dia do calendário local do aparelho, da meia-noite à meia-noite | Igual à barra de progresso do lobby (LOBBY-49) | y |
| Sequência atual | Dias estudados seguidos terminando hoje; se hoje ainda não foi estudado, terminando ontem; senão 0 | Hoje só quebra a sequência quando acaba sem estudo | y |
| Dias antes da 012 | Reconstruídos do que o banco já guarda: revisões e treinos, lições concluídas, quiz de kana, último dia de cada kanji escrito, frases salvas; rodadas de ouvir sem revisão e rodadas de fala antigas não contam | O app não guardava esses dias | y |
| Revisões por dia | Conta cada resposta gravada (agenda e treino); acerto = respostas diferentes de "De novo" ÷ respostas do dia | É o que a tabela de revisões guarda | y |
| Próximos 7 dias | De hoje a hoje+6; cartões atrasados entram em "Hoje"; cartões novos (nunca revisados) não entram | Cartões novos não têm data; a fila de novos já aparece no Início | y |
| Texto do lembrete | Título "Diving Down", texto "Você ainda não estudou japonês hoje." | Curto; o número de cartões mudaria até a hora do aviso | y |
| Horário do lembrete | Pode atrasar alguns minutos (aviso não exato do Android) | Aviso exato exige permissão especial do Android | y |
| Estudo no PC | O celular não sabe; o lembrete aparece se no celular não houve estudo | Sem sincronização (004) | y |
| Avisos já agendados por 30 dias | O app agenda um aviso por dia para os próximos 30 dias e refaz a lista ao abrir, voltar ao Início, sair para o segundo plano e estudar; sem abrir o app por 30 dias, os avisos acabam | Escolha da usuária no Design, que trazia esse limite: "Avisos já agendados (Recomendado)" (Verifier F2) | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Sequência de dias ⭐ MVP

**User Story**: Como estudante, quero ver quantos dias seguidos estudei, para manter o hábito.

**Why P1**: É o número que a usuária vê todo dia no Início.

**Acceptance Criteria**:

1. The app SHALL contar como estudado o dia local em que houve pelo menos uma destas: resposta de revisão ou treino, lição concluída, resposta do quiz de kana, resposta da rodada de ouvir, palavra da rodada de fala, kanji escolhido no quadro de escrita ou frase salva. <!-- SEQ-01 -->
2. WHEN a usuária responde uma palavra da rodada de fala THEN o app SHALL gravar o dia como estudado, sem gravar a %. <!-- SEQ-02 -->
3. WHEN a usuária responde uma palavra da rodada de ouvir de um cartão fora da data THEN o app SHALL gravar o dia como estudado, sem mudar a agenda do cartão. <!-- SEQ-03 -->
4. The app SHALL calcular a sequência atual como o número de dias estudados seguidos que termina hoje, ou ontem quando hoje ainda não foi estudado; sem estudo hoje nem ontem, a sequência SHALL ser 0. <!-- SEQ-04 -->
5. The app SHALL calcular o recorde como a maior sequência de dias estudados seguidos já registrada no aparelho. <!-- SEQ-05 -->
6. The app SHALL mostrar no Início um cartão com "N dias seguidos" (N = sequência atual) e "Recorde: M dias". <!-- SEQ-06 -->
7. WHILE hoje ainda não foi estudado e a sequência atual é maior que 0, the app SHALL mostrar no cartão do Início "Estude hoje para manter a sequência". <!-- SEQ-07 -->
8. WHEN a usuária volta ao Início depois de uma atividade THEN o app SHALL mostrar a sequência atualizada. <!-- SEQ-08 -->
9. WHEN a usuária toca o cartão da sequência no Início THEN o app SHALL abrir a tela de estatísticas. <!-- SEQ-09 -->
10. The app SHALL usar 1 dia para "dia" e N dias para N diferente de 1 nos textos da sequência, em português e inglês. <!-- SEQ-10 -->

**Independent Test**: Com revisões gravadas em 3 dias seguidos até ontem, o Início mostra "3 dias seguidos" e o aviso de estudar hoje; depois de uma revisão hoje, "4 dias seguidos".

---

### P1: Tela de estatísticas ⭐ MVP

**User Story**: Como estudante, quero ver quanto revisei, quanto acertei e o que vem pela frente, para saber como estou indo.

**Why P1**: É o pedido de estatísticas.

**Acceptance Criteria**:

1. The app SHALL mostrar no topo da tela de estatísticas um seletor com "Todos os decks" e cada deck pelo nome, começando em "Todos os decks". <!-- STAT-01 -->
2. WHEN a usuária escolhe um deck no seletor THEN o app SHALL mostrar as revisões por dia, o estado dos cartões e os próximos 7 dias só desse deck. <!-- STAT-02 -->
3. The app SHALL mostrar a sequência atual e o recorde na tela de estatísticas, iguais aos do Início, qualquer que seja o deck escolhido. <!-- STAT-03 -->
4. The app SHALL mostrar um gráfico de barras com uma barra por dia dos últimos 30 dias (de hoje-29 a hoje), cada barra com a altura proporcional ao número de respostas de revisão e treino do dia. <!-- STAT-04 -->
5. The app SHALL mostrar abaixo do gráfico o total de respostas dos 30 dias e o acerto, em porcentagem inteira arredondada, das respostas diferentes de "De novo" sobre o total. <!-- STAT-05 -->
6. WHEN a usuária toca uma barra THEN o app SHALL mostrar a data dessa barra, o número de respostas e o acerto do dia em porcentagem inteira. <!-- STAT-06 -->
7. The app SHALL mostrar o número de cartões novos (sem nenhuma revisão da agenda), aprendendo (revisados, intervalo menor que 21 dias) e maduros (intervalo de 21 dias ou mais). <!-- STAT-07 -->
8. WHILE "Todos os decks" está escolhido, the app SHALL mostrar também, para cada deck, os números de novos, aprendendo e maduros. <!-- STAT-08 -->
9. The app SHALL mostrar para cada dia de hoje a hoje+6 o número de cartões já revisados cuja próxima data cai nesse dia, com os cartões atrasados somados em hoje. <!-- STAT-09 -->
10. The app SHALL calcular intervalos e próximas datas com a mesma agenda da revisão (AD-008), ignorando treinos. <!-- STAT-10 -->
11. The app SHALL calcular todos os números da tela no domínio, testado sem a tela. <!-- STAT-11 -->

**Independent Test**: Com revisões conhecidas em dois decks, a tela mostra os totais, o acerto, os estados e a previsão esperados para "Todos os decks" e para cada deck.

---

### P1: Lembrete diário no Android ⭐ MVP

**User Story**: Como estudante, quero um aviso no celular no horário que escolher quando ainda não estudei, para não perder o dia.

**Why P1**: É o pedido de lembrete.

**Acceptance Criteria**:

1. WHERE o app roda no Android the app SHALL mostrar em Configurações o item "Lembrete diário" com um interruptor e o horário, desligado e com 20:00 na primeira vez. <!-- LEMB-01 -->
2. WHERE o app roda no Windows the app SHALL não mostrar o item "Lembrete diário". <!-- LEMB-02 -->
3. WHEN a usuária liga o lembrete THEN o app SHALL pedir a permissão de notificação do Android e, concedida, agendar o aviso diário no horário escolhido. <!-- LEMB-03 -->
4. IF a usuária nega a permissão de notificação THEN o app SHALL deixar o interruptor desligado e mostrar "Sem permissão de notificação. Libere nas configurações do Android.". <!-- LEMB-04 -->
5. WHEN a usuária escolhe outro horário THEN o app SHALL gravar o horário e reagendar o aviso para ele. <!-- LEMB-05 -->
6. WHEN a usuária desliga o lembrete THEN o app SHALL cancelar o aviso agendado. <!-- LEMB-06 -->
7. WHEN chega o horário e o dia de hoje não foi estudado no aparelho THEN o app SHALL mostrar a notificação com o título "Diving Down" e o texto "Você ainda não estudou japonês hoje.". <!-- LEMB-07 -->
8. IF o dia de hoje já foi estudado THEN o app SHALL não mostrar a notificação de hoje e SHALL manter a de amanhã. <!-- LEMB-08 -->
9. WHEN a usuária toca a notificação THEN o app SHALL abrir no Início. <!-- LEMB-09 -->
10. WHEN o aparelho reinicia com o lembrete ligado THEN o app SHALL manter o aviso diário agendado. <!-- LEMB-10 -->
11. The app SHALL guardar no aparelho se o lembrete está ligado e o horário, e mantê-los depois de fechar o app. <!-- LEMB-11 -->

**Independent Test**: Liga o lembrete para daqui a 2 minutos sem estudar: a notificação aparece; estuda e reagenda: no mesmo dia não aparece.

---

## Edge Cases

- WHEN não há nenhum estudo gravado THEN o app SHALL mostrar a sequência 0, recorde 0, o gráfico com 30 barras vazias e o acerto como "—". <!-- STAT-12 -->
- WHEN um deck não tem cartões THEN o app SHALL mostrar 0 novos, 0 aprendendo e 0 maduros para ele. <!-- STAT-13 -->
- IF um dia do gráfico não tem respostas THEN o app SHALL mostrar a barra vazia e, ao tocar, "0 respostas" sem porcentagem. <!-- STAT-14 -->
- IF o deck escolhido no seletor é apagado THEN o app SHALL voltar para "Todos os decks" ao abrir a tela de novo. <!-- STAT-15 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| SEQ-01 | P1: Sequência de dias | Design | Pending |
| SEQ-02 | P1: Sequência de dias | Design | Pending |
| SEQ-03 | P1: Sequência de dias | Design | Pending |
| SEQ-04 | P1: Sequência de dias | Design | Pending |
| SEQ-05 | P1: Sequência de dias | Design | Pending |
| SEQ-06 | P1: Sequência de dias | Design | Pending |
| SEQ-07 | P1: Sequência de dias | Design | Pending |
| SEQ-08 | P1: Sequência de dias | Design | Pending |
| SEQ-09 | P1: Sequência de dias | Design | Pending |
| SEQ-10 | P1: Sequência de dias | Design | Pending |
| STAT-01 | P1: Tela de estatísticas | Design | Pending |
| STAT-02 | P1: Tela de estatísticas | Design | Pending |
| STAT-03 | P1: Tela de estatísticas | Design | Pending |
| STAT-04 | P1: Tela de estatísticas | Design | Pending |
| STAT-05 | P1: Tela de estatísticas | Design | Pending |
| STAT-06 | P1: Tela de estatísticas | Design | Pending |
| STAT-07 | P1: Tela de estatísticas | Design | Pending |
| STAT-08 | P1: Tela de estatísticas | Design | Pending |
| STAT-09 | P1: Tela de estatísticas | Design | Pending |
| STAT-10 | P1: Tela de estatísticas | Design | Pending |
| STAT-11 | P1: Tela de estatísticas | Design | Pending |
| STAT-12 | P1: Tela de estatísticas | Design | Pending |
| STAT-13 | P1: Tela de estatísticas | Design | Pending |
| STAT-14 | P1: Tela de estatísticas | Design | Pending |
| STAT-15 | P1: Tela de estatísticas | Design | Pending |
| LEMB-01 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-02 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-03 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-04 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-05 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-06 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-07 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-08 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-09 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-10 | P1: Lembrete diário no Android | Design | Pending |
| LEMB-11 | P1: Lembrete diário no Android | Design | Pending |

**Coverage:** 36 total, 0 mapped to tasks.

---

## Implicit-requirement dimensions

| Dimension | Resolution |
| --------- | ---------- |
| Input validation & bounds | Horário de 00:00 a 23:59 escolhido pelo seletor do sistema (LEMB-05) |
| Failure / partial-failure states | Permissão negada (LEMB-04) |
| Idempotency / retry / duplicate handling | Várias atividades no mesmo dia gravam um só dia estudado (SEQ-01); reagendar troca o aviso, não soma (LEMB-05) |
| Auth boundaries & rate limits | N/A because o app é de uso pessoal e offline |
| Concurrency / ordering | N/A because as gravações são locais e sequenciais |
| Data lifecycle / expiry | Dias estudados ficam no aparelho; não saem na exportação (Out of Scope) |
| Observability | N/A because o app não tem servidor |
| External-dependency failure | Notificações do Android; reinício do aparelho (LEMB-10) |
| State-transition integrity | Lembrete ligado/desligado (LEMB-03, LEMB-06) |

## Sources

- `context.md` - decisões da usuária nas rodadas 1 e 2.
- `.specs/STATE.md` Handoff - roteiro: "Estatísticas e lembrete".

## Success Criteria

- [ ] A usuária vê a sequência no Início todo dia e abre as estatísticas com um toque.
- [ ] No celular, o lembrete aparece no horário só nos dias sem estudo.
