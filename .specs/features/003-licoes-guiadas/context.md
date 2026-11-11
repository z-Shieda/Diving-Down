# 003 — Lições guiadas Context

**Gathered:** 2026-11-11
**Spec:** `.specs/features/003-licoes-guiadas/spec.md` (ainda não escrita)
**Status:** Esperando respostas às perguntas

---

## Pedido do usuário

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
- Ler um PDF e gerar atividade exige IA. Dentro do app, isso pede internet, chave de API e custo, contra o princípio offline (AD-002). Fora do app, já funciona: o usuário manda o PDF, o Claude gera um deck no formato do app e ela importa.
- O pedido se sobrepõe à 005 (conteúdo pronto).

## Implementation Decisions

Respostas em 2026-11-11 -

- 1A: lições com conteúdo próprio, montado a partir de fontes abertas por frequência de uso: palavra, kana, romaji, tradução em português e frase de exemplo, offline.
- 2A: grupos de ~10 palavras; apresentação, exercício de escolher a tradução, e as palavras viram cartões na revisão diária.
- 3A: mostrar kanji, kana e romaji; uma opção esconde o romaji, outra esconde também o kana.
- "3-B": a pergunta 3 já tinha resposta A; lido como 4B (gerar lições dentro do app, online) - a confirmar com o usuário.
- Pergunta 4 substituída pela ideia do usuário Aceita: botão "Gerar lição com Claude" com três prompts prontos (a partir de um PDF, sobre um tema, a partir do meu progresso); o app copia o prompt e abre o Claude; o usuário importa o arquivo de lição. Sem chave de API, sem a 008, tudo na 003.
- Pergunta do usuário: usar a conta Claude dela para gerar lições no app. Resposta do agente: a assinatura do claude.ai não vale para outros apps; o app precisaria de uma chave da API da Anthropic (Console), cobrada por uso, separada da assinatura.

## Deferred Ideas

- Editar e anotar PDF, estilo Obsidian (spec futura).
