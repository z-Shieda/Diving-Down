# 005 — Conteúdo pronto Design

**Spec**: `.specs/features/005-conteudo-pronto/spec.md`
**Status**: Approved
**Approved**: 2026-11-12 - user: "Aprovo + sub-agentes + GitHub (Recomendado)"

---

## Architecture Overview

Todo o conteúdo novo vem embutido como asset JSON aberto e versionado, gerado por scripts em `tool/` a partir de fontes abertas (KANJIDIC2, JMdict, Tatoeba). O catálogo vira deck da usuária só quando ela toca em "Adicionar": a partir daí os cartões são dela, no banco, e seguem a revisão da 002. O segundo pacote de lições é um segundo asset somado ao primeiro, então as chaves `pack:1..30` não mudam.

Todas as regras (montar cartões, nome livre, "Já adicionado", ordem das lições, fontes dos créditos) ficam em `lib/domain/`; as telas só mostram e chamam.

```mermaid
flowchart LR
  K[KANJIDIC2 + JMdict + Tatoeba] --> S1[tool/lesson_pack/build_catalog.py] --> D1[rascunho] --> A1[assets/catalog/catalog_ja_v1.json]
  J[JMdict + Tatoeba + pack_ja_v1.json] --> S2[tool/lesson_pack/build_pack.py --skip] --> D2[rascunho] --> A2[assets/lessons/pack_ja_v2.json]
  A1 --> C[Catalog.parse] --> CS[CatalogService] --> DB[(AppDatabase v4)]
  CS --> UI1[CatalogPage]
  A0[pack_ja_v1.json] --> P[LessonPack.combine]
  A2 --> P --> R[LessonRepository] --> UI2[LessonsPage]
  A0 --> CR[CreditsPage]
  A1 --> CR
```

## Abordagens

Duas decisões têm alternativas reais.

**Como o app sabe que um deck veio do catálogo (CAT-03 a CAT-05).** Recomendado: coluna.

| Opção | Como | Prós | Contras |
|---|---|---|---|
| **A. Coluna `catalogId` (texto, nula) em `Decks`** ✅ | Schema 4, `addColumn`; o item está adicionado enquanto existe deck com aquele `catalogId` | Apagar o deck libera sozinho (CAT-04); renomear não mexe na coluna (CAT-05); uma consulta; a transação de `DeckService.delete` não muda | Muda o schema (mais uma migração) |
| B. Tabela `CatalogDecks(catalogId, deckId)` | Linha à parte, apagada junto com o deck | Não toca na tabela `Decks` | Precisa mudar `DeckService.delete` e todo caminho que apaga deck; linha órfã se algum caminho esquecer |
| C. Comparar pelo nome | Sem schema novo | Nada a migrar | Quebra CAT-05 (renomear liberaria) e CAT-06 (deck da usuária com o mesmo nome bloquearia) |

**Como entram as lições 31 a 60 (PACK2-01, PACK2-05).** Escolhido: segundo asset `pack_ja_v2.json`, somado ao primeiro na carga (`LessonPack.combine`). As chaves são a posição (`pack:<n>`), então 1 a 30 continuam as mesmas e as conclusões valem. Estender o `pack_ja_v1.json` para 60 lições daria o mesmo resultado, mas reescreveria um asset já provado e os testes da 003 que contam 30 lições.

## Catálogo embutido

**Arquivo:** `assets/catalog/catalog_ja_v1.json`, declarado no `pubspec.yaml`. JSON aberto com versão de formato, como os arquivos da 001 e da 003.

```json
{
  "tipo": "catalogo",
  "versao_formato": 1,
  "idioma": "ja",
  "fontes": [
    { "nome": "KANJIDIC (EDRDG)", "licenca": "CC BY-SA 4.0", "site": "https://www.edrdg.org/wiki/index.php/KANJIDIC_Project" },
    { "nome": "JMdict (EDRDG)", "licenca": "CC BY-SA 4.0", "site": "https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project" }
  ],
  "decks": [
    { "id": "hiragana", "tipo": "kana", "itens": ["あ", "い", "う", "…", "ぴょ"] },
    { "id": "katakana", "tipo": "kana", "itens": ["ア", "イ", "ウ", "…", "ピョ"] },
    { "id": "kanji-basicos", "tipo": "kanji", "itens": [
      { "kanji": "日", "frequencia": 1, "significado": "dia; sol",
        "on": ["ニチ", "ジツ"], "kun": ["ひ", "か"],
        "exemplo": { "escrita": "日本", "kana": "にほん", "traducao": "Japão" } }
    ] }
  ]
}
```

- `id` é o `catalogId` gravado no deck. Os nomes e as frases do catálogo ("Hiragana", "Kanji básicos", "Aprenda a ler…") são texto de interface: ficam nos `.arb` (AD-005), com uma chave por `id`.
- O deck criado recebe o nome na língua do app no momento de adicionar ("Kanji básicos" ou "Basic kanji"). Depois o nome é da usuária.
- Asset ilegível ou fora do formato é falha de build: os testes leem o asset real.

### Kana (KANA-01 a KANA-05)

- Ordem dos `itens` (KANA-04): 46 básicos na ordem do quadro (あいうえお, かきくけこ, さしすせそ, たちつてと, なにぬねの, はひふへほ, まみむめも, やゆよ, らりるれろ, わを, ん); 25 com ゛゜ (が行, ざ行, だ行, ば行, ぱ行); 33 combinações (きゃ… de き, し, ち, に, ひ, み, り, ぎ, じ, び, ぴ, cada uma com ゃゅょ). Sem ゐ, ゑ, ゔ e ぢゃ. Katakana é o mesmo quadro (ア…ン, ガ…ポ, キャ…ピョ).
- O app monta o cartão: frente = o kana; verso = `Romaji.fromKana(kana)`; leitura = nula. O romaji sai da mesma função da 003, então a regra é uma só por construção (KANA-03): し "shi", ち "chi", つ "tsu", ふ "fu", を "wo", ん "n", しゃ "sha", じゃ "ja"; ぢ "di" e づ "du", como se digitam.
- Leitura nula = nenhuma linha de leitura na revisão nem na lista de cartões (KANA-05). A revisão só mostra leitura quando `card.reading != null` (`lib/ui/review_page.dart:97`).

### Kanji (KANJI-01 a KANJI-04)

- Os 100 kanji com `<freq>` 1 a 100 no KANJIDIC2, nessa ordem; `frequencia` vai no asset para o teste conferir 1..100 em ordem (KANJI-01).
- Cartão: frente = só o kanji (KANJI-02); leitura = nula; verso = linhas separadas por `\n`, nesta ordem (KANJI-03):
  1. significado: as duas primeiras acepções `m_lang="pt"`, separadas por "; ", com a primeira letra minúscula ("País" → "país");
  2. on: as leituras `ja_on` em katakana, separadas por "、";
  3. kun: as leituras `ja_kun` em hiragana, separadas por "、" (linha omitida quando não há kun: 議, 地, 員, 題, 意);
  4. exemplo: `<escrita> (<kana>) <tradução>`.

  日 vira `dia; sol\nニチ、ジツ\nひ、か\n日本 (にほん) Japão`.
- Leituras kun normalizadas pelo script: tira os hífens ("-か" → "か"), junta o okurigana ("ひと.つ" → "ひとつ"), tira repetidas e tira a forma com rendaku quando a forma sem ela também está na lista ("び" sai porque há "ひ"). É isso que dá "ひ、か" para 日.
- Palavra de exemplo: entre as entradas do JMdict aceitas pelo `candidate()` da 003, a de 2 ou mais caracteres que contém o kanji e aparece em mais frases do Tatoeba (mesma contagem da 003). A tradução para o português é escrita na montagem, como as da 003.
- KANJI-04: todo item tem `significado` não vazio e pelo menos uma leitura (os 100 têm on).

## Segundo pacote de lições

- **Arquivo:** `assets/lessons/pack_ja_v2.json`, mesmo formato do `pack_ja_v1.json` (`licoes`, `fontes`), 30 lições "Lição 31 - <tema>" a "Lição 60 - <tema>", 10 palavras cada, todas com `exemplo` e `exemplo_traducao` (PACK2-02).
- **Geração:** `build_pack.py` ganha `--skip <arquivo>` (repetível). As palavras do arquivo pulado (mesma `escrita` e mesmo `kana`) saem da lista ordenada antes de escolher as `--count`. Com `--skip assets/lessons/pack_ja_v1.json --count 300`, o rascunho traz as 300 seguintes na mesma ordem (PACK2-03, PACK2-04).
- **Ordem:** as 300 entram na ordem do script, sem reagrupar por tema; padrão de gramática que a montagem descartar é trocado pela próxima palavra da `reserva`, mantendo a ordem. Cada palavra leva `frequencia` (as `frases_tatoeba` do rascunho), campo extra que `LessonFile.fromJson` ignora; o teste confere que ela nunca sobe de uma palavra para a seguinte (PACK2-04).
- **Carga:** `loadBundledLessonPack` lê os dois assets e devolve `LessonPack.combine([v1, v2])`: lições de v1 seguidas das de v2; fontes sem repetir pelo nome. `LessonRepository` não muda: `pack:31` é a primeira lição de v2 e as importadas continuam no fim (PACK2-01). `CompletedLessons` não é tocada: `pack:1..30` continuam concluídas (PACK2-05).

## Components

| Componente | Local | Responsabilidade |
|---|---|---|
| `Catalog`, `CatalogDeck`, `Catalog.parse` | `lib/domain/catalog/catalog.dart` | Lê o asset; `CatalogDeck.cards()` monta frente/verso/leitura de kana e de kanji; `cardCount` |
| `CatalogService` | `lib/domain/catalog/catalog_service.dart` | `addedIds()`: ids com deck existente; `add(deck, name)`: deck + cartões numa transação |
| `LessonPack.combine`, `PackSource.merge` | `lib/domain/lessons/lesson_repository.dart` (modifica) | Soma pacotes; fontes sem repetir |
| `Decks.catalogId` | `lib/data/database.dart` (modifica) | Schema 4 e migração 3→4 |
| `build_catalog.py` | `tool/lesson_pack/build_catalog.py` | Quadro de kana fixo; KANJIDIC2 + JMdict + Tatoeba → rascunho do catálogo |
| `build_pack.py --skip` | `tool/lesson_pack/build_pack.py` (modifica) | Rascunho das palavras 301 a 600 |
| `CatalogPage` | `lib/ui/catalog_page.dart` | Lista, "Adicionar", "Já adicionado", aviso |
| Botão "Conteúdo pronto" | `lib/ui/decks_page.dart` (modifica) | Ícone ao lado de "Importar"; recarrega a lista ao voltar |
| Carga dos dois pacotes | `lib/ui/lessons_page.dart` (modifica) | `loadBundledLessonPack` com v1 + v2 |
| Créditos | `lib/ui/credits_page.dart` (modifica) | Fontes do pacote + do catálogo, via `PackSource.merge` |
| Verso longo | `lib/ui/review_page.dart` (modifica) | Cartão dentro de `SingleChildScrollView` para o verso do kanji caber a 360 px |

### Interfaces

- `Catalog.parse(String text) → Catalog` (`decks`, `sources`).
- `CatalogDeck.cards() → List<CatalogCard>`; `CatalogCard(front, back, reading)` com `reading` sempre nulo.
- `CatalogService(AppDatabase db, {DateTime Function()? now})`
  - `Future<Set<String>> addedIds()` — `SELECT DISTINCT catalog_id FROM decks WHERE catalog_id IS NOT NULL`.
  - `Future<Deck> add(CatalogDeck deck, String name)` — numa transação: se já há deck com o `catalogId`, lança `RuleError(RuleCode.catalogAlreadyAdded)`; nome = `ImportService.freeName(DeckService(db), name)` (CAT-06); deck com `language: ja`, `newCardsPerDay: 20`, `catalogId: deck.id` (CAT-08); cartões inseridos na ordem do catálogo, todos com o mesmo `createdAt`, então a fila de novos (por `createdAt`, depois `id`) segue a ordem (CAT-02, KANA-04).
- `LessonPack.combine(List<LessonPack>) → LessonPack`; `PackSource.merge(List<List<PackSource>>) → List<PackSource>` (primeira ocorrência de cada nome, na ordem).
- `CatalogLoader = Future<Catalog> Function()`, padrão `loadBundledCatalog` (asset), injetável em `DecksPage`, `CatalogPage` e `CreditsPage` como o `LessonPackLoader`.

## Data Model (schema versão 4)

| Tabela | Mudança |
|---|---|
| `Decks` | `catalogId` texto, nulo. Nulo = deck criado, importado ou de lições |

- Migração 3→4: `m.addColumn(decks, decks.catalogId)` numa transação, como `_migrateTo3`. Não toca em linhas existentes; todo deck antigo fica com `catalogId` nulo. Teste com um banco real no schema 3 (decks, cartões, revisões, lição importada, lição concluída) que confere as linhas intactas e `user_version` 4.
- Os testes de migração existentes (`migration_test.dart`, `migration_v3_test.dart`) esperam `user_version` 3; passam a esperar 4, porque migram até a versão atual. A asserção não fica mais fraca.
- **Exportar e importar:** `catalogId` não entra no arquivo (formato 2 continua igual, AD-003). Um deck do catálogo exportado e importado volta como deck comum: o item do catálogo continua "Adicionar" se o original foi apagado. Isso mantém o formato e não exige migração de arquivo.

## Error Handling

| Situação | Tratamento | O que a usuária vê |
|---|---|---|
| Falha no meio de "Adicionar" | Transação desfaz deck e cartões (CAT-07, AD-007) | "Não foi possível adicionar o deck." e o botão "Adicionar" de volta |
| Dois toques em "Adicionar" | Botão desativado enquanto grava; `add` recusa `catalogAlreadyAdded` | Um deck só |
| Deck da usuária com o mesmo nome | `freeName` | "Deck adicionado: Hiragana (cópia)" |
| Asset do catálogo ou do pacote 2 ilegível | Teste do asset real falha no build | Não chega à usuária |

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
|---|---|---|---|
| A 004 (pausada, Draft) também planeja "schema 4" | `.specs/features/004-sincronizacao/design.md:93` | Duas migrações com o mesmo número | A 005 fica com o 4; ao retomar a 004, renumerar para 5 e decidir se `catalogId` viaja na sincronização (deck do catálogo poderia usar UUID v5 de `catalogId`) |
| Verso do kanji com muitas leituras (生 tem 18 kun no KANJIDIC; 上 15, 下 12) | `lib/ui/review_page.dart:65` (Column sem rolagem) | Estouro de layout a 360 px | O cartão passa a rolar; teste de widget com o cartão 生 do asset real a 360×640 sem erro de layout |
| Testes de migração fixam `user_version` 3 | `test/data/migration_test.dart:95`, `test/data/migration_v3_test.dart:96` | Quebram com o schema 4 | Atualizados para 4 na tarefa do schema, explicitado no `tasks.md` |
| Teste de tradução trata "Hiragana"/"Katakana" iguais em pt e en como não traduzidos | `test/l10n/l10n_test.dart` (`sameInBoth`) | Falso vermelho | As duas chaves entram em `sameInBoth`, como `appTitle` |
| Tradução das palavras de exemplo e do pacote 2 escrita na montagem | `assets/catalog/`, `assets/lessons/pack_ja_v2.json` | Tradução errada | Teste de formato; a usuária confere uma amostra no walk; regenerável |
| Acepções pt do KANJIDIC com caixa ou forma estranha ("País", "une") | KANJIDIC2 | Verso pouco natural | Só as duas primeiras acepções, primeira letra minúscula; nas 100, "une" não está entre as duas primeiras |
| Exemplo de 日 pode não sair "日本" | Escolha por frases do Tatoeba | Diferente do exemplo da spec | A spec dá "por exemplo"; o teste fixa significado e leituras de 日 exatos e o formato do exemplo |
| `-I` do Python não põe a pasta do script no `sys.path` | `build_catalog.py` importando `build_pack.py` | Import falha | O script insere a própria pasta no `sys.path` antes do import |

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Romaji dos kana | Calculado no app ao adicionar, por `Romaji.fromKana` | Uma regra só; o asset guarda só o kana |
| Verso do kanji sem rótulos "On"/"Kun" | Katakana = on, hiragana = kun | Igual ao exemplo da spec; nenhum texto de interface dentro do cartão |
| Leitura do cartão do catálogo | Sempre nula | KANA-05; o verso do kanji já traz as leituras na ordem da spec |
| Nome do deck adicionado | Na língua do app ao adicionar | Os nomes são texto de interface (AD-005) |
| `catalogId` fora da exportação | Formato 2 sem mudança | AD-003 sem versão nova de arquivo |
| Scripts na mesma pasta | `tool/lesson_pack/` | Reaproveita leitura do JMdict, índices e frases do Tatoeba |

Nenhuma decisão aqui vira AD nova: o catálogo como asset segue AD-002 e AD-003; a transação segue AD-007.

## Sources

- KANJIDIC2: http://ftp.edrdg.org/pub/Nihongo/kanjidic2.xml.gz; licença EDRDG CC BY-SA 4.0 (https://www.edrdg.org/edrdg/licence.html). Conferido em 2026-11-12: os 100 kanji com `freq` 1 a 100 existem (um por posição), os 100 têm acepção `m_lang="pt"`, todos têm leitura on, 5 não têm kun.
- JMdict e Tatoeba: como na 003 (`tool/lesson_pack/README.md`).
- Código: `lib/data/database.dart`, `lib/domain/import_service.dart` (`freeName`), `lib/domain/daily_queue_service.dart:22` (ordem dos novos), `lib/domain/lessons/lesson_repository.dart`, `lib/domain/lessons/romaji.dart`, `lib/ui/review_page.dart`.
