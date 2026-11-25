# 013 Digitar a leitura verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at ec27d1f
**Verifier**: independent sub-agent (author != verifier)

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/typing_launcher_test.dart` `DIG-01 rodada de digitar com até 10 cartões sem repetir` | yes - 12 elegíveis + 2 fora; afirma 10, sem repetir, só elegíveis, "Palavra 1 de 10" |
| C2 | `test/domain/card_service_test.dart` `DIG-02 só cartões revisados com kanji e leitura em kana` | yes - lista exata em ordem: não revisado, só kana, romaji, nula, espaço, outro idioma fora; catálogo entra só com o KANJIDIC |
| C3 | `test/domain/typing/typing_round_test.dart` `DIG-03 na data primeiro e completa até 10` | yes - 3 da data nas 3 primeiras, 7 de fora, sorteio dos dois lados, 12 na data dá 10 da data; a ligação com `dueCardIds` é provada pelo DIG-21 (total 6 → 5) |
| C4 | `test/ui/typing_page_test.dart` `DIG-04 mostra a frente sem leitura nem significado` | yes |
| C5 | `test/ui/romaji_kana_formatter_test.dart` `DIG-05 romaji vira hiragana ao digitar` | yes - letra a letra: kyou, kka, kann, ra-; "ky" fica; com os testes T01 do conversor. Ver F2 (sokuon Hepburn `tch`) |
| C6 | `test/ui/romaji_kana_formatter_test.dart` `DIG-06 kana digitado fica igual` | yes - hiragana e katakana ficam iguais |
| C7 | `test/ui/typing_page_test.dart` `DIG-07 conferir compara com as leituras aceitas` | yes - botão e Enter, segunda leitura aceita, errado em vermelho |
| C8 | `test/domain/typing/romaji_kana_test.dart` `DIG-08 n final vira ん` | partial - kan, nihon, n, kana, kann; não cobre o `n` seguido de espaço, que falha (F1) |
| C9 | `test/ui/typing_page_test.dart` `DIG-09 resposta certa em verde com leituras` | yes - cor do texto e da borda, leituras, significado, "Continuar" |
| C10 | `test/ui/typing_page_test.dart` `DIG-10 resposta errada em vermelho com o digitado` | yes |
| C11 | `test/ui/typing_page_test.dart` `DIG-11 não sei conta como erro` | yes - conta no resultado 2 de 3 e lista a palavra |
| C12 | `test/ui/typing_page_test.dart` `DIG-12 conferir desativado sem texto` | yes - vazio e só espaços; toque e Enter não conferem |
| C13 | `test/ui/typing_page_test.dart` `DIG-13 continuar limpa o campo e avança` | yes |
| C14 | `test/ui/typing_page_test.dart` `DIG-14 resultado com acertos e erradas` | yes - "1 de 3 acertos", 2 erradas com frente e todas as leituras, a certa fora |
| C15 | `test/ui/typing_page_test.dart` `DIG-15 sair no meio mantém as respostas` | yes - volta sem diálogo, as duas revisões ficam |
| C16 | `test/ui/typing_page_test.dart` `DIG-16 acerto na data grava Bom` | yes - lista exata de revisões (cartão, Bom, não treino) |
| C17 | `test/ui/typing_page_test.dart` `DIG-17 erro na data grava De novo` | yes - erro e "Não sei" |
| C18 | `test/ui/typing_page_test.dart` `DIG-18 fora da data só grava o dia` | yes - sem revisão e o dia gravado, certo e "Não sei" |
| C19 | `test/ui/typing_decks_test.dart` `DIG-19 menu Atividades com as três rodadas` | yes - botão só no `ja`, botões antigos fora, menu na ordem, cada item abre a sua página do deck |
| C20 | `test/ui/typing_launcher_test.dart` `DIG-20 deck sem elegíveis avisa` | yes - texto exato e a rodada não abre |
| C21 | `test/ui/typing_lobby_test.dart` `DIG-21 atalho Digitar pede o deck e abre a rodada` | yes - escolha entre os dois `ja`, rodada do escolhido, nos dois sistemas; o caso de um deck só está em `T10 um só deck japonês abre direto` |
| C22 | `test/ui/typing_pick_test.dart` `DIG-22 sem deck japonês o atalho avisa` | yes |
| C23 | `test/ui/typing_lobby_test.dart` `DIG-23 celular com 7 atalhos em 2-2-2-1` | yes - contagem por linha [2, 2, 2, 1] e alinhamento |
| C24 | `test/l10n/typing_l10n_test.dart` `DIG-24 textos da rodada de digitar em pt e en` | yes - valor a valor nas duas línguas |
| C25 | `test/domain/typing/typing_round_test.dart` `DIG-25 menos de 10 usa todos` | yes |
| C26 | `test/ui/typing_page_test.dart` `DIG-26 várias leituras aceita qualquer uma` | yes - kun do meio e on aceitos, as cinco leituras mostradas |
| C27 | `test/domain/typing/reading_answers_test.dart` `DIG-27 katakana igual a hiragana` | yes - nos dois sentidos, e キヨウ (ヨ grande) recusado |
| C28 | `test/domain/typing/reading_answers_test.dart` `DIG-28 vogal longa faltando é erro` | yes |
| C29 | walk (`**Walked:**` em tasks.md, 2026-11-24) | yes - Gboard: じゅう; Windows: きをつける; ambos conferidos em verde |
| C30 | `test/ui/typing_lobby_test.dart` `DIG-29 Windows atalhos sem quebrar palavra` | partial - afirma que nenhuma palavra quebra em 1280×720 e 1920×1080, mas não a disposição: passa com 2-2-2-1, 7 linhas ou uma linha (F3) |

Testes antigos mudados no intervalo: FALA-01/02/05, OUVIR-01/02/18 e o teste da fala em `speaking_page_test.dart` só trocaram o toque no ícone pelo menu "Atividades" (`openRound`) e as asserções do botão pelas do menu, conforme AD-014; OUVIR-19 (`lobby_activities_test.dart`) troca "uma linha" por "ordem de leitura", conforme DIG-29; OUVIR-21 saiu, substituído pelo DIG-23 (decisão "7º atalho, 4 linhas"); LOBBY-44 só fixa uma janela de desktop no Windows. Nenhum perdeu o que afirmava sobre a rodada; a perda é a forma do Windows, que nenhum teste agora fixa (F3).

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 - DIG-07/DIG-08: um `n` seguido de espaço não vira ん, e a resposta certa dá errado. "hon " (espaço no fim, comum no teclado do celular) para ほん e "kan ji" para かんじ dão falso, enquanto "kyo u" dá certo | `lib/domain/typing/reading_answers.dart:29` chama `RomajiKana.finish(typed)` antes de tirar os espaços, e `finish` (`lib/domain/typing/romaji_kana.dart:63`) só olha o último caractere; `matches('hon ', ['ほん'])` = false, `matches('kan ji', ['かんじ'])` = false (teste descartável em ec27d1f) | tirar os espaços antes de `finish` e tratar `n` antes de espaço/fim como ん; afirmar no teste do DIG-08 `matches('hon ', ['ほん'])` e `matches('kan ji', ['かんじ'])` | 4972685 |
| F2 - DIG-05 / premissa "sílabas Hepburn": o sokuon antes de `ch` em Hepburn é `tch`, e não converte: "kotchi" → こtち, "matcha" → まtちゃ, "itchi" → いtち; a resposta certa こっち dá errado | `lib/domain/typing/romaji_kana.dart:41` só trata consoante igual à seguinte (`next == c`); `matches('kotchi', ['こっち'])` = false | `t` antes de `ch` = っ; caso "kotchi" → こっち no teste T01/DIG-05 | 29f1a5a |
| F3 - C30 mais frouxo que o DIG-29: o critério fixa "quando não couberem numa linha, em 2 linhas (4 e 3)", e o teste só afirma que nenhuma palavra quebra; com o `rows(2)` do celular, ou uma coluna, no Windows ele passaria | `test/ui/typing_lobby_test.dart:109-129` não lê as posições dos atalhos; `lobby_activities_test.dart` e `T12 Digitar no Windows fica por último` só afirmam a ordem de leitura | no DIG-29, para cada tamanho, afirmar as linhas: uma linha de 7, ou [4, 3] na ordem; e forçar pelo menos um tamanho (ou uma escala de texto) em que não cabe numa linha, para o ramo 4 e 3 ser exercido | 4b2293d |

Sondado sem achado: "kanji" → かんじ, "konnnichiha" e "kon'nichiha" → こんにちは ("konnichiha" → こんいちは, como `nn` = ん da premissa), "shinbun" → しんぶん ("shimbun" fica しmぶん: a premissa só pede `n` antes de consoante), "tte" → って, "ltu"/"xtu" → っ, maiúsculas, "hon'ya" → ほんや, katakana nos dois sentidos, okurigana `ひと.つ` → ひとつ, leitura só romaji → sem resposta (cartão fora), catálogo ignora a leitura do cartão, campo só com espaços não confere, cartão fora da data não grava revisão.
