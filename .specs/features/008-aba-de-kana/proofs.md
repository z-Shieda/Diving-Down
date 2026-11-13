# 008-aba-de-kana proofs

**HEAD**: bf35b78
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 43 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ NAV-01 botão Kana abre a tela com Hiragana selecionada` | pass |
| C2 | `run unit / ✅ NAV-02 textos da tela de kana em pt e en` | pass |
| C3 | `run unit / ✅ NAV-03 tela de kana e quiz sem rede` | pass |
| C4 | `run unit / ✅ BOARD-01 quadro com grupos na ordem e extras` | pass |
| C5 | `run unit / ✅ BOARD-02 cores dos estados e rótulo de acessibilidade` | pass |
| C6 | `run unit / ✅ BOARD-03 tocar no kana mostra romaji e estado` | pass |
| C7 | `run unit / ✅ BOARD-04 sinal mostra explicação e palavras` | pass |
| C8 | `run unit / ✅ BOARD-05 quadro em 360 dp sem rolagem horizontal` | pass |
| C9 | `run unit / ✅ BOARD-06 indicador enquanto carrega` | pass |
| C10 | `run unit / ✅ STATE-01 sem revisão contada é Novo` | pass |
| C11 | `run unit / ✅ STATE-02 intervalo menor que 7 é Aprendendo` | pass |
| C12 | `run unit / ✅ STATE-03 intervalo de 7 ou mais é Aprendido` | pass |
| C13 | `run unit / ✅ STATE-04 quiz sem acerto é Novo` | pass |
| C14 | `run unit / ✅ STATE-05 três dias de acerto depois do erro é Aprendido` | pass |
| C15 | `run unit / ✅ STATE-06 acerto sem sequência é Aprendendo` | pass |
| C16 | `run unit / ✅ STATE-07 somados é o mais avançado` | pass |
| C17 | `run unit / ✅ STATE-08 cartão associado pela frente no deck do catálogo` | pass |
| C18 | `run unit / ✅ STATE-09 cartão apagado é Novo` | pass |
| C19 | `run unit / ✅ STATE-10 deck apagado volta o aviso` | pass |
| C20 | `run unit / ✅ PROG-01 barras geral e por grupo com dois trechos` | pass |
| C21 | `run unit / ✅ PROG-02 texto da barra com contagens` | pass |
| C22 | `run unit / ✅ PROG-03 trocar a fonte recalcula` | pass |
| C23 | `run unit / ✅ PROG-04 visão revisão sem extras` | pass |
| C24 | `run unit / ✅ PROG-05 abre em Somados` | pass |
| C25 | `run unit / ✅ PROG-06 volta do quiz com estado novo` | pass |
| C26 | `run unit / ✅ QUIZ-01 escolha mostra grupos e linhas` | pass |
| C27 | `run unit / ✅ QUIZ-02 Começar desativado sem marcação` | pass |
| C28 | `run unit / ✅ QUIZ-03 rodada de 10 das linhas marcadas` | pass |
| C29 | `run unit / ✅ QUIZ-04 dois sentidos de pergunta` | pass |
| C30 | `run unit / ✅ QUIZ-05 quatro alternativas distintas` | pass |
| C31 | `run unit / ✅ QUIZ-06 sinal pergunta por palavra` | pass |
| C32 | `run unit / ✅ QUIZ-07 resposta gravada e marcada com Continuar` | pass |
| C33 | `run unit / ✅ QUIZ-08 resultado com acertos e errados` | pass |
| C34 | `run unit / ✅ QUIZ-09 sair no meio mantém respostas` | pass |
| C35 | `run unit / ✅ QUIZ-10 quiz não cria revisões` | pass |
| C36 | `run unit / ✅ DECK-01 aviso de deck não adicionado` | pass |
| C37 | `run unit / ✅ DECK-02 adicionar deck pela tela de kana` | pass |
| C38 | `run unit / ✅ DECK-03 revisar deck abre a revisão` | pass |
| C39 | `run unit / ✅ DECK-04 falha ao adicionar mantém o aviso` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/settings_page_test.dart: UI-02 primeira abertura em sistema inglês mostra inglês
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-04 cada toque grava a resposta
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-03 escolher Escuro muda na hora
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-05 placar conta as quatro respostas
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-01 tela revisa só os cartões do dia
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-04 tela mostra nada para revisar e o botão
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 revisar tudo abre todos os cartões
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
::endgroup::

🎉 413 tests passed.
```
