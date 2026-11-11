# 002-repeticao-espacada proofs

**HEAD**: 51024bd
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 47 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ THEME-01 sem escolha abre escuro` | pass |
| C2 | `run unit / ✅ THEME-02 escolher Claro muda na hora` | pass |
| C3 | `run unit / ✅ THEME-03 escolher Escuro muda na hora` | pass |
| C4 | `run unit / ✅ THEME-04 tema fica guardado ao reabrir` | pass |
| C5 | `run unit / ✅ THEME-05 telas usam fundo escuro` | pass |
| C6 | `walk - abrir o app no Android com o sistema em modo claro e no Windows; nenhum fundo branco antes da primeira ` | pass (Walked) |
| C7 | `run unit / ✅ ANS-01 mostrar verso traz os quatro botões` | pass |
| C8 | `run unit / ✅ ANS-02 tocar Errei manda o cartão para o fim` | pass |
| C9 | `run unit / ✅ ANS-03 tocar Difícil, Bom ou Fácil tira da fila` | pass |
| C10 | `run unit / ✅ ANS-04 cada toque grava a resposta` | pass |
| C11 | `run unit / ✅ ANS-05 placar conta as quatro respostas` | pass |
| C12 | `run unit / ✅ SRS-01 sem resposta que conte é novo` | pass |
| C13 | `run unit / ✅ SRS-02 primeira resposta do dia define a data` | pass |
| C14 | `run unit / ✅ SRS-03 segunda resposta do dia não muda a data` | pass |
| C15 | `run unit / ✅ SRS-04 Errei volta no dia seguinte` | pass |
| C16 | `run unit / ✅ SRS-05 Fácil maior que Bom maior que Difícil` | pass |
| C17 | `run unit / ✅ SRS-06 Difícil dá pelo menos 1 dia` | pass |
| C18 | `run unit / ✅ SRS-07 Bom em sequência aumenta o intervalo` | pass |
| C19 | `run unit / ✅ SRS-08 agenda sai do histórico` | pass |
| C20 | `run unit / ✅ SRS-09 revisão antiga vira Bom ou Errei` | pass |
| C21 | `run unit / ✅ DAY-01 fila tem vencidos e novos no limite` | pass |
| C22 | `run unit / ✅ DAY-02 data futura fica fora da fila` | pass |
| C23 | `run unit / ✅ DAY-03 fila em ordem aleatória` | pass |
| C24 | `run unit / ✅ DAY-04 tela mostra nada para revisar e o botão` | pass |
| C25 | `run unit / ✅ DAY-05 treino livre tem todos os cartões em ordem aleatória` | pass |
| C26 | `run unit / ✅ DAY-06 resposta no treino grava a marca` | pass |
| C27 | `run unit / ✅ DAY-07 treino não muda a agenda` | pass |
| C28 | `run unit / ✅ DAY-08 lista mostra N para hoje` | pass |
| C29 | `run unit / ✅ DAY-09 dia vira à meia-noite` | pass |
| C30 | `run unit / ✅ NEW-01 limite padrão é 20` | pass |
| C31 | `run unit / ✅ NEW-02 salvar limite muda a contagem` | pass |
| C32 | `run unit / ✅ NEW-03 tela mostra erro do limite` | pass |
| C33 | `run unit / ✅ NEW-04 entram os novos mais antigos` | pass |
| C34 | `run unit / ✅ NEW-05 limite atingido espera o dia seguinte` | pass |
| C35 | `run unit / ✅ MIG-01 banco da 001 mantém os dados` | pass |
| C36 | `run unit / ✅ EXP-06 exporta versão 2` | pass |
| C37 | `run unit / ✅ EXP-07 importa versão 2` | pass |
| C38 | `run unit / ✅ EXP-08 importa versão 1` | pass |
| C39 | `run unit / ✅ EXP-09 recusa versão desconhecida` | pass |
| C40 | `run unit / ✅ EXP-10 recusa resposta desconhecida` | pass |
| C41 | `run unit / ✅ SRS-10 intervalo não passa de 36500 dias` | pass |
| C42 | `run unit / ✅ DAY-09 lista recalcula ao voltar em outro dia` | pass |
| C43 | `run unit / ✅ THEME-05 aviso de rodapé usa fundo escuro` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-01 os quatro botões cabem em 360 px de largura
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-02 tocar Errei manda o cartão para o fim
✅ G:/Claude/Diving Down languages/test/ui/deck_edit_test.dart: NEW-03 tela mostra erro do limite
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-03 tocar Difícil, Bom ou Fácil tira da fila
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-04 cada toque grava a resposta
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-05 placar conta as quatro respostas
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-01 tela revisa só os cartões do dia
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-04 tela mostra nada para revisar e o botão
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 revisar tudo abre todos os cartões
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
::endgroup::

🎉 118 tests passed.
```
