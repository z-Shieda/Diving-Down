# 014-pagina-inicial Context

**Gathered:** 2026-11-18
**Spec:** `.specs/features/014-pagina-inicial/spec.md`
**Status:** Em discussão

---

## Feature Boundary

O app passa a abrir numa página inicial (lobby) em vez da lista de decks. Pedido do usuário (2026-11-17).

---

## Implementation Decisions

### Navegação

- Barra inferior fixa com as abas Início, Decks, Kana e Lições.

### Conteúdo do lobby

- Revisão de hoje, Meus decks (resumo), Atividades prontas e Continuar de onde parei.
- Pedido extra. Decisão: cartão "Kanji do dia" no lobby (Android e Windows), o mesmo o dia todo, trocando a cada dia; o widget do Android vira feature própria.

### Revisar a partir do lobby

- "Revisar" começa pelo deck com mais cartões vencidos; ao terminar, oferece o próximo deck que ainda tem revisão.

### Continuar de onde parei

- Lembra a última lição aberta e não concluída; some quando não houver lição aberta pendente.

### Ações extras

- Configurações vira uma engrenagem no lobby; Importar deck (Anki) e Catálogo vão para a tela de Decks, junto do "Criar deck".

### App vazio

- Sem nenhum deck, o lobby mostra boas-vindas com três caminhos: Catálogo, importar do Anki, criar deck.

### Agent's Discretion

(nenhum ainda)

### Declined / Undiscussed Gray Areas → Assumptions

(nenhum ainda)

---

## Specific References

No specific requirements - open to standard approaches.

---

## Deferred Ideas

- Refazer as capturas do Início no celular: a 007 (T25) acrescentou o atalho Escrever e compactou os atalhos de atividades só no celular (ícone e nome numa linha, 3 linhas: 2, 2, 1).

- Widget "Kanji do dia" na tela inicial do Android (fora do app), reaproveitando o sorteio do cartão do lobby. Feature própria, a pôr na fila.
