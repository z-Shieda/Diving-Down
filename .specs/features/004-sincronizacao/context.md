# 004 — Sincronização Context

> **Revisão 3 (2026-11-28)**: este arquivo registra a revisão 2 (Google Drive com login OAuth), implementada e depois retirada pelo AD-017. A revisão em vigor está em `spec.md` e `design.md`; as regras de junção registradas aqui continuam valendo.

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

- ~~Google Drive como segunda nuvem~~ entrou na revisão de 2026-11-27.
- OneDrive como opção visível: quando o usuário fizer o registro no Azure.

---

## Design (2026-11-12)

- Abordagem: login no navegador que volta para o app (Android e Windows) e um arquivo único na nuvem, como no SYNC-08.
- Registro do app: a Microsoft exige uma conta Azure (diretório) para registrar o app desde 2024. O usuário pediu o passo a passo do Azure e do Google Drive antes de decidir a nuvem. O design fica em Draft até essa escolha.
 a conta gratuita é desativada se não for atualizada (não confirmado se o registro do app sobrevive). Google Cloud: sem cartão; o escopo `drive.appdata` é não sensível, então o app pode ser publicado "Em produção" sem verificação e o login não expira a cada 7 dias (expira em modo Teste). Aguardando a escolha da nuvem.

## Pedido vindo da 007 (2026-11-22)

- A sincronização precisa levar também o histórico da escrita (kanji, contagens, datas) e a lista de Frases da 007.

## Revisão (2026-11-27): duas nuvens, Linux e dados novos

- Pedido: sync com as duas nuvens.
- Duas nuvens, uma por vez: cada aparelho escolhe Google Drive ou OneDrive em Configurações; aparelhos na mesma nuvem sincronizam entre si.
 Só Google Drive entra agora; o código fica pronto para o OneDrive, mas a opção da Microsoft só aparece quando houver o registro.
- Dados: todo o estudo - decks, cartões, revisões, lições importadas e concluídas, histórico da escrita e Frases (007), dias estudados e sequência (012), quiz de kana (008), lição do Continuar (014); Configurações e lembrete ficam em cada aparelho.
- Aparelhos: Android, Windows e Linux.
- Isso substitui "Só OneDrive" (2026-11-12) e tira o Google Drive de Deferred Ideas; o OneDrive passa a Deferred Ideas até o registro no Azure.

## Design (revisão de 2026-11-27)

- Login: `google_sign_in` (folha de contas do Android) no celular e navegador com retorno ao app no Windows e no Linux.
- Gravação: arquivo único, conferindo a `version` do arquivo antes de gravar; corrida rara se resolve na rodada seguinte.
- Sem senha própria do app; nenhum passo a mais para estudar. O design já não tinha senha do app; a "senha do cadastro" era o `client_secret`, invisível para o usuário. Explicitado no design.
- Desconectar no PC revoga o acesso no Google (refresh token), não só apaga a cópia local; offline, tenta na abertura seguinte.
- Flags de segurança 6, 7, 8, 9, 11 viram correções no design; ERR-09 e ERR-10 no spec.
- Sem Play Store; o repositório vai ser open source no GitHub (AD-015); tudo que era da Play Store sai (a chave de assinatura própria, flag 10, saiu do design).
