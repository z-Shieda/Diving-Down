# 008 Aba de kana Specification

**Approved**: 2026-11-13 - user: "Sim, aprova e executa tudo (Recomendado)"

A aprovação foi dada antes de a usuária sair, à pergunta "Você vai sair. O fluxo exige sua aprovação da spec e das tarefas. Posso considerar aprovadas se seguirem exatamente estas respostas?". Esta spec segue as respostas de `context.md`; o que não foi perguntado está em Assumptions com `n` para ela revisar.

## Problem Statement

A usuária está aprendendo a ler hiragana e katakana com os decks da 005, mas não vê quanto já sabe de cada alfabeto nem quais kana faltam. Também não tem um jeito rápido de treinar uma linha do quadro fora da revisão diária, e っ, ー e o katakana estendido não aparecem em lugar nenhum.

Pedido, user: "Como uma Aba pra aprender hiragana e katakana, onde ela me mostra uma barrinha de progresso pros que eu estou fazendo. Dakuten e outras coisas semelhantes também entram."

## Goals

- [ ] Ver, para cada alfabeto, o estado de cada kana (Novo, Aprendendo, Aprendido) num quadro e em barras de progresso, somando revisão e quiz ou vendo cada fonte
- [ ] Treinar linhas ou grupos escolhidos num quiz de múltipla escolha de 10 perguntas, offline
- [ ] Incluir っ, ー e o katakana estendido no quadro, nas barras e no quiz

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Extras (っ, ー, estendido) nos decks Hiragana/Katakana | Ficam só no quadro e no quiz, user: "Só no quadro e no quiz (Recomendado)"; os decks seguem com 104 cartões (KANA-01) |
| Quiz digitando o romaji | Feature 013 (digitar a leitura) |
| Som dos kana | Feature 009 (ouvir a pronúncia) |
| Escrever os kana | Feature 007 (escrita com caneta) |
| Progresso do quiz no arquivo de exportação | Como a conclusão de lições (003), fica só no aparelho; entra na sincronização (004) |
| Barra de abas na parte de baixo do app | Escolhido botão no topo, user: "Botão no topo (Recomendado)" |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Local da tela | Botão "Kana" no topo da lista de decks, ao lado de Lições; tela com abas Hiragana e Katakana | user: "Botão no topo (Recomendado)" | y |
| Fonte do progresso | Revisão dos decks e quiz somados, com seletor Somados / Revisão / Quiz | user: "Os dois somados, mas tambem uma opcao pra ver individualmente" | y |
| Estado somado | O mais avançado das duas fontes | user: "O mais avançado (Recomendado)" | y |
| Estados pela revisão | Novo = sem revisão que conta; Aprendendo = revisado, intervalo atual < 7 dias; Aprendido = intervalo atual ≥ 7 dias | user: "3 estados (Recomendado)" | y |
| Estados pelo quiz | Novo = nenhum acerto; Aprendendo = acertou ao menos uma vez; Aprendido = acertos em 3 dias diferentes desde o último erro | user: "1 acerto / 3 seguidos (Recomendado)" | y |
| Tela | Quadro colorido pelo estado, barra geral e barras por grupo; tocar no kana mostra o romaji | user: "Quadro + barras por grupo (Recomendado)" | y |
| Quiz | Múltipla escolha, escolhe linhas ou grupos, kana→4 romaji e romaji→4 kana, 10 perguntas | user: "Múltipla escolha por grupo (Recomendado)" | y |
| Extras | っ, ー (katakana) e katakana estendido, só no quadro e no quiz | user: "っ pequeno (consoante dobrada), ー (vogal longa, katakana), Katakana estendido"; "Só no quadro e no quiz (Recomendado)" | y |
| Deck não adicionado | Quadro e quiz funcionam; aviso com "Adicionar deck" | user: "Mostra botão Adicionar (Recomendado)" | y |
| Erro depois de Aprendido no quiz | Volta a Aprendendo (a sequência zera) | Resposta "um erro volta a contagem para zero (fica Aprendendo)" | y |
| Como っ, ッ e ー caem no quiz | Por palavras curtas: きって, がっこう, ざっし, いっぱい (っ); ベッド, カップ, ネット, ロボット (ッ); コーヒー, ケーキ, ルール, スーパー (ー); a resposta é o romaji da palavra; acertar ou errar a palavra conta para o item | Um sinal sozinho não tem romaji próprio; a palavra mostra o efeito | n |
| Romaji do katakana estendido | ファ fa, フィ fi, フェ fe, フォ fo, ティ ti, ディ di, トゥ tu, ドゥ du, ウィ wi, ウェ we, ヴァ va, ヴィ vi, ヴ vu, ヴェ ve, ヴォ vo, シェ she, ジェ je, チェ che, ツァ tsa, デュ dyu, フュ fyu (21 itens) | Leitura mais comum; ウォ fica de fora porque seria "wo", igual a ヲ | n |
| Escolha do quiz | Lista de grupos; cada grupo com suas linhas marcáveis e um "marcar o grupo todo"; pelo menos uma linha | Atende "linhas ou grupo" com uma tela só | n |
| Rodada com menos de 10 kana marcados | Os kana se repetem até completar 10 perguntas; as alternativas erradas vêm do mesmo alfabeto | A rodada tem sempre 10 perguntas | n |
| Sentido da pergunta | Sorteado a cada pergunta: kana→romaji ou romaji→kana | Treina os dois sentidos | n |
| Depois de responder | Mostra certo/errado com a resposta certa e o botão "Continuar", como o exercício da 003 | Mesmo padrão já aprovado na 003 | n |
| Sair do quiz no meio | Sem confirmação; respostas já dadas ficam gravadas | Cada resposta é gravada na hora | n |
| Fim do quiz | Mostra "Acertou X de 10" e os kana errados, com "Jogar de novo" e "Voltar" | Fecha a rodada com o que errou | n |
| Barras na visão Revisão | O grupo de extras não tem barra e seus kana aparecem como Novo | Extras não estão nos decks | n |
| Botão "Revisar" na tela | Com o deck adicionado, "Revisar deck" abre a revisão de hoje desse deck | Estudar pela revisão sem voltar à lista | n |
| Associação cartão↔kana | Cartão do deck com catalogId "hiragana"/"katakana" cuja frente é o kana | É o que a 005 grava | n |

**Open questions:** none - all resolved or logged above. As linhas com `n` foram decididas pelo agente com autorização da usuária ("Sim, aprova e executa tudo (Recomendado)") e ficam para ela revisar.

---

## User Stories

### P1: Abrir a tela de kana ⭐ MVP

**User Story**: Como estudante, quero uma tela de kana a um toque da lista de decks, para acompanhar os dois alfabetos.

**Why P1**: É a porta de entrada de tudo.

**Acceptance Criteria**:

1. WHEN a usuária toca no botão "Kana" no topo da lista de decks THEN o sistema SHALL abrir a tela "Kana" com as abas "Hiragana" e "Katakana", com "Hiragana" selecionada  <!-- NAV-01 -->
2. The system SHALL mostrar todos os textos da tela de kana e do quiz em português e em inglês, conforme a língua do app (AD-005)  <!-- NAV-02 -->
3. The system SHALL funcionar na tela de kana e no quiz sem internet  <!-- NAV-03 -->

**Independent Test**: Em modo avião, tocar em "Kana" e ver as duas abas.

---

### P1: Quadro de kana ⭐ MVP

**User Story**: Como estudante, quero ver o quadro de cada alfabeto com a cor do estado de cada kana, para saber o que falta.

**Why P1**: É o "o que eu já sei" pedido.

**Acceptance Criteria**:

1. The system SHALL mostrar no quadro de cada alfabeto os grupos nesta ordem: básicos (46), com ゛ e ゜ (25), combinações (33) e extras (hiragana: っ; katakana: ッ, ー e os 21 do katakana estendido), cada grupo na ordem do quadro da 005  <!-- BOARD-01 -->
2. The system SHALL mostrar cada kana do quadro com uma cor diferente para Novo, Aprendendo e Aprendido, e com o rótulo de acessibilidade "<kana>, <romaji>, <estado>"  <!-- BOARD-02 -->
3. WHEN a usuária toca num kana dos básicos, ゛゜, combinações ou katakana estendido THEN o sistema SHALL mostrar o kana, o seu romaji (estilo da 005, KANA-03; estendido conforme a tabela de Assumptions) e o seu estado  <!-- BOARD-03 -->
4. WHEN a usuária toca em っ, ッ ou ー THEN o sistema SHALL mostrar o que o sinal faz ("dobra a consoante seguinte" / "alonga a vogal anterior") e as 4 palavras de exemplo com romaji  <!-- BOARD-04 -->
5. The system SHALL caber o quadro numa tela de 360 dp de largura sem rolagem horizontal, rolando na vertical  <!-- BOARD-05 -->
6. WHILE os dados de progresso estão sendo lidos o sistema SHALL mostrar um indicador de carregamento no lugar do quadro  <!-- BOARD-06 -->

**Independent Test**: Abrir Katakana, rolar até os extras, tocar em ティ e ver "ti"; tocar em ー e ver コーヒー "koohii".

---

### P1: Estado de cada kana ⭐ MVP

**User Story**: Como estudante, quero que o estado venha do que eu fiz na revisão e no quiz, para a barra refletir meu estudo real.

**Why P1**: Sem a regra, as cores não significam nada.

**Acceptance Criteria**:

1. The system SHALL dar pela revisão o estado Novo a um kana cujo cartão não tem revisão que conta para a agenda (as de treino não contam, 002), ou cujo deck não foi adicionado  <!-- STATE-01 -->
2. The system SHALL dar pela revisão o estado Aprendendo a um kana cujo cartão tem revisão que conta e intervalo atual menor que 7 dias  <!-- STATE-02 -->
3. The system SHALL dar pela revisão o estado Aprendido a um kana cujo cartão tem intervalo atual de 7 dias ou mais  <!-- STATE-03 -->
4. The system SHALL dar pelo quiz o estado Novo a um kana sem nenhum acerto no quiz  <!-- STATE-04 -->
5. The system SHALL dar pelo quiz o estado Aprendido a um kana com acertos em 3 dias diferentes (dia local) depois do seu último erro, ou sem erro  <!-- STATE-05 -->
6. The system SHALL dar pelo quiz o estado Aprendendo a um kana com ao menos um acerto que não está Aprendido (STATE-05)  <!-- STATE-06 -->
7. The system SHALL dar na visão Somados o estado mais avançado entre revisão e quiz (Novo < Aprendendo < Aprendido)  <!-- STATE-07 -->
8. The system SHALL associar o cartão ao kana pela frente do cartão nos decks adicionados do catálogo com id "hiragana" ou "katakana"  <!-- STATE-08 -->

**Independent Test**: Kana あ com 3 acertos no quiz em dias seguidos → Aprendido no Quiz e no Somados; errar uma vez → Aprendendo.

---

### P1: Barras de progresso ⭐ MVP

**User Story**: Como estudante, quero uma barrinha de progresso de cada alfabeto e de cada grupo, para ver o avanço de longe.

**Why P1**: É o centro do pedido.

**Acceptance Criteria**:

1. The system SHALL mostrar em cada aba uma barra geral e uma barra por grupo (básicos, ゛゜, combinações, extras), cada uma com dois trechos: Aprendido e Aprendendo, proporcionais ao total do grupo  <!-- PROG-01 -->
2. The system SHALL mostrar junto de cada barra o texto "<A> aprendidos · <B> aprendendo · de <N>", com N = 105 para o total do hiragana e 127 para o total do katakana na visão Somados ou Quiz  <!-- PROG-02 -->
3. WHEN a usuária escolhe Somados, Revisão ou Quiz no seletor THEN o sistema SHALL recalcular as cores do quadro e as barras com os estados dessa fonte (STATE-01 a STATE-07)  <!-- PROG-03 -->
4. WHILE a visão Revisão está escolhida o sistema SHALL esconder a barra do grupo de extras, contar o total sem os extras (104) e mostrar os extras como Novo  <!-- PROG-04 -->
5. The system SHALL abrir a tela de kana na visão Somados  <!-- PROG-05 -->
6. WHEN a usuária volta à tela de kana depois de revisar ou de um quiz THEN o sistema SHALL mostrar o quadro e as barras com os estados novos  <!-- PROG-06 -->

**Independent Test**: Com 2 kana Aprendidos e 3 Aprendendo nos básicos do hiragana, a barra dos básicos mostra "2 aprendidos · 3 aprendendo · de 46".

---

### P1: Quiz de múltipla escolha ⭐ MVP

**User Story**: Como estudante, quero treinar as linhas que escolho num quiz rápido, para fixar os kana fora da revisão diária.

**Why P1**: É a outra fonte de progresso aprovada.

**Acceptance Criteria**:

1. WHEN a usuária toca em "Quiz" numa aba THEN o sistema SHALL mostrar os grupos do alfabeto da aba, cada um com suas linhas (ex.: あ行, か行; combinações por consoante; extras como uma linha) para marcar, e um "marcar todo o grupo" por grupo  <!-- QUIZ-01 -->
2. WHILE nenhuma linha está marcada o sistema SHALL manter "Começar" desativado  <!-- QUIZ-02 -->
3. WHEN a usuária toca em "Começar" THEN o sistema SHALL iniciar uma rodada de exatamente 10 perguntas com kana sorteados das linhas marcadas, repetindo kana quando houver menos de 10  <!-- QUIZ-03 -->
4. The system SHALL fazer cada pergunta num de dois sentidos, sorteado: o kana com 4 romaji para escolher, ou o romaji com 4 kana para escolher  <!-- QUIZ-04 -->
5. The system SHALL ter em cada pergunta exatamente 4 alternativas diferentes entre si, uma certa, com as erradas do mesmo alfabeto e sem duas com o mesmo romaji  <!-- QUIZ-05 -->
6. WHEN a pergunta é sobre っ, ッ ou ー THEN o sistema SHALL mostrar uma das 4 palavras de exemplo do sinal e alternativas de romaji de palavras (kana→romaji) ou de palavras escritas (romaji→kana), uma certa  <!-- QUIZ-06 -->
7. WHEN a usuária escolhe uma alternativa THEN o sistema SHALL gravar o acerto ou o erro desse kana com a data e hora, marcar a certa e, se errou, a escolhida, e mostrar "Continuar"  <!-- QUIZ-07 -->
8. WHEN a usuária responde a 10ª pergunta e toca em "Continuar" THEN o sistema SHALL mostrar "Acertou X de 10", os kana errados com o romaji, e os botões "Jogar de novo" (mesmas linhas) e "Voltar"  <!-- QUIZ-08 -->
9. IF a usuária sai do quiz antes da 10ª pergunta THEN o sistema SHALL manter gravadas as respostas já dadas e voltar à tela de kana sem pedir confirmação  <!-- QUIZ-09 -->

**Independent Test**: Marcar só あ行, começar, responder 10 perguntas só com あいうえお; errar uma e vê-la no resultado.

---

### P2: Decks de revisão a partir da tela

**User Story**: Como estudante, quero adicionar ou revisar o deck do alfabeto dali mesmo, para não voltar à lista.

**Why P2**: A tela funciona sem isso, mas a fonte Revisão depende do deck.

**Acceptance Criteria**:

1. WHILE o deck do alfabeto da aba não foi adicionado o sistema SHALL mostrar o aviso "O deck <Hiragana|Katakana> ainda não foi adicionado" com o botão "Adicionar deck"  <!-- DECK-01 -->
2. WHEN a usuária toca em "Adicionar deck" THEN o sistema SHALL adicionar o deck do catálogo como em "Conteúdo pronto" (005), trocar o aviso pelo botão "Revisar deck" e o deck SHALL aparecer na lista de decks  <!-- DECK-02 -->
3. WHEN a usuária toca em "Revisar deck" THEN o sistema SHALL abrir a revisão de hoje desse deck, como na lista de decks  <!-- DECK-03 -->
4. IF a adição do deck falha THEN o sistema SHALL mostrar "Não foi possível adicionar o deck." e manter o aviso com "Adicionar deck"  <!-- DECK-04 -->

**Independent Test**: Sem o deck Katakana, abrir a aba Katakana, tocar em "Adicionar deck", ver "Revisar deck" e o deck na lista.

---

## Edge Cases

- IF o cartão de um kana foi apagado do deck THEN o sistema SHALL dar a esse kana o estado Novo pela revisão  <!-- STATE-09 -->
- IF o deck do catálogo foi apagado THEN o sistema SHALL dar a todos os kana do alfabeto o estado Novo pela revisão e mostrar de novo "Adicionar deck"  <!-- STATE-10 -->
- WHEN o quiz grava respostas THEN o sistema SHALL não criar revisões nos decks nem mudar a agenda (002)  <!-- QUIZ-10 -->

### Implicit-requirement dimensions

| Dimension | Coverage |
| --------- | -------- |
| Input validation & bounds | QUIZ-02 (nada marcado), QUIZ-03 (sempre 10), QUIZ-05 (4 alternativas distintas) |
| Failure / partial-failure states | DECK-04; QUIZ-09 (sair no meio) |
| Idempotency / retry / duplicate | DECK-02 usa a adição da 005, que já impede deck duplicado ("Já adicionado") |
| Auth boundaries & rate limits | N/A because o app é pessoal e offline, sem contas |
| Concurrency / ordering | N/A because cada resposta é gravada antes da próxima pergunta, num só aparelho |
| Data lifecycle / expiry | STATE-09, STATE-10; respostas do quiz ficam para sempre e fora da exportação (Out of Scope) |
| Observability | N/A because o app não tem registro de uso |
| External-dependency failure | N/A because tudo é local (NAV-03) |
| State-transition integrity | STATE-01 a STATE-07 |

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| NAV-01 | P1: Abrir a tela | Phase 3 (T08), Phase 3 (T12) | Implemented |
| NAV-02 | P1: Abrir a tela | Phase 2 (T06), Phase 3 (T12) | Implemented |
| NAV-03 | P1: Abrir a tela | Phase 3 (T12), Phase 4 (T15) | Implemented |
| BOARD-01 | P1: Quadro | Phase 1 (T02), Phase 3 (T09) | Implemented |
| BOARD-02 | P1: Quadro | Phase 3 (T09) | Implemented |
| BOARD-03 | P1: Quadro | Phase 1 (T02), Phase 3 (T09) | Implemented |
| BOARD-04 | P1: Quadro | Phase 1 (T02), Phase 3 (T09) | Implemented |
| BOARD-05 | P1: Quadro | Phase 3 (T09) | Implemented |
| BOARD-06 | P1: Quadro | Phase 3 (T08) | Implemented |
| STATE-01 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-02 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-03 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-04 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-05 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-06 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-07 | P1: Estado | Phase 1 (T03) | Implemented |
| STATE-08 | P1: Estado | Phase 1 (T04) | Implemented |
| STATE-09 | Edge | Phase 1 (T04) | Implemented |
| STATE-10 | Edge | Phase 1 (T04), Phase 3 (T11) | Implemented |
| PROG-01 | P1: Barras | Phase 1 (T04), Phase 3 (T10) | Implemented |
| PROG-02 | P1: Barras | Phase 1 (T04), Phase 3 (T10) | Implemented |
| PROG-03 | P1: Barras | Phase 3 (T08) | Implemented |
| PROG-04 | P1: Barras | Phase 1 (T04), Phase 3 (T10) | Implemented |
| PROG-05 | P1: Barras | Phase 3 (T08) | Implemented |
| PROG-06 | P1: Barras | Phase 4 (T15) | Implemented |
| QUIZ-01 | P1: Quiz | Phase 4 (T13), Phase 4 (T15) | Implemented |
| QUIZ-02 | P1: Quiz | Phase 4 (T13) | Implemented |
| QUIZ-03 | P1: Quiz | Phase 1 (T05), Phase 4 (T14) | Implemented |
| QUIZ-04 | P1: Quiz | Phase 1 (T05), Phase 4 (T14) | Implemented |
| QUIZ-05 | P1: Quiz | Phase 1 (T05) | Implemented |
| QUIZ-06 | P1: Quiz | Phase 1 (T05), Phase 4 (T14) | Implemented |
| QUIZ-07 | P1: Quiz | Phase 1 (T01, T05), Phase 4 (T14) | Implemented |
| QUIZ-08 | P1: Quiz | Phase 4 (T14) | Implemented |
| QUIZ-09 | P1: Quiz | Phase 4 (T14) | Implemented |
| QUIZ-10 | Edge | Phase 1 (T05) | Implemented |
| DECK-01 | P2: Decks | Phase 3 (T11) | Implemented |
| DECK-02 | P2: Decks | Phase 3 (T11) | Implemented |
| DECK-03 | P2: Decks | Phase 2 (T07), Phase 3 (T11) | Implemented |
| DECK-04 | P2: Decks | Phase 3 (T11) | Implemented |

**Coverage:** 39 total, 0 mapped to tasks, 39 unmapped ⚠️ (mapeados na fase Tasks)

## Sources

- `.specs/features/008-aba-de-kana/context.md` - respostas da usuária de 2026-11-13
- `.specs/features/005-conteudo-pronto/spec.md` - decks Hiragana/Katakana (KANA-01 a KANA-05) e "Conteúdo pronto"
- `.specs/STATE.md` - AD-003, AD-005, AD-008 e o roteiro aprovado

## Success Criteria

- [ ] Da lista de decks ao quadro de hiragana em 1 toque, offline
- [ ] Um quiz de 10 perguntas termina em menos de 1 minuto
