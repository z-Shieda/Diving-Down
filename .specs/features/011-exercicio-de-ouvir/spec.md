# 011 Exercício de ouvir Specification

**Approved**: 2026-11-22 - user: "Ok, tudo certo."

## Problem Statement

O app já fala as palavras (009) e ouve a pronúncia (010), mas não treina entender o japonês de ouvido. A usuária quer uma rodada em que o app fala uma palavra de um deck e ela escolhe o significado, e quer que isso conte na revisão espaçada dos cartões que estão na data.

## Goals

- [ ] Uma rodada de 10 palavras de um deck, em que a usuária ouve cada palavra e escolhe o significado entre 4 opções.
- [ ] Cartões na data de revisão recebem "Bom" ao acertar e "De novo" ao errar; os outros cartões não mudam a agenda.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Escolher a escrita em vez do significado | Decidido na discussão, user: "Escolher o significado (Recomendado)" |
| Digitar o que ouviu | É a 013 (digitar a leitura) |
| Frases inteiras para ouvir | O pedido é de palavras dos decks |
| Voz embutida / voz nova | A voz é a do sistema (AD-009) |
| Estatísticas da rodada além do resultado no fim | É a 012 |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Palavras elegíveis | As mesmas da Rodada de fala (`CardService.speakableCards`): cartões com texto japonês que a voz consegue falar | Reaproveita a regra da 010; "De um deck, como a fala (Recomendado)" | y |
| Ordem dos cartões | Primeiro os cartões na data (sorteados entre eles), depois outros elegíveis sorteados até 10 | "Só os da data contam (Recomendado)" | y |
| As 4 opções | O verso do cartão certo + 3 versos diferentes sorteados de outros cartões do mesmo deck, em ordem sorteada | Quiz de 4 opções como nas lições (003) | y |
| Deck com menos de 4 versos diferentes | Mostra só as opções que existem (mínimo 2) | Igual à limitação conhecida da 003 | y |
| Velocidade lenta | Botão "Ouvir devagar" fala a mesma palavra com velocidade de 0,5 da normal | "Quantas quiser (Recomendado)" inclui a opção lenta | y |
| A palavra escrita | Só aparece depois de responder, junto com a leitura e o significado certo | Senão a rodada vira leitura, não escuta | y |
| Resultado | No fim: "N de 10 acertos" e a lista das palavras erradas | Igual ao resultado do quiz de kana (008) | y |
| Sair no meio | Sai sem confirmação; as revisões já respondidas ficam gravadas | Cada resposta grava na hora, como a revisão normal | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Rodada de ouvir ⭐ MVP

**User Story**: Como estudante, quero ouvir palavras de um deck e escolher o significado, para treinar entender japonês de ouvido.

**Why P1**: É o pedido da feature.

**Acceptance Criteria**:

1. WHEN a usuária toca "Rodada de ouvir" nas ações de um deck THEN o app SHALL abrir a rodada com até 10 cartões elegíveis desse deck, sem repetir cartão. <!-- OUVIR-01 -->
2. The app SHALL montar a rodada primeiro com os cartões do deck que estão na data de revisão e completar com outros cartões elegíveis do deck até 10. <!-- OUVIR-02 -->
3. WHEN uma palavra aparece na rodada THEN o app SHALL falá-la uma vez com a voz do sistema, sem mostrar a escrita. <!-- OUVIR-03 -->
4. The app SHALL mostrar "Palavra N de T" na rodada, com N a palavra atual e T o total da rodada. <!-- OUVIR-04 -->
5. WHEN a usuária toca "Ouvir de novo" THEN o app SHALL falar a palavra de novo, sem limite de vezes. <!-- OUVIR-05 -->
6. WHEN a usuária toca "Ouvir devagar" THEN o app SHALL falar a palavra com velocidade de 0,5 da normal. <!-- OUVIR-06 -->
7. The app SHALL mostrar 4 opções de significado: o verso do cartão certo e 3 versos diferentes de outros cartões do deck, em ordem sorteada. <!-- OUVIR-07 -->
8. WHEN a usuária toca a opção certa THEN o app SHALL marcá-la em verde e mostrar a palavra escrita, a leitura e o significado. <!-- OUVIR-08 -->
9. WHEN a usuária toca uma opção errada THEN o app SHALL marcá-la em vermelho, marcar a certa em verde e mostrar a palavra escrita, a leitura e o significado. <!-- OUVIR-09 -->
10. WHILE a resposta da palavra atual está marcada o app SHALL ignorar toques nas outras opções. <!-- OUVIR-10 -->
11. WHEN a usuária toca "Continuar" depois de responder THEN o app SHALL ir para a próxima palavra. <!-- OUVIR-11 -->
12. WHEN a usuária responde a última palavra e toca "Continuar" THEN o app SHALL mostrar "N de T acertos" e a lista das palavras erradas com o significado de cada uma. <!-- OUVIR-12 -->

**Independent Test**: No deck Lições de japonês, abrir "Rodada de ouvir", ouvir a palavra, tocar "Ouvir de novo" e "Ouvir devagar", escolher uma opção e ver a marca verde/vermelha e a palavra escrita; terminar as 10 e ver o resultado.

---

### P1: Vale na revisão espaçada ⭐ MVP

**User Story**: Como estudante, quero que a rodada de ouvir conte na agenda dos cartões que estão na data, para não precisar revisá-los de novo no mesmo dia.

**Why P1**: Decisão da usuária, user: "Conta na agenda".

**Acceptance Criteria**:

1. WHEN a usuária acerta um cartão que estava na data de revisão THEN o app SHALL gravar uma revisão "Bom" desse cartão, como na revisão normal. <!-- OUVIR-13 -->
2. WHEN a usuária erra um cartão que estava na data de revisão THEN o app SHALL gravar uma revisão "De novo" desse cartão, como na revisão normal. <!-- OUVIR-14 -->
3. WHEN a usuária responde um cartão que não estava na data de revisão THEN o app SHALL não gravar revisão nem mudar a agenda desse cartão. <!-- OUVIR-15 -->
4. WHEN a usuária sai da rodada antes do fim THEN o app SHALL manter as revisões já gravadas e não gravar as palavras não respondidas. <!-- OUVIR-16 -->
5. WHEN uma revisão é gravada pela rodada de ouvir THEN o app SHALL contá-la na revisão de hoje do Início, como a revisão normal. <!-- OUVIR-17 -->

**Independent Test**: Com 3 cartões do deck para hoje, fazer a rodada acertando 2 e errando 1: os 2 somem de "para hoje" com a próxima data de "Bom", o errado volta como "De novo", e os outros 7 cartões continuam com a mesma data.

---

### P1: Entradas da rodada ⭐ MVP

**User Story**: Como estudante, quero abrir a rodada de ouvir pelo deck e pelo Início, como a Rodada de fala.

**Why P1**: Decisão da usuária, user: "Junto da Rodada de fala (Recomendado)".

**Acceptance Criteria**:

1. The app SHALL mostrar "Rodada de ouvir" nas ações do deck, junto da "Rodada de fala". <!-- OUVIR-18 -->
2. The app SHALL mostrar o atalho "Ouvir" nas atividades do Início, no Windows e no Android. <!-- OUVIR-19 -->
3. WHEN a usuária toca o atalho "Ouvir" no Início THEN o app SHALL pedir o deck, como o atalho da Rodada de fala, e abrir a rodada desse deck. <!-- OUVIR-20 -->
4. WHILE o app roda no Android o Início SHALL mostrar os atalhos de atividades em 3 linhas de 2 e "Meus decks" sem rolar em 390×844. <!-- OUVIR-21 -->
5. The app SHALL ter todo texto novo da rodada em português e inglês. <!-- OUVIR-22 -->

**Independent Test**: No Início, tocar "Ouvir", escolher um deck e cair na rodada; nas ações de um deck, ver "Rodada de ouvir" ao lado de "Rodada de fala".

---

## Edge Cases

- IF o deck não tem cartão elegível THEN o app SHALL mostrar "Este deck não tem palavras para ouvir." e não abrir a rodada. <!-- EDGE-01 -->
- IF o deck tem menos de 4 versos diferentes THEN o app SHALL mostrar só as opções que existem, no mínimo 2. <!-- EDGE-02 -->
- IF o deck tem só um verso diferente entre os elegíveis THEN o app SHALL mostrar "Este deck precisa de pelo menos 2 significados diferentes." e não abrir a rodada. <!-- EDGE-03 -->
- IF a voz japonesa não está instalada THEN o app SHALL mostrar o aviso de voz da 009 e não abrir a rodada. <!-- EDGE-04 -->
- WHEN o deck tem menos de 10 cartões elegíveis THEN o app SHALL fazer a rodada com todos eles. <!-- EDGE-05 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| OUVIR-01 | P1: Rodada de ouvir | Design | Done |
| OUVIR-02 | P1: Rodada de ouvir | Design | Done |
| OUVIR-03 | P1: Rodada de ouvir | Design | Done |
| OUVIR-04 | P1: Rodada de ouvir | Design | Done |
| OUVIR-05 | P1: Rodada de ouvir | Design | Done |
| OUVIR-06 | P1: Rodada de ouvir | Design | Done |
| OUVIR-07 | P1: Rodada de ouvir | Design | Done |
| OUVIR-08 | P1: Rodada de ouvir | Design | Done |
| OUVIR-09 | P1: Rodada de ouvir | Design | Done |
| OUVIR-10 | P1: Rodada de ouvir | Design | Done |
| OUVIR-11 | P1: Rodada de ouvir | Design | Done |
| OUVIR-12 | P1: Rodada de ouvir | Design | Done |
| OUVIR-13 | P1: Vale na revisão espaçada | Design | Done |
| OUVIR-14 | P1: Vale na revisão espaçada | Design | Done |
| OUVIR-15 | P1: Vale na revisão espaçada | Design | Done |
| OUVIR-16 | P1: Vale na revisão espaçada | Design | Done |
| OUVIR-17 | P1: Vale na revisão espaçada | Design | Done |
| OUVIR-18 | P1: Entradas da rodada | Design | Done |
| OUVIR-19 | P1: Entradas da rodada | Design | Done |
| OUVIR-20 | P1: Entradas da rodada | Design | Done |
| OUVIR-21 | P1: Entradas da rodada | Design | Done |
| OUVIR-22 | P1: Entradas da rodada | Design | Done |
| EDGE-01 | Edge Cases | Design | Done |
| EDGE-02 | Edge Cases | Design | Done |
| EDGE-03 | Edge Cases | Design | Done |
| EDGE-04 | Edge Cases | Design | Done |
| EDGE-05 | Edge Cases | Design | Done |

**Coverage:** 27 total, 0 mapped to tasks, 27 unmapped ⚠️

---

## Implicit-requirement dimensions

| Dimension | Requirement |
| --------- | ----------- |
| Input validation & bounds | OUVIR-01, EDGE-02, EDGE-03, EDGE-05 |
| Failure / partial-failure states | OUVIR-16, EDGE-04 |
| Idempotency / retry / duplicate handling | OUVIR-10 (uma resposta por palavra) |
| Auth boundaries & rate limits | N/A because o app é local e sem conta |
| Concurrency / ordering | OUVIR-10 |
| Data lifecycle / expiry | OUVIR-13 a OUVIR-15 (revisões gravadas como as da revisão normal) |
| Observability | N/A because o app não tem registro de uso |
| External-dependency failure | EDGE-04 (voz do sistema) |
| State-transition integrity | OUVIR-08 a OUVIR-12, OUVIR-15 |

## Sources

- `011-exercicio-de-ouvir/context.md` - decisões da usuária de 2026-11-22.
- Roteiro de 2026-11-12 em `.specs/STATE.md`.

---

## Success Criteria

- [ ] A usuária faz uma rodada de 10 palavras do deck Lições de japonês no Android e no Windows.
- [ ] Cartões da data respondidos na rodada não aparecem de novo em "para hoje", salvo os errados ("De novo").
