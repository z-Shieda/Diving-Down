# 006 — Importar do Anki Specification

**Approved**: 2026-11-10 - user: "Aceito todas."

## Problem Statement

A usuária quer estudar com uma base de conhecimento maior do que a que digita à mão. Decks do Anki já existem em grande número, e ela tem o próprio progresso guardado lá. A 006 faz o app ler arquivos `.apkg`, com os cartões e o histórico.

## Goals

- [ ] Importar `All Decks.apkg` e estudar os 101 cartões em 3 decks
- [ ] Manter o progresso: as revisões do Anki alimentam a agenda do app
- [ ] Abrir tanto arquivos do Anki atual quanto decks compartilhados em formato antigo

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Áudio e imagens nos cartões | O app ainda não mostra mídia (Spec 001) |
| Exportar para o Anki | Fora do pedido |
| Importar texto simples do Anki | Resposta 1A |
| Cartões de lacuna (cloze) | Precisam de um tipo de cartão que o app não tem |
| Suspender cartões | O app não tem suspensão |
| Etiquetas (tags) do Anki | Fora do pedido |
| Manter as datas exatas calculadas pelo Anki | Resposta 2A da segunda rodada |

---

## Assumptions & Open Questions

Respostas de 2026-11-10 — user: "Todas aprovadas." e user: "1A 2A Pode fazer do jeito q vc falou". Detalhes em `context.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| O que importar | Arquivos `.apkg` | Formato dos decks compartilhados | y |
| Histórico | Importado quando o arquivo tiver | O progresso não se perde | y |
| Campos | A usuária escolhe Frente, Verso e Leitura, vendo um exemplo | Cada deck tem campos próprios | y |
| Subdecks | Cada subdeck com cartões vira um deck | Mantém a ordem de estudo e um limite por deck | y |
| Datas da agenda | Recalculadas pelo SM-2 a partir do histórico | Mesmo mecanismo da 002 (AD-008) | y |
| Áudio e imagens | Ignorados | O app não mostra mídia | y |
| HTML nos campos | Vira texto simples | O app só mostra texto | y |
| Idioma do deck | Escolhido na importação, um para todo o arquivo | O Anki não informa o idioma | y |
| Cartões de uma mesma nota | Entra um por nota, com o histórico do primeiro | O app tem um cartão por item | y |
| Cloze | Ignorado, com aviso da quantidade | O app não tem lacunas | y |
| Revisões em deck filtrado | Entram como treino | Não refletem a agenda normal | y |
| Cartões suspensos | Entram normalmente | O app não tem suspensão | y |
| Importar o mesmo deck de novo | Regra atual: "(cópia)" | EXP-04 e EXP-05 | y |
| Campos sugeridos | 1º campo Frente, 2º Verso, 3º Leitura, se existir | Corresponde à sugestão aceita para o arquivo da usuária | y |
| "Nenhum" nos três seletores e seletor do Android sem filtro de tipo | Mantidos como implementados | user delegated: "2 e 3 tanto faz, pode fazer o que voce achar melhor, nao tem problema." | y |
| Tamanho máximo do arquivo | Sem limite no MVP | Uso pessoal | y |
| Concorrência | N/A because um único usuário em um aparelho por vez | — | y |
| Login, permissões, limites de uso | N/A because app pessoal sem conta | — | y |
| Dependência externa | N/A because o arquivo é lido no aparelho, sem rede (AD-002) | — | y |
| Observabilidade | N/A because app local; erros aparecem na tela | — | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Abrir um arquivo do Anki ⭐ MVP

**User Story**: Como estudante, quero abrir um `.apkg`, para usar decks prontos e os meus do Anki.

**Why P1**: É a entrada da feature.

**Acceptance Criteria**:

1. WHEN a usuária escolhe um arquivo `.apkg` em "Importar" THEN o sistema SHALL mostrar a tela de importação do Anki  <!-- ANKI-01 -->
2. WHEN o arquivo tem `collection.anki21b` THEN o sistema SHALL ler os dados desse banco comprimido  <!-- ANKI-02 -->
3. WHEN o arquivo não tem `collection.anki21b` e tem `collection.anki21` THEN o sistema SHALL ler os dados desse banco  <!-- ANKI-03 -->
4. WHEN o arquivo tem só `collection.anki2` THEN o sistema SHALL ler os dados desse banco  <!-- ANKI-04 -->
5. IF o arquivo não é um `.apkg` válido THEN o sistema SHALL recusar, mostrar "Arquivo inválido: <motivo>" e não alterar nenhum dado  <!-- ANKI-05 -->
6. IF o arquivo não tem nenhum cartão importável THEN o sistema SHALL recusar, mostrar "Arquivo inválido: nenhum cartão para importar" e não alterar nenhum dado  <!-- ANKI-06 -->
7. WHEN a usuária escolhe um arquivo `.json` em "Importar" THEN o sistema SHALL importar como antes  <!-- ANKI-07 -->

**Independent Test**: Tocar em "Importar", escolher `All Decks.apkg` e ver a tela de importação; escolher um arquivo que não é do Anki e ver a recusa.

---

### P1: Escolher os campos ⭐ MVP

**User Story**: Como estudante, quero dizer qual campo do Anki vira Frente, Verso e Leitura, para os cartões ficarem certos.

**Why P1**: Cada deck do Anki tem campos diferentes.

**Acceptance Criteria**:

1. WHEN a tela de importação abre THEN o sistema SHALL mostrar, para cada tipo de nota com cartões importáveis, o nome de cada campo e o texto dele na primeira nota  <!-- MAP-01 -->
2. WHEN a tela de importação abre THEN o sistema SHALL sugerir o 1º campo como Frente, o 2º como Verso e o 3º, se existir, como Leitura  <!-- MAP-02 -->
3. WHEN a usuária confirma a importação THEN o sistema SHALL preencher Frente, Verso e Leitura de cada cartão com os campos escolhidos  <!-- MAP-03 -->
4. WHEN a usuária escolhe "Nenhum" para Leitura THEN o sistema SHALL importar os cartões sem leitura  <!-- MAP-04 -->
5. IF Frente ou Verso não têm campo escolhido THEN o sistema SHALL recusar e mostrar "Escolha os campos de Frente e Verso."  <!-- MAP-05 -->
6. IF nenhum idioma foi escolhido THEN o sistema SHALL recusar e mostrar "Escolha o idioma do deck."  <!-- MAP-06 -->
7. WHEN a usuária cancela a tela de importação THEN o sistema SHALL não alterar nenhum dado  <!-- MAP-07 -->

**Independent Test**: Abrir `All Decks.apkg`, ver "Kana: あ", manter a sugestão, escolher Japonês e confirmar; um cartão mostra Frente "あ" e Verso "a".

---

### P1: Limpar o conteúdo ⭐ MVP

**User Story**: Como estudante, quero ver só o texto dos cartões, sem códigos, para estudar sem ruído.

**Why P1**: 71 das 101 notas do arquivo da usuária têm HTML.

**Acceptance Criteria**:

1. WHEN um campo tem marcações HTML THEN o sistema SHALL gravar só o texto delas, com `<br>` e `<div>` virando quebra de linha  <!-- CONT-01 -->
2. WHEN um campo tem entidades HTML THEN o sistema SHALL gravar o caractere correspondente, como `&nbsp;` virando espaço e `&amp;` virando "&"  <!-- CONT-02 -->
3. WHEN um campo tem `[sound:...]` ou `<img ...>` THEN o sistema SHALL remover essas referências  <!-- CONT-03 -->
4. The system SHALL preservar caracteres Unicode dos campos, como "あ" e "漢字"  <!-- CONT-04 -->
5. IF, depois da limpeza, a Frente ou o Verso de uma nota ficam vazios THEN o sistema SHALL ignorar essa nota e contá-la como ignorada  <!-- CONT-05 -->
6. IF uma nota é de um tipo cloze THEN o sistema SHALL ignorar essa nota e contá-la como ignorada  <!-- CONT-06 -->
7. WHEN uma nota tem mais de um cartão THEN o sistema SHALL criar um único cartão no app  <!-- CONT-07 -->

**Independent Test**: Importar um arquivo com campo `Find the capital \n<u>A</u> in あ.` e ver "A" sem o sublinhado em código.

---

### P1: Criar os decks ⭐ MVP

**User Story**: Como estudante, quero os subdecks do Anki como decks separados, para manter minha ordem de estudo.

**Why P1**: Resposta 1A.

**Acceptance Criteria**:

1. WHEN o arquivo tem subdecks THEN o sistema SHALL criar um deck no app para cada deck do Anki que tem cartões  <!-- SUB-01 -->
2. The system SHALL nomear o deck com o caminho completo do Anki, separado por " - ", como "Tofugu Hiragana Anki Deck - 1: Hiragana"  <!-- SUB-02 -->
3. IF um deck do Anki não tem cartões THEN o sistema SHALL não criar esse deck  <!-- SUB-03 -->
4. IF o nome do deck já existe THEN o sistema SHALL usar as regras EXP-04 e EXP-05 de "(cópia)"  <!-- SUB-04 -->
5. The system SHALL manter nos cartões importados a ordem de criação das notas do Anki  <!-- SUB-05 -->
6. IF um cartão está em deck filtrado THEN o sistema SHALL colocá-lo no deck de origem  <!-- SUB-06 -->

**Independent Test**: Importar `All Decks.apkg` e ver 3 decks, com 46, 25 e 30 cartões, sem "Default" e sem o deck pai vazio.

---

### P1: Trazer o histórico ⭐ MVP

**User Story**: Como estudante, quero que meu progresso do Anki conte, para não recomeçar do zero.

**Why P1**: Resposta 2A.

**Acceptance Criteria**:

1. WHEN uma revisão do Anki tem resposta 1, 2, 3 ou 4 THEN o sistema SHALL gravá-la como "Errei", "Difícil", "Bom" ou "Fácil", com a data e hora dela  <!-- HIS-01 -->
2. IF a revisão foi feita em deck filtrado THEN o sistema SHALL gravá-la marcada como treino  <!-- HIS-02 -->
3. IF a revisão do Anki tem resposta 0 THEN o sistema SHALL não gravá-la  <!-- HIS-03 -->
4. WHEN a nota tem mais de um cartão THEN o sistema SHALL importar só as revisões do primeiro cartão  <!-- HIS-04 -->
5. WHEN a importação termina THEN o sistema SHALL calcular a agenda dos cartões a partir das revisões importadas  <!-- HIS-05 -->
6. WHILE um cartão importado não tem revisão que conte o sistema SHALL tratá-lo como novo  <!-- HIS-06 -->

**Independent Test**: Importar `All Decks.apkg` e ver 237 revisões gravadas, 12 delas como treino.

---

### P1: Concluir a importação ⭐ MVP

**User Story**: Como estudante, quero saber o que entrou, para confiar no resultado.

**Why P1**: Importação grande não pode ficar pela metade.

**Acceptance Criteria**:

1. IF ocorre um erro durante a gravação THEN o sistema SHALL desfazer a importação inteira e não alterar nenhum dado  <!-- IMP-01 -->
2. WHILE a importação está em andamento o sistema SHALL mostrar um indicador de progresso e impedir uma segunda importação  <!-- IMP-02 -->
3. WHEN a importação termina THEN o sistema SHALL mostrar "Importados: N cartões em M decks. Ignorados: K." e os decks novos na lista, no singular quando N ou M é 1 ("1 cartão", "1 deck")  <!-- IMP-03; singular pedido em 2026-11-11 - user: "Pode ajustar o plural." -->
4. The system SHALL importar sem nenhuma conexão de rede  <!-- IMP-04 -->

**Independent Test**: Em modo avião, importar `All Decks.apkg` e ver "Importados: 101 cartões em 3 decks. Ignorados: 0."

---

## Edge Cases

Já cobertos acima: arquivo inválido (ANKI-05), sem cartões (ANKI-06), campo vazio depois da limpeza (CONT-05), cloze (CONT-06), nome repetido (SUB-04), resposta 0 (HIS-03), cancelar (MAP-07).

Regras que continuam valendo: todo texto novo em português e inglês (AD-005), tema escuro nas telas novas (THEME-05), limite de novos padrão 20 em cada deck importado (NEW-01).

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| ANKI-01 | P1: Abrir | Phase 3 (T10) | Implemented |
| ANKI-02 | P1: Abrir | Phase 1 (T02) | Implemented |
| ANKI-03 | P1: Abrir | Phase 1 (T03) | Implemented |
| ANKI-04 | P1: Abrir | Phase 1 (T03) | Implemented |
| ANKI-05 | P1: Abrir | Phase 3 (T10) | Implemented |
| ANKI-06 | P1: Abrir | Phase 3 (T10) | Implemented |
| ANKI-07 | P1: Abrir | Phase 3 (T10) | Implemented |
| MAP-01 | P1: Campos | Phase 3 (T11) | Implemented |
| MAP-02 | P1: Campos | Phase 3 (T11) | Implemented |
| MAP-03 | P1: Campos | Phase 3 (T11) | Implemented |
| MAP-04 | P1: Campos | Phase 3 (T11) | Implemented |
| MAP-05 | P1: Campos | Phase 3 (T11) | Implemented |
| MAP-06 | P1: Campos | Phase 3 (T11) | Implemented |
| MAP-07 | P1: Campos | Phase 3 (T11) | Implemented |
| CONT-01 | P1: Conteúdo | Phase 1 (T01) | Implemented |
| CONT-02 | P1: Conteúdo | Phase 1 (T01) | Implemented |
| CONT-03 | P1: Conteúdo | Phase 1 (T01) | Implemented |
| CONT-04 | P1: Conteúdo | Phase 1 (T01) | Implemented |
| CONT-05 | P1: Conteúdo | Phase 2 (T06) | Implemented |
| CONT-06 | P1: Conteúdo | Phase 2 (T06) | Implemented |
| CONT-07 | P1: Conteúdo | Phase 2 (T06) | Implemented |
| SUB-01 | P1: Decks | Phase 2 (T06) | Implemented |
| SUB-02 | P1: Decks | Phase 2 (T06) | Implemented |
| SUB-03 | P1: Decks | Phase 2 (T06) | Implemented |
| SUB-04 | P1: Decks | Phase 2 (T06) | Implemented |
| SUB-05 | P1: Decks | Phase 2 (T06) | Implemented |
| SUB-06 | P1: Decks | Fix antes da verificação | Implemented |
| HIS-01 | P1: Histórico | Phase 2 (T07) | Implemented |
| HIS-02 | P1: Histórico | Phase 2 (T07) | Implemented |
| HIS-03 | P1: Histórico | Phase 2 (T07) | Implemented |
| HIS-04 | P1: Histórico | Phase 1 (T04) | Implemented |
| HIS-05 | P1: Histórico | Phase 2 (T07) | Implemented |
| HIS-06 | P1: Histórico | Phase 2 (T07) | Implemented |
| IMP-01 | P1: Concluir | Phase 2 (T08) | Implemented |
| IMP-02 | P1: Concluir | Phase 3 (T12) | Implemented |
| IMP-03 | P1: Concluir | Phase 3 (T12) | Implemented |
| IMP-04 | P1: Concluir | Walk (C36) | Implemented |

**Coverage:** 37 total, 0 mapped to tasks (tasks vêm depois da aprovação e do design).

---

## Sources

- Respostas da usuária em 2026-11-10, registradas em `context.md`
- Inspeção de `All Decks.apkg`, registrada em `context.md`
- Spec 001 (EXP-04, EXP-05) e spec 002 (agenda, AD-008)

---

## Success Criteria

- [ ] `All Decks.apkg` entra no app com 101 cartões em 3 decks e 237 revisões
- [ ] Um deck compartilhado em formato antigo também entra
- [ ] Os cartões importados aparecem em "Revisar" conforme a agenda
