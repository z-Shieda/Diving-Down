# 010-atividades-com-voz proofs

**HEAD**: 3329aee
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 36 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ FALA-01 deck japonês mostra Falar` | pass |
| C2 | `run unit / ✅ FALA-02 deck que não é japonês sem Falar` | pass |
| C3 | `run unit / ✅ FALA-03 rodada sorteia 10 cartões distintos` | pass |
| C4 | `run unit / ✅ FALA-04 rodada com menos de 10 usa todos` | pass |
| C5 | `run unit / ✅ FALA-05 sem cartão elegível mostra a mensagem` | pass |
| C6 | `run unit / ✅ FALA-05 elegível é revisado e tem japonês` | pass |
| C7 | `run unit / ✅ FALA-06 palavra mostra frente leitura e contador sem o verso` | pass |
| C8 | `run unit / ✅ FALA-07 microfone mostra Ouvindo até o fim` | pass |
| C9 | `run unit / ✅ FALA-07 ouve em japonês e devolve as alternativas` | pass |
| C10 | `run unit / ✅ FALA-08 tentativa mostra porcentagem texto ouvido e botões de ouvir` | pass |
| C11 | `run unit / ✅ FALA-09 normaliza o texto antes de comparar` | pass |
| C12 | `run unit / ✅ FALA-09 calcula a porcentagem pela distância de edição` | pass |
| C13 | `run unit / ✅ FALA-10 alvos incluem frente leitura e leituras do kanji` | pass |
| C14 | `run unit / ✅ FALA-11 cor da porcentagem por faixa` | pass |
| C15 | `run unit / ✅ FALA-12 permite até 3 tentativas por palavra` | pass |
| C16 | `run unit / ✅ FALA-13 microfone desativado depois da terceira tentativa` | pass |
| C17 | `run unit / ✅ FALA-14 vale a maior porcentagem da palavra` | pass |
| C18 | `run unit / ✅ FALA-15 próxima mostra a palavra seguinte` | pass |
| C19 | `run unit / ✅ FALA-16 resultado mostra cada palavra e a média` | pass |
| C20 | `run unit / ✅ FALA-17 resultado sem média quando tudo foi pulado` | pass |
| C21 | `run unit / ✅ FALA-18 rodada não grava nada` | pass |
| C22 | `run unit / ✅ FALA-19 nada escuta sem toque` | pass |
| C23 | `run unit / ✅ FALA-20 tela mostra não ouvi nada e não gasta tentativa` | pass |
| C24 | `run unit / ✅ FALA-21 tela mostra o aviso do microfone` | pass |
| C25 | `run unit / ✅ FALA-22 tela mostra reconhecimento indisponível` | pass |
| C26 | `run unit / ✅ FALA-23 tela avisa o reconhecimento online` | pass |
| C27 | `run unit / ✅ FALA-23 sem modelo offline usa o online` | pass |
| C28 | `run unit / ✅ FALA-24 tela mostra sem internet e não gasta tentativa` | pass |
| C29 | `run unit / ✅ FALA-25 sair da rodada para de ouvir` | pass |
| C30 | `run unit / ✅ FALA-26 textos da fala em pt e en` | pass |
| C32 | `walk - no Windows com o reconhecedor MS-1041, "Falar" num deck com 先生 revisado, falar せんせい e ver a % verde, co` | pass (Walked) |
| C31 | `walk - no emulador/aparelho Android e no Windows, "Falar" num deck com 先生 revisado, falar せんせい e ver a % verde` | pass (Walked) |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/speaking_page_test.dart: FALA-15 próxima mostra a palavra seguinte
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-01 tela revisa só os cartões do dia
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/speaking_page_test.dart: FALA-16 resultado mostra cada palavra e a média
✅ G:/Claude/Diving Down languages/test/ui/speaking_page_test.dart: FALA-17 resultado sem média quando tudo foi pulado
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-04 tela mostra nada para revisar e o botão
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 revisar tudo abre todos os cartões
✅ G:/Claude/Diving Down languages/test/ui/speaking_page_test.dart: FALA-18 rodada não grava nada
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
::endgroup::

🎉 515 tests passed.
```
