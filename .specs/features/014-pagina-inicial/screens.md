# 014-pagina-inicial screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 1

Fotos refeitas pelo verificador em 2026-11-20 no build release da HEAD 4058137: Windows com `capwin.ps1` (área cliente 1280×800, tema claro e escuro pela pref, tema restaurado para escuro); Android no emulador em execução (1170×2532 @ 480 dpi = 390×844 dp), escuro na abertura e claro por Configurações → Tema → Claro, tema escuro restaurado. As fotos refeitas ficaram no scratchpad (o despacho proibiu sobrescrever as `*.running.png` gravadas) e têm o mesmo layout das gravadas. Os dados diferem da captura (nomes de decks, números, kanji do dia): isso é conteúdo, não layout. Estados que vivem fora desta foto não contam como falta: o cartão Continuar (nenhuma lição iniciada e não concluída), a barra de Hoje vazia (nenhuma revisão da agenda hoje), "em dia" (nenhum deck com 0) e, no Windows, "Ver todos" (3 decks; LOBBY-41 o esconde com 5 ou menos).

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/lobby-desktop-claro.running.png` | `captures/lobby-desktop-claro.png` | diverges | 2 rows differ |
| `captures/lobby-desktop-escuro.running.png` | `captures/lobby-desktop-escuro.png` | diverges | 2 rows differ |
| `captures/lobby-celular-claro.running.png` | `captures/lobby-celular-claro.png` | diverges | 3 rows differ |
| `captures/lobby-celular-escuro.running.png` | `captures/lobby-celular-escuro.png` | diverges | 3 rows differ |

### `captures/lobby-desktop-claro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo creme claro, barra lateral separada por linha vertical à esquerda | same | |
| barra lateral: Início, Decks, Kana, Lições em coluna no topo, engrenagem no pé | same | |
| barra lateral: Início selecionado com pílula clara atrás do ícone e rótulo em destaque | same | |
| barra lateral: ícones de contorno (casa, dois quadrados empilhados, あ, livro aberto) | differs | ícones preenchidos: casa cheia, cartas em leque em Decks, glifo de tradução (文A) em Kana, livro cheio em Lições |
| cabeçalho: título "Diving Down" grande à esquerda, data por extenso à direita | same | nota: data do dia da foto ("Sexta, 20 de novembro") |
| coluna esquerda larga, coluna direita estreita com o Kanji do dia | same | |
| cartão Hoje: "Hoje", número grande + "cartões", barra de progresso, resumo por deck com " · ", botão Revisar pílula à direita | same | nota: barra vazia (estado de dados) |
| quatro atividades em linha: ícone acima, rótulo em negrito (Lições, Kana, Quiz de kana, Rodada de fala), fundo bege | same | nota: ícone de Lições preenchido em vez de contorno |
| título "Meus decks" e "Ver todos" à direita | same | nota: "Ver todos" ausente com 3 decks (LOBBY-41) |
| lista de decks num cartão com divisórias: nome à esquerda, "N para hoje" à direita com N em negrito e cor de destaque | differs | "N para hoje" inteiro em cinza pequeno, sem N em negrito nem cor de destaque |
| Kanji do dia: rótulo "KANJI DO DIA" em destaque, botão ouvir redondo à direita, kanji grande centrado, significado em negrito, on/kun, divisória, exemplo | same | nota: ícone do alto-falante preenchido |
| cartão Continuar tracejado abaixo do Kanji | same | outro estado (sem lição em andamento) |
| tipografia | same | nota: família de fonte diferente da captura (a captura parece Inter) |

### `captures/lobby-desktop-escuro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo marrom quase preto, cartões em marrom escuro, destaque laranja | same | |
| barra lateral: Início, Decks, Kana, Lições em coluna no topo, engrenagem no pé | same | |
| barra lateral: Início selecionado com pílula escura e rótulo laranja | same | |
| barra lateral: ícones de contorno (casa, dois quadrados, あ, livro aberto) | differs | ícones preenchidos: casa cheia, cartas em leque, glifo de tradução em Kana, livro cheio |
| cabeçalho: título à esquerda, data por extenso à direita | same | |
| duas colunas: esquerda larga, direita com o Kanji do dia | same | |
| cartão Hoje com número, barra, resumo e botão Revisar laranja com texto escuro | same | nota: barra vazia (estado de dados) |
| quatro atividades em linha com ícone laranja e rótulo em negrito | same | nota: ícone de Lições preenchido |
| "Meus decks" e "Ver todos" | same | nota: "Ver todos" ausente com 3 decks (LOBBY-41) |
| lista de decks: "N para hoje" com N em negrito laranja | differs | "N para hoje" inteiro em cinza, sem N destacado |
| Kanji do dia: rótulo laranja, ouvir redondo, kanji claro grande, significado, on/kun, divisória, exemplo | same | nota: alto-falante preenchido |
| cartão Continuar tracejado | same | outro estado |
| tipografia | same | nota: família de fonte diferente |

### `captures/lobby-celular-claro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| barra de cima: "Diving Down" pequeno em negrito à esquerda, engrenagem à direita | differs | título em tamanho de manchete (~1,6× o da captura), dominando o topo |
| Kanji do dia: rótulo, ouvir à direita; kanji grande à esquerda, significado e on/kun em linhas à direita; divisória; exemplo | same | nota: alto-falante preenchido |
| Hoje: "Hoje", número + "cartões", barra, resumo por deck; Revisar pílula à direita, fora de cartão | same | nota: resumo cortado com "…" (LOBBY-48), barra vazia (dados) |
| atividades em grade 2×2 com ícone acima e rótulo em negrito | same | nota: ícone de Lições preenchido |
| cartão Continuar tracejado | same | outro estado |
| "Meus decks" com "Ver todos" à direita | same | |
| decks em cartões lado a lado, o terceiro cortado na borda direita, inteiros acima da barra inferior | differs | cartões cortados embaixo pela barra inferior (só nome e "N para hoje" visíveis, borda inferior escondida), mesmo sem o cartão Continuar |
| barra inferior: 4 abas com ícones de contorno (casa, dois quadrados, あ, livro), Início com traço sob o rótulo | differs | ícones preenchidos, cartas em leque em Decks, glifo de tradução em Kana; sem o traço sob "Início" |
| tipografia | same | nota: família de fonte diferente |

### `captures/lobby-celular-escuro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo escuro, cartões marrom escuro, destaque laranja | same | |
| barra de cima: título pequeno em negrito, engrenagem à direita | differs | título em tamanho de manchete (~1,6×) |
| Kanji do dia com kanji à esquerda e significado/on/kun à direita, exemplo abaixo | same | nota: alto-falante preenchido |
| Hoje com barra, resumo e Revisar laranja com texto escuro | same | nota: barra vazia (dados) |
| atividades 2×2 com ícone laranja | same | nota: ícone de Lições preenchido |
| cartão Continuar tracejado | same | outro estado |
| "Meus decks" e "Ver todos" laranja | same | |
| decks em cartões lado a lado, inteiros acima da barra inferior | differs | cartões cortados embaixo pela barra inferior |
| barra inferior: ícones de contorno, あ em Kana, traço laranja sob "Início" | differs | ícones preenchidos, glifo de tradução em Kana, sem traço sob "Início" |
| tipografia | same | nota: família de fonte diferente |
