# 014-pagina-inicial Specification

**Approved**: 2026-11-18 - user: "Pode"

**Revised**: 2026-11-18 - visual escolhido, user: "Pode fazer o B laranja, mas faz o modo escuro dele. Navegação do Windows com barra lateral. Se o simbulo for pra representar o nome do app, pode tirar, não tem necessidade"

**Revised**: 2026-11-22 - Kanji do dia mais fácil de entender, user: "essa parte de Kanji do dia ta meio confusa... Tem alguma forma de deixar ela mais facil de entender ? Usar esse kanji em alguma frase, ou ter uma explicação melhor?", escolha: "Rótulos + abrir a ficha (Recomendado)" (LOBBY-52, LOBBY-53); "Ver todos" no Windows como no desenho, user: "Corrigir (Recomendado)" (LOBBY-54, LOBBY-41 só no Android)

## Problem Statement

O app sempre abre na lista de decks, e o acesso a Lições, Kana, Importar, Catálogo e Configurações são cinco ícones soltos na barra de cima. A usuária sente que a interface "ta muito com cara de teste ainda" e quer uma página inicial ("Main", um lobby) que reúna os decks, as atividades prontas e o que fazer hoje.

## Goals

- [ ] O app abre numa página inicial que mostra, sem nenhum toque, quantos cartões há para revisar hoje e quais atividades existem.
- [ ] Decks, Kana e Lições ficam a um toque de qualquer parte principal do app, por uma barra inferior fixa.
- [ ] A barra de cima da tela de Decks fica só com o que é de decks.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Widget "Kanji do dia" na tela inicial do Android (fora do app) | Peça nativa do Android; feature própria na fila. User: "Cartão no lobby agora (Recomendado)" |
| Revisão única misturando cartões de vários decks | Mexe na lógica de revisão (002). User escolheu "Um deck após o outro (Recomendado)" |
| "Continuar" para quiz de kana, rodada de fala ou revisão | User escolheu "Última lição não concluída (Recomendado)" |
| Estatísticas, sequência de dias e lembrete diário | Feature 012 |
| Mudar as telas de Kana, Lições, revisão e rodada de fala por dentro | Só mudam de lugar (viram abas ou atalhos) |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Navegação | Barra inferior no Android; barra lateral no Windows (AD-012) | User: "Barra inferior (Recomendado)"; depois, user: "Navegação do Windows com barra lateral." | y |
| Visual | Proposta B laranja, nos temas claro e escuro, sem símbolo na barra lateral | User: "Pode fazer o B laranja, mas faz o modo escuro dele." / "pode tirar, não tem necessidade" | y |
| Barra de progresso de hoje | Revisados hoje ÷ (revisados hoje + para hoje), cartões distintos no dia local | A captura desenha a barra; é a leitura mais direta de "quanto do dia já foi" | y - user: "Pode continuar com a demanda, ficaram muito bons" |
| Linha de decks abaixo do total | Decks com cartões para hoje, na ordem de Meus decks, cortada com "…" | A captura desenha a linha; com até 5 decks ela pode não caber | y - user: "Pode continuar com a demanda, ficaram muito bons" |
| Deck sem cartões para hoje | "em dia" | A captura do desktop desenha assim | y - user: "Pode continuar com a demanda, ficaram muito bons" |
| Conteúdo do lobby | Revisão de hoje, Meus decks, Atividades prontas, Continuar e Kanji do dia | User: "Revisão de hoje, Meus decks (resumo), Atividades prontas, Continuar de onde parei" + pedido do kanji | y |
| Ações extras | Engrenagem de Configurações no lobby; Importar e Catálogo na barra de Decks | User: "Divididos (Recomendado)" | y |
| App sem decks | Boas-vindas com Catálogo, Importar do Anki e Criar deck | User: "Boas-vindas com 3 caminhos (Recomendado)" | y |
| Revisar pelo lobby | Deck com mais cartões para hoje primeiro; ao terminar, oferece o próximo | User: "Um deck após o outro (Recomendado)" | y |
| Continuar | Última lição aberta e não concluída | User: "Última lição não concluída (Recomendado)" | y |
| Kanji do dia | Cartão no lobby; mesmo kanji o dia todo, troca à meia-noite local | User: "Cartão no lobby agora (Recomendado)" | y |
| De onde vem o kanji do dia | Do deck "kanji-basicos" do catálogo embutido (005), escolhido pela data, sem internet e sem precisar de deck criado | Já está no app, offline (AD-002), tem significado, leituras e exemplo | y - aprovada com a spec |
| O que o cartão do kanji mostra | Kanji, significado, leituras on e kun, e a palavra de exemplo com tradução e botão de ouvir (009) | Os campos que o catálogo já traz | y - aprovada com a spec |
| Contagem "para hoje" | A mesma de cada deck na tela de Decks hoje (`dueToday`), somada | Os números do lobby e da lista batem | y - aprovada com a spec |
| Empate no "deck com mais cartões" | Desempate pelo nome do deck, em ordem alfabética | Ordem previsível e testável | y - aprovada com a spec |
| Meus decks no lobby | Até 5 decks, ordenados por cartões para hoje (maior primeiro) e depois nome; "Ver todos" abre a aba Decks | Resumo, não a lista inteira | y - aprovada com a spec |
| "Ver todos" no Windows | Sempre visível em Meus decks no Windows, como na captura do desktop; no Android só com mais de 5 decks | User: "Corrigir (Recomendado)" | y |
| Cartão do Kanji do dia | Rótulos "Significado", "Leitura" (on e kun em kana com o romaji) e "Palavra de exemplo" (palavra, kana, romaji e tradução); tocar abre a ficha do kanji da aba Escrever | User: "Rótulos + abrir a ficha (Recomendado)" | y |
| De onde vêm as leituras do cartão | Até 3 on e 3 kun do catálogo (as de LOBBY-36), com "…" quando há mais (o 上 tem 11 kun), com o romaji pela conversão que o `KanjiDictionary` usa (`Romaji.fromKana`); a lista completa do `KanjiDictionary` fica na ficha | O `KanjiDictionary` chega a 18 leituras kun por kanji e carregar a escrita na abertura do app atrasaria o Início | y - decisão do agente dentro da escolha da usuária |
| Rodada de fala no lobby | Com um deck em japonês, abre direto; com vários, a usuária escolhe o deck; sem nenhum, avisa que precisa de um deck em japonês | A rodada (010) é sempre de um deck | y - aprovada com a spec |
| Atividades prontas | Lições, Kana, Quiz de kana e Rodada de fala | As atividades que existem hoje | y - aprovada com a spec |
| Lição "aberta" | Conta como aberta quando a usuária entra na lição; a mais recente vale | Simples e previsível | y - aprovada com a spec |
| Guardar a última lição aberta | Fica só no aparelho, fora da exportação | Igual ao progresso do quiz de kana (008); não é dado de estudo | y - aprovada com a spec |
| Voltar no Android | Fora do Início, o voltar leva ao Início; no Início, fecha o app | Padrão de apps com barra inferior | y - aprovada com a spec |
| Aba ao abrir o app | Sempre Início | Pedido: "Ela sempre começa na aba de decks" | y - aprovada com a spec |
| Textos | Português e inglês (AD-005) | Decisão do projeto | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Abrir na página inicial com barra de navegação ⭐ MVP

**User Story**: Como usuária, quero que o app abra numa página inicial com uma barra inferior, para chegar a decks, kana e lições sem caçar ícones.

**Why P1**: É o pedido central; sem isso não há lobby.

**Acceptance Criteria**:

1. WHEN o app abre THEN the system SHALL mostrar a aba Início (o lobby), não a lista de decks.  <!-- LOBBY-01 -->
2. WHERE o app roda no Android the system SHALL mostrar uma barra inferior com as abas Início, Decks, Kana e Lições, nessa ordem.  <!-- LOBBY-02 -->
10. WHERE o app roda no Windows the system SHALL mostrar as abas Início, Decks, Kana e Lições, nessa ordem, numa barra lateral à esquerda, com a engrenagem de Configurações no pé dessa barra (AD-012).  <!-- LOBBY-43 -->
3. WHEN a usuária toca numa aba da barra inferior THEN the system SHALL mostrar a tela daquela aba com a aba marcada como selecionada.  <!-- LOBBY-03 -->
4. WHILE uma tela aberta por cima de uma aba (deck, revisão, lição, quiz, rodada de fala, Configurações) está na frente the system SHALL esconder a barra inferior.  <!-- LOBBY-04 -->
5. WHEN a usuária usa o voltar do Android numa aba que não é Início THEN the system SHALL mostrar a aba Início.  <!-- LOBBY-05 -->
6. WHEN a usuária usa o voltar do Android na aba Início THEN the system SHALL fechar o app.  <!-- LOBBY-06 -->
7. WHEN a usuária toca na engrenagem do lobby THEN the system SHALL abrir as Configurações.  <!-- LOBBY-07 -->
8. The system SHALL mostrar na barra de cima da aba Decks os botões Importar deck e Catálogo, e não mais os de Lições, Kana e Configurações.  <!-- LOBBY-08 -->
9. The system SHALL mostrar todo texto novo em português e em inglês, conforme a língua escolhida.  <!-- LOBBY-09 -->
11. WHILE o tema escolhido nas Configurações é claro the system SHALL mostrar o Início no Android como em `.specs/features/014-pagina-inicial/captures/lobby-celular-claro.png`.  <!-- LOBBY-44 -->
12. WHILE o tema escolhido nas Configurações é escuro the system SHALL mostrar o Início no Android como em `.specs/features/014-pagina-inicial/captures/lobby-celular-escuro.png`.  <!-- LOBBY-45 -->
13. WHILE o tema escolhido nas Configurações é claro the system SHALL mostrar o Início no Windows como em `.specs/features/014-pagina-inicial/captures/lobby-desktop-claro.png`.  <!-- LOBBY-46 -->
14. WHILE o tema escolhido nas Configurações é escuro the system SHALL mostrar o Início no Windows como em `.specs/features/014-pagina-inicial/captures/lobby-desktop-escuro.png`.  <!-- LOBBY-47 -->
15. WHERE o app roda no Windows the system SHALL mostrar no cabeçalho do Início a data de hoje por extenso (dia da semana, dia e mês), na língua escolhida.  <!-- LOBBY-51 -->

**Independent Test**: Abrir o app, ver o Início, tocar em cada aba e voltar com o botão do Android.

---

### P1: Revisão de hoje no lobby ⭐ MVP

**User Story**: Como usuária, quero ver quantos cartões tenho para hoje e começar a revisar com um toque.

**Why P1**: É o que se faz todo dia ao abrir o app.

**Acceptance Criteria**:

1. The system SHALL mostrar no lobby o total de cartões para hoje, igual à soma dos números "para hoje" de todos os decks na aba Decks.  <!-- LOBBY-10 -->
2. WHEN a usuária toca em "Revisar" THEN the system SHALL abrir a revisão do deck com mais cartões para hoje, com empate decidido pelo nome em ordem alfabética.  <!-- LOBBY-11 -->
3. WHEN termina a revisão de um deck aberta pelo lobby e outro deck ainda tem cartões para hoje THEN the system SHALL oferecer "Revisar o próximo deck" com o nome desse deck e o número de cartões, e "Voltar ao início".  <!-- LOBBY-12 -->
4. WHEN a usuária escolhe "Revisar o próximo deck" THEN the system SHALL abrir a revisão do deck oferecido.  <!-- LOBBY-13 -->
5. WHEN termina a revisão de um deck aberta pelo lobby e nenhum deck tem cartões para hoje THEN the system SHALL voltar ao lobby mostrando que não há nada para revisar hoje.  <!-- LOBBY-14 -->
6. IF o total de cartões para hoje é 0 THEN the system SHALL mostrar "Nada para revisar hoje" sem o botão "Revisar".  <!-- LOBBY-15 -->
7. WHEN a usuária volta ao lobby depois de revisar, criar, importar ou apagar um deck THEN the system SHALL mostrar o total e o resumo de decks atualizados.  <!-- LOBBY-16 -->
8. The system SHALL mostrar abaixo do total de hoje, numa linha, cada deck com cartões para hoje e o seu número, na ordem de Meus decks, separados por " · ", cortando com "…" o que não couber.  <!-- LOBBY-48 -->
9. The system SHALL mostrar junto do total de hoje uma barra preenchida na fração revisados hoje ÷ (revisados hoje + para hoje), em que "revisados hoje" é o número de cartões distintos com revisão da agenda registrada no dia local, sem contar o treino livre (`isPractice`); sem nenhum dos dois, a barra fica vazia.  <!-- LOBBY-49 --> <!-- 2026-11-18 user: "Só revisões da agenda (Recomendado)" -->

**Independent Test**: Com dois decks com cartões vencidos, tocar em Revisar, terminar o primeiro e seguir para o segundo.

---

### P1: Meus decks e atividades no lobby ⭐ MVP

**User Story**: Como usuária, quero ver meus decks e as atividades prontas logo na entrada.

**Why P1**: Faz parte do pedido ("um lobby onde aparece decks, atividades prontas e etc.").

**Acceptance Criteria**:

1. The system SHALL mostrar no lobby até 5 decks, ordenados por cartões para hoje (maior primeiro) e depois pelo nome, cada um com o número de cartões para hoje.  <!-- LOBBY-17 -->
10. IF um deck de Meus decks tem 0 cartões para hoje THEN the system SHALL mostrar "em dia" no lugar do número.  <!-- LOBBY-50 -->
2. WHEN a usuária toca num deck do lobby THEN the system SHALL abrir aquele deck, como a aba Decks abre.  <!-- LOBBY-18 -->
3. WHEN a usuária toca em "Ver todos" THEN the system SHALL mostrar a aba Decks.  <!-- LOBBY-19 -->
4. The system SHALL mostrar no lobby os atalhos Lições, Kana, Quiz de kana e Rodada de fala.  <!-- LOBBY-20 -->
5. WHEN a usuária toca em Lições ou Kana THEN the system SHALL mostrar a aba correspondente.  <!-- LOBBY-21 -->
6. WHEN a usuária toca em Quiz de kana THEN the system SHALL abrir a escolha de linhas do quiz de kana.  <!-- LOBBY-22 -->
7. WHEN a usuária toca em Rodada de fala e existe exatamente um deck em japonês THEN the system SHALL abrir a rodada de fala desse deck.  <!-- LOBBY-23 -->
8. WHEN a usuária toca em Rodada de fala e existem dois ou mais decks em japonês THEN the system SHALL pedir que ela escolha o deck e abrir a rodada do escolhido.  <!-- LOBBY-24 -->
9. IF a usuária toca em Rodada de fala e não existe deck em japonês THEN the system SHALL avisar "Crie ou importe um deck em japonês para usar a rodada de fala." sem abrir a rodada.  <!-- LOBBY-25 -->
11. WHERE o app roda no Windows the system SHALL mostrar "Ver todos" em Meus decks com qualquer número de decks, como na captura do desktop.  <!-- LOBBY-54 --> <!-- 2026-11-22 user: "Corrigir (Recomendado)" -->

**Independent Test**: Com 6 decks, ver só 5 no lobby na ordem certa, abrir um e usar cada atalho.

---

### P1: Boas-vindas sem decks ⭐ MVP

**User Story**: Como usuária com o app novo, quero saber por onde começar.

**Why P1**: É a primeira impressão do app; sem decks, revisão e resumo ficam vazios.

**Acceptance Criteria**:

1. WHILE não existe nenhum deck the system SHALL mostrar no lobby uma mensagem de boas-vindas com os botões "Conteúdo pronto", "Importar do Anki" e "Criar deck", no lugar da revisão de hoje e de Meus decks.  <!-- LOBBY-26 -->
2. WHEN a usuária toca em "Conteúdo pronto" THEN the system SHALL abrir o Catálogo.  <!-- LOBBY-27 -->
3. WHEN a usuária toca em "Importar do Anki" THEN the system SHALL abrir a escolha do arquivo `.apkg`, como o Importar da aba Decks.  <!-- LOBBY-28 -->
4. WHEN a usuária toca em "Criar deck" THEN the system SHALL abrir o formulário de criar deck.  <!-- LOBBY-29 -->
5. WHILE não existe nenhum deck the system SHALL continuar mostrando as atividades prontas e o kanji do dia.  <!-- LOBBY-30 -->

**Independent Test**: Apagar todos os decks, abrir o Início e usar cada um dos três botões.

---

### P2: Continuar de onde parei

**User Story**: Como usuária, quero voltar à lição que deixei pela metade com um toque.

**Why P2**: Útil, mas o lobby funciona sem ele.

**Acceptance Criteria**:

1. WHEN a usuária entra numa lição THEN the system SHALL guardar essa lição como a última aberta, substituindo a anterior.  <!-- LOBBY-31 -->
2. WHILE a última lição aberta não está concluída the system SHALL mostrar no lobby "Continuar" com o título dessa lição.  <!-- LOBBY-32 -->
3. WHEN a usuária toca em "Continuar" THEN the system SHALL abrir essa lição.  <!-- LOBBY-33 -->
4. IF a última lição aberta foi concluída ou não existe mais THEN the system SHALL esconder "Continuar".  <!-- LOBBY-34 -->
5. The system SHALL guardar a última lição aberta só no aparelho, fora do arquivo de exportação.  <!-- LOBBY-35 -->

**Independent Test**: Abrir uma lição, sair sem terminar, ver "Continuar" no lobby; concluir e ver sumir.

---

### P2: Kanji do dia

**User Story**: Como usuária, quero ver um kanji diferente a cada dia ao abrir o app.

**Why P2**: Pedido da usuária; o lobby funciona sem ele.

**Acceptance Criteria**:

1. The system SHALL mostrar no lobby um cartão "Kanji do dia" com um kanji do deck "kanji-basicos" do catálogo embutido, seu significado, leituras on e kun, e a palavra de exemplo com tradução.  <!-- LOBBY-36 -->
2. The system SHALL mostrar o mesmo kanji do dia durante todo o dia local e escolher outro kanji no dia seguinte.  <!-- LOBBY-37 -->
3. The system SHALL escolher o kanji do dia só pela data, sem internet e sem depender dos decks da usuária.  <!-- LOBBY-38 -->
4. WHEN a usuária toca em ouvir no cartão do kanji do dia THEN the system SHALL falar a palavra de exemplo em japonês, como os botões de ouvir da 009.  <!-- LOBBY-39 -->
5. The system SHALL mostrar no cartão do kanji do dia os rótulos "Significado" com o significado, "Leitura" com até 3 leituras on e até 3 kun em kana, cada uma seguida do romaji e com "…" quando há mais, e "Palavra de exemplo" com a palavra, sua leitura em kana e em romaji e a tradução, com os rótulos em português ("Significado", "Leitura", "Palavra de exemplo") ou em inglês ("Meaning", "Reading", "Example word") conforme a língua escolhida.  <!-- LOBBY-52 --> <!-- 2026-11-22 user: "Rótulos + abrir a ficha (Recomendado)" -->
6. WHEN a usuária toca no cartão do kanji do dia THEN the system SHALL abrir a ficha desse kanji da aba Escrever (007), com as leituras em kana e romaji, o significado e o botão "Ordem dos traços".  <!-- LOBBY-53 --> <!-- 2026-11-22 user: "Rótulos + abrir a ficha (Recomendado)" -->

**Independent Test**: Mudar a data do relógio falso nos testes e ver o kanji mudar; no mesmo dia, reabrir e ver o mesmo.

---

## Edge Cases

- IF o carregamento dos decks ainda não terminou THEN the system SHALL mostrar um indicador de carregamento no lugar da revisão e de Meus decks.  <!-- LOBBY-40 -->
- WHEN existem 5 decks ou menos THEN the system SHALL mostrar todos no lobby, e no Android sem "Ver todos".  <!-- LOBBY-41 --> <!-- 2026-11-22 só no Android: user: "Corrigir (Recomendado)" -->
- IF a voz japonesa não está instalada THEN the system SHALL mostrar no ouvir do kanji do dia o mesmo aviso da 009.  <!-- LOBBY-42 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| LOBBY-01 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-02 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-03 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-04 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-05 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-06 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-07 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-08 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-09 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-10 | P1: Revisão de hoje | Design | Pending |
| LOBBY-11 | P1: Revisão de hoje | Design | Pending |
| LOBBY-12 | P1: Revisão de hoje | Design | Pending |
| LOBBY-13 | P1: Revisão de hoje | Design | Pending |
| LOBBY-14 | P1: Revisão de hoje | Design | Pending |
| LOBBY-15 | P1: Revisão de hoje | Design | Pending |
| LOBBY-16 | P1: Revisão de hoje | Design | Pending |
| LOBBY-17 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-18 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-19 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-20 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-21 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-22 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-23 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-24 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-25 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-26 | P1: Boas-vindas sem decks | Design | Pending |
| LOBBY-27 | P1: Boas-vindas sem decks | Design | Pending |
| LOBBY-28 | P1: Boas-vindas sem decks | Design | Pending |
| LOBBY-29 | P1: Boas-vindas sem decks | Design | Pending |
| LOBBY-30 | P1: Boas-vindas sem decks | Design | Pending |
| LOBBY-31 | P2: Continuar | Design | Pending |
| LOBBY-32 | P2: Continuar | Design | Pending |
| LOBBY-33 | P2: Continuar | Design | Pending |
| LOBBY-34 | P2: Continuar | Design | Pending |
| LOBBY-35 | P2: Continuar | Design | Pending |
| LOBBY-36 | P2: Kanji do dia | Design | Pending |
| LOBBY-37 | P2: Kanji do dia | Design | Pending |
| LOBBY-38 | P2: Kanji do dia | Design | Pending |
| LOBBY-39 | P2: Kanji do dia | Design | Pending |
| LOBBY-40 | Edge cases | Design | Pending |
| LOBBY-41 | Edge cases | Design | Pending |
| LOBBY-42 | Edge cases | Design | Pending |
| LOBBY-43 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-44 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-45 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-46 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-47 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-48 | P1: Revisão de hoje | Design | Pending |
| LOBBY-49 | P1: Revisão de hoje | Design | Pending |
| LOBBY-50 | P1: Meus decks e atividades | Design | Pending |
| LOBBY-51 | P1: Abrir na página inicial | Design | Pending |
| LOBBY-52 | P2: Kanji do dia | Tasks | T21 |
| LOBBY-53 | P2: Kanji do dia | Tasks | T21 |
| LOBBY-54 | P1: Meus decks e atividades | Tasks | T22 |

**Coverage:** 54 total, 3 mapped to tasks, 51 unmapped ⚠️

---

## Implicit-requirement sweep

| Dimension | Resolution |
| --------- | ---------- |
| Input validation & bounds | LOBBY-17 (até 5 decks), LOBBY-41 |
| Failure / partial-failure | LOBBY-25 (sem deck japonês), LOBBY-34, LOBBY-42 |
| Idempotency / retry | N/A because o lobby só lê dados e abre telas existentes |
| Auth & rate limits | N/A because o app é pessoal e offline |
| Concurrency / ordering | LOBBY-11 e LOBBY-17 (ordem e desempate) |
| Data lifecycle | LOBBY-35 (última lição só no aparelho), LOBBY-37 (troca diária) |
| Observability | N/A because o app não tem registro de eventos |
| External-dependency failure | LOBBY-38 (sem internet), LOBBY-42 (voz ausente) |
| State-transition integrity | LOBBY-12 a LOBBY-14 (sequência de revisão), LOBBY-05/06 (voltar) |

## Differences from the source

None - the product matches the source.

## Sources

- `.specs/STATE.md` Handoff, "Nova ideia (2026-11-17)" - pedido do lobby nas palavras da usuária.
- `context.md` desta feature - decisões da usuária em 2026-11-18.
- `assets/catalog/catalog_ja_v1.json`, deck `kanji-basicos` - dados do kanji do dia.
- ![lobby-celular-claro](captures/lobby-celular-claro.png) - binding - Início no Android, tema claro (390×844)
- ![lobby-celular-escuro](captures/lobby-celular-escuro.png) - binding - Início no Android, tema escuro (390×844)
- ![lobby-desktop-claro](captures/lobby-desktop-claro.png) - binding - Início no Windows, tema claro, barra lateral (1280×800)
- ![lobby-desktop-escuro](captures/lobby-desktop-escuro.png) - binding - Início no Windows, tema escuro, barra lateral (1280×800)
- Quadro com as propostas: https://claude.ai/artifact/5hsNZqJu4eFwjAZYh3E7hb (dados de exemplo: nomes de decks, números e título da lição não são transcritos)

---

## Success Criteria

- [ ] Ao abrir o app, a usuária vê o total para hoje e começa a revisar com um toque.
- [ ] Decks, Kana e Lições ficam a um toque pela barra inferior no Android e no Windows.
