# 005 — Conteúdo pronto verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 6fbbc0c (HEAD d0e0d67 só muda `.specs/`)
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/catalog_page_test.dart` `CAT-01 catálogo mostra os três decks com cartões e descrição` | yes - os três itens em ordem, "104/104/100 cartões" e a frase exata de cada um dentro do item |
| C2 | `test/ui/catalog_page_test.dart` `CAT-02 adicionar cria o deck com os cartões em ordem e avisa` | yes - toca "Adicionar", espera "Deck adicionado: Kanji básicos" e compara as 100 frentes com o asset na ordem |
| C3 | `test/ui/catalog_page_test.dart` `CAT-03 item adicionado mostra Já adicionado sem botão` | yes - sem `FilledButton` no item, toque em "Já adicionado" não cria deck, reabrir mantém; o serviço também recusa (`catalog_service_test`) |
| C4 | `test/ui/catalog_flow_test.dart` `CAT-04 apagar o deck volta Adicionar` | yes - apaga pelo menu e o botão volta ativo |
| C5 | `test/ui/catalog_flow_test.dart` `CAT-05 renomear o deck mantém Já adicionado` | yes - renomeia pelo menu e o item segue sem botão |
| C6 | `test/ui/catalog_page_test.dart` `CAT-06 nome repetido vira cópia` | yes - aviso exato "Deck adicionado: Hiragana (cópia)" e os dois nomes no banco |
| C7 | `test/domain/catalog/catalog_service_test.dart` `CAT-07 falha no meio não cria deck nem cartão` | yes - trigger aborta o 3º cartão depois do deck inserido; contagem (1, 0) com o deck pré-existente intacto |
| C8 | `test/domain/catalog/catalog_service_test.dart` `CAT-08 deck do catálogo em japonês com 20 novos` | yes - (ja, 20, catalogId) nos três tipos de deck |
| C9 | walk (`**Walked:**` 2026-11-12, HEAD c2b4d1a; depois só commits de `.specs/`) | yes - modo avião confirmado, catálogo abre, adiciona Hiragana com 104 cartões |
| C10 | `test/assets/catalog_test.dart` `KANA-01 Hiragana tem os 104 kana do quadro` | yes - lista escrita à mão comparada item a item com o asset |
| C11 | `test/assets/catalog_test.dart` `KANA-02 Katakana tem os 104 equivalentes` | yes - cada posição = hiragana + 0x60 |
| C12 | `test/assets/catalog_test.dart` `KANA-03 verso do kana é o romaji de digitação` | no - confere 12 dos 104 versos; os outros 92 de cada deck podem mudar sem falhar (ver F3) |
| C13 | `test/assets/catalog_test.dart` `KANA-04 kana chegam na ordem do quadro` | yes - ordem dos 104 cartões gravados e conjunto exato dos 20 novos do 1º dia (あ a と) |
| C14 | `test/ui/catalog_review_test.dart` `KANA-05 revisão de kana sem linha de leitura` | yes - nas 4 combinações de "Mostrar romaji/kana", só frente e romaji na tela |
| C15 | `test/assets/catalog_test.dart` `KANJI-01 Kanji básicos tem os 100 mais frequentes em ordem` | no - confere o campo `frequencia` que o próprio asset declara e só o primeiro kanji; trocar o 2º ao 100º kanji mantendo os números passa (ver F1) |
| C16 | `test/assets/catalog_test.dart` `KANJI-02 frente do kanji é só o kanji` | yes - toda frente é um único kanji e `reading` nula |
| C17 | `test/assets/catalog_test.dart` `KANJI-03 verso do kanji tem significado, leituras e exemplo` | no - o exemplo de 日 que o critério fixa ("日本 (にほん) Japão") não é conferido; o asset traz "今日 (きょう) hoje" (ver F2) |
| C18 | `test/assets/catalog_test.dart` `KANJI-04 todo kanji tem significado e leitura` | yes - nos 100 do asset real |
| C19 | `test/ui/lessons_page_test.dart` `PACK2-01 tela mostra as lições 31 a 60 depois da 30 e antes das importadas` | yes - assets reais pelo loader do app, 31 colada na 30, importada colada na 60 |
| C20 | `test/assets/lesson_pack_v2_test.dart` `PACK2-02 pacote 2 tem 30 lições de 10 palavras completas` | yes - 30 × 10, cinco campos não vazios, kana só kana |
| C21 | `test/assets/lesson_pack_v2_test.dart` `PACK2-03 pacote 2 não repete palavra do pacote 1` | yes - 300 pares (escrita, kana) contra os 300 do pacote 1 |
| C22 | `test/assets/lesson_pack_v2_test.dart` `PACK2-04 pacote 2 segue a frequência` | yes - contagem não crescente nas 300 palavras na ordem das lições (o número vem do asset; 良い 2084 abre, como a decisão aprovada) |
| C23 | `test/domain/lessons/lesson_repository_test.dart` `PACK2-05 lições concluídas de 1 a 30 continuam concluídas` | yes - chaves `pack:<n>` do 1º pacote ficam iguais na soma; reforçado por `migration_v4_test` (pack:1 sobrevive ao schema 3→4) e pelo widget `PACK2-05` com os assets reais |
| C24 | `test/ui/credits_page_test.dart` `CRED-01 créditos listam KANJIDIC, JMdict e Tatoeba` | yes - nome, licença e site de cada fonte; JMdict uma vez só |
| C25 | `test/l10n/l10n_test.dart` `CRED-02 textos do catálogo em português e inglês` | yes - valor exato em pt, en diferente valor a valor; a chave `errorCatalogAlreadyAdded` fica coberta por `UI-01 inglês traduz todos os textos` |

Exemplos próprios rodados em `HEAD` (teste descartável, apagado; árvore limpa):
- Os 208 versos de kana do asset real: todos no estilo de digitação (ぢ "di", づ "du", ちゃ "cha", ヲ "wo".). Correto hoje; só o teste não segura.
- Segundo dia do Hiragana, depois de responder os 20 primeiros: os 20 novos são exatamente な…り (な, は, ま, や e ら, り). KANA-04 vale além do 1º dia.
- Hiragana do catálogo renomeado para "Meu" + deck do usuário "Hiragana": o item segue "Já adicionado"; apagado "Meu", adicionar de novo dá "Hiragana (cópia)". Correto.
- A ordem dos 100 kanji do asset confere com a frequência do KANJIDIC (日一国会人年大十二本 … 題下首意法).

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 - KANJI-01: o teste não segura quais são os 100 kanji; só confere o número `frequencia` que o próprio asset declara e o 1º kanji | `test/assets/catalog_test.dart:94-100` - `kanji.frequency` == 1.100 e `first.kanji == '日'` | fixar no teste a sequência exata dos 100 kanji de frequência 1 a 100 do KANJIDIC, na ordem (日一国会人年大十二本中長出三同時政事自行社見月分議後前民生連五発間対上部東者党地合市業内相方四定今回新場金員九入選立開手米力学問高代明実円関決子動京全目表戦経通外最言氏現理調体化田当八六約主題下首意法), como o KANA-01 faz com o quadro | 5ac5553 - C15 (KANJI-01) confere os 100 kanji na ordem |
| F2 - KANJI-03: o critério fixa o exemplo de 日 como "日本 (にほん) Japão"; o asset traz "今日 (きょう) hoje" e o teste só confere que o exemplo contém 日 | `test/assets/catalog_test.dart:118-122`; `assets/catalog/catalog_ja_v1.json` (日 → 今日); `spec.md:107` | depende do usuário: (a) trocar o exemplo de 日 para 日本 (にほん) Japão e conferir no teste o verso inteiro de 日 como o critério escreve; ou (b) o responsável aprovar 今日 e a mudança entrar em `context.md`, com o teste fixando o verso inteiro de 日 com 今日 | 901f777 - C17 (KANJI-03) confere o verso inteiro de 日; spec com o exemplo aprovado |
| F3 - KANA-03: "cada cartão" com romaji de digitação é provado em 12 kana de 104; os outros 92 versos de cada deck mudam sem falhar | `test/assets/catalog_test.dart:63-66` - mapa `expected` com 12 entradas | conferir os 104 versos de cada deck contra uma tabela de romaji escrita à mão (a mesma ordem de `basic`, `voiced`, `combined`) | aa5023a - C12 (KANA-03) confere os 104 versos de cada deck |
