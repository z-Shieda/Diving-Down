# 005 — Conteúdo pronto Context

**Gathered:** 2026-11-12
**Spec:** `.specs/features/005-conteudo-pronto/spec.md`
**Status:** Ready for spec

---

## Feature Boundary

Conteúdo de japonês pronto, embutido no app e offline: decks de kana, deck de kanji básicos e um segundo pacote de lições.

---

## Implementation Decisions

### Conteúdo
- Kana (hiragana e katakana), kanji básicos e mais lições de japonês. User: "Kana (hiragana e katakana), Kanji básicos, Mais lições de japonês".
- Inglês fica de fora.

### Formato
- Uma tela "Conteúdo pronto" lista os decks; a usuária toca em "Adicionar" e ele vira um deck dela, com revisão diária; nada aparece sem ela pedir. User: "Catálogo para adicionar (Recomendado)".

### Kana
- Dois decks, Hiragana e Katakana, 104 cartões cada: 46 básicos, 25 com ゛゜, 33 combinações. Frente: kana; verso: romaji. User: "2 decks completos (Recomendado)".

### Kanji
- Um deck com os 100 kanji mais frequentes (KANJIDIC); verso com significado em português, leituras on/kun e uma palavra de exemplo. User: "100 mais frequentes (Recomendado)".

### Segundo pacote de lições
- Lições 31 a 60 (palavras 301 a 600 por frequência) direto na tela Lições, depois da 30, sem passar pelo catálogo. User: "Continua a lista (Recomendado)".

### Deck já adicionado
- O botão vira "Já adicionado" enquanto o deck existir; apagado o deck, dá para adicionar de novo. User: "Mostra \"Já adicionado\" (Recomendado)".

---

## Deferred Ideas

- Conteúdo de inglês.

---

## Decisões durante a execução (2026-11-12)

Aprovadas em bloco, user: "Tudo aprovado, monta um APK pra eu instalar no meu celular e me manda o download".
- Pacote 2: a frequência é crescente dentro do pacote 2; as palavras frequentes que o pacote 1 tinha descartado (ex. 良い) abrem o pacote 2 (ajusta PACK2-04).
- Leituras on estrangeiras do KANJIDIC (立 リットル, 米 メエトル, 法 フラン, 力 リイ) ficam.
- As 10 traduções incertas do pacote 2 ficam como estão.
- O exemplo de 日 é "今日 (きょう) hoje", não "日本 (にほん) Japão" (apresentado à usuária antes da aprovação em bloco).
- Escolhas do Lote 2: ícone `library_add` entre "Importar" e "Configurações"; "Ready-made content"; "Basic kanji"; frases dos decks; "Já adicionado" como texto; erro "Não foi possível adicionar o deck."; créditos com a introdução atual.
