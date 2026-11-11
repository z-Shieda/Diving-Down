# 006-importar-anki proofs

**HEAD**: 115de54
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 42 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ ANKI-01 escolher apkg abre a tela` | pass |
| C2 | `run unit / ✅ ANKI-02 lê collection.anki21b` | pass |
| C3 | `run unit / ✅ ANKI-03 lê collection.anki21` | pass |
| C4 | `run unit / ✅ ANKI-04 lê collection.anki2` | pass |
| C5 | `run unit / ✅ ANKI-05 tela recusa arquivo inválido` | pass |
| C6 | `run unit / ✅ ANKI-06 tela recusa arquivo sem cartões` | pass |
| C7 | `run unit / ✅ ANKI-07 json importa como antes` | pass |
| C8 | `run unit / ✅ MAP-01 tela mostra campos e exemplo` | pass |
| C9 | `run unit / ✅ MAP-02 tela sugere os campos` | pass |
| C10 | `run unit / ✅ MAP-03 confirmar usa os campos escolhidos` | pass |
| C11 | `run unit / ✅ MAP-04 nenhum importa sem leitura` | pass |
| C12 | `run unit / ✅ MAP-05 tela exige Frente e Verso` | pass |
| C13 | `run unit / ✅ MAP-06 tela exige idioma` | pass |
| C14 | `run unit / ✅ MAP-07 cancelar não altera dados` | pass |
| C15 | `run unit / ✅ CONT-01 HTML vira texto` | pass |
| C16 | `run unit / ✅ CONT-02 entidades viram caracteres` | pass |
| C17 | `run unit / ✅ CONT-03 remove som e imagem` | pass |
| C18 | `run unit / ✅ CONT-04 preserva Unicode` | pass |
| C19 | `run unit / ✅ CONT-05 ignora nota vazia` | pass |
| C20 | `run unit / ✅ CONT-06 ignora cloze` | pass |
| C21 | `run unit / ✅ CONT-07 um cartão por nota` | pass |
| C22 | `run unit / ✅ SUB-01 um deck por subdeck` | pass |
| C23 | `run unit / ✅ SUB-02 nome com caminho completo` | pass |
| C24 | `run unit / ✅ SUB-03 deck vazio não é criado` | pass |
| C25 | `run unit / ✅ SUB-04 nome repetido vira cópia` | pass |
| C26 | `run unit / ✅ SUB-05 mantém a ordem das notas` | pass |
| C27 | `run unit / ✅ HIS-01 converte respostas e data` | pass |
| C28 | `run unit / ✅ HIS-02 deck filtrado vira treino` | pass |
| C29 | `run unit / ✅ HIS-03 ignora resposta 0` | pass |
| C30 | `run unit / ✅ HIS-04 revisões do primeiro cartão` | pass |
| C31 | `run unit / ✅ HIS-05 agenda sai das revisões importadas` | pass |
| C32 | `run unit / ✅ HIS-06 sem revisão é novo` | pass |
| C33 | `run unit / ✅ IMP-01 erro desfaz a importação` | pass |
| C34 | `run unit / ✅ IMP-02 mostra progresso e bloqueia` | pass |
| C35 | `run unit / ✅ IMP-03 tela mostra resultado` | pass |
| C36 | `walk - em modo avião no emulador Android, importar All Decks.apkg e ver "Importados: 101 cartões em 3 decks. I` | pass (Walked) |
| C37 | `run unit / ✅ SUB-06 cartão em deck filtrado entra no deck de origem` | pass |
| C38 | `run unit / ✅ IMP-03 resultado usa singular para um cartão e um deck` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: MAP-05 tela exige Frente e Verso
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: MAP-06 tela exige idioma
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: MAP-07 cancelar não altera dados
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: ANKI-06 campos escolhidos vazios recusam na tela
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: MAP-01 tela cabe em 360 px no tema escuro
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-02 mostra progresso e bloqueia
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-02 erro inesperado na leitura libera Importar
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-01 tela mostra erro de gravação e libera confirmar
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-03 tela mostra resultado
✅ G:/Claude/Diving Down languages/test/ui/anki_import_test.dart: IMP-03 resultado aparece em inglês
::endgroup::

🎉 199 tests passed.
```
