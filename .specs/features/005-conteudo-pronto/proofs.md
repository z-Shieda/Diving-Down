# 005-conteudo-pronto proofs

**HEAD**: aa5023a
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 29 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ CAT-01 catálogo mostra os três decks com cartões e descrição` | pass |
| C2 | `run unit / ✅ CAT-02 adicionar cria o deck com os cartões em ordem e avisa` | pass |
| C3 | `run unit / ✅ CAT-03 item adicionado mostra Já adicionado sem botão` | pass |
| C4 | `run unit / ✅ CAT-04 apagar o deck volta Adicionar` | pass |
| C5 | `run unit / ✅ CAT-05 renomear o deck mantém Já adicionado` | pass |
| C6 | `run unit / ✅ CAT-06 nome repetido vira cópia` | pass |
| C7 | `run unit / ✅ CAT-07 falha no meio não cria deck nem cartão` | pass |
| C8 | `run unit / ✅ CAT-08 deck do catálogo em japonês com 20 novos` | pass |
| C9 | `walk - em modo avião no emulador Android, abrir "Conteúdo pronto", adicionar "Hiragana" e ver o deck com 104 c` | pass (Walked) |
| C10 | `run unit / ✅ KANA-01 Hiragana tem os 104 kana do quadro` | pass |
| C11 | `run unit / ✅ KANA-02 Katakana tem os 104 equivalentes` | pass |
| C12 | `run unit / ✅ KANA-03 verso do kana é o romaji de digitação` | pass |
| C13 | `run unit / ✅ KANA-04 kana chegam na ordem do quadro` | pass |
| C14 | `run unit / ✅ KANA-05 revisão de kana sem linha de leitura` | pass |
| C15 | `run unit / ✅ KANJI-01 Kanji básicos tem os 100 mais frequentes em ordem` | pass |
| C16 | `run unit / ✅ KANJI-02 frente do kanji é só o kanji` | pass |
| C17 | `run unit / ✅ KANJI-03 verso do kanji tem significado, leituras e exemplo` | pass |
| C18 | `run unit / ✅ KANJI-04 todo kanji tem significado e leitura` | pass |
| C19 | `run unit / ✅ PACK2-01 tela mostra as lições 31 a 60 depois da 30 e antes das importadas` | pass |
| C20 | `run unit / ✅ PACK2-02 pacote 2 tem 30 lições de 10 palavras completas` | pass |
| C21 | `run unit / ✅ PACK2-03 pacote 2 não repete palavra do pacote 1` | pass |
| C22 | `run unit / ✅ PACK2-04 pacote 2 segue a frequência` | pass |
| C23 | `run unit / ✅ PACK2-05 lições concluídas de 1 a 30 continuam concluídas` | pass |
| C24 | `run unit / ✅ CRED-01 créditos listam KANJIDIC, JMdict e Tatoeba` | pass |
| C25 | `run unit / ✅ CRED-02 textos do catálogo em português e inglês` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-02 escolher Claro muda na hora
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-04 cada toque grava a resposta
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: ANS-05 placar conta as quatro respostas
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-03 escolher Escuro muda na hora
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-01 tela revisa só os cartões do dia
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-04 tela mostra nada para revisar e o botão
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 revisar tudo abre todos os cartões
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-05 treino livre tem todos os cartões em ordem aleatória
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: DAY-06 resposta no treino grava a marca
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
::endgroup::

🎉 339 tests passed.
```
