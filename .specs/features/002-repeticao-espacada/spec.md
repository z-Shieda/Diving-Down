# 002 — Repetição espaçada e tema escuro Specification

**Approved**: 2026-11-10 - user: "Aprovado"

## Problem Statement

Hoje o botão "Revisar" mostra todos os cartões do deck, sempre. A usuária não sabe o que precisa estudar em cada dia e revisa de novo o que já domina. A 002 faz o app escolher os cartões do dia a partir das respostas dadas e troca a aparência para tema escuro, que a usuária precisa.

## Goals

- [ ] Abrir "Revisar" e receber só os cartões que vencem hoje e os novos dentro do limite
- [ ] Responder com quatro níveis e ver o cartão voltar mais cedo ou mais tarde conforme a resposta
- [ ] Usar o app inteiro em tema escuro
- [ ] Manter todos os decks, cartões e revisões feitos na 001

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Notificações e lembretes | Fora do pedido |
| Gráficos e estatísticas | Fora do pedido |
| Mostrar nos botões o intervalo previsto ("10 dias") | Fora do pedido |
| Sessão única juntando vários decks | Fora do pedido; a revisão continua por deck |
| Lições guiadas | Spec 003 |
| Sincronização | Spec 004 (AD-004) |
| Escrita com caneta e mesa digitalizadora dentro do app | Spec 007 (AD-006) |
| Editar e anotar PDF | Spec futura |

---

## Assumptions & Open Questions

Respostas de 2026-11-10 — user: "1-A 2-B 3-A 4-A 5-A 6-A". Detalhes em `context.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Q1. Tema | Abre escuro, com opção Escuro / Claro nas configurações | Resposta 1-A | y |
| Q2. Botões da resposta | Quatro: Errei, Difícil, Bom, Fácil | Resposta 2-B | y |
| Q3. Limite de cartões novos | 20 por dia, por deck, editável em cada deck | Resposta 3-A | y |
| Q4. Nada para revisar | Mensagem e botão de treino livre que não muda a agenda | Resposta 4-A | y |
| Q5. Revisões já feitas | A agenda sai do histórico gravado | Resposta 5-A | y |
| Q6. Lista de decks | Mostra "N para hoje" em cada deck | Resposta 6-A | y |
| Revisões da 001 só têm acerto ou erro | Acerto conta como Bom, erro como Errei | Consequência de 2-B com 5-A: nada se perde e Bom é a resposta neutra | y |
| Formato do arquivo | Versão 2; a importação continua aceitando a versão 1 | A resposta precisa ir no arquivo; AD-003 manda manter ou recusar versões antigas, e recusar perderia dados | y |
| Respostas no treino livre | Gravadas, marcadas como treino, e ignoradas pela agenda | REV-05 grava toda resposta; Q4 não deixa mudar a agenda | y |
| Faixa do limite de novos | Inteiro de 0 a 999; 0 significa nenhum novo | Precisa de limite para virar teste | y |
| Quais novos entram primeiro | Os criados há mais tempo | Respeita a ordem em que a usuária montou o deck | y |
| Quando o dia vira | Meia-noite no horário do aparelho | Proposto na pergunta, sem objeção | y |
| Respostas repetidas no mesmo dia | Só a primeira do dia de cada cartão conta para a agenda | Proposto na pergunta, sem objeção | y |
| Tela nativa de abertura | Sempre escura, antes de o app saber a escolha | O pedido fala em escuro "por completo"; o sistema mostra essa tela antes do app carregar | y |
| Algoritmo (SM-2 ou FSRS) | Decidido no Design, com recomendação | Decisão técnica; os critérios abaixo valem para os dois | y |
| Sessão aberta na virada do dia | A fila é montada ao iniciar e não muda até o fim | Uma fila que muda no meio confunde o placar | y |
| Teto do intervalo | 36500 dias (100 anos) | Sem teto a data estoura com histórico longo (finding F3 do Verifier); não afeta o uso normal | y |
| Concorrência | N/A because um único usuário em um aparelho por vez; sincronização é a 004 | — | y |
| Login, permissões, limites de uso | N/A because app pessoal sem conta | — | y |
| Dependência externa | N/A because nada usa rede (AD-002) | — | y |
| Observabilidade | N/A because app local; erros aparecem na tela | — | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Tema escuro ⭐ MVP

**User Story**: Como estudante, quero usar o app em tema escuro, para estudar sem a tela clara.

**Why P1**: Necessidade declarada pela usuária.

**Acceptance Criteria**:

1. WHEN o app abre sem tema escolhido THEN o sistema SHALL usar o tema escuro  <!-- THEME-01 -->
2. WHEN a usuária escolhe "Claro" nas configurações THEN o sistema SHALL mostrar o tema claro sem precisar reabrir o app  <!-- THEME-02 -->
3. WHEN a usuária escolhe "Escuro" nas configurações THEN o sistema SHALL mostrar o tema escuro sem precisar reabrir o app  <!-- THEME-03 -->
4. WHEN a usuária fecha e reabre o app THEN o sistema SHALL manter o tema escolhido  <!-- THEME-04 -->
5. WHILE o tema escuro está ativo o sistema SHALL mostrar lista de decks, cartões, revisão, configurações, formulários, menus e avisos de rodapé com fundo escuro  <!-- THEME-05; avisos incluídos em 2026-11-10 - user: "E sim, pode deixar a faixa escura." -->
6. WHEN o app inicia no Android ou no Windows THEN o sistema SHALL mostrar fundo escuro antes da primeira tela  <!-- THEME-06 -->

**Independent Test**: Abrir o app sem dados: a abertura e todas as telas estão escuras; trocar para Claro muda na hora; reabrir mantém Claro.

---

### P1: Responder em quatro níveis ⭐ MVP

**User Story**: Como estudante, quero dizer o quanto lembrei de cada cartão, para o intervalo acompanhar minha dificuldade.

**Why P1**: É a entrada do agendamento. Substitui "Acertei" e "Errei" da 001 (REV-03, REV-04, REV-05, REV-06).

**Acceptance Criteria**:

1. WHEN a usuária toca em "Mostrar verso" THEN o sistema SHALL mostrar os botões "Errei", "Difícil", "Bom" e "Fácil"  <!-- ANS-01 -->
2. WHEN a usuária marca "Errei" THEN o sistema SHALL colocar o cartão no fim da fila da sessão atual  <!-- ANS-02 -->
3. WHEN a usuária marca "Difícil", "Bom" ou "Fácil" THEN o sistema SHALL tirar o cartão da fila da sessão atual  <!-- ANS-03 -->
4. WHEN a usuária responde THEN o sistema SHALL gravar uma revisão com o cartão, a resposta escolhida e a data e hora  <!-- ANS-04 -->
5. WHEN a fila fica vazia THEN o sistema SHALL mostrar "Acertos: N, Erros: M", com N igual ao total de "Difícil", "Bom" e "Fácil" e M igual ao total de "Errei"  <!-- ANS-05 -->

**Independent Test**: Deck com 3 cartões; marcar Errei, Bom, Fácil e, quando o primeiro voltar, Difícil; a sessão fecha com "Acertos: 3, Erros: 1" e 4 revisões gravadas com as respostas certas.

---

### P1: Agenda dos cartões ⭐ MVP

**User Story**: Como estudante, quero que cada cartão volte no momento certo, para não revisar o que já sei.

**Why P1**: É o objetivo da feature.

**Acceptance Criteria**:

1. WHILE um cartão não tem resposta que conte para a agenda o sistema SHALL tratá-lo como novo  <!-- SRS-01 -->
2. WHEN a usuária dá a primeira resposta do dia a um cartão THEN o sistema SHALL calcular a próxima data desse cartão  <!-- SRS-02 -->
3. IF o cartão já recebeu uma resposta que contou no mesmo dia THEN o sistema SHALL manter a próxima data calculada pela primeira  <!-- SRS-03 -->
4. WHEN a primeira resposta do dia é "Errei" THEN o sistema SHALL marcar a próxima data para o dia seguinte  <!-- SRS-04 -->
5. The system SHALL dar, para o mesmo estado do cartão e abaixo do teto da SRS-10, intervalo de "Fácil" maior que o de "Bom" e intervalo de "Bom" maior que o de "Difícil"  <!-- SRS-05 -->
6. The system SHALL dar a "Difícil" um intervalo de pelo menos 1 dia  <!-- SRS-06 -->
7. WHEN um cartão recebe "Bom" em dias diferentes em sequência THEN o sistema SHALL dar a cada resposta, até o teto da SRS-10, um intervalo maior que o da anterior  <!-- SRS-07 -->
8. The system SHALL calcular a agenda a partir das revisões gravadas  <!-- SRS-08 -->
9. WHEN a agenda lê uma revisão da 001 THEN o sistema SHALL contar acerto como "Bom" e erro como "Errei"  <!-- SRS-09 -->
10. The system SHALL limitar o intervalo de um cartão a 36500 dias  <!-- SRS-10, finding F3 do Verifier -->

**Independent Test**: Com o relógio simulado, responder "Bom" a um cartão em dias seguidos e conferir que cada próxima data fica mais distante; responder "Errei" e conferir que ele volta no dia seguinte.

---

### P1: Revisão do dia ⭐ MVP

**User Story**: Como estudante, quero abrir um deck e revisar só o que é de hoje, para estudar o necessário.

**Why P1**: É onde a agenda chega à usuária.

**Acceptance Criteria**:

1. WHEN a usuária inicia a revisão THEN o sistema SHALL montar a fila com os cartões cuja próxima data é hoje ou anterior e com os cartões novos dentro do limite  <!-- DAY-01 -->
2. The system SHALL deixar fora da fila do dia os cartões com próxima data futura  <!-- DAY-02 -->
3. WHEN a usuária inicia a revisão THEN o sistema SHALL colocar a fila em ordem aleatória  <!-- DAY-03 -->
4. IF o deck tem cartões e nenhum é para hoje THEN o sistema SHALL mostrar "Nada para revisar hoje" e o botão "Revisar tudo mesmo assim"  <!-- DAY-04 -->
5. WHEN a usuária toca em "Revisar tudo mesmo assim" THEN o sistema SHALL montar uma fila com todos os cartões do deck em ordem aleatória  <!-- DAY-05 -->
6. WHEN a usuária responde no treino livre THEN o sistema SHALL gravar a revisão marcada como treino  <!-- DAY-06 -->
7. The system SHALL ignorar na agenda as revisões marcadas como treino  <!-- DAY-07 -->
8. The system SHALL mostrar em cada deck da lista o texto "N para hoje", com N igual ao tamanho da fila que a revisão montaria naquele momento  <!-- DAY-08 -->
9. WHEN passa da meia-noite no horário do aparelho THEN o sistema SHALL considerar o novo dia para a agenda e para o limite  <!-- DAY-09 -->

**Independent Test**: Deck com um cartão vencido, um futuro e um novo: a fila tem 2 cartões e a lista mostra "2 para hoje". Depois de responder, a tela mostra "Nada para revisar hoje"; o treino livre mostra os 3 e não muda as datas.

---

### P1: Limite de cartões novos ⭐ MVP

**User Story**: Como estudante, quero limitar os cartões novos por dia em cada deck, para não acumular revisões.

**Why P1**: Sem o limite, um deck grande entra inteiro no primeiro dia.

**Acceptance Criteria**:

1. WHILE a usuária não mudou o limite de um deck o sistema SHALL usar 20 cartões novos por dia  <!-- NEW-01 -->
2. WHEN a usuária salva um limite válido nas opções do deck THEN o sistema SHALL usar esse limite na fila do dia  <!-- NEW-02 -->
3. IF o limite não é um número inteiro de 0 a 999 THEN o sistema SHALL recusar e mostrar "O limite precisa ser um número de 0 a 999."  <!-- NEW-03 -->
4. WHEN há mais cartões novos que o limite THEN o sistema SHALL escolher os criados há mais tempo  <!-- NEW-04 -->
5. IF o deck já recebeu hoje respostas que contam em tantos cartões novos quanto o limite THEN o sistema SHALL deixar outros cartões novos fora da fila até o dia seguinte  <!-- NEW-05 -->

**Independent Test**: Deck com 25 cartões novos: a fila tem 20; responder todos e reabrir a revisão no mesmo dia não traz os 5 restantes; no dia seguinte eles entram.

---

### P1: Manter os dados da 001 ⭐ MVP

**User Story**: Como estudante, quero atualizar o app sem perder nada, para continuar de onde parei.

**Why P1**: Os dados são da usuária (AD-003).

**Acceptance Criteria**:

1. WHEN o app abre um banco criado na 001 THEN o sistema SHALL manter todos os decks, cartões e revisões  <!-- MIG-01 -->

**Independent Test**: Abrir na 002 um banco gravado pela 001 e encontrar os mesmos decks, cartões e revisões.

---

### P2: Exportar e importar com a agenda

**User Story**: Como estudante, quero levar meu progresso no arquivo, para continuar em outro aparelho.

**Why P2**: Ponte entre aparelhos até a 004.

**Acceptance Criteria**:

1. WHEN a usuária exporta um deck THEN o sistema SHALL gerar um arquivo versão 2 com o limite de novos e, em cada revisão, a resposta e a marca de treino  <!-- EXP-06 -->
2. WHEN a usuária importa um arquivo versão 2 THEN o sistema SHALL recriar o deck com o mesmo limite e as mesmas revisões  <!-- EXP-07 -->
3. WHEN a usuária importa um arquivo versão 1 THEN o sistema SHALL aceitar o arquivo, contar acerto como "Bom", erro como "Errei" e usar limite 20  <!-- EXP-08 -->
4. IF a versão do arquivo não é 1 nem 2 THEN o sistema SHALL recusar a importação inteira e não alterar nenhum dado  <!-- EXP-09 -->
5. IF uma revisão de arquivo versão 2 tem resposta desconhecida THEN o sistema SHALL recusar a importação inteira e não alterar nenhum dado  <!-- EXP-10 -->

**Independent Test**: Exportar um deck com revisões, importar em banco vazio e comparar as próximas datas de cada cartão; importar um arquivo salvo pela 001.

---

## Edge Cases

Já cobertos acima: deck sem cartões continua com a mensagem da REV-01; nada para hoje (DAY-04); limite inválido (NEW-03); limite 0 (NEW-02, sem cartões novos); repetição no mesmo dia (SRS-03); arquivo antigo (EXP-08) e desconhecido (EXP-09).

Regras da 001 que continuam valendo: REV-01, REV-07 (sair no meio mantém as respostas), todas as de deck, cartão, edição e idioma. Todo texto novo existe em português e inglês (AD-005). Apagar um cartão apaga as revisões e, com elas, a agenda dele (EDIT-03).

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| THEME-01 | P1: Tema escuro | Phase 4 (T12) | Implemented |
| THEME-02 | P1: Tema escuro | Phase 4 (T12) | Implemented |
| THEME-03 | P1: Tema escuro | Phase 4 (T12) | Implemented |
| THEME-04 | P1: Tema escuro | Phase 4 (T12) | Implemented |
| THEME-05 | P1: Tema escuro | Phase 4 (T13) | Implemented |
| THEME-06 | P1: Tema escuro | Phase 4 (T14) | Implemented |
| ANS-01 | P1: Responder | Phase 5 (T15) | Implemented |
| ANS-02 | P1: Responder | Phase 5 (T15) | Implemented |
| ANS-03 | P1: Responder | Phase 5 (T15) | Implemented |
| ANS-04 | P1: Responder | Phase 5 (T15) | Implemented |
| ANS-05 | P1: Responder | Phase 5 (T15) | Implemented |
| SRS-01 | P1: Agenda | Phase 1 (T03) | Implemented |
| SRS-02 | P1: Agenda | Phase 1 (T03) | Implemented |
| SRS-03 | P1: Agenda | Phase 1 (T03) | Implemented |
| SRS-04 | P1: Agenda | Phase 1 (T02) | Implemented |
| SRS-05 | P1: Agenda | Phase 1 (T02) | Implemented |
| SRS-06 | P1: Agenda | Phase 1 (T02) | Implemented |
| SRS-07 | P1: Agenda | Phase 1 (T02) | Implemented |
| SRS-08 | P1: Agenda | Phase 1 (T03) | Implemented |
| SRS-09 | P1: Agenda | Phase 1 (T01) | Implemented |
| SRS-10 | P1: Agenda | Fix pós-verificação | Implemented |
| DAY-01 | P1: Revisão do dia | Phase 5 (T16) | Implemented |
| DAY-02 | P1: Revisão do dia | Phase 2 (T07) | Implemented |
| DAY-03 | P1: Revisão do dia | Phase 2 (T07) | Implemented |
| DAY-04 | P1: Revisão do dia | Phase 5 (T16) | Implemented |
| DAY-05 | P1: Revisão do dia | Phase 5 (T16) | Implemented |
| DAY-06 | P1: Revisão do dia | Phase 5 (T16) | Implemented |
| DAY-07 | P1: Revisão do dia | Phase 1 (T03) | Implemented |
| DAY-08 | P1: Revisão do dia | Phase 5 (T17) | Implemented |
| DAY-09 | P1: Revisão do dia | Phase 2 (T07) | Implemented |
| NEW-01 | P1: Limite de novos | Phase 2 (T07) | Implemented |
| NEW-02 | P1: Limite de novos | Phase 5 (T18) | Implemented |
| NEW-03 | P1: Limite de novos | Phase 5 (T18) | Implemented |
| NEW-04 | P1: Limite de novos | Phase 2 (T07) | Implemented |
| NEW-05 | P1: Limite de novos | Phase 2 (T07) | Implemented |
| MIG-01 | P1: Manter os dados | Phase 1 (T01) | Implemented |
| EXP-06 | P2: Exportar e importar | Phase 3 (T09) | Implemented |
| EXP-07 | P2: Exportar e importar | Phase 3 (T10) | Implemented |
| EXP-08 | P2: Exportar e importar | Phase 3 (T10) | Implemented |
| EXP-09 | P2: Exportar e importar | Phase 3 (T10) | Implemented |
| EXP-10 | P2: Exportar e importar | Phase 3 (T10) | Implemented |

**Coverage:** 41 total, 0 mapped to tasks (tasks vêm depois da aprovação e do design).

---

## Sources

- Respostas da usuária em 2026-11-10, registradas em `context.md`
- Spec 001, requisitos REV-03 a REV-06 e EXP-01 a EXP-05, que esta feature substitui ou estende
- `.specs/STATE.md`: AD-002, AD-003, AD-005

---

## Success Criteria

- [ ] Depois de uma semana de uso, "Revisar" traz só cartões vencidos e novos dentro do limite
- [ ] O app inteiro abre escuro no Android e no Windows
- [ ] Um banco e um arquivo feitos na 001 continuam funcionando
