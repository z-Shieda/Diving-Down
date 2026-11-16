# 009-ouvir-a-pronuncia proofs

**HEAD**: 2b713c7
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 31 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ VOZ-01 revisão mostra os botões com a resposta` | pass |
| C2 | `run unit / ✅ VOZ-02 revisão sem botões antes da resposta` | pass |
| C3 | `run unit / ✅ VOZ-03 ouvir fala com a voz japonesa na velocidade normal` | pass |
| C4 | `run unit / ✅ VOZ-04 devagar usa metade da velocidade normal` | pass |
| C5 | `run unit / ✅ VOZ-05 texto falado é a leitura ou a frente` | pass |
| C6 | `run unit / ✅ VOZ-06 kanji fala on, kun e exemplo` | pass |
| C7 | `run unit / ✅ VOZ-07 nada fala sem toque` | pass |
| C8 | `run unit / ✅ VOZ-08 deck que não é japonês sem botões` | pass |
| C9 | `run unit / ✅ VOZ-09 texto sem japonês sem botões` | pass |
| C10 | `run unit / ✅ VOZ-10 fala sem pedido à internet` | pass |
| C11 | `run unit / ✅ VOZ-11 sem voz japonesa mostra aviso com passos` | pass |
| C12 | `run unit / ✅ VOZ-12 falha da fala mostra aviso e tela segue` | pass |
| C13 | `run unit / ✅ VOZ-13 nova fala para a anterior` | pass |
| C14 | `run unit / ✅ VOZ-14 sair da tela para a fala` | pass |
| C15 | `run unit / ✅ VOZ-15 textos da voz em pt e en` | pass |
| C16 | `run unit / ✅ VOZ-16 lição fala o kana da palavra` | pass |
| C17 | `run unit / ✅ VOZ-17 exercício respondido fala o kana` | pass |
| C18 | `run unit / ✅ VOZ-18 exercício sem resposta sem botões` | pass |
| C19 | `run unit / ✅ VOZ-19 detalhe do kana fala o kana` | pass |
| C20 | `run unit / ✅ VOZ-20 sinais sem som não têm botões` | pass |
| C21 | `run unit / ✅ VOZ-21 quiz respondido fala a pergunta` | pass |
| C22 | `run unit / ✅ VOZ-22 quiz sem resposta sem botões` | pass |
| C23 | `run unit / ✅ VOZ-23 lista fala o texto de cada cartão` | pass |
| C24 | `run unit / ✅ VOZ-24 lista de deck não japonês sem botões` | pass |
| C25 | `run unit / ✅ VOZ-25 voz japonesa sem dados instalados conta como sem voz` | pass |
| C26 | `run unit / ✅ VOZ-26 erro de síntese depois do início mostra aviso` | pass |
| C27 | `run unit / ✅ VOZ-27 última linha da lista fica tocável` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-02 tocar Errei manda o cartão para o fim
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-03 tocar Difícil, Bom ou Fácil tira da fila
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-04 cada toque grava a resposta
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-05 placar conta as quatro respostas
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-01 tela revisa só os cartões do dia
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-04 tela mostra nada para revisar e o botão
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 revisar tudo abre todos os cartões
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
::endgroup::

🎉 470 tests passed.
```
