# 006 — Importar do Anki Context

**Gathered:** 2026-11-10
**Spec:** `.specs/features/006-importar-anki/spec.md`
**Status:** Em especificação

---

## Feature Boundary

Importar decks do Anki para o app, para usar uma base de conhecimento maior.

Pedido - user: "Existe alguma forma de conseguirmos exportar arquivos que são compativeis com o Anki direto pro nosso projeto? Assim eu uso uma base de conhecimento maior."

---

## Implementation Decisions

Respostas às perguntas, em 2026-11-10 - user: "Todas aprovadas." (recomendações 1A, 2A, 3A e as suposições).

### O que importar (1A)

- Arquivos `.apkg`.

### Histórico de estudo (2A)

- Importar o histórico quando o arquivo tiver; as quatro respostas do Anki correspondem aos quatro botões.

### Campos dos cartões (3A)

- Ao importar, o app mostra os campos com um exemplo, e a usuária escolhe qual vira Frente, Verso e Leitura.

### Subdecks e datas (segunda rodada)

Respostas em 2026-11-10 - user: "1A 2A Pode fazer do jeito q vc falou".

- Cada subdeck com cartões vira um deck no app.
- O app importa as revisões e recalcula as datas com o SM-2; as datas podem diferir das do Anki.
- Aceitas as suposições: idioma escolhido na importação; um cartão por nota; cloze ignorado com aviso; revisões em deck filtrado como treino; suspensos entram normalmente; importar de novo cria "(cópia)".

### Suposições aceitas

- Áudio e imagens são ignorados.
- Formatação HTML dos campos vira texto simples.

---

## Specific References

Arquivo de exemplo da usuária: `C:\Users\Shieda\OneDrive\PC\Documentos\All Decks.apkg` - user: "O arquivo ta em C:\Users\Shieda\OneDrive\PC\Documentos\All Decks.apkg". Fica fora do repositório.

---

Inspeção do arquivo em 2026-11-10 (cópia isolada, só leitura):

- `meta` versão 3, banco em `collection.anki21b` comprimido em zstd sem tamanho no cabeçalho; `collection.anki2` é só um aviso para versões antigas do Anki. Schema 18.
- Tabelas `notes`, `cards`, `revlog`, `notetypes`, `fields`, `templates`, `decks`. Várias colunas usam a collation `unicase`, que precisa ser registrada ao abrir o banco.
- Deck "Tofugu Hiragana Anki Deck" com 3 subdecks, nomes separados por `\x1f`: 46, 25 e 30 cartões; 101 notas, 1 cartão por nota.
- Tipo de nota "Basic (type in the answer)+", campos Kana, Romaji, Mnemonic Text, Mnemonic Image, Audio.
- 237 revisões: ease 1 a 3; tipos 0 (aprendendo), 1 (revisão), 2 (reaprendendo), 3 (filtrado). Cartões: 25 novos, 6 aprendendo, 70 em revisão.
- HTML em 71 notas, `[sound:` em 101, `<img` em 46, `&nbsp;` em 7, nenhum cloze.
- Pacote `archive` 4.6.0 (Dart puro, MIT) lê zip e zstd.

---

## Deferred Ideas

- Áudio e imagens nos cartões.
- Importar texto simples do Anki.
