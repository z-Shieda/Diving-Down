# 003 — Lições guiadas Context

**Gathered:** 2026-11-11
**Spec:** `.specs/features/003-licoes-guiadas/spec.md` (ainda não escrita)
**Status:** Esperando respostas às perguntas

---

## Pedido da usuária

User: "As lições guiadas, podem ser palavras e expressões comuns do japones. Coisas com uso prático, aqui tem um site que tem uma lista de 5000 palavras. Quero que você mostre o uso delas, tradução e mostre os kanjis (caso tenha) na sua forma romanizada. Tambem quero uma funcao para poder esconder a forma romanizada, pro usuario tentar ler o kanji via japones mesmo. Ou o app ser inteligente o suficiente pra ler o PDF de uma instituição, como por exemplo o que eu deixei em anexo. E com esse PDF ele consegue me gerar uma atividade"

Referências citadas:

- https://www.kanshudo.com/collections/routledge - lista de 5000 palavras ("A Frequency Dictionary of Japanese", Routledge)
- www.tufs.ac.jp/common/mlmc/kyouzai/brazil/docs/1nen_kanji/1nen_kanji_all.pdf - material de kanji do 1º ano da TUFS. O anexo citado não chegou na conversa; só o link.

O que se tira do pedido:

- Conteúdo: palavras e expressões comuns, de uso prático.
- Cada item mostra uso (exemplo), tradução, kanji quando houver e a leitura romanizada.
- Uma opção esconde a romanização, para treinar a leitura do kanji.
- Alternativa: gerar uma atividade a partir de um PDF de uma instituição.

## Pontos levantados pelo agente

- A lista Routledge é de um livro com direitos autorais, e o Kanshudo tem termos de uso próprios: copiar a lista para dentro do app ou do repositório não é seguro. Fontes abertas possíveis: JMdict/EDICT e KANJIDIC (EDRDG, CC BY-SA) e Tatoeba (frases, CC BY), com atribuição.
- Ler um PDF e gerar atividade exige IA. Dentro do app, isso pede internet, chave de API e custo, contra o princípio offline (AD-002). Fora do app, já funciona: a usuária manda o PDF, o Claude gera um deck no formato do app e ela importa.
- O pedido se sobrepõe à 005 (conteúdo pronto).

## Implementation Decisions

Respostas em 2026-11-11 - user: "1-A 2-A 3_A 3-B Com essa opção de usar o APP online, podemos fazer um sincronismo da minha conta CLAUDE pra gerar as lições quando necessário ? Seria muito útil."

- 1A: lições com conteúdo próprio, montado a partir de fontes abertas por frequência de uso: palavra, kana, romaji, tradução em português e frase de exemplo, offline.
- 2A: grupos de ~10 palavras; apresentação, exercício de escolher a tradução, e as palavras viram cartões na revisão diária.
- 3A: mostrar kanji, kana e romaji; uma opção esconde o romaji, outra esconde também o kana.
- "3-B": a pergunta 3 já tinha resposta A; lido como 4B (gerar lições dentro do app, online) - a confirmar com a usuária.
- Pergunta 4 substituída pela ideia da usuária, user: "E se ao invés de gerarmos a lição dentro do APP, nós colocarmos uma opção que me leva pro app do Claude, com um prompt pronto para realizar a criação da lição e eu apenas alimento com o PDF ? Depois eu subo manualmente." Aceita, user: "1-B, confirmo": botão "Gerar lição com Claude" com três prompts prontos (a partir de um PDF, sobre um tema, a partir do meu progresso); o app copia o prompt e abre o Claude; a usuária importa o arquivo de lição. Sem chave de API, sem a 008, tudo na 003.
- Pergunta da usuária: usar a conta Claude dela para gerar lições no app. Resposta do agente: a assinatura do claude.ai não vale para outros apps; o app precisaria de uma chave da API da Anthropic (Console), cobrada por uso, separada da assinatura.

## Deferred Ideas

- Editar e anotar PDF, estilo Obsidian (spec futura).
