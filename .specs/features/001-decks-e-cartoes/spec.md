# 001 — Decks e cartões Specification

**Approved**: 2026-11-09 - user: "Pode autorizar a spec."

## Problem Statement

A usuária quer criar o próprio material de estudo (foco em japonês, também inglês e português) e revisá-lo sem internet, no celular Android e no PC Windows. Esta feature é a base das outras: decks, cartões, revisão simples e um arquivo para levar os dados de um aparelho para o outro.

## Goals

- [ ] Criar um deck e adicionar cartões em japonês, inglês e português sem internet
- [ ] Fazer uma sessão de revisão completa e ter cada resposta gravada (base para a 002)
- [ ] Exportar um deck no Android e importá-lo no Windows (e o contrário) sem perder nada

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Repetição espaçada (SM-2/FSRS) | Spec 002 |
| Lições guiadas | Spec 003 |
| Sincronização automática, login | Spec 004 (AD-004) |
| Conteúdo pronto, importar do Anki | Specs 005 e 006 |
| Tela de escrita com caneta dentro do app | Spec 007 |
| Áudio e imagens nos cartões | Depois da 007 |
| iOS, macOS, Linux | Fora das plataformas-alvo (AD-001) |
| Editar e anotar PDF: páginas em branco ou por cima de um PDF existente, no estilo do Obsidian | Spec futura, pedida em 2026-11-09 - user: "futuramente preciso que no app tambem tenha uma parte onde o usuario pode editar PDF e efetuar anotações (Criando paginas em branco, ou em cima de um PDF ja existente), semelhante ao app Obsidian" |

---

## Assumptions & Open Questions

Q1–Q8, textos de erro e limite de tamanho: aceitos em 2026-11-09 — user: "siga todas as suas propostas".

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Q1. Campo de leitura/furigana no cartão (D2 diz que sim; o rascunho da 001 só tinha frente e verso) | Campo opcional "Leitura" além de frente e verso | Japonês é o foco; adicionar campo depois muda o formato do arquivo (AD-003) | y |
| Q2. Exportar leva só os cartões ou também o histórico de revisões? (a história P2 fala em "levar o progresso", o AC-6 fala em "deck idêntico") | Leva cartões e histórico de revisões | Sem o histórico, o export não serve de ponte até a 004 | y |
| Q3. Idioma do deck | Obrigatório, escolhido entre Japonês, Inglês e Português | Lista fechada evita "japones"/"Japonês" duplicados | y |
| Q4. Criar deck com nome que já existe (só a importação estava definida) | Recusar com mensagem | Nomes repetidos confundem; a importação continua criando "(cópia)" | y |
| Q5. Apagar e renomear deck (a regra de importação diz "a usuária apaga um dos dois", mas nenhuma história permite apagar deck) | Incluir apagar e renomear deck na P3 | Sem isso a regra do "(cópia)" não tem saída | y |
| Q6. Ordem dos cartões na revisão | Aleatória a cada sessão | Evita decorar pela posição | y |
| Q7. Apagar cartão ou deck | Pede confirmação e apaga também as revisões ligadas | Ação sem volta; revisões órfãs não servem para nada | y |
| Q8. Idioma da interface na primeira abertura | Idioma do sistema se for pt ou en; senão português | Funciona sem pedir nada no primeiro uso | y |
| Textos das mensagens de erro | Os textos citados nos critérios abaixo | Critério precisa de resultado exato para virar teste | y |
| Tamanho máximo de frente/verso | Sem limite no MVP | Uso pessoal; nada no pedido pede limite | y |
| Concorrência / ordem | N/A because um único usuário em um aparelho por vez; sincronização é a 004 | — | y |
| Login, permissões, limites de uso | N/A because app pessoal sem conta (D1) | — | y |
| Dependência externa | N/A because nada usa rede nesta feature (AD-002) | — | y |
| Observabilidade | N/A because app local de uma usuária; erros aparecem na tela | — | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Criar deck ⭐ MVP

**User Story**: Como estudante, quero criar um deck por idioma, para separar o que estudo.

**Why P1**: Sem deck não existe cartão.

**Acceptance Criteria**:

1. WHEN a usuária salva um deck com nome e idioma preenchidos THEN o sistema SHALL mostrar o deck na lista de decks  <!-- DECK-01 -->
2. IF o nome do deck está vazio ou só tem espaços THEN o sistema SHALL recusar e mostrar "O deck precisa de um nome."  <!-- DECK-02, era AC-2 -->
3. IF nenhum idioma foi escolhido THEN o sistema SHALL recusar e mostrar "Escolha o idioma do deck."  <!-- DECK-03, Q3 -->
4. IF já existe um deck com o mesmo nome THEN o sistema SHALL recusar e mostrar "Já existe um deck com esse nome."  <!-- DECK-04, Q4 -->
5. WHEN a lista de decks está vazia THEN o sistema SHALL mostrar "Nenhum deck ainda" e o botão de criar deck  <!-- DECK-05 -->

**Independent Test**: Abrir o app sem dados, criar "Japonês N5" com idioma Japonês e vê-lo na lista.

---

### P1: Adicionar cartões ⭐ MVP

**User Story**: Como estudante, quero adicionar cartões com frente, verso e leitura, para registrar vocabulário e frases.

**Why P1**: É o conteúdo do estudo.

**Acceptance Criteria**:

1. WHEN a usuária salva um cartão com frente e verso preenchidos THEN o sistema SHALL mostrá-lo na lista de cartões do deck  <!-- CARD-01 -->
2. IF a frente ou o verso está vazio ou só tem espaços THEN o sistema SHALL recusar e mostrar "Frente e verso são obrigatórios."  <!-- CARD-02, era AC-3 -->
3. WHEN a usuária salva um cartão com o campo Leitura vazio THEN o sistema SHALL aceitar o cartão  <!-- CARD-03, Q1 -->
4. The system SHALL gravar e exibir frente, verso e leitura com os mesmos caracteres digitados, em qualquer escrita Unicode (ex.: "ありがとう", "漢字", "coração")  <!-- CARD-04, era AC-4 -->
5. The system SHALL aceitar em todo campo de texto o texto vindo do teclado de escrita à mão do sistema operacional  <!-- CARD-05, era AC-8 -->

**Independent Test**: Criar o cartão frente "ありがとう", leitura "arigatou", verso "obrigado"; fechar e reabrir o app; o cartão aparece igual.

---

### P1: Revisar cartões ⭐ MVP

**User Story**: Como estudante, quero revisar os cartões de um deck e marcar "acertei" ou "errei", para praticar.

**Why P1**: É o uso principal do app.

**Acceptance Criteria**:

1. IF a usuária inicia a revisão de um deck sem cartões THEN o sistema SHALL não iniciar e mostrar "Este deck não tem cartões."  <!-- REV-01 -->
2. WHEN a usuária inicia a revisão THEN o sistema SHALL montar uma fila com todos os cartões do deck em ordem aleatória  <!-- REV-02, Q6 -->
3. WHEN a usuária marca "errei" THEN o sistema SHALL colocar o cartão no fim da fila da sessão atual  <!-- REV-03, era AC-5 -->
4. WHEN a usuária marca "acertei" THEN o sistema SHALL tirar o cartão da fila da sessão atual  <!-- REV-04 -->
5. WHEN a usuária marca "acertei" ou "errei" THEN o sistema SHALL gravar uma revisão com o cartão, o resultado e a data e hora  <!-- REV-05, necessário para a 002 -->
6. WHEN a fila fica vazia THEN o sistema SHALL encerrar a sessão e mostrar o total de acertos e de erros  <!-- REV-06 -->
7. IF a usuária sai da revisão antes do fim THEN o sistema SHALL manter gravadas as revisões já respondidas  <!-- REV-07 -->

**Independent Test**: Deck com 3 cartões; errar 1 e acertar 2; o errado volta antes do fim; ao acertar, a sessão fecha com "Acertos: 3, Erros: 1" e há 4 revisões gravadas.

---

### P1: Funcionar offline e guardar os dados ⭐ MVP

**User Story**: Como estudante, quero usar o app sem internet e encontrar tudo ao reabrir, para estudar em qualquer lugar.

**Why P1**: Princípio do projeto (AD-002).

**Acceptance Criteria**:

1. The system SHALL criar, editar, revisar, exportar e importar sem nenhuma conexão de rede  <!-- DATA-01, era AC-1 -->
2. WHEN a usuária fecha e reabre o app THEN o sistema SHALL mostrar os mesmos decks, cartões e revisões  <!-- DATA-02 -->

**Independent Test**: Em modo avião no Android e com a rede desligada no Windows, fazer o fluxo completo.

---

### P2: Exportar e importar deck

**User Story**: Como estudante, quero exportar e importar meus decks em arquivo, para levar o progresso do celular para o PC.

**Why P2**: Ponte entre aparelhos até a sincronização (004).

**Acceptance Criteria**:

1. WHEN a usuária exporta um deck THEN o sistema SHALL gerar um arquivo com a versão do formato, o nome, o idioma, os cartões e as revisões do deck  <!-- EXP-01, Q2 -->
2. WHEN a usuária importa um arquivo exportado pelo app THEN o sistema SHALL criar um deck com o mesmo nome, idioma, cartões e revisões do deck exportado  <!-- EXP-02, era AC-6 -->
3. IF o arquivo está corrompido, tem versão de formato desconhecida ou tem cartão sem frente ou verso THEN o sistema SHALL recusar a importação inteira, mostrar o motivo e não alterar nenhum dado  <!-- EXP-03, era AC-7 -->
4. WHEN a usuária importa um deck cujo nome já existe THEN o sistema SHALL criar um deck separado chamado "<nome> (cópia)" e não alterar o deck existente  <!-- EXP-04, era AC-10 -->
5. WHEN "<nome> (cópia)" também já existe THEN o sistema SHALL usar "<nome> (cópia 2)", "(cópia 3)" e assim por diante  <!-- EXP-05 -->

**Independent Test**: Exportar "Japonês N5" no Android, importar no Windows e comparar cartões e revisões.

---

### P3: Editar e apagar

**User Story**: Como estudante, quero editar e apagar cartões e decks, para corrigir erros.

**Why P3**: Útil, mas dá para estudar sem.

**Acceptance Criteria**:

1. WHEN a usuária salva a edição de um cartão THEN o sistema SHALL aplicar as mesmas regras de CARD-02  <!-- EDIT-01 -->
2. WHEN a usuária pede para apagar um cartão THEN o sistema SHALL pedir confirmação antes de apagar  <!-- EDIT-02, Q7 -->
3. WHEN a usuária confirma apagar um cartão THEN o sistema SHALL apagar o cartão e as revisões dele  <!-- EDIT-03, Q7 -->
4. WHEN a usuária renomeia um deck THEN o sistema SHALL aplicar as mesmas regras de DECK-02 e DECK-04  <!-- EDIT-04, Q5 -->
5. WHEN a usuária confirma apagar um deck THEN o sistema SHALL apagar o deck, os cartões e as revisões dele  <!-- EDIT-05, Q5 -->

---

### P2: Idioma da interface

**User Story**: Como usuária, quero escolher entre português e inglês na interface, para usar o app na língua que prefiro.

**Why P2**: Barato agora, caro depois (AD-005).

**Acceptance Criteria**:

1. WHEN a usuária escolhe português ou inglês nas configurações THEN o sistema SHALL mostrar todos os textos da interface nessa língua  <!-- UI-01, era AC-9 -->
2. WHEN o app abre pela primeira vez THEN o sistema SHALL usar o idioma do sistema operacional se for português ou inglês, e português nos outros casos  <!-- UI-02, Q8 -->

---

## Edge Cases

Já cobertos acima: nome vazio (DECK-02), deck vazio (REV-01), arquivo inválido (EXP-03), nome repetido na importação (EXP-04, EXP-05), sair no meio da revisão (REV-07).

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| DECK-01 | P1: Criar deck | Phase 2 (T04) | Implemented |
| DECK-02 | P1: Criar deck | Phase 2 (T04) | Implemented |
| DECK-03 | P1: Criar deck | Phase 2 (T04) | Implemented |
| DECK-04 | P1: Criar deck | Phase 2 (T04) | Implemented |
| DECK-05 | P1: Criar deck | Phase 4 (T14) | Implemented |
| CARD-01 | P1: Adicionar cartões | Phase 2 (T05) | Implemented |
| CARD-02 | P1: Adicionar cartões | Phase 2 (T05) | Implemented |
| CARD-03 | P1: Adicionar cartões | Phase 2 (T05) | Implemented |
| CARD-04 | P1: Adicionar cartões | Phase 2 (T05) | Implemented |
| CARD-05 | P1: Adicionar cartões | Walk Windows (C10) | Implemented |
| REV-01 | P1: Revisar cartões | Phase 2 (T06) | Implemented |
| REV-02 | P1: Revisar cartões | Phase 2 (T06) | Implemented |
| REV-03 | P1: Revisar cartões | Phase 2 (T06) | Implemented |
| REV-04 | P1: Revisar cartões | Phase 2 (T06) | Implemented |
| REV-05 | P1: Revisar cartões | Phase 2 (T07) | Implemented |
| REV-06 | P1: Revisar cartões | Phase 2 (T06) | Implemented |
| REV-07 | P1: Revisar cartões | Phase 2 (T07) | Implemented |
| DATA-01 | P1: Offline | Walk Android + Windows (C18) | Implemented |
| DATA-02 | P1: Offline | Phase 1 (T03) | Implemented |
| EXP-01 | P2: Exportar e importar | Phase 3 (T10) | Implemented |
| EXP-02 | P2: Exportar e importar | Phase 3 (T11) | Implemented |
| EXP-03 | P2: Exportar e importar | Phase 3 (T11) | Implemented |
| EXP-04 | P2: Exportar e importar | Phase 3 (T11) | Implemented |
| EXP-05 | P2: Exportar e importar | Phase 3 (T11) | Implemented |
| UI-01 | P2: Idioma da interface | Phase 4 (T13) | Implemented |
| UI-02 | P2: Idioma da interface | Phase 4 (T12) | Implemented |
| EDIT-01 | P3: Editar e apagar | Phase 2 (T09) | Implemented |
| EDIT-02 | P3: Editar e apagar | Phase 4 (T15) | Implemented |
| EDIT-03 | P3: Editar e apagar | Phase 2 (T09) | Implemented |
| EDIT-04 | P3: Editar e apagar | Phase 2 (T08) | Implemented |
| EDIT-05 | P3: Editar e apagar | Phase 2 (T08) | Implemented |

**Coverage:** 31 total, 0 mapped to tasks (tasks vêm depois da aprovação e do design).

---

## Sources

- SDD — App de Idiomas (Guia + Spec inicial), 2026-11-09 — decisões D1–D7, rascunho da spec 001, ordem das features

---

## Success Criteria

- [ ] Fluxo criar deck → adicionar 3 cartões → revisar funciona em modo avião no Android e no Windows
- [ ] Deck exportado no Android e importado no Windows tem os mesmos cartões e revisões
