# 004 — Sincronização Specification

**Approved**: 2026-11-12 - user: "spec aprovada"

## Problem Statement

A usuária estuda no celular Android e no PC Windows, mas cada aparelho guarda os próprios decks, revisões e lições. Hoje a única ponte é exportar e importar um arquivo à mão, deck por deck. Ela quer o mesmo progresso nos dois aparelhos sem pensar nisso, usando o OneDrive dela e sem servidor próprio (AD-004).

## Goals

- [ ] Conectar o app ao OneDrive uma vez em cada aparelho
- [ ] Estudar em um aparelho e encontrar o mesmo progresso no outro, sem ação manual
- [ ] Nunca perder uma revisão, nem quando os dois aparelhos mudam antes de sincronizar
- [ ] Continuar estudando offline; a sincronização acontece quando houver internet

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Google Drive | Resposta "Só OneDrive"; fica para uma feature futura |
| Sincronizar as Configurações (idioma, romaji/kana, tema) | Resposta "Juntar; config. por aparelho (Recomendado)" |
| Escolher a versão num conflito | Resposta "A mudança mais recente (Recomendado)": sem perguntas |
| Sincronização em tempo real entre aparelhos abertos | A sincronização acontece em momentos fixos (SYNC-01 a SYNC-03) |
| Várias contas, compartilhar decks com outras pessoas | Uso pessoal de uma usuária |
| Histórico de versões e desfazer uma sincronização | O arquivo exportado (001) continua sendo o backup manual |
| Lições do pacote embutido | Já estão nos dois aparelhos; só a conclusão delas sincroniza |

---

## Assumptions & Open Questions

Respostas de 2026-11-12 — user: "Só OneDrive", "Automática + botão (Recomendado)", "A mudança mais recente (Recomendado)", "Juntar; config. por aparelho (Recomendado)". Detalhes em `context.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Nuvem | OneDrive da conta Microsoft da usuária | Resposta "Só OneDrive" | y |
| Quando sincroniza | Ao abrir o app, ao terminar uma revisão ou lição, e no botão "Sincronizar agora" | Resposta "Automática + botão (Recomendado)" | y |
| Conflito de edição | Vale a mudança mais recente, pelo relógio do aparelho; apagar vence editar | Resposta "A mudança mais recente (Recomendado)" | y |
| Primeira sincronização | Junta os dados; decks com o mesmo nome e idioma viram um só | Resposta "Juntar; config. por aparelho (Recomendado)" | y |
| Configurações | Ficam em cada aparelho | Mesma resposta | y |
| Cartões iguais em decks juntados | Cartões com a mesma frente, verso e leitura no mesmo deck viram um só, com as revisões dos dois | Sem isso, a primeira sincronização duplica os decks que a usuária copiou à mão pelo arquivo exportado | y - user: "spec aprovada" |
| Lições importadas iguais | Lições importadas com o mesmo título e as mesmas palavras viram uma só | Mesmo motivo | y - user: "spec aprovada" |
| Nome de deck repetido depois de renomear | Se a mudança mais recente deixa dois decks diferentes com o mesmo nome, o mais novo recebe " (cópia)", como na importação (001) | Reaproveita a regra de nome livre que já existe | y - user: "spec aprovada" |
| Desconectar | "Desconectar" para de sincronizar e mantém os dados no aparelho e a cópia no OneDrive | Desconectar não deve apagar estudo | y - user: "spec aprovada" |
| Onde aparece o estado | Em Configurações → Sincronização: conta conectada, última sincronização e o último erro | Um lugar só, sem poluir a tela de estudo | y - user: "spec aprovada" |
| Contas aceitas | Conta Microsoft pessoal (outlook.com, hotmail.com, live.com) | É a conta de uso pessoal; contas de trabalho exigem aprovação do administrador | y - user: "spec aprovada" |
| Registro do app na Microsoft | A usuária cria uma vez o registro gratuito do app no portal Azure, com o passo a passo do agente, antes do walk | O login da Microsoft só funciona com um ID de app registrado | y - user: "spec aprovada" |
| Onde o arquivo fica no OneDrive | Na pasta do app (`Aplicativos/Diving Down`), que o app só pode ver ela | O app não ganha acesso aos outros arquivos da usuária | y |
| Formato na nuvem | Um arquivo aberto e versionado, como o exportado (AD-003) | Os dados continuam legíveis fora do app | y |
| Relógios diferentes | A "mudança mais recente" usa o relógio de cada aparelho; uma diferença de minutos entre relógios pode decidir um empate apertado | Sem servidor, não há relógio comum | y |
| Validação de entrada | O arquivo da nuvem passa pelas mesmas regras da importação (001): versão conhecida, campos obrigatórios | Um arquivo corrompido não pode estragar os dados locais | y |
| Falha no meio | Tudo ou nada: ou a sincronização inteira entra no banco, ou nada muda | Transação, como a importação (AD-007) | y |
| Repetição | Sincronizar de novo sem mudanças não altera nada nem duplica revisões | Revisões têm identificador próprio | y |
| Login e limites | Login OAuth da Microsoft; o token fica só no aparelho; o OneDrive limita chamadas, e o app tenta de novo na próxima vez | Exigência da Microsoft | y |
| Dois aparelhos ao mesmo tempo | Se o arquivo da nuvem mudou desde a leitura, o app lê de novo e junta antes de gravar | Nenhum lado apaga o que o outro acabou de gravar | y |
| Vida dos dados | Itens apagados deixam uma marca de apagado no arquivo da nuvem para o outro aparelho também apagar | Sem a marca, o outro aparelho traria o item de volta | y |
| Observabilidade | N/A because app local; o último erro aparece em Configurações → Sincronização | — | y |

**Open questions:** none - all resolved or logged above. Os padrões do agente foram confirmados na aprovação, user: "spec aprovada".

---

## User Stories

### P1: Conectar o OneDrive ⭐ MVP

**User Story**: Como estudante, quero ligar o app à minha conta Microsoft uma vez em cada aparelho, para que ele possa guardar meu progresso no meu OneDrive.

**Why P1**: Sem conexão não há sincronização.

**Acceptance Criteria**:

1. WHEN a usuária toca em "Conectar ao OneDrive" em Configurações → Sincronização THEN o sistema SHALL abrir o login da Microsoft no navegador  <!-- CONN-01 -->
2. WHEN o login termina com sucesso THEN o sistema SHALL mostrar "Conectado como <e-mail da conta>" e fazer a primeira sincronização  <!-- CONN-02 -->
3. IF a usuária cancela o login ou ele falha THEN o sistema SHALL mostrar "Não foi possível conectar ao OneDrive." e continuar desconectado, sem mudar nenhum dado  <!-- CONN-03 -->
4. WHEN a usuária toca em "Desconectar" e confirma THEN o sistema SHALL parar de sincronizar e manter os dados do aparelho e o arquivo no OneDrive  <!-- CONN-04 -->
5. WHEN a usuária fecha e reabre o app THEN o sistema SHALL continuar conectado sem pedir login de novo  <!-- CONN-05 -->
6. IF a Microsoft recusa o acesso guardado (expirado ou revogado) THEN o sistema SHALL mostrar "Entre de novo no OneDrive." em Configurações → Sincronização e não sincronizar até um novo login  <!-- CONN-06 -->

**Independent Test**: No Windows, conectar a conta, ver "Conectado como …", fechar e reabrir o app e continuar conectada; desconectar e ver os decks continuarem lá.

---

### P1: Sincronizar sozinho e no botão ⭐ MVP

**User Story**: Como estudante, quero que o progresso vá e venha do OneDrive sem eu lembrar, e poder forçar quando quiser.

**Why P1**: É o motivo da feature.

**Acceptance Criteria**:

1. WHILE conectado, WHEN o app abre THEN o sistema SHALL sincronizar  <!-- SYNC-01 -->
2. WHILE conectado, WHEN uma revisão termina ou uma lição é concluída THEN o sistema SHALL sincronizar  <!-- SYNC-02 -->
3. WHEN a usuária toca em "Sincronizar agora" THEN o sistema SHALL sincronizar e mostrar "Sincronizado." ao terminar  <!-- SYNC-03 -->
4. WHEN uma sincronização termina com sucesso THEN o sistema SHALL mostrar em Configurações → Sincronização "Última sincronização: <data e hora local>"  <!-- SYNC-04 -->
5. WHEN uma sincronização traz mudanças do outro aparelho THEN o sistema SHALL mostrar os decks, cartões e lições atualizados na tela aberta sem reiniciar o app  <!-- SYNC-05 -->
6. WHILE uma sincronização está em andamento, the system SHALL deixar a usuária estudar e editar normalmente  <!-- SYNC-06 -->
7. WHILE uma sincronização está em andamento, WHEN outra é pedida THEN o sistema SHALL não iniciar uma segunda ao mesmo tempo  <!-- SYNC-07 -->
8. The system SHALL guardar os dados no OneDrive num único arquivo aberto e versionado, na pasta do app  <!-- SYNC-08 -->

**Independent Test**: Revisar um cartão no Android; abrir o app no Windows e ver a mesma agenda do cartão; tocar em "Sincronizar agora" e ver "Sincronizado.".

---

### P1: Juntar sem perder nada ⭐ MVP

**User Story**: Como estudante, quero que o que fiz nos dois aparelhos seja juntado, para nunca perder uma revisão.

**Why P1**: Perder estudo seria pior que não sincronizar.

**Acceptance Criteria**:

1. WHEN os dois aparelhos têm revisões novas THEN o sistema SHALL guardar todas as revisões dos dois, sem perder nem duplicar nenhuma  <!-- MRG-01 -->
2. WHEN a sincronização junta as revisões THEN o sistema SHALL calcular a agenda de cada cartão a partir do histórico juntado (AD-008), igual nos dois aparelhos  <!-- MRG-02 -->
3. WHEN o mesmo cartão ou deck foi editado nos dois aparelhos THEN o sistema SHALL manter nos dois a versão inteira do item editada por último (todos os campos dela)  <!-- MRG-03 -->
4. WHEN um item foi apagado em um aparelho e editado no outro THEN o sistema SHALL apagá-lo nos dois  <!-- MRG-04 -->
5. WHEN um deck é apagado em um aparelho THEN o sistema SHALL apagar no outro o deck, os cartões e as revisões dele  <!-- MRG-05 -->
6. WHEN um deck, cartão ou lição importada é criado em um aparelho THEN o sistema SHALL criá-lo no outro na sincronização seguinte  <!-- MRG-06 -->
7. WHEN uma lição é concluída em qualquer aparelho THEN o sistema SHALL mostrá-la concluída nos dois  <!-- MRG-07 -->
8. WHEN a sincronização roda de novo sem mudanças THEN o sistema SHALL deixar os dados exatamente iguais  <!-- MRG-08 -->
9. The system SHALL não enviar nem receber as Configurações do aparelho  <!-- MRG-09 -->

**Independent Test**: Com o Android em modo avião, revisar o cartão A e renomear o deck; no Windows, revisar o cartão B e editar o cartão A; sincronizar os dois: as duas revisões estão nos dois aparelhos e o deck tem o nome mais recente.

---

### P1: Primeira sincronização ⭐ MVP

**User Story**: Como estudante que já tem decks nos dois aparelhos, quero que a primeira sincronização junte tudo sem criar duplicatas.

**Why P1**: A usuária já tem dados nos dois aparelhos (o arquivo exportado da 001 foi a ponte até aqui).

**Acceptance Criteria**:

1. WHEN a primeira sincronização encontra decks com o mesmo nome e idioma nos dois aparelhos THEN o sistema SHALL juntá-los num deck só  <!-- FIRST-01 -->
2. WHEN dois decks juntados têm cartões com a mesma frente, verso e leitura THEN o sistema SHALL juntá-los num cartão só, com as revisões dos dois  <!-- FIRST-02 -->
3. WHEN os dois aparelhos têm lições importadas com o mesmo título e as mesmas palavras THEN o sistema SHALL juntá-las numa lição só  <!-- FIRST-03 -->
4. WHEN o OneDrive ainda não tem o arquivo THEN o sistema SHALL criá-lo com os dados do aparelho  <!-- FIRST-04 -->

**Independent Test**: Importar o mesmo deck exportado nos dois aparelhos, revisar cartões diferentes em cada um, conectar os dois: um deck só, com as revisões dos dois.

---

## Edge Cases

1. IF não há internet ou o OneDrive não responde THEN o sistema SHALL manter os dados do aparelho sem mudança e mostrar "Sem conexão. Tenta de novo na próxima vez." em Configurações → Sincronização  <!-- ERR-01 -->
2. IF a sincronização falha no meio THEN o sistema SHALL deixar os dados do aparelho exatamente como estavam antes dela  <!-- ERR-02 -->
3. IF o arquivo do OneDrive tem uma versão de formato que o app não conhece THEN o sistema SHALL não mudar nada e mostrar "O arquivo do OneDrive é de uma versão mais nova do app. Atualize o app."  <!-- ERR-03 -->
4. IF o arquivo do OneDrive não é válido THEN o sistema SHALL não mudar nada e mostrar "O arquivo do OneDrive está danificado."  <!-- ERR-04 -->
5. IF o arquivo do OneDrive mudou entre a leitura e a gravação THEN o sistema SHALL ler de novo, juntar e gravar, sem apagar o que o outro aparelho gravou  <!-- ERR-05 -->
6. IF o OneDrive está sem espaço THEN o sistema SHALL mostrar "Seu OneDrive está sem espaço." e manter os dados do aparelho  <!-- ERR-06 -->
7. WHEN a mudança mais recente deixa dois decks diferentes com o mesmo nome THEN o sistema SHALL acrescentar " (cópia)" ao nome do deck criado por último  <!-- ERR-07 -->
8. The system SHALL mostrar todos os textos da sincronização em português e inglês (AD-005)  <!-- ERR-08 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| CONN-01 | P1: Conectar o OneDrive | Design | Pending |
| CONN-02 | P1: Conectar o OneDrive | Design | Pending |
| CONN-03 | P1: Conectar o OneDrive | Design | Pending |
| CONN-04 | P1: Conectar o OneDrive | Design | Pending |
| CONN-05 | P1: Conectar o OneDrive | Design | Pending |
| CONN-06 | P1: Conectar o OneDrive | Design | Pending |
| SYNC-01 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-02 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-03 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-04 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-05 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-06 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-07 | P1: Sincronizar sozinho e no botão | Design | Pending |
| SYNC-08 | P1: Sincronizar sozinho e no botão | Design | Pending |
| MRG-01 | P1: Juntar sem perder nada | Design | Pending |
| MRG-02 | P1: Juntar sem perder nada | Design | Pending |
| MRG-03 | P1: Juntar sem perder nada | Design | Pending |
| MRG-04 | P1: Juntar sem perder nada | Design | Pending |
| MRG-05 | P1: Juntar sem perder nada | Design | Pending |
| MRG-06 | P1: Juntar sem perder nada | Design | Pending |
| MRG-07 | P1: Juntar sem perder nada | Design | Pending |
| MRG-08 | P1: Juntar sem perder nada | Design | Pending |
| MRG-09 | P1: Juntar sem perder nada | Design | Pending |
| FIRST-01 | P1: Primeira sincronização | Design | Pending |
| FIRST-02 | P1: Primeira sincronização | Design | Pending |
| FIRST-03 | P1: Primeira sincronização | Design | Pending |
| FIRST-04 | P1: Primeira sincronização | Design | Pending |
| ERR-01 | Edge Cases | Design | Pending |
| ERR-02 | Edge Cases | Design | Pending |
| ERR-03 | Edge Cases | Design | Pending |
| ERR-04 | Edge Cases | Design | Pending |
| ERR-05 | Edge Cases | Design | Pending |
| ERR-06 | Edge Cases | Design | Pending |
| ERR-07 | Edge Cases | Design | Pending |
| ERR-08 | Edge Cases | Design | Pending |

**Coverage:** 35 total, 0 mapped to tasks, 35 unmapped ⚠️ (tarefas ainda não escritas)

---

## Sources

- `.specs/STATE.md` AD-002, AD-003, AD-004, AD-005, AD-007, AD-008 - offline primeiro, arquivo aberto, OneDrive/Drive sem servidor, traduções, SQLite, agenda a partir do histórico
- `.specs/features/004-sincronizacao/context.md` - respostas da usuária de 2026-11-12

---

## Success Criteria

- [ ] Uma revisão feita num aparelho aparece no outro depois de abrir o app, sem ação manual
- [ ] Nenhuma revisão se perde quando os dois aparelhos mudam antes de sincronizar
- [ ] Estudar offline funciona igual a hoje
