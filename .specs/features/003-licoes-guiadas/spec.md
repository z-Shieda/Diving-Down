# 003 — Lições guiadas Specification

**Approved**: 2026-11-11 - user: "Spec aprovada, pode continuar."

## Problem Statement

A usuária quer aprender palavras e expressões comuns do japonês, de uso prático, com exemplo, tradução, kanji e leitura, e treinar a leitura do kanji sem a romanização. Também quer transformar materiais de estudo, como PDFs de instituições, em atividades no app, usando a assinatura do Claude que já tem.

## Goals

- [ ] Estudar lições prontas, offline, com palavras comuns do japonês
- [ ] Esconder o romaji, e depois o kana, para treinar a leitura do kanji
- [ ] Gerar uma lição a partir de um PDF, de um tema ou do próprio progresso, com o Claude, e importá-la no app
- [ ] Ver as palavras estudadas voltarem na revisão diária

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Gerar lições dentro do app com IA (chave de API) | Substituído pelo botão que abre o Claude, user: "1-B, confirmo" |
| Copiar a lista Routledge / Kanshudo | Direitos autorais; o conteúdo vem de fontes abertas |
| Áudio e pronúncia | O app ainda não toca mídia |
| Exercício de digitar a leitura | Resposta 2A |
| Lições de inglês e português | O pedido é sobre japonês |
| Ler o PDF dentro do app | Quem lê o PDF é o Claude |

---

## Assumptions & Open Questions

Respostas de 2026-11-11 — user: "1-A 2-A 3_A 3-B ..." e user: "1-B, confirmo". Detalhes em `context.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Conteúdo | Pacote embutido, montado de fontes abertas por frequência de uso | Resposta 1A | y |
| Formato da lição | ~10 palavras; apresentação, exercício de escolher a tradução, palavras viram cartões | Resposta 2A | y |
| Leitura | Kanji, kana e romaji; opção esconde o romaji; outra esconde também o kana | Resposta 3A | y |
| Gerar lição | Botão copia um prompt pronto e abre o Claude; três prompts: PDF, tema, progresso | Ideia da usuária, resposta 1B | y |
| Fontes do conteúdo | JMdict (palavras e frequência), KANJIDIC (kanji), Tatoeba (frases), com tela de créditos | Licenças abertas que permitem o uso com atribuição | y |
| Traduções para o português | Escritas na montagem do pacote, a partir dos significados do JMdict; frases do Tatoeba quando houver tradução em português | O JMdict não tem português | y |
| Tamanho do primeiro pacote | 300 palavras e expressões, em 30 lições | Começo útil e revisável; mais pacotes depois | y |
| Romanização | Calculada do kana, estilo de digitação: とうきょう = "toukyou", せんせい = "sensei" | Igual ao que se digita no teclado japonês; sem acentos especiais | y |
| Exercício | 4 opções de tradução, as erradas tiradas de outras palavras da lição | Simples e sem digitação (2A) | y |
| Respostas do exercício | Acerto conta como "Bom" e erro como "Errei" na agenda | A palavra entra na revisão já com a primeira resposta | y |
| Onde os cartões ficam | Um deck "Lições de japonês" | Uma revisão diária só para o que veio das lições | y |
| Abrir o Claude | Link do claude.ai; abre o app do Claude quando o sistema encaminhar | Funciona no Android e no Windows | y |
| Concorrência | N/A because um único usuário em um aparelho por vez | — | y |
| Login, permissões, limites de uso | N/A because o app não tem conta; o Claude usa a conta da usuária no app dele | — | y |
| Dependência externa | Só ao tocar em "Gerar lição com Claude"; o resto é offline (AD-002) | — | y |
| Observabilidade | N/A because app local; erros aparecem na tela | — | y |
| Leitura no exercício | O exercício mostra escrita, kana e romaji conforme as opções de leitura (READ-01, READ-02), com toque para revelar (READ-03) | Escolha do Lote 3, aprovada em 2026-11-11, user: "Aprovo os três" | y |
| Momento da conclusão | A conclusão (EXE-05, SRS-11) é gravada na última resposta; o placar aparece no toque seguinte, em "Continuar" | Escolha do Lote 3, aprovada em 2026-11-11, user: "Aprovo os três" | y |
| Leitura na revisão | Na revisão, uma leitura que não é só kana (READ-06) aparece sempre, mesmo com as opções de leitura desligadas | Escolha do Lote 3, aprovada em 2026-11-11, user: "Aprovo os três" | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Lista de lições ⭐ MVP

**User Story**: Como estudante, quero ver as lições em ordem e saber quais já fiz, para seguir um caminho.

**Why P1**: É a entrada da feature.

**Acceptance Criteria**:

1. WHEN a usuária abre "Lições" THEN o sistema SHALL mostrar as lições do pacote em ordem, cada uma com título e número de palavras  <!-- LES-01 -->
2. The system SHALL mostrar as lições importadas depois das lições do pacote  <!-- LES-02 -->
3. WHEN uma lição foi concluída THEN o sistema SHALL marcá-la como concluída na lista  <!-- LES-03 -->
4. The system SHALL abrir as lições do pacote sem nenhuma conexão de rede  <!-- LES-04 -->
5. WHEN a usuária rola a lista de lições até o fim THEN o sistema SHALL mostrar a última lição inteira acima do botão "Gerar lição com Claude", também com a barra de navegação do sistema (achado do walk de 2026-11-11, user: "Botão cobre a última lição")  <!-- LES-05 -->

**Independent Test**: Em modo avião, abrir "Lições" e ver 30 lições em ordem; concluir a primeira e vê-la marcada.

---

### P1: Apresentação das palavras ⭐ MVP

**User Story**: Como estudante, quero ver cada palavra com uso, tradução, kanji e leitura, para entender antes de treinar.

**Why P1**: É o conteúdo da lição.

**Acceptance Criteria**:

1. WHEN a usuária abre uma lição THEN o sistema SHALL mostrar uma palavra por vez, com a escrita japonesa, o kana, o romaji, a tradução em português, uma frase de exemplo e a tradução da frase  <!-- WORD-01 -->
2. WHEN a palavra não tem kanji THEN o sistema SHALL mostrar o kana como escrita japonesa, sem repetir o kana  <!-- WORD-02 -->
3. WHEN a usuária toca em "Próxima" THEN o sistema SHALL mostrar a palavra seguinte  <!-- WORD-03 -->
4. WHEN a última palavra é mostrada e a usuária toca em "Próxima" THEN o sistema SHALL iniciar o exercício  <!-- WORD-04 -->

**Independent Test**: Abrir a lição 1 e ver, por exemplo, "今日", "きょう", "kyou", "hoje", uma frase e a tradução dela.

---

### P1: Esconder a leitura ⭐ MVP

**User Story**: Como estudante, quero esconder o romaji, e depois o kana, para treinar a leitura do kanji em japonês.

**Why P1**: Pedido explícito.

**Acceptance Criteria**:

1. WHEN a usuária desliga "Mostrar romaji" THEN o sistema SHALL esconder o romaji nas lições e na revisão  <!-- READ-01 -->
2. WHEN a usuária desliga "Mostrar kana" THEN o sistema SHALL esconder o kana e o romaji nas lições e na revisão  <!-- READ-02 -->
3. WHILE uma leitura está escondida o sistema SHALL mostrá-la quando a usuária toca na palavra  <!-- READ-03 -->
4. WHEN a usuária fecha e reabre o app THEN o sistema SHALL manter essas escolhas  <!-- READ-04 -->
5. The system SHALL calcular o romaji a partir do kana no estilo de digitação, como "toukyou" para とうきょう e "kitte" para きって; ん antes de vogal, de や行 ou de な行 vira "n'", como "kon'nichiha" para こんにちは e "don'na" para どんな, e antes de outra consoante vira "n", como "sanpo" para さんぽ (decisão de 2026-11-11, user: "kon'nichiha (Recomendado)")  <!-- READ-05 -->
6. WHEN um cartão tem a leitura só em kana THEN o sistema SHALL mostrar também o romaji na revisão, seguindo "Mostrar romaji"  <!-- READ-06 -->

**Independent Test**: Desligar "Mostrar romaji": a lição mostra só kanji e kana; tocar na palavra mostra o romaji; reabrir o app mantém a escolha.

---

### P1: Exercício ⭐ MVP

**User Story**: Como estudante, quero testar o que acabei de ver, para fixar.

**Why P1**: Resposta 2A.

**Acceptance Criteria**:

1. WHEN o exercício começa THEN o sistema SHALL perguntar cada palavra da lição uma vez, em ordem aleatória, com 4 opções de tradução  <!-- EXE-01 -->
2. The system SHALL tirar as 3 opções erradas das traduções de outras palavras da mesma lição, sem repetir opção  <!-- EXE-02 -->
3. WHEN a usuária escolhe a opção certa THEN o sistema SHALL marcar a opção como certa e mostrar a próxima palavra quando a usuária toca em "Continuar"; antes do toque a palavra e a marca ficam na tela (decisão de 2026-11-11, user: "Botão Continuar (Recomendado)")  <!-- EXE-03 -->
4. WHEN a usuária escolhe uma opção errada THEN o sistema SHALL marcar a escolhida como errada, mostrar a certa e mostrar a próxima palavra quando a usuária toca em "Continuar"; antes do toque a palavra e a marca ficam na tela (decisão de 2026-11-11, user: "Botão Continuar (Recomendado)")  <!-- EXE-04 -->
5. WHEN a última palavra é respondida THEN o sistema SHALL mostrar "Acertos: N, Erros: M" e marcar a lição como concluída  <!-- EXE-05 -->
6. IF a lição tem menos de 4 palavras THEN o sistema SHALL mostrar todas as traduções da lição como opções  <!-- EXE-06 -->

**Independent Test**: Fazer o exercício da lição 1, errar uma, e terminar com "Acertos: 9, Erros: 1".

---

### P1: Palavras na revisão ⭐ MVP

**User Story**: Como estudante, quero que as palavras da lição voltem na revisão diária, para não esquecer.

**Why P1**: Liga a lição à agenda da 002.

**Acceptance Criteria**:

1. WHEN a lição é concluída THEN o sistema SHALL criar no deck "Lições de japonês" um cartão por palavra, com a escrita japonesa na frente, a tradução no verso e o kana na leitura  <!-- SRS-11 -->
2. WHEN a lição é concluída THEN o sistema SHALL gravar a resposta do exercício de cada palavra como revisão, acerto como "Bom" e erro como "Errei"  <!-- SRS-12 -->
3. IF o deck "Lições de japonês" não existe THEN o sistema SHALL criá-lo com idioma Japonês  <!-- SRS-13 -->
4. IF a palavra já tem cartão nesse deck THEN o sistema SHALL não criar outro cartão e SHALL gravar a revisão no cartão existente  <!-- SRS-14 -->
5. WHEN a usuária sai da lição antes do fim do exercício THEN o sistema SHALL não criar cartões e não marcar a lição como concluída  <!-- SRS-15 -->

**Independent Test**: Concluir a lição 1 e ver o deck "Lições de japonês" com 10 cartões e a agenda de cada um conforme a resposta.

---

### P1: Gerar lição com o Claude ⭐ MVP

**User Story**: Como estudante, quero criar lições a partir de um PDF, de um tema ou do meu progresso, usando o Claude, para estudar o que eu preciso.

**Why P1**: Ideia da usuária, resposta 1B.

**Acceptance Criteria**:

1. WHEN a usuária toca em "Gerar lição com Claude" THEN o sistema SHALL oferecer "A partir de um PDF", "Sobre um tema" e "A partir do meu progresso"  <!-- GEN-01 -->
2. WHEN a usuária escolhe uma opção THEN o sistema SHALL copiar o prompt dessa opção para a área de transferência e abrir o Claude  <!-- GEN-02 -->
3. The system SHALL incluir em cada prompt as regras da lição e o formato exato do arquivo de lição, pedindo que o Claude entregue um arquivo para baixar  <!-- GEN-03 -->
4. WHEN o prompt é copiado THEN o sistema SHALL mostrar "Prompt copiado. Cole no Claude e anexe o seu material."  <!-- GEN-04 -->
5. IF o Claude não pode ser aberto THEN o sistema SHALL manter o prompt copiado e mostrar "Não foi possível abrir o Claude. O prompt está copiado."  <!-- GEN-05 -->
6. WHEN a usuária escolhe "A partir do meu progresso" THEN o sistema SHALL pedir no prompt que o Claude priorize as palavras com mais erros no arquivo exportado que a usuária anexar  <!-- GEN-06 -->

**Independent Test**: Tocar em "Gerar lição com Claude" → "Sobre um tema": o prompt está na área de transferência e o Claude abre.

---

### P1: Importar uma lição ⭐ MVP

**User Story**: Como estudante, quero importar a lição que o Claude gerou, para estudá-la como as outras.

**Why P1**: Fecha o ciclo do botão.

**Acceptance Criteria**:

1. WHEN a usuária importa um arquivo de lição válido em "Importar" THEN o sistema SHALL adicionar a lição ao fim da lista de lições  <!-- LFILE-01 -->
2. IF o arquivo de lição está fora do formato THEN o sistema SHALL recusar, mostrar "Arquivo inválido: <motivo>" e não alterar nenhum dado  <!-- LFILE-02 -->
3. IF uma palavra do arquivo não tem escrita japonesa, kana ou tradução THEN o sistema SHALL recusar o arquivo inteiro e dizer o número da palavra  <!-- LFILE-03 -->
4. IF já existe uma lição com o mesmo título THEN o sistema SHALL usar as regras EXP-04 e EXP-05 de "(cópia)"  <!-- LFILE-04 -->
5. WHEN a usuária importa um arquivo de deck (`.json` de deck ou `.apkg`) THEN o sistema SHALL importar como antes  <!-- LFILE-05 -->

**Independent Test**: Importar um arquivo de lição com 10 palavras e vê-lo no fim da lista; importar um com uma palavra sem tradução e ver a recusa.

---

### P2: Créditos das fontes

**User Story**: Como usuária, quero saber de onde vem o conteúdo, para respeitar as licenças.

**Why P2**: As licenças pedem atribuição.

**Acceptance Criteria**:

1. WHEN a usuária abre "Créditos" nas configurações THEN o sistema SHALL mostrar o nome, a licença e o site de cada fonte do pacote  <!-- CRED-01 -->

---

## Edge Cases

Já cobertos acima: palavra sem kanji (WORD-02), lição com menos de 4 palavras (EXE-06), sair no meio (SRS-15), palavra repetida (SRS-14), arquivo inválido (LFILE-02, LFILE-03), Claude indisponível (GEN-05).

Regras que continuam valendo: todo texto novo em português e inglês (AD-005), tema escuro nas telas novas (THEME-05), as telas funcionam a 360 px de largura.

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| LES-01 | P1: Lista | Phase 4 (T13) | Implemented |
| LES-02 | P1: Lista | Phase 4 (T13) | Implemented |
| LES-03 | P1: Lista | Phase 5 (T15) | Implemented |
| LES-04 | P1: Lista | Phase 2 (T06) | Implemented |
| LES-05 | P1: Lista | Correção pós-walk | Implemented |
| WORD-01 | P1: Apresentação | Phase 4 (T14) | Implemented |
| WORD-02 | P1: Apresentação | Phase 4 (T14) | Implemented |
| WORD-03 | P1: Apresentação | Phase 4 (T14) | Implemented |
| WORD-04 | P1: Apresentação | Phase 5 (T15) | Implemented |
| READ-01 | P1: Leitura | Phase 5 (T16) | Implemented |
| READ-02 | P1: Leitura | Phase 5 (T16) | Implemented |
| READ-03 | P1: Leitura | Phase 4 (T14) | Implemented |
| READ-04 | P1: Leitura | Phase 4 (T12) | Implemented |
| READ-05 | P1: Leitura | Phase 1 (T01) | Implemented |
| READ-06 | P1: Leitura | Phase 5 (T16) | Implemented |
| EXE-01 | P1: Exercício | Phase 5 (T15) | Implemented |
| EXE-02 | P1: Exercício | Phase 3 (T07) | Implemented |
| EXE-03 | P1: Exercício | Phase 5 (T15) | Implemented |
| EXE-04 | P1: Exercício | Phase 5 (T15) | Implemented |
| EXE-05 | P1: Exercício | Phase 5 (T15) | Implemented |
| EXE-06 | P1: Exercício | Phase 3 (T07) | Implemented |
| SRS-11 | P1: Revisão | Phase 5 (T15) | Implemented |
| SRS-12 | P1: Revisão | Phase 3 (T08) | Implemented |
| SRS-13 | P1: Revisão | Phase 3 (T08) | Implemented |
| SRS-14 | P1: Revisão | Phase 3 (T08) | Implemented |
| SRS-15 | P1: Revisão | Phase 5 (T15) | Implemented |
| GEN-01 | P1: Gerar | Phase 5 (T17) | Implemented |
| GEN-02 | P1: Gerar | Phase 5 (T17) | Implemented |
| GEN-03 | P1: Gerar | Phase 3 (T10) | Implemented |
| GEN-04 | P1: Gerar | Phase 5 (T17) | Implemented |
| GEN-05 | P1: Gerar | Phase 5 (T17) | Implemented |
| GEN-06 | P1: Gerar | Phase 3 (T10) | Implemented |
| LFILE-01 | P1: Importar | Phase 5 (T18) | Implemented |
| LFILE-02 | P1: Importar | Phase 5 (T18) | Implemented |
| LFILE-03 | P1: Importar | Phase 5 (T18) | Implemented |
| LFILE-04 | P1: Importar | Phase 3 (T09) | Implemented |
| LFILE-05 | P1: Importar | Phase 5 (T18) | Implemented |
| CRED-01 | P2: Créditos | Phase 5 (T18) | Implemented |

**Coverage:** 38 total, 38 mapped to tasks (LES-05 entrou depois do walk, com a correção).

---

## Sources

- Pedido e respostas da usuária em 2026-11-11, registrados em `context.md`
- Spec 002 (agenda, AD-008) e spec 006 (Importar)
- JMdict, KANJIDIC (EDRDG) e Tatoeba, como fontes de conteúdo; licenças conferidas no Design

---

## Success Criteria

- [ ] Concluir a lição 1 offline e ver as 10 palavras na revisão do dia seguinte
- [ ] Estudar uma lição com o romaji escondido
- [ ] Gerar uma lição a partir do PDF da TUFS com o Claude e importá-la
