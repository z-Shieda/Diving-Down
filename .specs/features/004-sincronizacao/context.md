# 004 — Sincronização Context

**Gathered:** 2026-11-12
**Spec:** `.specs/features/004-sincronizacao/spec.md`
**Status:** Ready for design

---

## Feature Boundary

O mesmo conteúdo de estudo (decks, cartões, revisões, lições importadas e lições concluídas) no celular Android e no PC Windows, sincronizado pelo OneDrive do usuário, sem servidor próprio (AD-004).

---

## Implementation Decisions

### Nuvem
- Só OneDrive (conta Microsoft do usuário).
- Google Drive fica fora desta feature.

### Quando sincroniza
- Automática ao abrir o app e ao terminar uma revisão ou lição, e um botão "Sincronizar agora". Sem internet, tenta de novo na próxima vez.

### Conflito
- Vale a mudança mais recente, pelo relógio; apagar vence editar; sem perguntas. As revisões dos dois lados são sempre juntadas.

### Primeira sincronização e configurações
- Os dados dos dois aparelhos são juntados; decks com o mesmo nome e idioma viram um só. As Configurações (idioma, romaji/kana, tema) ficam separadas em cada aparelho.

### Agent's Discretion
Nenhuma área foi delegada.

### Declined / Undiscussed Gray Areas → Assumptions
Os padrões abaixo foram escolhidos pelo agente e estão na tabela de Assumptions do spec para o usuário corrigir na aprovação: cartões iguais em decks juntados, lições importadas iguais, desconectar a conta, onde aparece o estado da sincronização.

---

## Specific References

Nenhuma - aberto a abordagens padrão.

---

## Deferred Ideas

- Google Drive como segunda nuvem (feature futura).
