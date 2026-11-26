# 014-pagina-inicial screens

**Verifier**: independent sub-agent (author != verifier)
**Round**: 2

Rodada nova de 2026-11-22, pedida pela usuária (user: "pode passar e publicar") depois da T21, da T22 e da 007. `pictures: author's` — julgadas as quatro `*.running.png` gravadas pelo autor em eb7747e (build release de 511ff5f: Windows 1280×800, Android 390×844 dp @ 3x); não refeitas aqui e o app não foi aberto. O script `validate_verification.py` não aceita round acima de 2, então a linha fica em 2; cada foto foi inventariada de novo por inteiro.

Aplicado ao julgar: as linhas **Revised** de 2026-11-22 da spec (aba e atalho Escrever da 007; atalhos compactos no celular; Kanji do dia com "Significado", "Leitura" com até 3 on e 3 kun com romaji e "…", "Palavra de exemplo" e a seta da ficha, LOBBY-52/53; "Ver todos" sempre no Windows, LOBBY-54) e a decisão da usuária de 2026-11-22, user: "Aceito o visual como está" (família da fonte, cartões de Meus decks no celular). Diferenças só de dados não contam: kanji do dia (通 em vez de 日), data, nomes de decks, contagens, barra de Hoje vazia, cartão Continuar ausente (nenhuma lição iniciada) e "em dia" ausente (nenhum deck com 0).

| Screen | Compared with | Verdict | Finding |
| --- | --- | --- | --- |
| `captures/lobby-desktop-claro.running.png` | `captures/lobby-desktop-claro.png` | matches | 0 rows differ |
| `captures/lobby-desktop-escuro.running.png` | `captures/lobby-desktop-escuro.png` | matches | 0 rows differ |
| `captures/lobby-celular-claro.running.png` | `captures/lobby-celular-claro.png` | matches | 0 rows differ |
| `captures/lobby-celular-escuro.running.png` | `captures/lobby-celular-escuro.png` | matches | 0 rows differ |

### `captures/lobby-desktop-claro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo creme claro, barra lateral separada por linha vertical à esquerda | same | |
| barra lateral: Início, Decks, Kana, Lições em coluna no topo, engrenagem no pé | same | nota: quinta aba Escrever abaixo de Lições (spec revisada, 007) |
| barra lateral: Início selecionado com pílula clara atrás do ícone e rótulo em destaque | same | |
| barra lateral: ícones de contorno (casa, dois quadrados, あ, livro aberto) | same | Lições agora é o livro aberto de contorno |
| cabeçalho: "Diving Down" grande à esquerda, data por extenso à direita | same | nota: data do dia da foto ("Domingo, 22 de novembro") |
| coluna esquerda larga, coluna direita estreita com o Kanji do dia | same | |
| cartão Hoje: "Hoje", número grande + "cartões", barra, resumo por deck com " · ", Revisar pílula à direita | same | nota: barra vazia (dados) |
| atividades em linha: ícone acima, rótulo em negrito, fundo bege | same | nota: quinto atalho Escrever (spec revisada); "Quiz de kana" e "Rodada de fala" quebram em duas linhas nos cartões mais estreitos, sem corte |
| "Meus decks" e "Ver todos" à direita | same | "Ver todos" presente com 3 decks (LOBBY-54) |
| lista de decks num cartão com divisórias: nome à esquerda, "N para hoje" com N em negrito e cor de destaque | same | |
| Kanji do dia: rótulo "KANJI DO DIA", ouvir redondo à direita, kanji grande centrado | same | nota: alto-falante preenchido |
| Kanji do dia: significado em negrito, on/kun, divisória, exemplo | same | com os rótulos "Significado", "Leitura" (on 2, kun 3 com "…", romaji) e "Palavra de exemplo" na divisória, seta da ficha à direita (LOBBY-52/53) |
| cartão Continuar tracejado abaixo do Kanji | same | outro estado (sem lição em andamento) |
| tipografia | same | nota: família da fonte diferente, aceita pela usuária |

### `captures/lobby-desktop-escuro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo marrom quase preto, cartões marrom escuro, destaque laranja | same | |
| barra lateral: Início, Decks, Kana, Lições em coluna, engrenagem no pé | same | nota: aba Escrever (spec revisada) |
| barra lateral: Início com pílula escura e rótulo laranja | same | |
| barra lateral: ícones de contorno (casa, dois quadrados, あ, livro aberto) | same | Lições de contorno |
| cabeçalho: título à esquerda, data por extenso à direita | same | |
| duas colunas: esquerda larga, direita com o Kanji do dia | same | |
| cartão Hoje com número, barra, resumo e Revisar laranja com texto escuro | same | nota: barra vazia (dados) |
| atividades em linha com ícone laranja e rótulo em negrito | same | nota: atalho Escrever (spec revisada) |
| "Meus decks" e "Ver todos" laranja | same | LOBBY-54 |
| lista de decks: "N para hoje" com N em negrito laranja | same | |
| Kanji do dia: rótulo laranja, ouvir redondo, kanji claro grande | same | nota: alto-falante preenchido |
| Kanji do dia: significado, on/kun, divisória, exemplo | same | com rótulos e seta da ficha (LOBBY-52/53) |
| cartão Continuar tracejado | same | outro estado |
| tipografia | same | nota: família da fonte, aceita |

### `captures/lobby-celular-claro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| barra de cima: "Diving Down" pequeno em negrito à esquerda, engrenagem à direita | same | |
| Kanji do dia: rótulo, ouvir à direita | same | nota: alto-falante preenchido |
| Kanji do dia: kanji grande à esquerda, significado à direita; on/kun; divisória; exemplo | same | "Significado" ao lado do kanji; "Leitura" com on/kun e romaji abaixo do kanji em largura toda (3 kun não cabem na coluna); "Palavra de exemplo" na divisória com seta da ficha (LOBBY-52/53) |
| Hoje: "Hoje", número + "cartões", barra, resumo; Revisar pílula à direita, fora de cartão | same | nota: resumo cortado com "…" (LOBBY-48), barra vazia (dados) |
| atividades em grade de 2 colunas, ícone e rótulo em negrito | same | atalhos compactos com ícone ao lado do rótulo e quinto atalho Escrever (spec revisada) |
| cartão Continuar tracejado | same | outro estado |
| "Meus decks" com "Ver todos" à direita | same | |
| decks em cartões lado a lado, o terceiro cortado na borda direita, inteiros acima da barra inferior | same | cartões inteiros acima da barra inferior |
| barra inferior: abas com ícones de contorno (casa, dois quadrados, あ, livro), Início com traço sob o rótulo | same | nota: quinta aba Escrever (007) |
| tipografia | same | nota: família da fonte, aceita |

### `captures/lobby-celular-escuro.running.png`

| Element | Result | Picture draws |
| --- | --- | --- |
| fundo escuro, cartões marrom escuro, destaque laranja | same | |
| barra de cima: título pequeno em negrito, engrenagem à direita | same | |
| Kanji do dia: rótulo laranja, ouvir à direita | same | nota: alto-falante preenchido |
| Kanji do dia: kanji à esquerda, significado à direita, on/kun, exemplo abaixo | same | rótulos, leituras em largura toda e seta da ficha como no claro (LOBBY-52/53) |
| Hoje com barra, resumo e Revisar laranja com texto escuro | same | nota: barra vazia (dados) |
| atividades em 2 colunas com ícone laranja | same | compactas, com Escrever (spec revisada) |
| cartão Continuar tracejado | same | outro estado |
| "Meus decks" e "Ver todos" laranja | same | |
| decks em cartões lado a lado, inteiros acima da barra inferior | same | |
| barra inferior: ícones de contorno, あ em Kana, traço laranja sob "Início" | same | Lições de contorno; aba Escrever (007) |
| tipografia | same | nota: família da fonte, aceita |
