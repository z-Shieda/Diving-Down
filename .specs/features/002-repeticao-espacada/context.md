# 002 — Repetição espaçada e tema escuro Context

**Gathered:** 2026-11-10
**Spec:** `.specs/features/002-repeticao-espacada/spec.md`
**Status:** Esperando a aprovação da spec

---

## Feature Boundary

O app escolhe quais cartões revisar em cada dia, a partir de quatro respostas e do histórico gravado, e passa a abrir em tema escuro.

---

## Implementation Decisions

Respostas às perguntas, em 2026-11-10 - user: "1-A 2-B 3-A 4-A 5-A 6-A".

### Tema (1-A)

- O app abre escuro; as configurações têm a opção Escuro / Claro.
- Pedido original - user: "Na proxima SPEC eu NECESSITO que seja adicionado o tema escuro, ou que o tema claro vire o tema escuro por completo."

### Botões da resposta (2-B)

- Quatro botões: Errei, Difícil, Bom, Fácil.

### Limite de cartões novos (3-A)

- 20 por dia, por deck, e a usuária pode mudar o número em cada deck.

### Nada para revisar hoje (4-A)

- Mensagem "Nada para revisar hoje" e botão "Revisar tudo mesmo assim", um treino livre que não muda a agenda.

### Revisões já feitas (5-A)

- A agenda é calculada a partir do histórico já gravado; nada se perde.
- Consequência da 2-B: a revisão passa a guardar uma de quatro respostas, então o arquivo de exportação vai para a versão 2 e a importação continua aceitando a versão 1.

### Lista de decks (6-A)

- Cada deck mostra quantos cartões há para hoje ("12 para hoje").

### Agent's Discretion

Algoritmo de agendamento (SM-2 ou FSRS): comparado no Design, com recomendação para aprovação.

---

## Specific References

As quatro respostas seguem o modelo do Anki, citado na pergunta 2.

---

## Deferred Ideas

- Importar arquivos do Anki para usar uma base maior (spec 006) - user: "Existe alguma forma de conseguirmos exportar arquivos que são compativeis com o Anki direto pro nosso projeto? Assim eu uso uma base de conhecimento maior."
- Gerar cartões com base no avanço da usuária - user: "Ou alguma forma de alimentar seus conhecimentos para que você desenvolva diversos cartões com base no meu avanco em conhecimento"
- Editar e anotar PDF, estilo Obsidian (spec futura).
- Escrita com caneta e mesa digitalizadora dentro do app (spec 007).
