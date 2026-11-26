# 014-pagina-inicial Context

**Gathered:** 2026-11-18
**Spec:** `.specs/features/014-pagina-inicial/spec.md`
**Status:** Em discussão

---

## Feature Boundary

O app passa a abrir numa página inicial (lobby) em vez da lista de decks. Pedido da usuária (2026-11-17): "quero que tenha uma pagina "Main" na interface, um lobby onde aparece decks, atividades prontas e etc. Sinto que a interface ta muito com cara de teste ainda. Ela sempre começa na aba de decks".

---

## Implementation Decisions

### Navegação

- Barra inferior fixa com as abas Início, Decks, Kana e Lições. User: "Barra inferior (Recomendado)".

### Conteúdo do lobby

- Revisão de hoje, Meus decks (resumo), Atividades prontas e Continuar de onde parei. User: "Revisão de hoje, Meus decks (resumo), Atividades prontas, Continuar de onde parei".
- Pedido extra, user: "Há possibilidade de colocar um Wigget que mostra um Kanji aleatorio todo dia ? (isso apenas pra Android, no PC é outro menu)". Decisão: cartão "Kanji do dia" no lobby (Android e Windows), o mesmo o dia todo, trocando a cada dia; o widget do Android vira feature própria. User: "Cartão no lobby agora (Recomendado)".

### Revisar a partir do lobby

- "Revisar" começa pelo deck com mais cartões vencidos; ao terminar, oferece o próximo deck que ainda tem revisão. User: "Um deck após o outro (Recomendado)".

### Continuar de onde parei

- Lembra a última lição aberta e não concluída; some quando não houver lição aberta pendente. User: "Última lição não concluída (Recomendado)".

### Ações extras

- Configurações vira uma engrenagem no lobby; Importar deck (Anki) e Catálogo vão para a tela de Decks, junto do "Criar deck". User: "Divididos (Recomendado)".

### App vazio

- Sem nenhum deck, o lobby mostra boas-vindas com três caminhos: Catálogo, importar do Anki, criar deck. User: "Boas-vindas com 3 caminhos (Recomendado)".

### Agent's Discretion

(nenhum ainda)

### Declined / Undiscussed Gray Areas → Assumptions

(nenhum ainda)

---

## Specific References

No specific requirements - open to standard approaches.

---

## Deferred Ideas

- Refazer as capturas do Início no celular: a 007 (T25) acrescentou o atalho Escrever e compactou os atalhos de atividades só no celular (ícone e nome numa linha, 3 linhas: 2, 2, 1). User: "Compactar os atalhos".

- Widget "Kanji do dia" na tela inicial do Android (fora do app), reaproveitando o sorteio do cartão do lobby. Feature própria, a pôr na fila.
