# 004 — Sincronização Context

**Gathered:** 2026-11-12
**Spec:** `.specs/features/004-sincronizacao/spec.md`
**Status:** Ready for design

---

## Feature Boundary

O mesmo conteúdo de estudo (decks, cartões, revisões, lições importadas e lições concluídas) no celular Android e no PC Windows, sincronizado pelo OneDrive da usuária, sem servidor próprio (AD-004).

---

## Implementation Decisions

### Nuvem
- Só OneDrive (conta Microsoft da usuária). User: "Só OneDrive".
- Google Drive fica fora desta feature.

### Quando sincroniza
- Automática ao abrir o app e ao terminar uma revisão ou lição, e um botão "Sincronizar agora". Sem internet, tenta de novo na próxima vez. User: "Automática + botão (Recomendado)".

### Conflito
- Vale a mudança mais recente, pelo relógio; apagar vence editar; sem perguntas. As revisões dos dois lados são sempre juntadas. User: "A mudança mais recente (Recomendado)".

### Primeira sincronização e configurações
- Os dados dos dois aparelhos são juntados; decks com o mesmo nome e idioma viram um só. As Configurações (idioma, romaji/kana, tema) ficam separadas em cada aparelho. User: "Juntar; config. por aparelho (Recomendado)".

### Agent's Discretion
Nenhuma área foi delegada.

### Declined / Undiscussed Gray Areas → Assumptions
Os padrões abaixo foram escolhidos pelo agente e estão na tabela de Assumptions do spec para a usuária corrigir na aprovação: cartões iguais em decks juntados, lições importadas iguais, desconectar a conta, onde aparece o estado da sincronização.

---

## Specific References

Nenhuma - aberto a abordagens padrão.

---

## Deferred Ideas

- Google Drive como segunda nuvem (feature futura).

---

## Design (2026-11-12)

- Abordagem: login no navegador que volta para o app (Android e Windows) e um arquivo único na nuvem, como no SYNC-08. User: "Navegador + arquivo único (Recomendado)".
- Registro do app: a Microsoft exige uma conta Azure (diretório) para registrar o app desde 2024. A usuária pediu o passo a passo do Azure e do Google Drive antes de decidir a nuvem. User: "Ver antes e decidir depois". O design fica em Draft até essa escolha.
- Comparação entregue à usuária em 2026-11-12 (pesquisa na web): Azure exige telefone e cartão (no Brasil, só cartão de crédito) com bloqueio temporário de ~US$ 1, sem cobrança; a conta gratuita é desativada se não for atualizada (não confirmado se o registro do app sobrevive). Google Cloud: sem cartão; o escopo `drive.appdata` é não sensível, então o app pode ser publicado "Em produção" sem verificação e o login não expira a cada 7 dias (expira em modo Teste). Aguardando a escolha da nuvem.

## Pedido vindo da 007 (2026-11-22)

- A sincronização precisa levar também o histórico da escrita (kanji, contagens, datas) e a lista de Frases da 007. User: "Já planejamos isso, seria alguma integração com o Google Drive/One Drive. Um arquvio sincronizado que salva o progresso"
