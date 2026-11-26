# 010 Atividades com voz Context

**Gathered:** 2026-11-16
**Spec:** `.specs/features/010-atividades-com-voz/spec.md`
**Status:** Em discussão

---

## Feature Boundary

O app mostra palavras de um deck japonês, pede que a usuária fale cada uma e mostra a % de acerto da pronúncia. A % é a semelhança entre o texto reconhecido pelo sistema e a palavra, não uma avaliação fonética. Pedido original, user: "Atividades com voz, o app me mostra palavras e solicita que eu fale, e mostra a % que eu acertei da pronúncia."

---

## Implementation Decisions

### Onde fica

- Cada deck japonês ganha um botão "Falar" na lista de decks, ao lado de Revisar, que abre uma rodada só de pronúncia. User: "Botão em cada deck (Recomendado)"

### Palavras da rodada

- Sorteia 10 cartões do deck que já foram revisados pelo menos uma vez. User: "10 já estudados (Recomendado)"

### Resultado

- Mostra a % de cada palavra e a média no fim; nada é salvo e a agenda de revisão não muda. Estatísticas ficam para a 012. User: "Só mostra (Recomendado)"

### Internet

- Prefere o reconhecimento offline; sem ele, usa o online do sistema e avisa que precisa de internet. Exceção ao AD-002 só para esta atividade. User: "Usa com internet (Recomendado)"

### Tentativas

- Até 3 tentativas por palavra; vale a melhor %. "Próxima" segue a qualquer momento. User: "Até 3, vale a melhor (Recomendado)"

### O que aparece depois de falar

- O texto que o sistema entendeu e os botões Ouvir/Ouvir devagar da 009. User: "O que foi ouvido + Ouvir (Recomendado)"

### A palavra mostrada

- Frente do cartão e a leitura embaixo, segundo as opções de leitura do app; tradução oculta. User: "Frente + leitura (Recomendado)"

### Agent's Discretion

(nenhuma ainda)

### Declined / Undiscussed Gray Areas → Assumptions

(a preencher na spec)

---

## Specific References

No specific requirements - open to standard approaches

---

## Deferred Ideas

- Guardar a % por cartão e estatísticas de pronúncia: 012 estatísticas.
