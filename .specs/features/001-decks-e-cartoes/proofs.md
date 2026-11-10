# 001-decks-e-cartoes proofs

**HEAD**: 97e8d6c
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 36 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ DECK-01 deck salvo aparece na lista` | pass |
| C2 | `run unit / ✅ DECK-02 tela mostra "O deck precisa de um nome."` | pass |
| C3 | `run unit / ✅ DECK-03 tela mostra "Escolha o idioma do deck."` | pass |
| C4 | `run unit / ✅ DECK-04 tela mostra "Já existe um deck com esse nome."` | pass |
| C5 | `run unit / ✅ DECK-05 lista vazia mostra aviso e botão` | pass |
| C6 | `run unit / ✅ CARD-01 cartão salvo aparece na lista` | pass |
| C7 | `run unit / ✅ CARD-02 tela mostra "Frente e verso são obrigatórios."` | pass |
| C8 | `run unit / ✅ CARD-03 aceita leitura vazia` | pass |
| C9 | `run unit / ✅ CARD-04 preserva texto Unicode` | pass |
| C10 | `walk - no Windows, com o teclado de escrita à mão do sistema, escrever "あ" no campo Frente e salvar; o cartão ` | pass (Walked) |
| C11 | `run unit / ✅ REV-01 tela mostra "Este deck não tem cartões."` | pass |
| C12 | `run unit / ✅ REV-02 fila tem todos os cartões embaralhados` | pass |
| C13 | `run unit / ✅ REV-03 errei manda o cartão para o fim` | pass |
| C14 | `run unit / ✅ REV-04 acertei tira o cartão da fila` | pass |
| C15 | `run unit / ✅ REV-05 cada toque na tela grava uma revisão` | pass |
| C16 | `run unit / ✅ REV-06 tela termina com "Acertos: 3, Erros: 1"` | pass |
| C17 | `run unit / ✅ REV-07 sair da tela no meio mantém as revisões` | pass |
| C18 | `walk - Android em modo avião e Windows com a rede desligada: criar deck, 3 cartões, revisar, exportar e import` | pass (Walked) |
| C19 | `run unit / ✅ DATA-02 dados continuam após fechar e reabrir` | pass |
| C20 | `run unit / ✅ EXP-01 exporta versão, deck, cartões e revisões` | pass |
| C21 | `run unit / ✅ EXP-02 importar recria o deck exportado` | pass |
| C22 | `run unit / ✅ EXP-03 arquivo inválido não altera dados` | pass |
| C23 | `run unit / ✅ EXP-04 importa com sufixo cópia` | pass |
| C24 | `run unit / ✅ EXP-05 numera cópias repetidas` | pass |
| C25 | `run unit / ✅ UI-01 trocar idioma muda a interface` | pass |
| C26 | `run unit / ✅ UI-02 idioma inicial segue o sistema` | pass |
| C27 | `run unit / ✅ EDIT-01 edição segue regras do cartão` | pass |
| C28 | `run unit / ✅ EDIT-02 apagar pede confirmação` | pass |
| C29 | `run unit / ✅ EDIT-03 apagar cartão remove revisões` | pass |
| C30 | `run unit / ✅ EDIT-04 renomear segue regras do nome` | pass |
| C31 | `run unit / ✅ EDIT-05 apagar deck remove tudo dele` | pass |
| C32 | `run unit / ✅ UI-01 inglês traduz todos os textos` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/settings_page_test.dart: UI-01 escolha de idioma fica guardada ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/settings_page_test.dart: UI-02 primeira abertura em sistema inglês mostra inglês
✅ G:/Claude/Diving Down languages/test/ui/import_export_test.dart: UI-01 motivo de arquivo inválido aparece em inglês
✅ G:/Claude/Diving Down languages/test/ui/decks_page_test.dart: DECK-02 tela mostra "O deck precisa de um nome."
✅ G:/Claude/Diving Down languages/test/ui/cards_page_test.dart: CARD-02 tela mostra "Frente e verso são obrigatórios."
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: REV-05 cada toque na tela grava uma revisão
✅ G:/Claude/Diving Down languages/test/ui/decks_page_test.dart: DECK-03 tela mostra "Escolha o idioma do deck."
✅ G:/Claude/Diving Down languages/test/ui/deck_edit_test.dart: EDIT-05 tela pede confirmação e apaga o deck
✅ G:/Claude/Diving Down languages/test/ui/cards_page_test.dart: EDIT-01 tela recusa edição com verso vazio
✅ G:/Claude/Diving Down languages/test/ui/decks_page_test.dart: DECK-04 tela mostra "Já existe um deck com esse nome."
✅ G:/Claude/Diving Down languages/test/ui/review_page_test.dart: REV-07 sair da tela no meio mantém as revisões
✅ G:/Claude/Diving Down languages/test/ui/cards_page_test.dart: EDIT-02 apagar pede confirmação
::endgroup::

🎉 57 tests passed.
```
