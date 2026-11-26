# 011 Exercício de ouvir Context

**Gathered:** 2026-11-22
**Spec:** `.specs/features/011-exercicio-de-ouvir/spec.md`
**Status:** Ready for design

---

## Feature Boundary

Rodada de ouvir: o app fala uma palavra em japonês com a voz do sistema (AD-009) e a usuária escolhe o significado. Origem no roteiro de 2026-11-12, user: "Ouvir a pronúncia,Exercício de ouvir,Estatísticas e lembrete,Digitar a leitura".

---

## Implementation Decisions

### Resposta

- Escolher o significado entre 4 opções. User: "Escolher o significado (Recomendado)".

### Palavras

- De um deck, como a Rodada de fala da 010: a usuária escolhe o deck e a rodada sorteia cartões dele. User: "De um deck, como a fala (Recomendado)".

### Revisão espaçada

- O acerto/erro conta na agenda do cartão (acertar = Bom, errar = De novo). User: "Conta na agenda".
- Só os cartões na data de revisão contam: a rodada usa primeiro os cartões para hoje; se completar com outros, esses são treino e não mudam a agenda. User: "Só os da data contam (Recomendado)".

### Entrada

- Junto da Rodada de fala: nas ações do deck e um atalho "Ouvir" nas atividades do Início (o celular fica 2-2-2). User: "Junto da Rodada de fala (Recomendado)".

### Tamanho da rodada

- 10 palavras, como a Rodada de fala. User: "10, como a fala (Recomendado)".

### Ouvir de novo

- Ouvir de novo sem limite, com opção de velocidade lenta. User: "Quantas quiser (Recomendado)".

### Agent's Discretion

- Atalho "Ouvir" sem deck em japonês: aviso próprio `lobbyNoJapaneseDeckListen` ("Crie ou importe um deck em japonês para usar a rodada de ouvir."), em vez do aviso da fala (2026-11-23).
- Falha da voz (não ausência) na 1ª palavra: mostra o aviso da 009 e abre a rodada mesmo assim.
- Marca das opções: borda de 2 px e texto em verde/vermelho, sem fundo (THEME-05).

### Declined / Undiscussed Gray Areas → Assumptions

Os padrões do agente (opções do mesmo deck, mínimo 2; Ouvir devagar a 0,5; escrita só depois de responder; resultado N de T + erradas; sair sem confirmação) foram aceitos com a spec, user: "Ok, tudo certo."

---

## Specific References

- Rodada de fala (010): `lib/ui/speaking_page.dart`, `lib/domain/speech/speaking_round.dart`.
- Voz: `Speaker` (009, AD-009).
- Quiz de 4 opções: exercícios das lições (003) e quiz de kana (008).

---

## Deferred Ideas

None yet.
