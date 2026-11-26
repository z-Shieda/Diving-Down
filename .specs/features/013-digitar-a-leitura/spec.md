# 013 Digitar a leitura Specification

**Approved**: 2026-11-24 - user: "Sim"

## Problem Statement

O app treina reconhecer o significado (revisão, lições, ouvir) e a pronúncia (fala), mas não treina lembrar como se lê uma palavra escrita com kanji. A usuária quer uma rodada em que vê a palavra e digita a leitura, com o romaji virando kana como num teclado japonês, e quer que isso conte na revisão espaçada dos cartões que estão na data.

## Goals

- [ ] Uma rodada de até 10 palavras com kanji de um deck, em que a usuária digita a leitura e o app confere contra a leitura em kana do cartão.
- [ ] Cartões na data recebem "Bom" ao acertar e "De novo" ao errar; os outros só contam como dia estudado.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Digitar dentro da revisão normal | User: "Rodada de 10 (Recomendado)" |
| Cartões só em kana | User: "Palavras com kanji (Recomendado)" |
| Aceitar vogal longa errada ("tokyo" para とうきょう) | User: "Mesma leitura em kana (Recomendado)" |
| Segunda tentativa | User: "Mostra e segue (Recomendado)" |
| Conversão de kana para kanji (como um IME completo) | A resposta é a leitura, só kana |
| Estatísticas próprias da rodada | A 012 já conta as respostas da agenda |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Cartões elegíveis | Do deck em japonês, com pelo menos uma revisão (como a rodada de ouvir), frente com pelo menos um kanji e leitura só de kana depois de tirar separadores; kanji do catálogo usam as leituras on e kun do KANJIDIC | Igual à regra de cartões da rodada de ouvir (011) + decisão "Palavras com kanji" | y |
| Leituras aceitas de um cartão | A leitura dividida em `、` `。` `・` `,` `/` `;` e espaços; cada parte sem `.` e `-` (okurigana do KANJIDIC: `た.べる` vale `たべる`); on em katakana vira hiragana | "Qualquer uma vale (Recomendado)" | y |
| Ordem | Primeiro os cartões na data, sorteados, depois os outros elegíveis sorteados até 10 | Igual à rodada de ouvir (OUVIR-02) | y |
| Conversão de romaji | Estilo de teclado japonês: sílabas Hepburn e Kunrei (shi/si, chi/ti, tsu/tu, fu/hu, ji/zi, sha/sya), `nn` e `n'` = ん, `n` antes de consoante que não seja y = ん, consoante dobrada = っ + sílaba, `-` = ー, `xa`/`la` etc. = kana pequeno; o que ainda não forma sílaba fica como digitado | Igual ao IME japonês e ao romaji das lições (READ-05) | y |
| `n` no fim | Ao conferir, um `n` sozinho no fim vira ん | O IME faz o mesmo ao confirmar | y |
| Comparação | Kana da resposta e da leitura em hiragana, sem espaços; igual = certo | "Mesma leitura em kana (Recomendado)" | y |
| Resultado | "N de T acertos" e a lista das palavras erradas com a leitura | Igual à rodada de ouvir | y |
| Sair no meio | Sem confirmação; respostas já dadas ficam gravadas | Igual à rodada de ouvir | y |
| Botões do deck | Um botão "Atividades" com menu no lugar dos botões separados de fala e de ouvir; tocar no nome do deck abre o deck (AD-014) | User: "Um botão Atividades (Recomendado)" | y |
| Atalho no Início | 7º atalho "Digitar" depois de "Ouvir"; no celular 2-2-2-1 e "Meus decks" pode ficar abaixo da dobra (substitui o OUVIR-21) | User: "7º atalho, 4 linhas (Recomendado)" | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Rodada de digitar ⭐ MVP

**User Story**: Como estudante, quero ver uma palavra com kanji e digitar como se lê, para fixar a leitura.

**Why P1**: É o pedido da feature.

**Acceptance Criteria**:

1. WHEN a usuária toca "Rodada de digitar" num deck em japonês THEN o app SHALL abrir a rodada com até 10 cartões elegíveis desse deck, sem repetir cartão. <!-- DIG-01 -->
2. The app SHALL considerar elegível o cartão do deck com pelo menos uma revisão, com pelo menos um kanji na frente e com pelo menos uma leitura aceita só de kana. <!-- DIG-02 -->
3. The app SHALL montar a rodada primeiro com os cartões elegíveis que estão na data de revisão e completar com os outros elegíveis até 10. <!-- DIG-03 -->
4. WHEN uma palavra aparece THEN o app SHALL mostrar a frente do cartão e "Palavra N de T", sem a leitura nem o significado. <!-- DIG-04 -->
5. WHEN a usuária digita romaji no campo THEN o app SHALL trocar cada sílaba completa por hiragana na hora ("ka" → か, "kya" → きゃ, "kka" → っか, "nn" → ん, "-" → ー) e deixar como digitado o que ainda não forma sílaba. <!-- DIG-05 -->
6. WHEN a usuária digita kana direto (teclado japonês) THEN o app SHALL manter o kana como foi digitado. <!-- DIG-06 -->
7. WHEN a usuária toca "Conferir" ou aperta Enter THEN o app SHALL dar a resposta como certa quando o kana digitado, em hiragana e sem espaços, é igual a uma das leituras aceitas do cartão. <!-- DIG-07 -->
8. IF a resposta termina com um "n" sozinho THEN o app SHALL tratá-lo como ん ao conferir. <!-- DIG-08 -->
9. WHEN a resposta está certa THEN o app SHALL marcá-la em verde e mostrar as leituras aceitas, o significado e "Continuar". <!-- DIG-09 -->
10. WHEN a resposta está errada THEN o app SHALL marcá-la em vermelho e mostrar o que foi digitado, as leituras aceitas, o significado e "Continuar". <!-- DIG-10 -->
11. WHEN a usuária toca "Não sei" THEN o app SHALL contar a palavra como errada e mostrar as leituras aceitas, o significado e "Continuar". <!-- DIG-11 -->
12. WHILE o campo está vazio the app SHALL deixar "Conferir" desativado. <!-- DIG-12 -->
13. WHEN a usuária toca "Continuar" THEN o app SHALL mostrar a próxima palavra com o campo vazio, ou o resultado depois da última. <!-- DIG-13 -->
14. WHEN a rodada termina THEN o app SHALL mostrar "N de T acertos" e a lista das palavras erradas com as leituras aceitas. <!-- DIG-14 -->
15. WHEN a usuária sai no meio da rodada THEN o app SHALL fechar sem confirmação e manter gravadas as respostas já dadas. <!-- DIG-15 -->

**Independent Test**: Num deck com 今日 (きょう) revisado, digitar "kyou" mostra きょう no campo, "Conferir" dá certo; digitar "kyo" dá errado e mostra きょう.

---

### P1: Vale na revisão espaçada ⭐ MVP

**User Story**: Como estudante, quero que acertar a leitura de um cartão que está na data conte na agenda.

**Why P1**: Decisão "Como a de ouvir (Recomendado)".

**Acceptance Criteria**:

1. WHEN a usuária acerta um cartão que está na data THEN o app SHALL gravar uma revisão "Bom" desse cartão. <!-- DIG-16 -->
2. WHEN a usuária erra ou toca "Não sei" num cartão que está na data THEN o app SHALL gravar uma revisão "De novo" desse cartão. <!-- DIG-17 -->
3. WHEN a usuária responde um cartão fora da data THEN o app SHALL não gravar revisão e SHALL gravar o dia como estudado. <!-- DIG-18 -->

**Independent Test**: Com um cartão na data e outro fora, acertar os dois grava uma revisão "Bom" só no da data e o dia aparece como estudado.

---

### P1: Entradas da rodada ⭐ MVP

**User Story**: Como estudante, quero abrir a rodada pelo deck e pelo Início.

**Why P1**: Decisão "Rodada de 10 (Recomendado)" com atalho no Início.

**Acceptance Criteria**:

1. WHERE o deck é em japonês the app SHALL mostrar na linha do deck, na lista de decks, um botão "Atividades" que abre um menu com "Rodada de fala", "Rodada de ouvir" e "Rodada de digitar", e cada item abre a sua rodada; os botões separados de fala e de ouvir saem da linha (AD-014). <!-- DIG-19 -->
2. IF o deck não tem cartões elegíveis THEN o app SHALL mostrar "Este deck não tem palavras com kanji já revisadas para digitar." e não abrir a rodada. <!-- DIG-20 -->
3. WHEN a usuária toca o atalho "Digitar" no Início THEN o app SHALL pedir o deck em japonês (ou usar o único que existir) e abrir a rodada dele. <!-- DIG-21 -->
4. IF não existe deck em japonês THEN o atalho "Digitar" SHALL mostrar "Crie ou importe um deck em japonês para usar a rodada de digitar.". <!-- DIG-22 -->
5. WHILE o app roda no Android o Início SHALL mostrar os 7 atalhos de atividades em 4 linhas, 2-2-2-1. <!-- DIG-23 -->
6. The app SHALL ter todos os textos novos em português e inglês. <!-- DIG-24 -->
7. WHERE o app roda no Windows the Início SHALL mostrar os 7 atalhos sem quebrar nenhuma palavra do nome no meio, em janelas de 1280×720 e de 1920×1080; quando não couberem numa linha, em 2 linhas (4 e 3). <!-- DIG-29 -->

**Independent Test**: Pelo atalho "Digitar" com dois decks em japonês, escolher um abre a rodada dele.

---

## Edge Cases

- WHEN o deck tem menos de 10 cartões elegíveis THEN o app SHALL montar a rodada com todos eles e mostrar "Palavra N de T" com T igual a esse número. <!-- DIG-25 -->
- WHEN um kanji do catálogo tem várias leituras THEN o app SHALL aceitar qualquer uma e mostrar todas na correção. <!-- DIG-26 -->
- IF a resposta usa katakana e a leitura está em hiragana (ou o contrário) THEN o app SHALL dar como certa quando o kana é o mesmo. <!-- DIG-27 -->
- WHEN a resposta tem a vogal longa faltando ("kyo" para きょう) THEN o app SHALL dar como errada. <!-- DIG-28 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| DIG-01 | P1: Rodada de digitar | Design | Pending |
| DIG-02 | P1: Rodada de digitar | Design | Pending |
| DIG-03 | P1: Rodada de digitar | Design | Pending |
| DIG-04 | P1: Rodada de digitar | Design | Pending |
| DIG-05 | P1: Rodada de digitar | Design | Pending |
| DIG-06 | P1: Rodada de digitar | Design | Pending |
| DIG-07 | P1: Rodada de digitar | Design | Pending |
| DIG-08 | P1: Rodada de digitar | Design | Pending |
| DIG-09 | P1: Rodada de digitar | Design | Pending |
| DIG-10 | P1: Rodada de digitar | Design | Pending |
| DIG-11 | P1: Rodada de digitar | Design | Pending |
| DIG-12 | P1: Rodada de digitar | Design | Pending |
| DIG-13 | P1: Rodada de digitar | Design | Pending |
| DIG-14 | P1: Rodada de digitar | Design | Pending |
| DIG-15 | P1: Rodada de digitar | Design | Pending |
| DIG-16 | P1: Vale na revisão espaçada | Design | Pending |
| DIG-17 | P1: Vale na revisão espaçada | Design | Pending |
| DIG-18 | P1: Vale na revisão espaçada | Design | Pending |
| DIG-19 | P1: Entradas da rodada | Design | Pending |
| DIG-20 | P1: Entradas da rodada | Design | Pending |
| DIG-21 | P1: Entradas da rodada | Design | Pending |
| DIG-22 | P1: Entradas da rodada | Design | Pending |
| DIG-23 | P1: Entradas da rodada | Design | Pending |
| DIG-24 | P1: Entradas da rodada | Design | Pending |
| DIG-25 | Edge | Design | Pending |
| DIG-26 | Edge | Design | Pending |
| DIG-27 | Edge | Design | Pending |
| DIG-28 | Edge | Design | Pending |
| DIG-29 | P1: Entradas da rodada | Design | Pending |

**Coverage:** 29 total, 0 mapped to tasks.

---

## Implicit-requirement dimensions

| Dimension | Resolution |
| --------- | ---------- |
| Input validation & bounds | Campo vazio desativa "Conferir" (DIG-12); romaji incompleto fica como digitado (DIG-05) |
| Failure / partial-failure states | Deck sem elegíveis (DIG-20); sem deck em japonês (DIG-22) |
| Idempotency / retry / duplicate handling | Uma resposta por palavra; sem segunda tentativa (Out of Scope) |
| Auth boundaries & rate limits | N/A because o app é de uso pessoal e offline |
| Concurrency / ordering | Ordem da rodada (DIG-03) |
| Data lifecycle / expiry | Revisões e dia estudado gravados na hora (DIG-15..18) |
| Observability | N/A because o app não tem servidor |
| External-dependency failure | N/A because a rodada é toda offline (teclado do sistema) |
| State-transition integrity | Pergunta → conferida → próxima → resultado (DIG-07, DIG-13, DIG-14) |

## Sources

- `context.md` - decisões da usuária nas rodadas 1 e 2.
- `.specs/STATE.md` Handoff - roteiro aprovado: "Digitar a leitura".
- `.specs/features/011-exercicio-de-ouvir/spec.md` - regras de rodada, agenda e atalho reaproveitadas.

## Success Criteria

- [ ] A usuária completa uma rodada de 10 palavras digitando em romaji sem trocar de teclado.
- [ ] Os cartões na data respondidos na rodada mudam de data como na revisão.
