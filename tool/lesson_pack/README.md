# Pacote de lições e catálogo (japonês)

`build_pack.py` monta o rascunho do pacote `assets/lessons/pack_ja_v1.json` a partir de fontes abertas.
`build_catalog.py` monta o rascunho do catálogo `assets/catalog/catalog_ja_v1.json` (kana e kanji básicos).

## Fontes

| Fonte | Arquivo baixado | Licença |
| --- | --- | --- |
| JMdict (EDRDG) | `http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz` | CC BY-SA 4.0 — https://www.edrdg.org/edrdg/licence.html |
| Tatoeba: frases em japonês, português e inglês | `https://downloads.tatoeba.org/exports/per_language/{jpn,por,eng}/<idioma>_sentences.tsv.bz2` | CC BY 2.0 FR — https://tatoeba.org |
| Tatoeba: ligações entre frases | `https://downloads.tatoeba.org/exports/links.tar.bz2` | CC BY 2.0 FR |
| Tatoeba: índices japoneses (palavra do JMdict em cada frase) | `https://downloads.tatoeba.org/exports/jpn_indices.tar.bz2` | CC BY 2.0 FR |
| KANJIDIC2 (EDRDG) — só o catálogo | `http://ftp.edrdg.org/pub/Nihongo/kanjidic2.xml.gz` | CC BY-SA 4.0 — https://www.edrdg.org/edrdg/licence.html |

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

## Pacote 2 (lições 31 a 60)

```powershell
cd $env:TEMP
py -3 -I "<repo>\tool\lesson_pack\build_pack.py" --data "<pasta-dos-downloads>" --out "<pasta>\rascunho_v2.json" --count 300 --skip "<repo>\assets\lessons\pack_ja_v1.json"
```

`--skip <pacote>` (repetível) tira da lista ordenada as palavras do pacote pronto, pela mesma `escrita` e o mesmo `kana`, antes de escolher as `--count` e a `reserva`; assim o rascunho traz as 300 palavras seguintes na mesma ordem. Sem `--skip`, a saída é a mesma de antes.

Na montagem de `assets/lessons/pack_ja_v2.json` ("Lição 31 - <tema>" a "Lição 60 - <tema>"):

- As 300 palavras entram na ordem do rascunho, sem reagrupar por tema; o tema de cada lição resume as suas 10 palavras.
- Padrão de gramática descartado é trocado pela próxima palavra da `reserva`, mantendo a ordem.
- Cada palavra leva `frequencia` (as `frases_tatoeba` do rascunho); o teste confere que ela nunca sobe de uma palavra para a seguinte.
- Tradução e frase como no pacote 1.

## Catálogo de conteúdo pronto

```powershell
cd $env:TEMP
py -3 -I "<repo>\tool\lesson_pack\build_catalog.py" --data "<pasta-dos-downloads>" --out "<pasta>\rascunho_catalogo.json"
```

Usa a mesma pasta de downloads (baixa o `kanjidic2.xml.gz` se faltar) e as mesmas recusas de `--data` e `--out` dentro do repositório.

- **Kana:** quadro fixo no script. 46 básicos na ordem do quadro (あいうえお… わを ん), 25 com ゛゜ (が行 a ぱ行), 33 combinações (き, し, ち, に, ひ, み, り, ぎ, じ, び, ぴ com ゃゅょ). Sem ゐ, ゑ, ゔ e ぢゃ. Katakana é o mesmo quadro convertido. O romaji não vai no asset: o app calcula com `Romaji.fromKana`.
- **Kanji:** os de `<freq>` 1 a 100 do KANJIDIC2, nessa ordem.
  - `significado`: as duas primeiras acepções `m_lang="pt"`, separadas por "; ", com a primeira letra minúscula ("País" → "país"); sigla fica como está ("EUA").
  - `on`: as leituras `ja_on` (katakana), sem repetir.
  - `kun`: as leituras `ja_kun` sem hífen ("-か" → "か"), com o okurigana junto ("ひと.つ" → "ひとつ"), sem repetir e sem a forma com rendaku quando a forma sem ela também está ("び" sai porque há "ひ").
  - `exemplo`: entre as entradas aceitas por `candidate()` de `build_pack.py`, a de 2 ou mais caracteres, só com kanji e kana (sem algarismos, como "１０００円"), que contém o kanji e aparece em mais frases do Tatoeba. O rascunho traz `significados` em inglês.

Na montagem do catálogo: `exemplo.traducao` em português escrita a partir dos significados em inglês (curta, a acepção mais comum); significado em português que faltar no KANJIDIC escrito do mesmo jeito; erro de digitação evidente do KANJIDIC corrigido ("exist6encia" → "existência", "vis-um-vis" → "vis-à-vis", "-vêzes" → "-vezes", "biro" → "repartição"); `fontes` com KANJIDIC (EDRDG) e JMdict (EDRDG), nome, licença e site. O teste `test/assets/catalog_test.dart` confere o asset.
