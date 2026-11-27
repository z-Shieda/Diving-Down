# 004 — Sincronização Specification

**Approved**: 2026-11-27 -; ERR-09 e ERR-10 acrescentados pelas flags de segurança (revisão: Google Drive, Linux e dados novos; a versão de 2026-11-12, era só OneDrive)

## Problem Statement

O usuário estuda no celular Android, no PC Windows e agora no Linux, mas cada aparelho guarda os próprios decks, revisões, lições, escrita e sequência de estudo. Hoje a única ponte é exportar e importar um arquivo à mão, deck por deck. Ela quer o mesmo progresso em todos os aparelhos sem pensar nisso, pela nuvem dela e sem servidor próprio (AD-004). Nesta feature a nuvem é o Google Drive; o OneDrive fica preparado para quando houver o registro no Azure.

## Goals

- [ ] Conectar o app ao Google Drive uma vez em cada aparelho (Android, Windows, Linux)
- [ ] Estudar em um aparelho e encontrar o mesmo progresso no outro, sem ação manual
- [ ] Nunca perder uma revisão, nem quando dois aparelhos mudam antes de sincronizar
- [ ] Continuar estudando offline; a sincronização acontece quando houver internet

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Opção OneDrive visível no app | Resposta "Só Google por agora": entra quando o usuário fizer o registro no Azure |
| Gravar nas duas nuvens ao mesmo tempo | Resposta "Uma por vez" |
| Sincronizar as Configurações (idioma, romaji/kana, tema) e o lembrete diário | Respostas "Juntar; config. por aparelho" e "Todo o estudo" |
| Escolher a versão num conflito | Resposta "A mudança mais recente": sem perguntas |
| Sincronização em tempo real entre aparelhos abertos | A sincronização acontece em momentos fixos (SYNC-01 a SYNC-03) |
| Várias contas, compartilhar decks com outras pessoas | Uso pessoal de um usuário |
| Histórico de versões e desfazer uma sincronização | O arquivo exportado (001) continua sendo o backup manual |
| Lições do pacote embutido | Já estão em todos os aparelhos; só a conclusão delas sincroniza |

---

## Assumptions & Open Questions

Respostas de 2026-11-12 —. Respostas de 2026-11-27 —. Detalhes em `context.md`.

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Nuvem | Google Drive da conta Google do usuário; o OneDrive só aparece depois do registro no Azure | Resposta "Só Google por agora" | y |
| Duas nuvens | Uma por vez por aparelho; aparelhos na mesma nuvem sincronizam entre si | Resposta "Uma por vez" | y |
| Aparelhos | Android, Windows e Linux | Resposta "Android, Windows e Linux" | y |
| O que sincroniza | Decks, cartões, revisões, lições importadas e concluídas, histórico da escrita, Frases, dias estudados, quiz de kana e a lição do Continuar | Resposta "Todo o estudo" | y |
| Quando sincroniza | Ao abrir o app, ao terminar uma revisão, lição ou atividade, e no botão "Sincronizar agora" | Resposta "Automática + botão"; "atividade" cobre fala, ouvir, digitar, escrita e quiz, que hoje também marcam o dia estudado | y - |
| Conflito de edição | Vale a mudança mais recente, pelo relógio do aparelho; apagar vence editar | Resposta "A mudança mais recente" | y |
| Primeira sincronização | Junta os dados; decks com o mesmo nome e idioma viram um só | Resposta "Juntar; config. por aparelho" | y |
| Cartões iguais em decks juntados | Mesma frente, verso e leitura no mesmo deck viram um só, com as revisões dos dois | Aprovado em 2026-11-12 | y - |
| Lições importadas iguais | Mesmo título e mesmas palavras viram uma só | Aprovado em 2026-11-12 | y - |
| Nome de deck repetido depois de renomear | O mais novo recebe " (cópia)", como na importação (001) | Aprovado em 2026-11-12 | y - |
| Contagem da escrita | A contagem de cada kanji é a soma do que foi escrito em cada aparelho, sem contar duas vezes; "última vez" é a mais recente | Escrever nos dois aparelhos é estudo dos dois | y - |
| Frases iguais | Frases com o mesmo texto viram uma só; apagar uma apaga em todos | Igual aos outros itens | y - |
| Dias estudados e sequência | União dos dias dos aparelhos; a sequência e o recorde saem dessa união | Um dia estudado em qualquer aparelho conta | y - |
| Lição do Continuar | Vale a última lição aberta em qualquer aparelho | É o "onde parei" mais recente | y - |
| Desconectar | Para de sincronizar e mantém os dados no aparelho e a cópia na nuvem | Aprovado em 2026-11-12 | y - |
| Trocar de nuvem | Desconectar e conectar a outra; a nova nuvem recebe os dados do aparelho como numa primeira sincronização | Decorre de "Uma por vez" | y - |
| Onde aparece o estado | Em Configurações → Sincronização: nuvem e conta conectada, última sincronização e o último erro | Aprovado em 2026-11-12 | y - |
| Contas aceitas | Conta Google pessoal (gmail.com) | Uso pessoal | y - |
| Registro do app no Google | O usuário cria uma vez o projeto gratuito no Google Cloud Console (sem cartão), com o passo a passo do agente, e o publica "Em produção" para o login não expirar a cada 7 dias | O login do Google só funciona com um ID de app registrado; escopo `drive.appdata` não exige verificação (context.md, 2026-11-12) | y - |
| Onde o arquivo fica no Drive | Na pasta oculta do app (`appDataFolder`), que só o app vê | O app não ganha acesso aos outros arquivos do usuário | y |
| Formato na nuvem | Um arquivo aberto e versionado, como o exportado (AD-003), igual para qualquer nuvem | Os dados continuam legíveis e a troca de nuvem não muda o formato | y |
| Relógios diferentes | A "mudança mais recente" usa o relógio de cada aparelho | Sem servidor, não há relógio comum | y |
| Validação de entrada | O arquivo da nuvem passa pelas regras da importação (001) | Um arquivo corrompido não pode estragar os dados locais | y |
| Falha no meio | Tudo ou nada, numa transação (AD-007) | Igual à importação | y |
| Repetição | Sincronizar de novo sem mudanças não altera nada nem duplica revisões | Itens têm identificador próprio | y |
| Login e limites | Login OAuth do Google; o token fica só no aparelho; a nuvem limita chamadas e o app tenta de novo na próxima vez | Exigência do Google | y |
| Dois aparelhos ao mesmo tempo | Se o arquivo da nuvem mudou desde a leitura, o app lê de novo e junta antes de gravar | Nenhum lado apaga o que o outro acabou de gravar | y |
| Vida dos dados | Itens apagados deixam uma marca de apagado no arquivo para os outros aparelhos também apagarem | Sem a marca, o outro aparelho traria o item de volta | y |
| Backup antes de apagar muito | Arquivo exportado (001) de cada deck afetado, guardado no aparelho; ficam os das 3 últimas sincronizações que apagaram; restaura pelo Importar | Flag de segurança 7 (arquivo adulterado ou bug apagando tudo); sem perguntas, como a resposta "A mudança mais recente" | y - |
| Limite de tamanho do arquivo | 50 MB | Flag 8 (arquivo gigante trava o celular); o uso real fica em poucos MB | y - |
| Observabilidade | N/A because app local; o último erro aparece em Configurações → Sincronização | — | y |

**Open questions:** none - as respostas estão acima; os padrões do agente foram confirmados na aprovação.

---

## User Stories

### P1: Conectar a nuvem ⭐ MVP

**User Story**: Como estudante, quero ligar o app à minha conta Google uma vez em cada aparelho, para que ele guarde meu progresso no meu Google Drive.

**Why P1**: Sem conexão não há sincronização.

**Acceptance Criteria**:

1. WHEN o usuário toca em "Conectar ao Google Drive" em Configurações → Sincronização THEN o sistema SHALL abrir o login do Google <!-- CONN-01 -->
2. WHEN o login termina com sucesso THEN o sistema SHALL mostrar "Conectado ao Google Drive como <e-mail da conta>" e fazer a primeira sincronização <!-- CONN-02 -->
3. IF o usuário cancela o login ou ele falha THEN o sistema SHALL mostrar "Não foi possível conectar ao Google Drive." e continuar desconectado, sem mudar nenhum dado <!-- CONN-03 -->
4. WHEN o usuário toca em "Desconectar" e confirma THEN o sistema SHALL parar de sincronizar e manter os dados do aparelho e o arquivo na nuvem <!-- CONN-04 -->
5. WHEN o usuário fecha e reabre o app THEN o sistema SHALL continuar conectado sem pedir login de novo <!-- CONN-05 -->
6. IF o Google recusa o acesso guardado (expirado ou revogado) THEN o sistema SHALL mostrar "Entre de novo no Google Drive." em Configurações → Sincronização e não sincronizar até um novo login <!-- CONN-06 -->
7. WHILE nenhuma nuvem está conectada, the system SHALL oferecer em Configurações → Sincronização só as nuvens disponíveis no app (nesta versão, o Google Drive) <!-- CONN-07 -->
8. WHILE uma nuvem está conectada, the system SHALL sincronizar só com ela <!-- CONN-08 -->
9. The system SHALL oferecer a conexão no Android, no Windows e no Linux <!-- CONN-09 -->

**Independent Test**: No Windows, conectar a conta, ver "Conectado ao Google Drive como …", fechar e reabrir o app e continuar conectada; desconectar e ver os decks continuarem lá.

---

### P1: Sincronizar sozinho e no botão ⭐ MVP

**User Story**: Como estudante, quero que o progresso vá e venha da nuvem sem eu lembrar, e poder forçar quando quiser.

**Why P1**: É o motivo da feature.

**Acceptance Criteria**:

1. WHILE conectado, WHEN o app abre THEN o sistema SHALL sincronizar <!-- SYNC-01 -->
2. WHILE conectado, WHEN uma revisão termina, uma lição é concluída ou uma atividade (fala, ouvir, digitar, escrita, quiz de kana) termina THEN o sistema SHALL sincronizar <!-- SYNC-02 -->
3. WHEN o usuário toca em "Sincronizar agora" THEN o sistema SHALL sincronizar e mostrar "Sincronizado." ao terminar <!-- SYNC-03 -->
4. WHEN uma sincronização termina com sucesso THEN o sistema SHALL mostrar em Configurações → Sincronização "Última sincronização: <data e hora local>" <!-- SYNC-04 -->
5. WHEN uma sincronização traz mudanças de outro aparelho THEN o sistema SHALL mostrar os dados atualizados na tela aberta sem reiniciar o app <!-- SYNC-05 -->
6. WHILE uma sincronização está em andamento, the system SHALL deixar o usuário estudar e editar normalmente <!-- SYNC-06 -->
7. WHILE uma sincronização está em andamento, WHEN outra é pedida THEN o sistema SHALL não iniciar uma segunda ao mesmo tempo <!-- SYNC-07 -->
8. The system SHALL guardar os dados na nuvem num único arquivo aberto e versionado, na pasta oculta do app, no mesmo formato para qualquer nuvem <!-- SYNC-08 -->

**Independent Test**: Revisar um cartão no Android; abrir o app no Windows e ver a mesma agenda do cartão; tocar em "Sincronizar agora" e ver "Sincronizado.".

---

### P1: Juntar sem perder nada ⭐ MVP

**User Story**: Como estudante, quero que o que fiz em cada aparelho seja juntado, para nunca perder estudo.

**Why P1**: Perder estudo seria pior que não sincronizar.

**Acceptance Criteria**:

1. WHEN dois aparelhos têm revisões novas THEN o sistema SHALL guardar todas as revisões dos dois, sem perder nem duplicar nenhuma <!-- MRG-01 -->
2. WHEN a sincronização junta as revisões THEN o sistema SHALL calcular a agenda de cada cartão a partir do histórico juntado (AD-008), igual nos dois aparelhos <!-- MRG-02 -->
3. WHEN o mesmo cartão ou deck foi editado em dois aparelhos THEN o sistema SHALL manter nos dois a versão inteira do item editada por último (todos os campos dela) <!-- MRG-03 -->
4. WHEN um item foi apagado em um aparelho e editado no outro THEN o sistema SHALL apagá-lo nos dois <!-- MRG-04 -->
5. WHEN um deck é apagado em um aparelho THEN o sistema SHALL apagar no outro o deck, os cartões e as revisões dele <!-- MRG-05 -->
6. WHEN um deck, cartão ou lição importada é criado em um aparelho THEN o sistema SHALL criá-lo no outro na sincronização seguinte <!-- MRG-06 -->
7. WHEN uma lição é concluída em qualquer aparelho THEN o sistema SHALL mostrá-la concluída nos dois <!-- MRG-07 -->
8. WHEN a sincronização roda de novo sem mudanças THEN o sistema SHALL deixar os dados exatamente iguais <!-- MRG-08 -->
9. The system SHALL não enviar nem receber as Configurações nem o lembrete diário do aparelho <!-- MRG-09 -->

**Independent Test**: Com o Android em modo avião, revisar o cartão A e renomear o deck; no Windows, revisar o cartão B e editar o cartão A; sincronizar os dois: as duas revisões estão nos dois aparelhos e o deck tem o nome mais recente.

---

### P1: Escrita, sequência e o resto do estudo

**User Story**: Como estudante, quero que a escrita, as Frases, a sequência de dias e o quiz de kana também venham comigo, para ver o mesmo progresso em qualquer aparelho.

**Why P1**: Resposta "Todo o estudo"; o histórico da escrita já foi pedido na 007.

**Acceptance Criteria**:

1. WHEN o mesmo kanji foi escrito em dois aparelhos THEN o sistema SHALL mostrar no histórico a soma das vezes escritas em cada aparelho, sem contar duas vezes, e a data mais recente <!-- DATA-01 -->
2. WHEN uma Frase é salva ou apagada em um aparelho THEN o sistema SHALL salvá-la ou apagá-la no outro; Frases com o mesmo texto viram uma só <!-- DATA-02 -->
3. WHEN dias foram estudados em aparelhos diferentes THEN o sistema SHALL mostrar nos dois a sequência e o recorde calculados com os dias dos dois <!-- DATA-03 -->
4. WHEN o quiz de kana foi respondido em dois aparelhos THEN o sistema SHALL mostrar nos dois o quadro de kana com as respostas dos dois, sem duplicar nenhuma <!-- DATA-04 -->
5. WHEN uma lição foi aberta por último em outro aparelho THEN o sistema SHALL mostrar essa lição no "Continuar" do Início <!-- DATA-05 -->

**Independent Test**: Escrever 日 duas vezes no Android e uma no Windows, estudar ontem só no Android e hoje só no Windows; sincronizar: 日 com 3 vezes e a sequência de 2 dias nos dois.

---

### P1: Primeira sincronização ⭐ MVP

**User Story**: Como estudante que já tem decks nos aparelhos, quero que a primeira sincronização junte tudo sem criar duplicatas.

**Why P1**: O usuário já tem dados em mais de um aparelho (o arquivo exportado da 001 foi a ponte até aqui).

**Acceptance Criteria**:

1. WHEN a primeira sincronização encontra decks com o mesmo nome e idioma no aparelho e na nuvem THEN o sistema SHALL juntá-los num deck só <!-- FIRST-01 -->
2. WHEN dois decks juntados têm cartões com a mesma frente, verso e leitura THEN o sistema SHALL juntá-los num cartão só, com as revisões dos dois <!-- FIRST-02 -->
3. WHEN o aparelho e a nuvem têm lições importadas com o mesmo título e as mesmas palavras THEN o sistema SHALL juntá-las numa lição só <!-- FIRST-03 -->
4. WHEN a nuvem ainda não tem o arquivo THEN o sistema SHALL criá-lo com os dados do aparelho <!-- FIRST-04 -->

**Independent Test**: Importar o mesmo deck exportado em dois aparelhos, revisar cartões diferentes em cada um, conectar os dois: um deck só, com as revisões dos dois.

---

## Edge Cases

1. IF não há internet ou a nuvem não responde THEN o sistema SHALL manter os dados do aparelho sem mudança e mostrar "Sem conexão. Tenta de novo na próxima vez." em Configurações → Sincronização <!-- ERR-01 -->
2. IF a sincronização falha no meio THEN o sistema SHALL deixar os dados do aparelho exatamente como estavam antes dela <!-- ERR-02 -->
3. IF o arquivo da nuvem tem uma versão de formato que o app não conhece THEN o sistema SHALL não mudar nada e mostrar "O arquivo na nuvem é de uma versão mais nova do app. Atualize o app." <!-- ERR-03 -->
4. IF o arquivo da nuvem não é válido THEN o sistema SHALL não mudar nada e mostrar "O arquivo na nuvem está danificado." <!-- ERR-04 -->
5. IF o arquivo da nuvem mudou entre a leitura e a gravação THEN o sistema SHALL ler de novo, juntar e gravar, sem apagar o que o outro aparelho gravou <!-- ERR-05 -->
6. IF a nuvem está sem espaço THEN o sistema SHALL mostrar "Seu Google Drive está sem espaço." e manter os dados do aparelho <!-- ERR-06 -->
7. WHEN a mudança mais recente deixa dois decks diferentes com o mesmo nome THEN o sistema SHALL acrescentar " (cópia)" ao nome do deck criado por último <!-- ERR-07 -->
8. The system SHALL mostrar todos os textos da sincronização em português e inglês (AD-005) <!-- ERR-08 -->
9. WHEN uma sincronização vai apagar um deck inteiro ou mais de 20% dos cartões de um deck THEN o sistema SHALL salvar antes, no aparelho, o arquivo exportado (001) de cada deck afetado e mostrar em Configurações → Sincronização "Backup salvo antes de sincronizar: <data e hora local>" <!-- ERR-09 -->
10. IF o arquivo da nuvem passa de 50 MB THEN o sistema SHALL não baixá-lo, não mudar nada e mostrar "O arquivo na nuvem está danificado." <!-- ERR-10 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| CONN-01 | P1: Conectar a nuvem | Design | Pending |
| CONN-02 | P1: Conectar a nuvem | Design | Pending |
| CONN-03 | P1: Conectar a nuvem | Design | Pending |
| CONN-04 | P1: Conectar a nuvem | Design | Pending |
| CONN-05 | P1: Conectar a nuvem | Design | Pending |
| CONN-06 | P1: Conectar a nuvem | Design | Pending |
| CONN-07 | P1: Conectar a nuvem | Design | Pending |
| CONN-08 | P1: Conectar a nuvem | Design | Pending |
| CONN-09 | P1: Conectar a nuvem | Design | Pending |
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
| DATA-01 | P1: Escrita, sequência e o resto do estudo | Design | Pending |
| DATA-02 | P1: Escrita, sequência e o resto do estudo | Design | Pending |
| DATA-03 | P1: Escrita, sequência e o resto do estudo | Design | Pending |
| DATA-04 | P1: Escrita, sequência e o resto do estudo | Design | Pending |
| DATA-05 | P1: Escrita, sequência e o resto do estudo | Design | Pending |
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
| ERR-09 | Edge Cases | Design | Pending |
| ERR-10 | Edge Cases | Design | Pending |

**Coverage:** 45 total, 0 mapped to tasks, 45 unmapped ⚠️ (tarefas ainda não escritas)

---

## Sources

- `.specs/STATE.md` AD-002, AD-003, AD-004, AD-005, AD-007, AD-008 - offline primeiro, arquivo aberto, nuvem sem servidor, traduções, SQLite, agenda a partir do histórico
- `.specs/features/004-sincronizacao/context.md` - respostas do usuário de 2026-11-12 e 2026-11-27
- `.specs/features/007-escrita-com-caneta/context.md` - pedido do histórico da escrita na sincronização
- `lib/data/database.dart` (schema 7) - tabelas `WrittenKanji`, `WrittenSentences`, `StudyDays`, `KanaQuizAttempts`, `CompletedLessons`

---

## Success Criteria

- [ ] Uma revisão feita num aparelho aparece no outro depois de abrir o app, sem ação manual
- [ ] Nenhuma revisão se perde quando dois aparelhos mudam antes de sincronizar
- [ ] Estudar offline funciona igual a hoje
