# Dados da escrita com caneta (japonês)

`build_writing_data.py` gera os três arquivos de `assets/writing/` usados pela aba Escrever (007).

## Fontes

| Fonte | Arquivo baixado | Licença |
| --- | --- | --- |
| KanjiVG r20260714 (Ulrich Apel) | `https://github.com/KanjiVG/kanjivg/releases/download/r20260714/kanjivg-20260714.xml.gz` | CC BY-SA 3.0 — https://kanjivg.tagaini.net |
| KANJIDIC2 (EDRDG) | `http://ftp.edrdg.org/pub/Nihongo/kanjidic2.xml.gz` | CC BY-SA 4.0 — https://www.edrdg.org/edrdg/licence.html |
| JMdict (EDRDG) | `http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz` | CC BY-SA 4.0 — https://www.edrdg.org/edrdg/licence.html |

Os arquivos gerados são derivados dessas fontes e ficam sob as mesmas licenças, com atribuição na tela de Créditos.

## Como regenerar

1. Crie uma pasta vazia **fora do repositório** para os downloads (são dados não confiáveis) e outra para a saída.
2. Rode o script a partir de uma terceira pasta, com `-I`:

   ```powershell
   cd $env:TEMP
   py -3 -I "<repo>\tool\writing_data\build_writing_data.py" --data "<pasta-dos-downloads>" --out "<pasta-de-saida>"
   ```

   O script baixa só os arquivos que faltam (cerca de 25 MB) e recusa `--data` e `--out` dentro do repositório.
3. Copie `strokes_v1.bin`, `kanji_v1.json` e `words_v1.json` da saída para `assets/writing/` e rode `flutter test`: o teste dos dados confere o formato e a cobertura.

## O que sai

- **Conjunto:** os kanji Jōyō (grau 1-6 e 8) e jinmeiyō (grau 9 e 10) do KANJIDIC2 que o KanjiVG tem (2.910 em r20260714), mais os 176 kana: hiragana U+3041-U+3096 e katakana U+30A1-U+30FA.
- **`strokes_v1.bin`** (little-endian): `DDWS`, versão (u8 = 1), nº de caracteres (u32); por caractere, em ordem de ponto de código: ponto de código (u32), nº de traços (u8); por traço: nº de pontos (u16) e os pontos `x, y` (um byte cada, 0-108). Os pontos seguem a curva do KanjiVG a cada ~2 unidades, na ordem e no sentido dos traços do KanjiVG; variantes (`-Kaisho` etc.) ficam de fora.
- **`kanji_v1.json`:** `fontes` e, por kanji, `on` e `kun` como no KANJIDIC2 (com o ponto do okurigana e o hífen de prefixo/sufixo), `pt` (lista, vazia quando o KANJIDIC2 não tem português) e `en`. Sem nanori.
- **`words_v1.json`:** `fontes` e `palavras`: cada escrita do JMdict com marca de frequência (`nf01`-`nf48`, `news1`, `ichi1`, `spec1`), sem escritas irregulares; palavras sem kanji ou marcadas `uk` entram pelo kana. Cada uma com `escrita`, `kana` e até 3 significados em inglês (o primeiro de cada acepção).
