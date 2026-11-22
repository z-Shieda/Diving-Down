# 014-pagina-inicial proofs

**HEAD**: 16bf624
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 58 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ LOBBY-01 app abre na aba Início` | pass |
| C2 | `run unit / ✅ LOBBY-02 Android mostra barra inferior com as quatro abas em ordem` | pass |
| C3 | `run unit / ✅ LOBBY-03 tocar na aba mostra a tela e marca a aba` | pass |
| C4 | `run unit / ✅ LOBBY-04 tela aberta por cima esconde a barra` | pass |
| C5 | `run unit / ✅ LOBBY-05 voltar fora do Início leva ao Início` | pass |
| C6 | `run unit / ✅ LOBBY-06 voltar no Início fecha o app` | pass |
| C7 | `run unit / ✅ LOBBY-07 engrenagem abre Configurações` | pass |
| C8 | `run unit / ✅ LOBBY-08 barra do Decks só com Importar e Catálogo` | pass |
| C9 | `run unit / ✅ LOBBY-09 textos do lobby em português e inglês` | pass |
| C10 | `run unit / ✅ LOBBY-10 total de hoje soma os decks` | pass |
| C11 | `run unit / ✅ LOBBY-11 Revisar abre o deck com mais cartões e desempata pelo nome` | pass |
| C12 | `run unit / ✅ LOBBY-12 ao terminar oferece o próximo deck` | pass |
| C13 | `run unit / ✅ LOBBY-13 próximo deck abre a revisão oferecida` | pass |
| C14 | `run unit / ✅ LOBBY-14 sem próximo volta ao lobby sem oferta` | pass |
| C15 | `run unit / ✅ LOBBY-15 total zero mostra Nada para revisar hoje` | pass |
| C16 | `run unit / ✅ LOBBY-16 lobby atualiza ao voltar` | pass |
| C17 | `run unit / ✅ LOBBY-17 Meus decks mostra até cinco na ordem` | pass |
| C18 | `run unit / ✅ LOBBY-18 tocar no deck abre o deck` | pass |
| C19 | `run unit / ✅ LOBBY-19 Ver todos abre a aba Decks` | pass |
| C20 | `run unit / ✅ LOBBY-20 lobby mostra as quatro atividades` | pass |
| C21 | `run unit / ✅ LOBBY-21 atalhos de Lições e Kana trocam de aba` | pass |
| C22 | `run unit / ✅ LOBBY-22 Quiz de kana abre a escolha de linhas` | pass |
| C23 | `run unit / ✅ LOBBY-23 um deck japonês abre a rodada direto` | pass |
| C24 | `run unit / ✅ LOBBY-24 vários decks japoneses pedem a escolha` | pass |
| C25 | `run unit / ✅ LOBBY-25 sem deck japonês avisa e não abre a rodada` | pass |
| C26 | `run unit / ✅ LOBBY-26 sem decks mostra boas-vindas com três botões` | pass |
| C27 | `run unit / ✅ LOBBY-27 Conteúdo pronto abre o Catálogo` | pass |
| C28 | `run unit / ✅ LOBBY-28 Importar do Anki abre a escolha do arquivo` | pass |
| C29 | `run unit / ✅ LOBBY-29 Criar deck abre o formulário` | pass |
| C30 | `run unit / ✅ LOBBY-30 sem decks mantém atividades e kanji do dia` | pass |
| C31 | `run unit / ✅ LOBBY-31 entrar na lição grava a última aberta` | pass |
| C32 | `run unit / ✅ LOBBY-32 Continuar mostra a lição não concluída` | pass |
| C33 | `run unit / ✅ LOBBY-33 Continuar abre a lição` | pass |
| C34 | `run unit / ✅ LOBBY-34 Continuar some com lição concluída ou ausente` | pass |
| C35 | `run unit / ✅ LOBBY-35 última lição fora da exportação` | pass |
| C36 | `run unit / ✅ LOBBY-36 cartão do kanji do dia mostra os campos do catálogo` | pass |
| C37 | `run unit / ✅ LOBBY-37 kanji do dia fica igual no dia e muda no seguinte` | pass |
| C38 | `run unit / ✅ LOBBY-38 kanji do dia depende só da data` | pass |
| C39 | `run unit / ✅ LOBBY-39 ouvir fala o exemplo do kanji` | pass |
| C40 | `run unit / ✅ LOBBY-40 carregando mostra indicador` | pass |
| C41 | `run unit / ✅ LOBBY-41 até cinco decks sem Ver todos` | pass |
| C42 | `run unit / ✅ LOBBY-42 sem voz japonesa mostra o aviso` | pass |
| C43 | `run unit / ✅ LOBBY-43 Windows mostra barra lateral com engrenagem no pé` | pass |
| C44 | `browser captures/lobby-celular-claro.running.png` | pass |
| C45 | `browser captures/lobby-celular-escuro.running.png` | pass |
| C46 | `browser captures/lobby-desktop-claro.running.png` | pass |
| C47 | `browser captures/lobby-desktop-escuro.running.png` | pass |
| C48 | `run unit / ✅ LOBBY-48 linha de decks abaixo do total` | pass |
| C49 | `run unit / ✅ LOBBY-49 barra de progresso do dia` | pass |
| C50 | `run unit / ✅ LOBBY-50 deck sem cartões mostra em dia` | pass |
| C51 | `run unit / ✅ LOBBY-51 Windows mostra a data por extenso` | pass |
| C52 | `run unit / ✅ LOBBY-52 cartão do kanji do dia com rótulos e romaji` | pass |
| C53 | `run unit / ✅ LOBBY-53 tocar no kanji do dia abre a ficha` | pass |
| C54 | `run unit / ✅ LOBBY-54 Windows mostra Ver todos com poucos decks` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-09 traduzir desativado sem frase
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-10 frase gravada sem duplicar
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-03 traços demais ainda mostram 5
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-11 limpar frase esvazia a linha
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-16 abrir no Google Tradutor com a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-17 frase mudada tira a tradução
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: HIDE-05 esconder cobre o palavra por palavra
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-04 tradução falha avisa e mantém a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-06 falha ao abrir o tradutor avisa
::endgroup::

🎉 696 tests passed.
```
