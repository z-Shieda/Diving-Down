# 006-importar-anki verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at fa56493
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/anki_import_test.dart` `ANKI-01 escolher apkg abre a tela` | yes |
| C2 | `test/domain/anki/apkg_reader_test.dart` `ANKI-02 lê collection.anki21b` | yes - o pacote traz o aviso em `collection.anki2` com outros dados |
| C3 | `test/domain/anki/apkg_reader_test.dart` `ANKI-03 lê collection.anki21` | yes - idem, com o aviso presente |
| C4 | `test/domain/anki/apkg_reader_test.dart` `ANKI-04 lê collection.anki2` | yes |
| C5 | `test/ui/anki_import_test.dart` `ANKI-05 tela recusa arquivo inválido` | yes - texto exato e contagens iguais |
| C6 | `test/ui/anki_import_test.dart` `ANKI-06 tela recusa arquivo sem cartões` | yes |
| C7 | `test/ui/anki_import_test.dart` `ANKI-07 json importa como antes` | yes - o deck do teste não tem cartões, mas os testes da 001 passam pelo mesmo caminho com as asserções intactas |
| C8 | `test/ui/anki_import_test.dart` `MAP-01 tela mostra campos e exemplo` | weak - `twoTypes` tem uma nota por tipo, então "primeira nota" não é exercido na tela; só `MAP-01 prévia traz campos e exemplo` segura a regra |
| C9 | `test/ui/anki_import_test.dart` `MAP-02 tela sugere os campos` | yes |
| C10 | `test/ui/anki_import_test.dart` `MAP-03 confirmar usa os campos escolhidos` | yes |
| C11 | `test/ui/anki_import_test.dart` `MAP-04 nenhum importa sem leitura` | yes |
| C12 | `test/ui/anki_import_test.dart` `MAP-05 tela exige Frente e Verso` | yes |
| C13 | `test/ui/anki_import_test.dart` `MAP-06 tela exige idioma` | yes |
| C14 | `test/ui/anki_import_test.dart` `MAP-07 cancelar não altera dados` | yes |
| C15 | `test/domain/anki/anki_text_test.dart` `CONT-01 HTML vira texto` | weak - verde com comentários e `<style>` saindo como texto; só marcações comuns são exercidas |
| C16 | `test/domain/anki/anki_text_test.dart` `CONT-02 entidades viram caracteres` | weak - cobre Latin-1 e poucos nomes; `&rarr;` e `&alpha;` ficam crus e nenhum caso nota isso |
| C17 | `test/domain/anki/anki_text_test.dart` `CONT-03 remove som e imagem` | weak - só atributos com aspas balanceadas |
| C18 | `test/domain/anki/anki_text_test.dart` `CONT-04 preserva Unicode` | yes |
| C19 | `test/domain/anki/anki_import_service_test.dart` `CONT-05 ignora nota vazia` | yes |
| C20 | `test/domain/anki/anki_import_service_test.dart` `CONT-06 ignora cloze` | yes - a marcação na leitura é provada pelos testes `CONT-06 leitor ...` |
| C21 | `test/domain/anki/anki_import_service_test.dart` `CONT-07 um cartão por nota` | yes |
| C22 | `test/domain/anki/anki_import_service_test.dart` `SUB-01 um deck por subdeck` | yes |
| C23 | `test/domain/anki/anki_import_service_test.dart` `SUB-02 nome com caminho completo` | yes - nos três formatos |
| C24 | `test/domain/anki/anki_import_service_test.dart` `SUB-03 deck vazio não é criado` | yes |
| C25 | `test/domain/anki/anki_import_service_test.dart` `SUB-04 nome repetido vira cópia` | yes |
| C26 | `test/domain/anki/anki_import_service_test.dart` `SUB-05 mantém a ordem das notas` | yes - notas fora de ordem, no mesmo segundo, e a fila |
| C27 | `test/domain/anki/anki_import_service_test.dart` `HIS-01 converte respostas e data` | yes |
| C28 | `test/domain/anki/anki_import_service_test.dart` `HIS-02 deck filtrado vira treino` | yes |
| C29 | `test/domain/anki/anki_import_service_test.dart` `HIS-03 ignora resposta 0` | yes |
| C30 | `test/domain/anki/apkg_reader_test.dart` `HIS-04 revisões do primeiro cartão` | yes - o cartão de menor `ord` tem o maior `id` |
| C31 | `test/domain/anki/anki_import_service_test.dart` `HIS-05 agenda sai das revisões importadas` | yes |
| C32 | `test/domain/anki/anki_import_service_test.dart` `HIS-06 sem revisão é novo` | yes |
| C33 | `test/domain/anki/anki_import_service_test.dart` `IMP-01 erro desfaz a importação` | yes - falha no meio, com linhas já gravadas |
| C34 | `test/ui/anki_import_test.dart` `IMP-02 mostra progresso e bloqueia` | yes |
| C35 | `test/ui/anki_import_test.dart` `IMP-03 tela mostra resultado` | yes |
| C36 | walk - linha `**Walked:**` de `tasks.md` (modo avião, 101 cartões em 3 decks) | yes - feito em fd76e25; fa56493 só muda o `odid` no leitor, e `lib/` não usa rede |
| C37 | `test/domain/anki/apkg_reader_test.dart` `SUB-06 cartão em deck filtrado entra no deck de origem` | yes - nos três formatos |
| C38 | `test/l10n/l10n_test.dart` `IMP-03 resultado usa singular para um cartão e um deck` | yes - julgado pelo orquestrador depois da verificação, não pelo Verifier: antes da correção o teste falhou com "1 cards in 1 decks" |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| CONT-01: comentário HTML fica no cartão como texto (média) | `lib/domain/anki/anki_text.dart:6` - `_tag` exige letra depois de `<`; `AnkiText.clean('<!--StartFragment-->texto<!--EndFragment-->')` devolve a entrada inteira. C15 fica verde | remover `<!-- ... -->` e assertar em `CONT-01` que o exemplo vira `texto` | 39aa60c |
| CONT-01: conteúdo de `<style>` e `<script>` vira texto do cartão (média) | `lib/domain/anki/anki_text.dart:56-62` - só a marcação sai; `clean('<style>.x{color:red}</style>texto')` devolve `.x{color:red}texto`, e `clean('<script>var a=1;</script>texto')` devolve `var a=1;texto` | descartar o corpo desses elementos e assertar `texto` nos dois casos | 39aa60c |
| CONT-02: entidades nomeadas fora da tabela não viram caractere (média) | `lib/domain/anki/anki_text.dart:19-36` - a tabela só tem Latin-1 e 11 nomes; `clean('a &rarr; b')` devolve `a &rarr; b`; `&alpha;`, `&oelig;`, `&Scaron;`, `&hearts;` e `&ensp;` também ficam crus | usar a tabela completa de entidades HTML e assertar `a → b` e `α` em `CONT-02` | 39aa60c |
| CONT-03: `<img>` com apóstrofo em atributo sem aspas não é removido (baixa) | `lib/domain/anki/anki_text.dart:6` - `'` sem par impede o casamento; `clean("<img src=it's.png>texto")` devolve a entrada inteira | aceitar aspas sem par em valor sem aspas e assertar `texto` em `CONT-03` | 39aa60c |
| C8 não segura "primeira nota" no teste que a prova nomeia (baixa) | `test/ui/anki_import_test.dart:151` usa `twoTypes` (`:490`), com uma nota por tipo; a tela passaria mostrando a última nota | dar duas notas a um tipo em `twoTypes` e assertar o exemplo da primeira | 39aa60c |

Sondado sem falha: arquivo com cabeçalho WAL em `collection.anki2` e `collection.anki21b` é lido; 5000 notas com 5000 revisões em `collection.anki21` entram em 2 decks com as contagens certas; `<br>` e `<div><br></div>` sozinhos ficam vazios. Não foi possível sondar zstd com blocos comprimidos grandes: não há ferramenta de zstd nesta máquina, e o fixture não gera esses blocos; o único exemplo real é o arquivo do walk.

## Round 2

Os 5 achados fecharam em 39aa60c: `AnkiText.clean` remove comentários, `<style>` e `<script>`, decodifica as 252 entidades nomeadas do HTML 4 e trata aspas soltas em atributo; o teste `MAP-01 tela mostra campos e exemplo` usa um tipo com duas notas. Os testes novos falharam antes da correção (3 de 3 de limpeza). O veredito FAIL acima é o do Verifier no round 1, mantido como foi escrito.
