# 004 — Sincronização Specification

**Revisão 3**: 2026-11-28. Sincronização manual por arquivo (AD-017). Substitui a revisão 2, de 2026-11-27, que sincronizava sozinha pelo Google Drive com login OAuth. Os critérios de junção (MRG, DATA, FIRST) e de segurança dos dados (ERR-02, ERR-03, ERR-04, ERR-07 a ERR-10) continuam com os mesmos IDs. Os de conexão (CONN-01 a CONN-09) e os de rede (ERR-01, ERR-05, ERR-06) saem.

## Problem Statement

O usuário estuda no Android, no Windows e no Linux, e cada aparelho guarda os próprios decks, revisões, lições, escrita e sequência de estudo. Antes desta feature, a única ponte era exportar e importar deck por deck, o que perde as lições, a escrita e a sequência e duplica o que já existe dos dois lados.

A revisão 2 resolvia isso com o Google Drive. Ela exigia um cadastro no Google Cloud, IDs e segredo fora do git, login OAuth em três sistemas e um serviço de terceiros que pode mudar. Para um projeto open source, esse custo de manutenção cai sobre quem mantém o repositório e sobre quem quiser compilar o app. A revisão 3 tira o app da conversa com a nuvem: ele gera e lê um arquivo. O transporte entre os aparelhos fica com o usuário, pela pasta já sincronizada do Google Drive, do OneDrive, por cabo ou como preferir.

## Goals

- [ ] Gerar num aparelho um único arquivo com todo o estudo
- [ ] Ler esse arquivo em outro aparelho e juntar os dados dos dois, sem perder nem duplicar nada
- [ ] Funcionar igual no Android, no Windows e no Linux, sem login, sem internet e sem cadastro em serviço externo

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Login em nuvem, acesso direto ao Google Drive ou OneDrive | AD-017: manutenção alta para um projeto open source; a pasta sincronizada do próprio sistema já leva o arquivo |
| Sincronizar sozinho (ao abrir o app, ao fim de uma atividade) | Sem acesso à nuvem não há onde ler e gravar sem o usuário escolher o arquivo |
| Sincronizar as Configurações (idioma, romaji/kana, tema) e o lembrete diário | São de cada aparelho |
| Escolher a versão num conflito | Vale a mudança mais recente, sem perguntas |
| Criptografar o arquivo | Só dados de estudo em formato aberto (AD-003); criptografar traria uma senha |
| Lições do pacote embutido | Já estão em todos os aparelhos; só a conclusão delas viaja no arquivo |

---

## Assumptions & Decisions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Como o arquivo chega ao outro aparelho | O usuário salva numa pasta que alcança o outro aparelho (Google Drive, OneDrive, pendrive, cabo) | AD-017 | y |
| Onde fica a ação | Configurações → Sincronização: "Gerar arquivo de sincronização" e "Ler arquivo de sincronização" | Mesmo lugar da revisão 2 | y |
| Nome do arquivo | `diving_down_sync.json`, sugerido no seletor | Nome fixo: salvar de novo na mesma pasta substitui o anterior | y |
| Escolher onde salvar e o que ler | Seletor de arquivos do sistema (`file_picker`), o mesmo da importação de decks | No Android, o seletor já mostra o Google Drive e o OneDrive instalados | y |
| O que viaja no arquivo | Decks, cartões, revisões, lições importadas e concluídas, histórico da escrita, Frases, dias estudados, quiz de kana e a lição do Continuar | Todo o estudo | y |
| Ler junta ou substitui | Junta, pelas regras da revisão 2 | Nada se perde dos dois lados; ler duas vezes não muda nada | y |
| Itens iguais criados nos dois aparelhos | Toda leitura aplica as regras da primeira sincronização (FIRST-01 a FIRST-03) | Sem conexão fixa, cada leitura pode ser a primeira entre dois aparelhos | y |
| Conflito de edição | A versão inteira editada por último, pelo relógio do aparelho; apagar vence editar | Sem servidor, não há relógio comum | y |
| Formato | Um arquivo aberto e versionado (AD-003), validado antes de mudar qualquer dado | Arquivo corrompido não estraga os dados locais | y |
| Falha no meio | Tudo ou nada, numa transação (AD-007) | Igual à importação | y |
| Backup antes de apagar muito | Exportado (001) de cada deck afetado, no aparelho; ficam os 3 mais recentes | Arquivo adulterado ou errado não apaga o estudo sem volta | y |
| Limite de tamanho | 50 MB | Arquivo gigante não trava o celular; o uso real fica em poucos MB | y |

**Open questions:** none.

---

## User Stories

### P1: Gerar e ler o arquivo ⭐ MVP

**User Story**: Como estudante, quero gerar um arquivo com meu progresso num aparelho e lê-lo no outro, para continuar de onde parei sem depender de conta nem de internet.

**Why P1**: É o motivo da feature.

**Acceptance Criteria**:

1. WHEN o usuário toca em "Gerar arquivo de sincronização" THEN o sistema SHALL abrir o seletor para salvar `diving_down_sync.json` com todo o estudo do aparelho e, salvo, mostrar "Arquivo de sincronização salvo." <!-- SYNC-01 -->
2. WHEN o usuário toca em "Ler arquivo de sincronização" e escolhe um arquivo válido THEN o sistema SHALL juntá-lo com os dados do aparelho e mostrar "Arquivo lido. Os dados foram juntados." ou, sem mudanças, "Arquivo lido. Este aparelho já estava em dia." <!-- SYNC-02 -->
3. IF o usuário cancela o seletor THEN o sistema SHALL não mudar nenhum dado nem mostrar mensagem <!-- SYNC-03 -->
4. WHEN um arquivo é gerado ou lido THEN o sistema SHALL mostrar "Último arquivo gerado: <data e hora local>" e "Último arquivo lido: <data e hora local>" <!-- SYNC-04 -->
5. WHEN a leitura traz mudanças THEN o sistema SHALL mostrar os dados atualizados na tela aberta sem reiniciar o app <!-- SYNC-05 -->
6. The system SHALL explicar na seção como levar o arquivo a outro aparelho (a pasta do Google Drive ou do OneDrive, por exemplo) <!-- SYNC-06 -->
7. The system SHALL oferecer as duas ações no Android, no Windows e no Linux, sem login e sem internet <!-- SYNC-07 -->
8. The system SHALL gravar o arquivo num único formato aberto e versionado <!-- SYNC-08 -->

**Independent Test**: Revisar um cartão no Android, gerar o arquivo na pasta do Google Drive; no Windows, ler o arquivo dessa pasta e ver a mesma agenda do cartão.

---

### P1: Juntar sem perder nada ⭐ MVP

**User Story**: Como estudante, quero que o que fiz em cada aparelho seja juntado, para nunca perder estudo.

**Why P1**: Perder estudo seria pior que não sincronizar.

**Acceptance Criteria**:

1. WHEN os dois aparelhos têm revisões novas THEN o sistema SHALL guardar todas as revisões dos dois, sem perder nem duplicar nenhuma <!-- MRG-01 -->
2. WHEN a leitura junta as revisões THEN o sistema SHALL calcular a agenda de cada cartão a partir do histórico juntado (AD-008), igual nos dois aparelhos <!-- MRG-02 -->
3. WHEN o mesmo cartão ou deck foi editado nos dois aparelhos THEN o sistema SHALL manter a versão inteira do item editada por último <!-- MRG-03 -->
4. WHEN um item foi apagado num aparelho e editado no outro THEN o sistema SHALL apagá-lo <!-- MRG-04 -->
5. WHEN um deck foi apagado no aparelho que gerou o arquivo THEN o sistema SHALL apagar o deck, os cartões e as revisões dele no aparelho que lê <!-- MRG-05 -->
6. WHEN um deck, cartão ou lição importada foi criado no aparelho que gerou o arquivo THEN o sistema SHALL criá-lo no aparelho que lê <!-- MRG-06 -->
7. WHEN uma lição foi concluída em qualquer aparelho THEN o sistema SHALL mostrá-la concluída depois da leitura <!-- MRG-07 -->
8. WHEN o mesmo arquivo é lido de novo THEN o sistema SHALL deixar os dados exatamente iguais <!-- MRG-08 -->
9. The system SHALL não gravar no arquivo nem ler dele as Configurações e o lembrete diário <!-- MRG-09 -->

**Independent Test**: No Android, revisar o cartão A e renomear o deck; no Windows, revisar o cartão B e editar o cartão A; gerar no Android e ler no Windows, gerar no Windows e ler no Android: as duas revisões nos dois aparelhos e o deck com o nome mais recente.

---

### P1: Escrita, sequência e o resto do estudo

**User Story**: Como estudante, quero que a escrita, as Frases, a sequência de dias e o quiz de kana também venham comigo.

**Why P1**: Todo o estudo viaja no arquivo.

**Acceptance Criteria**:

1. WHEN o mesmo kanji foi escrito nos dois aparelhos THEN o sistema SHALL mostrar no histórico a soma das vezes escritas em cada aparelho, sem contar duas vezes, e a data mais recente <!-- DATA-01 -->
2. WHEN uma Frase foi salva ou apagada num aparelho THEN o sistema SHALL salvá-la ou apagá-la no outro; Frases com o mesmo texto viram uma só <!-- DATA-02 -->
3. WHEN dias foram estudados em aparelhos diferentes THEN o sistema SHALL mostrar a sequência e o recorde calculados com os dias dos dois <!-- DATA-03 -->
4. WHEN o quiz de kana foi respondido nos dois aparelhos THEN o sistema SHALL mostrar o quadro de kana com as respostas dos dois, sem duplicar nenhuma <!-- DATA-04 -->
5. WHEN uma lição foi aberta por último no outro aparelho THEN o sistema SHALL mostrar essa lição no "Continuar" do Início <!-- DATA-05 -->

**Independent Test**: Escrever 日 duas vezes no Android e uma no Windows, estudar ontem só no Android e hoje só no Windows; levar o arquivo do Android ao Windows: 日 com 3 vezes e sequência de 2 dias.

---

### P1: Dados que já existem nos dois aparelhos ⭐ MVP

**User Story**: Como estudante que já tem decks nos aparelhos, quero que a leitura junte tudo sem criar duplicatas.

**Why P1**: O usuário já tem dados em mais de um aparelho (o exportado da 001 foi a ponte até aqui).

**Acceptance Criteria**:

1. WHEN o arquivo e o aparelho têm decks com o mesmo nome e idioma THEN o sistema SHALL juntá-los num deck só <!-- FIRST-01 -->
2. WHEN dois decks juntados têm cartões com a mesma frente, verso e leitura THEN o sistema SHALL juntá-los num cartão só, com as revisões dos dois <!-- FIRST-02 -->
3. WHEN o arquivo e o aparelho têm lições importadas com o mesmo título e as mesmas palavras THEN o sistema SHALL juntá-las numa lição só <!-- FIRST-03 -->
4. WHEN o aparelho ainda não tem dados THEN o sistema SHALL trazer tudo do arquivo <!-- FIRST-04 -->

**Independent Test**: Importar o mesmo deck exportado nos dois aparelhos, revisar cartões diferentes em cada um, levar o arquivo de um ao outro: um deck só, com as revisões dos dois.

---

## Edge Cases

1. IF a leitura falha no meio THEN o sistema SHALL deixar os dados do aparelho exatamente como estavam antes dela <!-- ERR-02 -->
2. IF o arquivo tem uma versão de formato que o app não conhece THEN o sistema SHALL não mudar nada e mostrar "O arquivo é de uma versão mais nova do app. Atualize o app." <!-- ERR-03 -->
3. IF o arquivo não é um arquivo de sincronização válido (incluindo um deck exportado na 001) THEN o sistema SHALL não mudar nada e mostrar "Este arquivo não é um arquivo de sincronização válido." <!-- ERR-04 -->
4. WHEN a mudança mais recente deixa dois decks diferentes com o mesmo nome THEN o sistema SHALL acrescentar " (cópia)" ao nome do deck criado por último <!-- ERR-07 -->
5. The system SHALL mostrar todos os textos da sincronização em português e inglês (AD-005) <!-- ERR-08 -->
6. WHEN a leitura vai apagar um deck inteiro ou mais de 20% dos cartões de um deck THEN o sistema SHALL salvar antes, no aparelho, o exportado (001) de cada deck afetado e mostrar "Backup salvo antes de sincronizar: <data e hora local>" <!-- ERR-09 -->
7. IF o arquivo passa de 50 MB THEN o sistema SHALL não lê-lo, não mudar nada e mostrar "Este arquivo não é um arquivo de sincronização válido." <!-- ERR-10 -->

---

## Requirement Traceability

| Requirement ID | Story | Test | Status |
| -------------- | ----- | ---- | ------ |
| SYNC-01 | Gerar e ler o arquivo | `test/ui/sync_settings_test.dart`, `test/domain/sync/manual_sync_test.dart` | Verified |
| SYNC-02 | Gerar e ler o arquivo | `test/ui/sync_settings_test.dart` | Verified |
| SYNC-03 | Gerar e ler o arquivo | `test/ui/sync_settings_test.dart` | Verified |
| SYNC-04 | Gerar e ler o arquivo | `test/ui/sync_settings_test.dart` | Verified |
| SYNC-05 | Gerar e ler o arquivo | `test/ui/sync_refresh_test.dart` | Verified |
| SYNC-06 | Gerar e ler o arquivo | `test/l10n/sync_l10n_test.dart` | Verified |
| SYNC-07 | Gerar e ler o arquivo | Teste manual nos três sistemas | Pending |
| SYNC-08 | Gerar e ler o arquivo | `test/domain/sync/sync_file_test.dart` | Verified |
| MRG-01 a MRG-09 | Juntar sem perder nada | `test/domain/sync/sync_merge_test.dart`, `two_devices_test.dart`, `manual_sync_test.dart` | Verified |
| DATA-01 a DATA-05 | Escrita, sequência e o resto do estudo | `test/domain/sync/sync_merge_data_test.dart`, `two_devices_test.dart` | Verified |
| FIRST-01 a FIRST-03 | Dados que já existem nos dois aparelhos | `test/domain/sync/sync_merge_first_test.dart` | Verified |
| FIRST-04 | Dados que já existem nos dois aparelhos | `test/domain/sync/manual_sync_test.dart` | Verified |
| ERR-02 | Edge Cases | `test/domain/sync/sync_store_test.dart` | Verified |
| ERR-03, ERR-04, ERR-09, ERR-10 | Edge Cases | `test/domain/sync/manual_sync_test.dart`, `test/ui/sync_settings_test.dart` | Verified |
| ERR-07 | Edge Cases | `test/domain/sync/sync_merge_test.dart` | Verified |
| ERR-08 | Edge Cases | `test/l10n/sync_l10n_test.dart`, `test/ui/sync_settings_test.dart` | Verified |

**Coverage:** 36 critérios; 35 com teste automatizado; SYNC-07 depende do teste manual no Android, Windows e Linux.

---

## Sources

- `.specs/STATE.md` AD-002, AD-003, AD-005, AD-007, AD-008, AD-016, AD-017
- `.specs/features/004-sincronizacao/context.md`: decisões da revisão 2, que continuam valendo para a junção
- `lib/data/database.dart` (schema 8): tabelas `WrittenKanji`, `OtherWrittenKanji`, `WrittenSentences`, `StudyDays`, `KanaQuizAttempts`, `CompletedLessons`, `Tombstones`, `SyncState`

---

## Success Criteria

- [ ] Uma revisão feita num aparelho aparece no outro depois de gerar e ler o arquivo
- [ ] Nenhuma revisão se perde quando os dois aparelhos mudaram antes da troca do arquivo
- [ ] O app compila e roda sem nenhum cadastro em serviço externo
