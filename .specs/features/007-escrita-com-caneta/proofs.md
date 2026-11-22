# 007-escrita-com-caneta proofs

**HEAD**: 9ea4650
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 81 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ REC-01 aba Escrever abre com quadro vazio` | pass |
| C2 | `run unit / ✅ REC-02 fim do traço mostra 5 candidatos em ordem` | pass |
| C3 | `run unit / ✅ REC-04 desfazer traço recalcula candidatos` | pass |
| C4 | `run unit / ✅ REC-05 desfazer último traço e limpar esvaziam o quadro` | pass |
| C5 | `run unit / ✅ REC-06 offline só devolve caracteres do conjunto` | pass |
| C6 | `run unit / ✅ REC-07 modelo limpo em 1º para 99% do conjunto` | pass |
| C7 | `run unit / ✅ REC-08 modelo com tremor entre os 5 para 95% do conjunto` | pass |
| C8 | `run unit / ✅ REC-09 candidato tocado vai para o fim da frase` | pass |
| C9 | `run unit / ✅ REC-10 online pede candidatos ao Google em japonês` | pass |
| C10 | `run unit / ✅ REC-11 online aceita palavra inteira` | pass |
| C11 | `run unit / ✅ REC-12 erro ou 3 s sem resposta usa o offline com aviso` | pass |
| C12 | `run unit / ✅ REC-13 candidatos só com kanji e kana` | pass |
| C13 | `run unit / ✅ REC-14 resposta antiga é ignorada` | pass |
| C14 | `run unit / ✅ REC-15 candidato de vários kanji abre o primeiro` | pass |
| C15 | `run unit / ✅ INFO-01 tradução mostra leituras romaji e significado` | pass |
| C16 | `run unit / ✅ INFO-02 okurigana entre parênteses` | pass |
| C17 | `run unit / ✅ INFO-03 sem português mostra o inglês` | pass |
| C18 | `run unit / ✅ INFO-04 kana mostra kana e romaji` | pass |
| C19 | `run unit / ✅ INFO-05 ouvir fala a primeira leitura` | pass |
| C20 | `run unit / ✅ INFO-06 todo kanji tem significado em português ou inglês` | pass |
| C21 | `run unit / ✅ INFO-07 kanji fora do conjunto avisa sem dados` | pass |
| C22 | `run unit / ✅ HIDE-01 esconder cobre três blocos` | pass |
| C23 | `run unit / ✅ HIDE-02 tocar bloco revela só ele` | pass |
| C24 | `run unit / ✅ HIDE-03 outro caractere volta coberto` | pass |
| C25 | `run unit / ✅ HIDE-04 esconder é lembrado` | pass |
| C26 | `run unit / ✅ HIDE-05 esconder cobre o palavra por palavra` | pass |
| C27 | `run unit / ✅ HIDE-06 desligar mostra tudo` | pass |
| C28 | `run unit / ✅ HIST-01 candidato grava ou soma kanji no histórico` | pass |
| C29 | `run unit / ✅ HIST-02 histórico lista do mais recente` | pass |
| C30 | `run unit / ✅ HIST-03 busca por kanji kana romaji e significado` | pass |
| C31 | `run unit / ✅ HIST-04 kanji do histórico abre a tradução` | pass |
| C32 | `run unit / ✅ HIST-05 histórico vazio avisa` | pass |
| C33 | `run unit / ✅ HIST-06 busca vazia avisa` | pass |
| C34 | `run unit / ✅ HIST-07 histórico persiste no banco` | pass |
| C35 | `run unit / ✅ ORD-01 animação traço a traço numerada` | pass |
| C36 | `run unit / ✅ ORD-02 repetir recomeça a animação` | pass |
| C37 | `run unit / ✅ ORD-03 próximo e anterior com contagem` | pass |
| C38 | `run unit / ✅ ORD-04 praticar mostra o modelo apagado` | pass |
| C39 | `run unit / ✅ ORD-05 traço certo é pintado` | pass |
| C40 | `run unit / ✅ ORD-06 traço fora da ordem avisa o número` | pass |
| C41 | `run unit / ✅ ORD-07 sentido invertido avisa` | pass |
| C42 | `run unit / ✅ ORD-08 traço sem casar pede de novo` | pass |
| C43 | `run unit / ✅ ORD-09 fim da prática mostra Pronto e erros` | pass |
| C44 | `run unit / ✅ ORD-10 todo caractere tem traços` | pass |
| C45 | `run unit / ✅ FRASE-01 linha da frase aparece` | pass |
| C46 | `run unit / ✅ FRASE-02 apagar tira o último caractere` | pass |
| C47 | `run unit / ✅ FRASE-03 palavra por palavra com os quatro campos` | pass |
| C48 | `run unit / ✅ FRASE-04 palavra das lições em português` | pass |
| C49 | `run unit / ✅ FRASE-05 palavra do JMdict marcada inglês` | pass |
| C50 | `run unit / ✅ FRASE-06 formas conjugadas acham o dicionário` | pass |
| C51 | `run unit / ✅ FRASE-07 caractere sem palavra aparece sozinho` | pass |
| C52 | `run unit / ✅ FRASE-08 traduzir mostra a tradução no app` | pass |
| C53 | `run unit / ✅ FRASE-09 traduzir desativado sem frase` | pass |
| C54 | `run unit / ✅ FRASE-10 frase gravada sem duplicar` | pass |
| C55 | `run unit / ✅ FRASE-11 limpar frase esvazia a linha` | pass |
| C56 | `run unit / ✅ FRASE-12 frases da mais recente` | pass |
| C57 | `run unit / ✅ FRASE-13 frase da lista volta para a linha` | pass |
| C58 | `run unit / ✅ FRASE-14 frases vazia avisa` | pass |
| C59 | `run unit / ✅ FRASE-15 palavra por palavra sem rede` | pass |
| C60 | `run unit / ✅ FRASE-16 abrir no Google Tradutor com a frase` | pass |
| C61 | `run unit / ✅ FRASE-17 frase mudada tira a tradução` | pass |
| C62 | `run unit / ✅ DECK-01 cria o deck Kanji escritos` | pass |
| C63 | `run unit / ✅ DECK-02 acrescenta só os que faltam` | pass |
| C64 | `run unit / ✅ DECK-03 cartão no formato do catálogo` | pass |
| C65 | `run unit / ✅ DECK-04 aviso com o número adicionado` | pass |
| C66 | `run unit / ✅ DECK-05 adicionar desativado sem histórico` | pass |
| C67 | `run unit / ✅ NAV-01 aba Escrever depois de Lições` | pass |
| C68 | `run unit / ✅ NAV-02 atalho do Início abre Escrever` | pass |
| C69 | `run unit / ✅ NAV-03 créditos com KanjiVG KANJIDIC2 e JMdict` | pass |
| C70 | `run unit / ✅ NAV-04 textos novos em pt e en` | pass |
| C71 | `run unit / ✅ EDGE-01 desfazer desativado com quadro vazio` | pass |
| C72 | `run unit / ✅ EDGE-02 toque conta como traço` | pass |
| C73 | `run unit / ✅ EDGE-03 traços demais ainda mostram 5` | pass |
| C74 | `run unit / ✅ EDGE-04 tradução falha avisa e mantém a frase` | pass |
| C75 | `run unit / ✅ EDGE-05 histórico grande monta só o visível` | pass |
| C76 | `run unit / ✅ EDGE-06 falha ao abrir o tradutor avisa` | pass |
| C77 | `run unit / ✅ REC-16 Ctrl+Z desfaz o último traço` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/writing_history_page_test.dart: EDGE-05 histórico grande monta só o visível
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-10 frase gravada sem duplicar
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-11 limpar frase esvazia a linha
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-16 abrir no Google Tradutor com a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-03 traços demais ainda mostram 5
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-17 frase mudada tira a tradução
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: HIDE-05 esconder cobre o palavra por palavra
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-04 tradução falha avisa e mantém a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-06 falha ao abrir o tradutor avisa
::endgroup::

🎉 697 tests passed.
```
