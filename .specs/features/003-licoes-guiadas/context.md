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

(pendente)

## Deferred Ideas

- Editar e anotar PDF, estilo Obsidian (spec futura).
