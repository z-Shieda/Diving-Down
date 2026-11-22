# 014-pagina-inicial screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 2

Fotos refeitas pelo verificador em 2026-11-20 no build release da HEAD 4058137: Windows com `capwin.ps1` (área cliente 1280×800, tema claro e escuro pela pref, tema restaurado para escuro); Android no emulador em execução (1170×2532 @ 480 dpi = 390×844 dp), escuro na abertura e claro por Configurações → Tema → Claro, tema escuro restaurado. As fotos refeitas ficaram no scratchpad (o despacho proibiu sobrescrever as `*.running.png` gravadas) e têm o mesmo layout das gravadas. Os dados diferem da captura (nomes de decks, números, kanji do dia): isso é conteúdo, não layout. Estados que vivem fora desta foto não contam como falta: o cartão Continuar (nenhuma lição iniciada e não concluída), a barra de Hoje vazia (nenhuma revisão da agenda hoje), "em dia" (nenhum deck com 0) e, no Windows, "Ver todos" (3 decks; LOBBY-41 o esconde com 5 ou menos).

Rodada 2 (2026-11-20, HEAD 29b6e30, depois do commit 6a311a9): `pictures: author's` — julgadas as quatro `*.running.png` gravadas, refeitas pelo autor no build release novo nos mesmos tamanhos; não refeitas aqui. Só as linhas `differs` da rodada 1 foram reabertas. O que ainda difere vai para o usuário.

**Decisão do usuário (2026-11-22)**: as divergências restantes da rodada 2 (o livro de Lições, os cartões de Meus decks junto da barra inferior no celular e a família da fonte; depois a opção C de 00e7691 e as fotos regravadas em 6e64b70 com a aba Escrever) ficam aceitas. O "Ver todos" ausente no Windows passa a aparecer (LOBBY-54) e o cartão do Kanji do dia ganha rótulos e abre a ficha (LOBBY-52, LOBBY-53).

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/lobby-desktop-claro.running.png` | `captures/lobby-desktop-claro.png` | diverges | 1 row differs |
| `captures/lobby-desktop-escuro.running.png` | `captures/lobby-desktop-escuro.png` | diverges | 1 row differs |
| `captures/lobby-celular-claro.running.png` | `captures/lobby-celular-claro.png` | diverges | 2 rows differ |
| `captures/lobby-celular-escuro.running.png` | `captures/lobby-celular-escuro.png` | diverges | 2 rows differ |

### `captures/lobby-desktop-claro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo creme claro, barra lateral separada por linha vertical à esquerda | same | |
| barra lateral: Início, Decks, Kana, Lições em coluna no topo, engrenagem no pé | same | |
| barra lateral: Início selecionado com pílula clara atrás do ícone e rótulo em destaque | same | |
| barra lateral: ícones de contorno (casa, dois quadrados empilhados, あ, livro aberto) | differs | rodada 2: casa de contorno, dois quadrados em Decks e あ em Kana como a captura; Lições ainda é um livro cheio (páginas preenchidas), não o livro aberto de contorno |
| cabeçalho: título "Diving Down" grande à esquerda, data por extenso à direita | same | nota: data do dia da foto ("Sexta, 20 de novembro") |
| coluna esquerda larga, coluna direita estreita com o Kanji do dia | same | |
| cartão Hoje: "Hoje", número grande + "cartões", barra de progresso, resumo por deck com " · ", botão Revisar pílula à direita | same | nota: barra vazia (estado de dados) |
| quatro atividades em linha: ícone acima, rótulo em negrito (Lições, Kana, Quiz de kana, Rodada de fala), fundo bege | same | nota: ícone de Lições preenchido em vez de contorno |
| título "Meus decks" e "Ver todos" à direita | same | nota: "Ver todos" ausente com 3 decks (LOBBY-41) |
| lista de decks num cartão com divisórias: nome à esquerda, "N para hoje" à direita com N em negrito e cor de destaque | same | rodada 2: N em negrito na cor de destaque |
| Kanji do dia: rótulo "KANJI DO DIA" em destaque, botão ouvir redondo à direita, kanji grande centrado, significado em negrito, on/kun, divisória, exemplo | same | nota: ícone do alto-falante preenchido |
| cartão Continuar tracejado abaixo do Kanji | same | outro estado (sem lição em andamento) |
| tipografia | same | nota: família de fonte diferente da captura (a captura parece Inter) |

### `captures/lobby-desktop-escuro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo marrom quase preto, cartões em marrom escuro, destaque laranja | same | |
| barra lateral: Início, Decks, Kana, Lições em coluna no topo, engrenagem no pé | same | |
| barra lateral: Início selecionado com pílula escura e rótulo laranja | same | |
| barra lateral: ícones de contorno (casa, dois quadrados, あ, livro aberto) | differs | rodada 2: casa, dois quadrados e あ como a captura; Lições ainda é um livro cheio |
| cabeçalho: título à esquerda, data por extenso à direita | same | |
| duas colunas: esquerda larga, direita com o Kanji do dia | same | |
| cartão Hoje com número, barra, resumo e botão Revisar laranja com texto escuro | same | nota: barra vazia (estado de dados) |
| quatro atividades em linha com ícone laranja e rótulo em negrito | same | nota: ícone de Lições preenchido |
| "Meus decks" e "Ver todos" | same | nota: "Ver todos" ausente com 3 decks (LOBBY-41) |
| lista de decks: "N para hoje" com N em negrito laranja | same | rodada 2: N em negrito laranja |
| Kanji do dia: rótulo laranja, ouvir redondo, kanji claro grande, significado, on/kun, divisória, exemplo | same | nota: alto-falante preenchido |
| cartão Continuar tracejado | same | outro estado |
| tipografia | same | nota: família de fonte diferente |

### `captures/lobby-celular-claro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| barra de cima: "Diving Down" pequeno em negrito à esquerda, engrenagem à direita | same | rodada 2: título com ~94 dp de largura, o mesmo tamanho da captura |
| Kanji do dia: rótulo, ouvir à direita; kanji grande à esquerda, significado e on/kun em linhas à direita; divisória; exemplo | same | nota: alto-falante preenchido |
| Hoje: "Hoje", número + "cartões", barra, resumo por deck; Revisar pílula à direita, fora de cartão | same | nota: resumo cortado com "…" (LOBBY-48), barra vazia (dados) |
| atividades em grade 2×2 com ícone acima e rótulo em negrito | same | nota: ícone de Lições preenchido |
| cartão Continuar tracejado | same | outro estado |
| "Meus decks" com "Ver todos" à direita | same | |
| decks em cartões lado a lado, o terceiro cortado na borda direita, inteiros acima da barra inferior | differs | rodada 2: sem mudança; os cartões continuam cortados embaixo pela barra inferior (borda inferior escondida), mesmo sem o cartão Continuar |
| barra inferior: 4 abas com ícones de contorno (casa, dois quadrados, あ, livro), Início com traço sob o rótulo | differs | rodada 2: casa de contorno, dois quadrados, あ e traço sob "Início" como a captura; Lições ainda é um livro cheio |
| tipografia | same | nota: família de fonte diferente |

### `captures/lobby-celular-escuro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo escuro, cartões marrom escuro, destaque laranja | same | |
| barra de cima: título pequeno em negrito, engrenagem à direita | same | rodada 2: mesmo tamanho da captura |
| Kanji do dia com kanji à esquerda e significado/on/kun à direita, exemplo abaixo | same | nota: alto-falante preenchido |
| Hoje com barra, resumo e Revisar laranja com texto escuro | same | nota: barra vazia (dados) |
| atividades 2×2 com ícone laranja | same | nota: ícone de Lições preenchido |
| cartão Continuar tracejado | same | outro estado |
| "Meus decks" e "Ver todos" laranja | same | |
| decks em cartões lado a lado, inteiros acima da barra inferior | differs | rodada 2: sem mudança; cartões cortados embaixo pela barra inferior |
| barra inferior: ícones de contorno, あ em Kana, traço laranja sob "Início" | differs | rodada 2: あ, dois quadrados e traço laranja sob "Início" como a captura; Lições ainda é um livro cheio |
| tipografia | same | nota: família de fonte diferente |
