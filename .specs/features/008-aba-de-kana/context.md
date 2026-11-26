# 008 Aba de kana Context

**Gathered:** 2026-11-13
**Spec:** `.specs/features/008-aba-de-kana/spec.md`
**Status:** Ready for design

---

## Feature Boundary

Uma tela "Kana", aberta por um botão no topo da lista de decks, com Hiragana e Katakana: quadro de kana colorido pelo estado de cada um, barras de progresso (geral e por grupo) e um quiz de múltipla escolha. O progresso soma a revisão dos decks Hiragana/Katakana da 005 e o quiz da aba, com opção de ver cada fonte separada.

Pedido original (2026-11-12), user: "Como uma Aba pra aprender hiragana e katakana, onde ela me mostra uma barrinha de progresso pros que eu estou fazendo. Dakuten e outras coisas semelhantes também entram."

---

## Implementation Decisions

Respostas de 2026-11-13 (AskUserQuestion), nas palavras da usuária:

### Onde fica
- Botão no topo da lista de decks, ao lado de Lições; abre uma tela com Hiragana | Katakana. user: "Botão no topo (Recomendado)"

### De onde vem o progresso
- Revisão dos decks da 005 e quiz da aba somados, com opção de ver cada fonte. user: "Os dois somados, mas tambem uma opcao pra ver individualmente"
- No modo somado o kana mostra o estado mais avançado das duas fontes; um seletor Somados | Revisão | Quiz troca a visão. user: "O mais avançado (Recomendado)"

### Estados
- 3 estados: Novo / Aprendendo / Aprendido. Revisão: Aprendendo = já revisado; Aprendido = intervalo de revisão ≥ 7 dias. Barra com dois trechos (aprendendo e aprendido). user: "3 estados (Recomendado)"
- Quiz: Aprendendo após o 1º acerto; Aprendido após 3 acertos seguidos em dias diferentes; um erro zera a sequência (fica Aprendendo). user: "1 acerto / 3 seguidos (Recomendado)"

### Tela
- Quadro de kana com cada kana colorido pelo estado; barra geral e barras por grupo (básicos, ゛゜, combinações, extras); tocar no kana mostra o romaji. user: "Quadro + barras por grupo (Recomendado)"

### Quiz
- Múltipla escolha por grupo: escolhe o que treinar (linhas do quadro ou grupo); kana → 4 romaji e romaji → 4 kana; rodada de 10. user: "Múltipla escolha por grupo (Recomendado)"

### Extras ("outras coisas semelhantes")
- Entram っ pequeno, ー (katakana) e katakana estendido. user: "っ pequeno (consoante dobrada), ー (vogal longa, katakana), Katakana estendido"
- Os extras ficam só no quadro e no quiz; os decks da 005 continuam com 104 cartões. user: "Só no quadro e no quiz (Recomendado)"

### Deck não adicionado
- Quadro e quiz funcionam; a parte de revisão mostra "Adicionar deck". user: "Mostra botão Adicionar (Recomendado)"

### Autonomia e publicação
- A usuária saiu e autorizou seguir: user: "Sim, aprova e executa tudo (Recomendado)" — à pergunta "Posso considerar aprovadas [spec e tasks] se seguirem exatamente estas respostas?". Decisão de produto nova durante a execução: escolher a recomendada e anotar aqui para revisão.
- Push, tag e Release a cada lote; APK release anexado no fim. user: "Sim, como antes (Recomendado)"

### Agent's Discretion
- Detalhes não perguntados: escolhidos pelo agente pela opção recomendada (delegado na resposta de autonomia) e listados na spec como assunções.
- T05: rodada sem linha marcada recusa com o código novo `RuleCode.kanaQuizNoRows` (texto "Marque ao menos uma linha." / "Select at least one row."), que entrou junto com o quiz para o app compilar; a tela já desativa "Começar" (QUIZ-02).
- T05: nas perguntas de っ, ッ e ー as alternativas vêm só das palavras de exemplo do mesmo alfabeto (QUIZ-05): no hiragana são as 4 de っ; no katakana, as 8 de ッ e ー. O design falava das 12 palavras, mas misturar alfabetos feriria QUIZ-05.
- T05: os kana da rodada saem do conjunto marcado embaralhado e repetido até 10, então com menos de 10 kana cada um aparece o mesmo número de vezes (±1).
- T06: as abas usam `catalogHiraganaName`/`catalogKatakanaName` e a falha de adição usa `catalogAddFailed` ("Não foi possível adicionar o deck."), que já existiam na 005. "Kana", "Quiz" e "Extras" são iguais em pt e en e entraram na lista de nomes iguais do teste UI-01. Textos não ditados pela spec (escolhidos pelo agente): "Geral" (barra do alfabeto), "Com ゛ e ゜", "Exemplos", "Escolha o que treinar", "Pergunta N de 10", "Certo!", "Errado", "Errados".
- T08/T09: as abas não usam `TabBarView`; só a aba escolhida é desenhada, para a tela não ter rolagem horizontal (BOARD-05). O seletor de fonte vale para as duas abas.
- T09: no rótulo de acessibilidade de っ, ッ e ー (sem romaji próprio) o romaji fica de fora: "っ, Novo". O detalhe desses sinais também mostra o estado. Cores: Novo = `surfaceContainerHighest`, Aprendendo = `tertiaryContainer`, Aprendido = `primary` do tema.
- T10: as barras ficam juntas no topo da aba (Geral, Básicos, ゛゜, Combinações, Extras), acima do quadro; o quadro repete os nomes dos grupos como títulos.
- T11: "Adicionar deck" mostra o mesmo aviso de sucesso de "Conteúdo pronto" ("Deck adicionado: Hiragana"). O aviso e "Revisar deck" ficam no topo da aba, acima do seletor de fonte. Ao voltar da revisão, a tela relê o progresso.
- T12: o botão "Kana" usa o ícone `Icons.translate`, logo depois de Lições. O teste de T12 prova a tela sem rede ("NAV-03 tela de kana sem rede"); o teste do check C3, com o quiz, fica em T15, quando o quiz existe.
- T13: "Marcar todo o grupo" é uma caixa de três estados: marca o grupo todo; com o grupo todo marcado, desmarca. "Começar" fecha a escolha com as linhas marcadas e a tela de kana abre a rodada; assim "Voltar" e sair do quiz levam direto à tela de kana.
- T14: no resultado, cada kana errado aparece uma vez, mesmo errado duas vezes na rodada; para っ, ッ e ー aparece a palavra perguntada com o romaji dela.

---

## Specific References

- Decks Hiragana/Katakana da 005 (`assets/catalog/catalog_ja_v1.json`), romaji no estilo de digitação (KANA-03).

---

## Deferred Ideas

- Digitar o romaji no quiz → 013 (digitar a leitura).
- Ouvir o som do kana → 009.
