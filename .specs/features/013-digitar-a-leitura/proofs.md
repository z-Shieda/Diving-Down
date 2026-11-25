# 013-digitar-a-leitura proofs

**HEAD**: 8398acc
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 34 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ DIG-01 rodada de digitar com até 10 cartões sem repetir` | pass |
| C2 | `run unit / ✅ DIG-02 só cartões revisados com kanji e leitura em kana` | pass |
| C3 | `run unit / ✅ DIG-03 na data primeiro e completa até 10` | pass |
| C4 | `run unit / ✅ DIG-04 mostra a frente sem leitura nem significado` | pass |
| C5 | `run unit / ✅ DIG-05 romaji vira hiragana ao digitar` | pass |
| C6 | `run unit / ✅ DIG-06 kana digitado fica igual` | pass |
| C7 | `run unit / ✅ DIG-07 conferir compara com as leituras aceitas` | pass |
| C8 | `run unit / ✅ DIG-08 n final vira ん` | pass |
| C9 | `run unit / ✅ DIG-09 resposta certa em verde com leituras` | pass |
| C10 | `run unit / ✅ DIG-10 resposta errada em vermelho com o digitado` | pass |
| C11 | `run unit / ✅ DIG-11 não sei conta como erro` | pass |
| C12 | `run unit / ✅ DIG-12 conferir desativado sem texto` | pass |
| C13 | `run unit / ✅ DIG-13 continuar limpa o campo e avança` | pass |
| C14 | `run unit / ✅ DIG-14 resultado com acertos e erradas` | pass |
| C15 | `run unit / ✅ DIG-15 sair no meio mantém as respostas` | pass |
| C16 | `run unit / ✅ DIG-16 acerto na data grava Bom` | pass |
| C17 | `run unit / ✅ DIG-17 erro na data grava De novo` | pass |
| C18 | `run unit / ✅ DIG-18 fora da data só grava o dia` | pass |
| C19 | `run unit / ✅ DIG-19 menu Atividades com as três rodadas` | pass |
| C20 | `run unit / ✅ DIG-20 deck sem elegíveis avisa` | pass |
| C21 | `run unit / ✅ DIG-21 atalho Digitar pede o deck e abre a rodada` | pass |
| C22 | `run unit / ✅ DIG-22 sem deck japonês o atalho avisa` | pass |
| C23 | `run unit / ✅ DIG-23 celular com 7 atalhos em 2-2-2-1` | pass |
| C24 | `run unit / ✅ DIG-24 textos da rodada de digitar em pt e en` | pass |
| C25 | `run unit / ✅ DIG-25 menos de 10 usa todos` | pass |
| C26 | `run unit / ✅ DIG-26 várias leituras aceita qualquer uma` | pass |
| C27 | `run unit / ✅ DIG-27 katakana igual a hiragana` | pass |
| C28 | `run unit / ✅ DIG-28 vogal longa faltando é erro` | pass |
| C29 | `walk - emulador Android (teclado Gboard) e Windows (teclado físico): rodada de um deck com 今日 revisado, digita` | pass (Walked) |
| C30 | `run unit / ✅ DIG-29 Windows atalhos sem quebrar palavra` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/writing_history_page_test.dart: EDGE-05 histórico grande monta só o visível
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: HIST-01 candidato grava ou soma kanji no histórico
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-10 frase gravada sem duplicar
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-01 desfazer desativado com quadro vazio
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-11 limpar frase esvazia a linha
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-16 abrir no Google Tradutor com a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-17 frase mudada tira a tradução
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-03 traços demais ainda mostram 5
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: HIDE-05 esconder cobre o palavra por palavra
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-04 tradução falha avisa e mantém a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-06 falha ao abrir o tradutor avisa
::endgroup::

🎉 879 tests passed.
```
