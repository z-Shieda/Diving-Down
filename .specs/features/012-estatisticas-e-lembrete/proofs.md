# 012-estatisticas-e-lembrete proofs

**HEAD**: cb8a181
**Tree**: clean
**Shell**: C:/Program Files/Git\bin\bash.exe
**Result**: 41 pass, 0 fail

| Check | Proof | Result |
| --- | --- | --- |
| C1 | `run unit / ✅ SEQ-01 cada fonte conta o dia uma vez` | pass |
| C2 | `run unit / ✅ SEQ-02 fala grava só o dia` | pass |
| C3 | `run unit / ✅ SEQ-03 ouvir fora da data grava o dia sem revisão` | pass |
| C4 | `run unit / ✅ SEQ-04 sequência atual termina hoje ou ontem` | pass |
| C5 | `run unit / ✅ SEQ-05 recorde é a maior sequência` | pass |
| C6 | `run unit / ✅ SEQ-06 cartão do Início com sequência e recorde` | pass |
| C7 | `run unit / ✅ SEQ-07 aviso de manter só sem estudo hoje` | pass |
| C8 | `run unit / ✅ SEQ-08 volta ao Início atualiza a sequência` | pass |
| C9 | `run unit / ✅ SEQ-09 toque no cartão abre as estatísticas` | pass |
| C10 | `run unit / ✅ SEQ-10 plural de dias em pt e en` | pass |
| C11 | `run unit / ✅ STAT-01 seletor começa em Todos os decks` | pass |
| C12 | `run unit / ✅ STAT-02 deck escolhido filtra os números` | pass |
| C13 | `run unit / ✅ STAT-03 sequência da tela igual à do Início` | pass |
| C14 | `run unit / ✅ STAT-04 30 barras proporcionais às respostas` | pass |
| C15 | `run unit / ✅ STAT-05 total e acerto dos 30 dias` | pass |
| C16 | `run unit / ✅ STAT-06 toque na barra mostra o dia` | pass |
| C17 | `run unit / ✅ STAT-07 novos aprendendo e maduros com corte em 21` | pass |
| C18 | `run unit / ✅ STAT-08 estados por deck em Todos os decks` | pass |
| C19 | `run unit / ✅ STAT-09 previsão de 7 dias com atrasados em hoje` | pass |
| C20 | `run unit / ✅ STAT-10 treino não muda intervalo nem data` | pass |
| C21 | `run unit / ✅ STAT-11 serviço calcula sem tela` | pass |
| C22 | `run unit / ✅ STAT-12 sem estudo mostra zeros e travessão` | pass |
| C23 | `run unit / ✅ STAT-13 deck vazio com zeros` | pass |
| C24 | `run unit / ✅ STAT-14 dia vazio sem porcentagem` | pass |
| C25 | `run unit / ✅ STAT-15 deck apagado volta para Todos os decks` | pass |
| C26 | `run unit / ✅ LEMB-01 Android mostra lembrete desligado às 20:00` | pass |
| C27 | `run unit / ✅ LEMB-02 Windows sem lembrete` | pass |
| C28 | `run unit / ✅ LEMB-03 ligar pede permissão e agenda` | pass |
| C29 | `run unit / ✅ LEMB-04 permissão negada desliga e avisa` | pass |
| C30 | `run unit / ✅ LEMB-05 novo horário reagenda` | pass |
| C31 | `run unit / ✅ LEMB-06 desligar cancela os avisos` | pass |
| C32 | `walk - emulador Android, lembrete ligado para 2 minutos à frente, sem estudar no dia: a notificação aparece co` | pass (Walked) |
| C33 | `run unit / ✅ LEMB-08 estudado hoje começa amanhã` | pass |
| C34 | `run unit / ✅ LEMB-09 toque na notificação volta ao Início` | pass |
| C35 | `walk - emulador Android, lembrete ligado, reiniciar o emulador sem abrir o app: a notificação aparece no horár` | pass (Walked) |
| C36 | `run unit / ✅ LEMB-11 configuração do lembrete persiste` | pass |
| C37 | `run unit / ✅ LEMB-08 estudo fora do Início reagenda o lembrete` | pass |
| Build | `dart run build_runner build --delete-conflicting-outputs` | pass |
| Build | `flutter analyze` | pass |
| Build | `flutter build windows --debug` | pass |
| Build | `flutter build apk --debug` | pass |

## Output

`Run unit` - exit 0

```
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-01 desfazer desativado com quadro vazio
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-10 frase gravada sem duplicar
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-04 tema fica guardado ao reabrir
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-11 limpar frase esvazia a linha
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 aviso de rodapé usa fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-16 abrir no Google Tradutor com a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_page_test.dart: EDGE-03 traços demais ainda mostram 5
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: FRASE-17 frase mudada tira a tradução
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: HIDE-05 esconder cobre o palavra por palavra
✅ G:/Claude/Diving Down languages/test/ui/theme_test.dart: THEME-05 telas usam fundo escuro
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-04 tradução falha avisa e mantém a frase
✅ G:/Claude/Diving Down languages/test/ui/writing_sentence_test.dart: EDGE-06 falha ao abrir o tradutor avisa
::endgroup::

🎉 818 tests passed.
```
