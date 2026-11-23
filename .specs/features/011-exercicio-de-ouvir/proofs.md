# 011-exercicio-de-ouvir proofs

**HEAD**: 2a6bd48
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 31 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ OUVIR-01 rodada com até 10 cartões sem repetir` | pass |
| C2 | `run unit / ✅ OUVIR-02 cartões na data primeiro e completa até 10` | pass |
| C3 | `run unit / ✅ OUVIR-03 fala a palavra uma vez sem mostrar a escrita` | pass |
| C4 | `run unit / ✅ OUVIR-04 mostra Palavra N de T` | pass |
| C5 | `run unit / ✅ OUVIR-05 Ouvir de novo sem limite` | pass |
| C6 | `run unit / ✅ OUVIR-06 Ouvir devagar fala lento` | pass |
| C7 | `run unit / ✅ OUVIR-07 quatro opções com o verso certo` | pass |
| C8 | `run unit / ✅ OUVIR-08 certa em verde e revela a palavra` | pass |
| C9 | `run unit / ✅ OUVIR-09 errada em vermelho e certa em verde` | pass |
| C10 | `run unit / ✅ OUVIR-10 ignora outro toque depois de responder` | pass |
| C11 | `run unit / ✅ OUVIR-11 Continuar vai para a próxima` | pass |
| C12 | `run unit / ✅ OUVIR-12 resultado com acertos e erradas` | pass |
| C13 | `run unit / ✅ OUVIR-13 acerto na data grava Bom` | pass |
| C14 | `run unit / ✅ OUVIR-14 erro na data grava De novo` | pass |
| C15 | `run unit / ✅ OUVIR-15 fora da data não grava revisão` | pass |
| C16 | `run unit / ✅ OUVIR-16 sair mantém só as respondidas` | pass |
| C17 | `run unit / ✅ OUVIR-17 revisão da rodada conta no Início` | pass |
| C18 | `run unit / ✅ OUVIR-18 deck japonês mostra Rodada de ouvir` | pass |
| C19 | `run unit / ✅ OUVIR-19 atalho Ouvir no Windows e no Android` | pass |
| C20 | `run unit / ✅ OUVIR-20 atalho Ouvir pede o deck e abre a rodada` | pass |
| C21 | `run unit / ✅ OUVIR-21 celular 3 linhas de 2 e Meus decks sem rolar` | pass |
| C22 | `run unit / ✅ OUVIR-22 textos da rodada em pt e en` | pass |
| C23 | `run unit / ✅ EDGE-01 deck sem palavras para ouvir` | pass |
| C24 | `run unit / ✅ EDGE-02 menos de 4 versos mostra os que existem` | pass |
| C25 | `run unit / ✅ EDGE-03 deck com um só significado` | pass |
| C26 | `run unit / ✅ EDGE-04 sem voz japonesa não abre` | pass |
| C27 | `run unit / ✅ EDGE-05 menos de 10 usa todos` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: HIST-01 candidato grava ou soma kanji no histórico
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-01 desfazer desativado com quadro vazio
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-11 limpar frase esvazia a linha
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-16 abrir no Google Tradutor com a frase
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-17 frase mudada tira a tradução
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: HIDE-05 esconder cobre o palavra por palavra
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-03 traços demais ainda mostram 5
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-04 tradução falha avisa e mantém a frase
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-06 falha ao abrir o tradutor avisa
::endgroup::

🎉 745 tests passed.
```
