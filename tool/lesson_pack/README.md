# Pacote de lições (japonês)

`build_pack.py` monta o rascunho do pacote `assets/lessons/pack_ja_v1.json` a partir de fontes abertas.

## Fontes

| Fonte | Arquivo baixado | Licença |
| --- | --- | --- |
| JMdict (EDRDG) | `http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz` | CC BY-SA 4.0 — https://www.edrdg.org/edrdg/licence.html |
| Tatoeba: frases em japonês, português e inglês | `https://downloads.tatoeba.org/exports/per_language/{jpn,por,eng}/<idioma>_sentences.tsv.bz2` | CC BY 2.0 FR — https://tatoeba.org |
| Tatoeba: ligações entre frases | `https://downloads.tatoeba.org/exports/links.tar.bz2` | CC BY 2.0 FR |
| Tatoeba: índices japoneses (palavra do JMdict em cada frase) | `https://downloads.tatoeba.org/exports/jpn_indices.tar.bz2` | CC BY 2.0 FR |

O pacote é derivado do JMdict e fica sob CC BY-SA 4.0, com atribuição ao EDRDG e ao Tatoeba. Não use a lista Routledge nem o Kanshudo.

## Como regenerar

A licença do EDRDG pede dados atualizados. Para regenerar:

1. Crie uma pasta vazia **fora do repositório** para os downloads (são dados não confiáveis).
2. Rode o script a partir de outra pasta, com `-I`:

   ```powershell
   cd $env:TEMP
   py -3 -I "<repo>\tool\lesson_pack\build_pack.py" --data "<pasta-dos-downloads>" --out "<pasta>\rascunho.json"
   ```

   O script baixa só os arquivos que faltam (cerca de 200 MB) e recusa `--data` e `--out` dentro do repositório.
3. Monte o pacote a partir do rascunho (abaixo) e rode `flutter test`: o teste do asset confere o formato.

## O que o script faz

- **Escolha:** entradas do JMdict com as marcas de frequência `nf01`–`nf06`, `news1`, `ichi1` ou `spec1`, sem partículas, auxiliares, cópula, sufixos, prefixos e contadores, nem acepções arcaicas, obsoletas ou vulgares.
- **Ordem:** pelo número de frases do Tatoeba em que a palavra aparece, contado pelos índices japoneses. As marcas do JMdict vêm de jornais; o Tatoeba puxa para palavras do dia a dia.
- **Forma:** a primeira escrita regular do JMdict; com a marca `uk` (escrita normalmente em kana), a escrita é o kana.
- **Frase:** a frase japonesa de até 20 caracteres em que a palavra aparece; primeiro com tradução em português, depois as marcadas como bom exemplo, depois as mais curtas.

## Rascunho

`rascunho.json` tem `itens` (as 300 primeiras) e `reserva` (as 200 seguintes e as expressões com pelo menos 5 frases). Cada item traz `escrita`, `kana`, `classe`, `marcas`, `significados` (inglês), `frases_tatoeba`, `exemplo`, `exemplo_pt` ou `exemplo_en`, e até três `outras_frases`.

Na montagem do pacote:

- 30 lições de 10 itens, sem repetir, agrupadas por tema quando fizer sentido.
- Padrões de gramática (`ことができる`, `について`...) trocados por expressões do dia a dia da `reserva` (cumprimentos, agradecimentos).
- Tradução para o português escrita a partir dos significados em inglês: curta, natural, a acepção mais comum.
- Frase do Tatoeba com tradução em português quando houver; senão, a frase japonesa com tradução escrita na montagem.
- `fontes` na raiz, com nome, licença e site de cada fonte usada.
