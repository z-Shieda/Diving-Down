# 005 — Conteúdo pronto Specification

**Approved**: 2026-11-12 - user: "spec aprovada"

## Problem Statement

A usuária começa o japonês e precisa ler kana e reconhecer os kanji mais comuns antes de avançar nas lições. Hoje ela teria de montar esses decks à mão, cartão por cartão. As 30 lições da 003 cobrem 300 palavras e acabam rápido.

## Goals

- [ ] Adicionar com um toque decks prontos de hiragana, katakana e kanji básicos, e estudá-los na revisão diária
- [ ] Ter mais 30 lições (31 a 60) na tela Lições, offline

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Conteúdo de inglês | Não marcado na resposta sobre conteúdo; fica para depois |
| Treino de escrita dos kana e kanji | Feature 007 (escrita com caneta) |
| Áudio e pronúncia | O app ainda não toca mídia (como na 003) |
| Atualizar um deck já adicionado quando o catálogo mudar | O deck adicionado é da usuária; ela pode apagar e adicionar de novo |
| Listas JLPT oficiais | Não existe lista oficial desde 2010; a ordem vem da frequência do KANJIDIC e do JMdict |
| Baixar conteúdo da internet | Tudo vem embutido no app (AD-002) |

---

## Assumptions & Open Questions

Respostas de 2026-11-12 — user: "Kana (hiragana e katakana), Kanji básicos, Mais lições de japonês", "Catálogo para adicionar (Recomendado)", "2 decks completos (Recomendado)", "100 mais frequentes (Recomendado)", "Continua a lista (Recomendado)", "Mostra \"Já adicionado\" (Recomendado)". Detalhes em `context.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Conteúdo | Kana, kanji básicos e mais lições de japonês | Resposta sobre conteúdo | y |
| Como chega | Tela "Conteúdo pronto" com "Adicionar"; nada aparece sem a usuária pedir | Resposta "Catálogo para adicionar (Recomendado)" | y |
| Kana | Decks "Hiragana" e "Katakana", 104 cartões cada (46 básicos, 25 com ゛゜, 33 combinações); frente kana, verso romaji | Resposta "2 decks completos (Recomendado)" | y |
| Kanji | Deck "Kanji básicos" com os 100 kanji mais frequentes do KANJIDIC; verso com significado em português, leituras on e kun e uma palavra de exemplo | Resposta "100 mais frequentes (Recomendado)" | y |
| Segundo pacote | Lições 31 a 60, palavras 301 a 600 por frequência, depois da lição 30 na tela Lições | Resposta "Continua a lista (Recomendado)" | y |
| Deck já adicionado | "Já adicionado" enquanto o deck existir; apagado, volta "Adicionar" | Resposta "Mostra \"Já adicionado\" (Recomendado)" | y |
| Onde fica o catálogo | Um botão "Conteúdo pronto" na lista de decks, ao lado de "Importar" | É onde os decks nascem hoje | y - user: "spec aprovada" |
| Ordem dos cartões de kana | Ordem do quadro (あいうえお, かきくけこ…), depois ゛゜, depois combinações; a ordem é a de chegada dos cartões novos | É a ordem em que se aprende | y - user: "spec aprovada" |
| Romaji dos kana | Estilo de digitação da 003 (し = "shi", ち = "chi", つ = "tsu", ふ = "fu", を = "wo", ん = "n") | Mesma regra das lições (READ-05) | y - user: "spec aprovada" |
| Ordem dos kanji | Do mais frequente para o menos frequente | Os mais úteis chegam primeiro | y - user: "spec aprovada" |
| Significado dos kanji em português | Do KANJIDIC quando houver; senão, escrito na montagem a partir do inglês, como as traduções da 003 | O KANJIDIC não tem português para todos | y - user: "spec aprovada" |
| Palavras do pacote 2 | Não repetem nenhuma palavra do pacote 1 | Senão a usuária estuda a mesma palavra duas vezes | y |
| Nome repetido | Se a usuária já tem um deck com o mesmo nome (criado por ela), o adicionado recebe " (cópia)", como na importação (001) | Regra de nome livre que já existe | y |
| Créditos | KANJIDIC (EDRDG, CC BY-SA 4.0) entra na tela de créditos | Exigência da licença | y |
| Limite de novos | 20 por dia em cada deck adicionado, como todo deck novo (NEW-01) | Regra existente | y |
| Falha ao adicionar | Tudo ou nada, numa transação | Como a importação (AD-007) | y |
| Concorrência, login, dependência externa, observabilidade | N/A because conteúdo embutido, offline, um aparelho, sem conta | — | y |

**Open questions:** none - all resolved or logged above. Os padrões do agente foram confirmados na aprovação, user: "spec aprovada".

---

## User Stories

### P1: Catálogo de conteúdo pronto ⭐ MVP

**User Story**: Como estudante, quero ver os decks prontos e adicionar os que quero, para começar a estudar sem montar cartões.

**Why P1**: É a porta de entrada de todo o conteúdo novo de decks.

**Acceptance Criteria**:

1. WHEN a usuária toca em "Conteúdo pronto" na lista de decks THEN o sistema SHALL mostrar os decks "Hiragana", "Katakana" e "Kanji básicos", cada um com o número de cartões e uma frase dizendo o que ensina  <!-- CAT-01 -->
2. WHEN a usuária toca em "Adicionar" num deck do catálogo THEN o sistema SHALL criar um deck dela com todos os cartões do catálogo, na ordem do catálogo, e mostrar "Deck adicionado: <nome>"  <!-- CAT-02 -->
3. WHILE um deck adicionado do catálogo existe, the system SHALL mostrar "Já adicionado" no lugar de "Adicionar" para esse item, sem deixar adicionar de novo  <!-- CAT-03 -->
4. WHEN a usuária apaga um deck que veio do catálogo THEN o sistema SHALL mostrar "Adicionar" de novo nesse item  <!-- CAT-04 -->
5. WHEN a usuária renomeia um deck que veio do catálogo THEN o sistema SHALL continuar mostrando "Já adicionado" nesse item  <!-- CAT-05 -->
6. IF a usuária já tem um deck criado por ela com o mesmo nome THEN o sistema SHALL adicionar o deck do catálogo com " (cópia)" no nome  <!-- CAT-06 -->
7. IF adicionar falha no meio THEN o sistema SHALL não criar o deck nem nenhum cartão  <!-- CAT-07 -->
8. The system SHALL criar os decks do catálogo com idioma japonês e limite de 20 cartões novos por dia  <!-- CAT-08 -->
9. WHILE o aparelho está sem internet, the system SHALL mostrar e adicionar os decks do catálogo normalmente  <!-- CAT-09 -->

**Independent Test**: Em modo avião, abrir "Conteúdo pronto", adicionar "Hiragana", ver "Já adicionado", abrir o deck com 104 cartões; apagar o deck e ver "Adicionar" de novo.

---

### P1: Decks de kana ⭐ MVP

**User Story**: Como estudante, quero decks de hiragana e katakana completos, para aprender a ler os dois alfabetos.

**Why P1**: Sem ler kana, o resto do japonês fica preso ao romaji.

**Acceptance Criteria**:

1. The system SHALL ter no deck "Hiragana" exatamente 104 cartões: os 46 básicos (あ a ん), os 25 com ゛ e ゜ (が a ぽ) e as 33 combinações (きゃ a ぴょ)  <!-- KANA-01 -->
2. The system SHALL ter no deck "Katakana" os 104 equivalentes em katakana (ア a ン, ガ a ポ, キャ a ピョ)  <!-- KANA-02 -->
3. The system SHALL mostrar em cada cartão de kana o kana na frente e o romaji no verso, no estilo de digitação: し = "shi", ち = "chi", つ = "tsu", ふ = "fu", を = "wo", ん = "n", しゃ = "sha", じゃ = "ja"  <!-- KANA-03 -->
4. The system SHALL ordenar os cartões de kana pelo quadro (あいうえお, かきくけこ…), depois os com ゛ e ゜, depois as combinações; essa é a ordem em que os cartões novos chegam à revisão, e a revisão embaralha os cartões do dia (002), user: "Manter embaralhado (Recomendado)"  <!-- KANA-04 -->
5. The system SHALL não mostrar linha de leitura nos cartões de kana  <!-- KANA-05 -->

**Independent Test**: Adicionar "Hiragana", revisar: os cartões do primeiro dia são os 20 primeiros do quadro (あ a と), em ordem aleatória, e あ tem verso "a"; contar 104 cartões; o cartão し tem verso "shi".

---

### P1: Deck de kanji básicos ⭐ MVP

**User Story**: Como estudante, quero os 100 kanji mais comuns com significado, leitura e exemplo, para reconhecê-los nas palavras.

**Why P1**: Os kanji frequentes aparecem em quase toda frase.

**Acceptance Criteria**:

1. The system SHALL ter no deck "Kanji básicos" exatamente 100 cartões, os 100 kanji de maior frequência do KANJIDIC, do mais frequente para o menos frequente  <!-- KANJI-01 -->
2. The system SHALL mostrar na frente de cada cartão de kanji só o kanji  <!-- KANJI-02 -->
3. The system SHALL mostrar no verso o significado em português, as leituras on (katakana) e kun (hiragana) e uma palavra de exemplo com kana e tradução, por exemplo 日 → "dia; sol", "ニチ、ジツ", "ひ、か", "今日 (きょう) hoje" (exemplo de 日 aprovado em 2026-11-12, user: "Tudo aprovado, monta um APK pra eu instalar no meu celular e me manda o download"; ver context.md)  <!-- KANJI-03 -->
4. The system SHALL ter em todo cartão de kanji um significado em português não vazio e pelo menos uma leitura  <!-- KANJI-04 -->

**Independent Test**: Adicionar "Kanji básicos", revisar o primeiro cartão, mostrar o verso e ver significado, leituras e exemplo.

---

### P1: Segundo pacote de lições ⭐ MVP

**User Story**: Como estudante que terminou as primeiras lições, quero mais lições no mesmo formato.

**Why P1**: As 30 lições da 003 acabam em poucas semanas.

**Acceptance Criteria**:

1. WHEN a usuária abre "Lições" THEN o sistema SHALL mostrar as lições 31 a 60 depois da lição 30 e antes das lições importadas  <!-- PACK2-01 -->
2. The system SHALL ter em cada lição de 31 a 60 exatamente 10 palavras, com escrita, kana, tradução, frase de exemplo e tradução da frase, no formato da 003  <!-- PACK2-02 -->
3. The system SHALL não repetir nas lições 31 a 60 nenhuma palavra (mesma escrita e mesmo kana) das lições 1 a 30  <!-- PACK2-03 -->
4. The system SHALL ordenar as palavras de 31 a 60 por frequência de uso, da mais frequente para a menos frequente dentro do pacote 2; palavras frequentes que o pacote 1 tinha descartado abrem o pacote 2, user: "Tudo aprovado, monta um APK pra eu instalar no meu celular e me manda o download"  <!-- PACK2-04 -->
5. WHEN a usuária já concluiu lições de 1 a 30 THEN o sistema SHALL mantê-las concluídas depois da atualização  <!-- PACK2-05 -->

**Independent Test**: Abrir "Lições", rolar até a 31, abrir, ver 10 palavras com exemplo; concluir a lição 31 e vê-la marcada; a lição 1 continua concluída.

---

## Edge Cases

1. WHEN a usuária abre a tela de créditos THEN o sistema SHALL listar KANJIDIC (EDRDG) com a licença CC BY-SA 4.0, além de JMdict e Tatoeba  <!-- CRED-01 -->
2. The system SHALL mostrar todos os textos novos em português e inglês (AD-005)  <!-- CRED-02 -->

Regras que continuam valendo: tema escuro nas telas novas (THEME-05), telas a 360 px de largura, revisão e agenda (002), romaji na revisão (READ-06 da 003).

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| CAT-01 | P1: Catálogo | Phase 3 (T10, T11) | Implemented |
| CAT-02 | P1: Catálogo | Phase 1 (T03), Phase 3 (T10) | Implemented |
| CAT-03 | P1: Catálogo | Phase 1 (T01, T03), Phase 3 (T10) | Implemented |
| CAT-04 | P1: Catálogo | Phase 1 (T01, T03), Phase 3 (T11) | Implemented |
| CAT-05 | P1: Catálogo | Phase 1 (T01, T03), Phase 3 (T11) | Implemented |
| CAT-06 | P1: Catálogo | Phase 1 (T03), Phase 3 (T10) | Implemented |
| CAT-07 | P1: Catálogo | Phase 1 (T03), Phase 3 (T10) | Implemented |
| CAT-08 | P1: Catálogo | Phase 1 (T03) | Implemented |
| CAT-09 | P1: Catálogo | Design | Pending |
| KANA-01 | P1: Decks de kana | Phase 2 (T06) | Implemented |
| KANA-02 | P1: Decks de kana | Phase 2 (T06) | Implemented |
| KANA-03 | P1: Decks de kana | Phase 1 (T02, T06) | Implemented |
| KANA-04 | P1: Decks de kana | Phase 2 (T06) | Implemented |
| KANA-05 | P1: Decks de kana | Phase 1 (T02), Phase 3 (T14) | Implemented |
| KANJI-01 | P1: Kanji básicos | Phase 2 (T06) | Implemented |
| KANJI-02 | P1: Kanji básicos | Phase 1 (T02, T06) | Implemented |
| KANJI-03 | P1: Kanji básicos | Phase 1 (T02, T06), Phase 3 (T14) | Implemented |
| KANJI-04 | P1: Kanji básicos | Phase 2 (T06) | Implemented |
| PACK2-01 | P1: Segundo pacote | Phase 1 (T04), Phase 3 (T12) | Implemented |
| PACK2-02 | P1: Segundo pacote | Phase 2 (T08) | Implemented |
| PACK2-03 | P1: Segundo pacote | Phase 2 (T07, T08) | Implemented |
| PACK2-04 | P1: Segundo pacote | Phase 2 (T07, T08) | Implemented |
| PACK2-05 | P1: Segundo pacote | Phase 1 (T04), Phase 3 (T12) | Implemented |
| CRED-01 | Edge Cases | Phase 3 (T13) | Implemented |
| CRED-02 | Edge Cases | Phase 3 (T09) | Implemented |

**Coverage:** 25 total, 0 mapped to tasks, 25 unmapped ⚠️ (tarefas ainda não escritas)

---

## Sources

- `.specs/STATE.md` AD-002, AD-003, AD-005, AD-007 - offline, arquivo aberto, traduções, SQLite
- `.specs/features/003-licoes-guiadas/spec.md` - formato de lição, romaji (READ-05), fontes JMdict e Tatoeba
- `.specs/features/005-conteudo-pronto/context.md` - respostas da usuária de 2026-11-12
- KANJIDIC2 (EDRDG, CC BY-SA 4.0) - kanji, frequência, leituras e significados

---

## Success Criteria

- [ ] Do zero ao primeiro cartão de hiragana em menos de 30 segundos, offline
- [ ] 60 lições disponíveis, sem palavra repetida entre os pacotes
