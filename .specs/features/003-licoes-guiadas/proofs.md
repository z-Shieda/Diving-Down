# 003-licoes-guiadas proofs

**HEAD**: 5aab4d7
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 43 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ LES-01 tela lista as lições em ordem` | pass |
| C2 | `run unit / ✅ LES-02 tela mostra importadas no fim` | pass |
| C3 | `run unit / ✅ LES-03 tela marca lição concluída` | pass |
| C4 | `walk - em modo avião no emulador Android, abrir "Lições" e a lição 1` | pass (Walked) |
| C5 | `run unit / ✅ WORD-01 tela mostra a palavra completa` | pass |
| C6 | `run unit / ✅ WORD-02 palavra sem kanji não repete o kana` | pass |
| C7 | `run unit / ✅ WORD-03 próxima mostra a palavra seguinte` | pass |
| C8 | `run unit / ✅ WORD-04 última palavra abre a tela do exercício` | pass |
| C9 | `run unit / ✅ READ-01 esconder romaji na lição` | pass |
| C10 | `run unit / ✅ READ-02 esconder kana na lição` | pass |
| C11 | `run unit / ✅ READ-03 tocar revela a leitura` | pass |
| C11 | `run unit / ✅ READ-03 exercício: tocar na palavra revela a leitura` | pass |
| C12 | `run unit / ✅ READ-04 opções de leitura ficam guardadas` | pass |
| C13 | `run unit / ✅ READ-05 romaji no estilo de digitação` | pass |
| C14 | `run unit / ✅ READ-06 revisão mostra romaji da leitura` | pass |
| C15 | `run unit / ✅ EXE-01 exercício pergunta cada palavra uma vez` | pass |
| C16 | `run unit / ✅ EXE-02 opções erradas vêm da lição` | pass |
| C17 | `run unit / ✅ EXE-03 tocar certo avança` | pass |
| C18 | `run unit / ✅ EXE-04 tocar errado mostra a certa` | pass |
| C19 | `run unit / ✅ EXE-05 fim mostra placar e conclui` | pass |
| C20 | `run unit / ✅ EXE-06 lição pequena mostra todas as opções` | pass |
| C21 | `run unit / ✅ SRS-11 concluir cria os cartões` | pass |
| C22 | `run unit / ✅ SRS-12 respostas do exercício viram revisões` | pass |
| C23 | `run unit / ✅ SRS-13 cria o deck de lições` | pass |
| C24 | `run unit / ✅ SRS-14 palavra repetida usa o cartão existente` | pass |
| C25 | `run unit / ✅ SRS-15 sair no meio não cria nada` | pass |
| C26 | `run unit / ✅ GEN-01 tela oferece as três opções` | pass |
| C27 | `run unit / ✅ GEN-02 copia o prompt e abre o Claude` | pass |
| C28 | `run unit / ✅ GEN-03 prompts têm regras e formato` | pass |
| C29 | `run unit / ✅ GEN-04 tela avisa prompt copiado` | pass |
| C30 | `run unit / ✅ GEN-05 tela avisa que o Claude não abriu` | pass |
| C31 | `run unit / ✅ GEN-06 prompt de progresso prioriza erros` | pass |
| C32 | `run unit / ✅ LFILE-01 tela importa lição` | pass |
| C33 | `run unit / ✅ LFILE-02 tela recusa lição inválida` | pass |
| C34 | `run unit / ✅ LFILE-03 tela diz a palavra inválida` | pass |
| C35 | `run unit / ✅ LFILE-04 título repetido vira cópia` | pass |
| C36 | `run unit / ✅ LFILE-05 decks importam como antes` | pass |
| C37 | `run unit / ✅ CRED-01 tela de créditos mostra as fontes` | pass |
| C38 | `run unit / ✅ LES-05 botão não cobre a última lição` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-01 tela revisa só os cartões do dia
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-02 erro inesperado na leitura libera Importar
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-04 tela mostra nada para revisar e o botão
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-01 tela mostra erro de gravação e libera confirmar
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 revisar tudo abre todos os cartões
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-03 tela mostra resultado
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-03 resultado aparece em inglês
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
::endgroup::

🎉 292 tests passed.
```
