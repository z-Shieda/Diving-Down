# 003-licoes-guiadas verification

**Verdict**: FAIL
**Proofs**: `proofs.md` at 7713aed (HEAD 4358349 só muda `.specs/`)
**Verifier**: independent sub-agent (author != verifier)

Resultado: 34 holds, 3 não. As regras de domínio (exercício com semente e ordem exata, conclusão, importação, prompts, pacote real) têm testes que falham se a regra mudar. O FAIL vem de três pontos: o romaji de ん antes de な行 não é o que se digita (C13), o aviso "Prompt copiado" só aparece no teste e não no aparelho (C29), e o exercício esconde a leitura sem deixar tocar para ver (C11). Uma quarta finding pede decisão da usuária: o botão "Continuar" no exercício não está na spec (C17, C18).

Exemplos próprios rodados no HEAD (teste descartável, apagado): exercício com 2, 4 e 11 palavras em 30 sementes (opções = min(n, 4), sem repetir, com a certa) - ok; `Romaji.fromKana` de こんにちは, どんな, あんない = "konnichiha", "donna", "annai" - falha (F1); lição com 5 palavras e só 2 traduções distintas dá 2 opções (lacuna da spec, sem finding: o pacote não tem tradução repetida); cartão 水 sem leitura já no deck "Lições de japonês" + lição com 水/みず cria um segundo cartão (interpretação de SRS-14, sem finding).

## Checks

| Check | Test | Holds |
| --- | --- | --- |
| C1 | `test/ui/lessons_page_test.dart` `LES-01 tela lista as lições em ordem` | yes - ordem pela posição na tela e "2/3/1 palavras" por lição |
| C2 | `test/ui/lessons_page_test.dart` `LES-02 tela mostra importadas no fim` | yes - duas importadas, ordem exata depois das 3 do pacote |
| C3 | `test/ui/lessons_page_test.dart` `LES-03 tela marca lição concluída` | yes - pacote e importada marcadas, as outras sem marca |
| C4 | walk (tasks.md `**Walked:**`) | yes - modo avião conferido (`airplane_mode_on` = 1, ping sem rede), 30 lições e lição 1 abertas |
| C5 | `test/ui/lesson_page_test.dart` `WORD-01 tela mostra a palavra completa` | yes - os 6 textos e só a palavra 1 |
| C6 | `test/ui/lesson_page_test.dart` `WORD-02 palavra sem kanji não repete o kana` | yes - `findsOneWidget` em ありがとう |
| C7 | `test/ui/lesson_page_test.dart` `WORD-03 próxima mostra a palavra seguinte` | yes |
| C8 | `test/ui/exercise_page_test.dart` `WORD-04 última palavra abre a tela do exercício` | yes |
| C9 | `test/ui/lesson_page_test.dart` `READ-01 esconder romaji na lição` | yes - a revisão é provada por `READ-01 esconder romaji na revisão` (não citado) |
| C10 | `test/ui/lesson_page_test.dart` `READ-02 esconder kana na lição` | yes - revisão em `READ-02 esconder kana na revisão` |
| C11 | `test/ui/lesson_page_test.dart` `READ-03 tocar revela a leitura` | no - prova lição e (em outro teste) revisão; o exercício esconde a leitura e não tem toque (F3) |
| C12 | `test/ui/reading_settings_test.dart` `READ-04 opções de leitura ficam guardadas` | yes - novo `ReadingSettings` lido das preferências |
| C13 | `test/domain/lessons/romaji_test.dart` `READ-05 romaji no estilo de digitação` | no - fixa "konnichiha", que um teclado japonês converte em こんいちは (F1) |
| C14 | `test/ui/review_romaji_test.dart` `READ-06 revisão mostra romaji da leitura` | yes - mais katakana, letras e leitura mista sem romaji |
| C15 | `test/domain/lessons/exercise_session_test.dart` `EXE-01 exercício pergunta cada palavra uma vez` | yes - ordem exata em duas sementes, 4 opções |
| C16 | `test/domain/lessons/exercise_session_test.dart` `EXE-02 opções erradas vêm da lição` | yes - opções exatas da semente 7 e tradução repetida em 20 sementes |
| C17 | `test/ui/exercise_page_test.dart` `EXE-03 tocar certo avança` | yes - marca certa; avança só depois de "Continuar" (F4) |
| C18 | `test/ui/exercise_page_test.dart` `EXE-04 tocar errado mostra a certa` | yes - marca errada e certa; avança só depois de "Continuar" (F4) |
| C19 | `test/ui/exercise_page_test.dart` `EXE-05 fim mostra placar e conclui` | yes - "Acertos: 4, Erros: 1", `pack:1` gravado, marca na lista |
| C20 | `test/domain/lessons/exercise_session_test.dart` `EXE-06 lição pequena mostra todas as opções` | yes - 3 e 1 palavras |
| C21 | `test/domain/lessons/lesson_completion_service_test.dart` `SRS-11 concluir cria os cartões` | yes - 4 cartões, frente/verso/leitura por palavra |
| C22 | `test/domain/lessons/lesson_completion_service_test.dart` `SRS-12 respostas do exercício viram revisões` | yes - grau e próxima data de cada cartão |
| C23 | `test/domain/lessons/lesson_completion_service_test.dart` `SRS-13 cria o deck de lições` | yes - com outro deck já existente; idioma `ja` |
| C24 | `test/domain/lessons/lesson_completion_service_test.dart` `SRS-14 palavra repetida usa o cartão existente` | yes - mesmo id, duas revisões em ordem |
| C25 | `test/domain/lessons/lesson_completion_service_test.dart` `SRS-15 sair no meio não cria nada` | yes - a saída pela tela está em `SRS-15 tela: ...` |
| C26 | `test/ui/generate_lesson_test.dart` `GEN-01 tela oferece as três opções` | yes |
| C27 | `test/ui/generate_lesson_test.dart` `GEN-02 copia o prompt e abre o Claude` | yes - prompt exato de cada opção e o link |
| C28 | `test/domain/lessons/lesson_prompts_test.dart` `GEN-03 prompts têm regras e formato` | yes - o bloco JSON é lido por `LessonFile.parse` |
| C29 | `test/ui/generate_lesson_test.dart` `GEN-04 tela avisa prompt copiado` | no - o abridor falso volta na hora; no aparelho o aviso sai com o app em segundo plano e não é visto (walk) (F2) |
| C30 | `test/ui/generate_lesson_test.dart` `GEN-05 tela avisa que o Claude não abriu` | yes - aviso e área de transferência |
| C31 | `test/domain/lessons/lesson_prompts_test.dart` `GEN-06 prompt de progresso prioriza erros` | yes |
| C32 | `test/ui/lesson_import_test.dart` `LFILE-01 tela importa lição` | yes - lição no fim, nenhum deck criado |
| C33 | `test/ui/lesson_import_test.dart` `LFILE-02 tela recusa lição inválida` | yes - dois motivos, nenhuma linha gravada |
| C34 | `test/ui/lesson_import_test.dart` `LFILE-03 tela diz a palavra inválida` | yes - "palavra 2" com a 1 e a 3 válidas |
| C35 | `test/domain/lessons/lesson_import_service_test.dart` `LFILE-04 título repetido vira cópia` | yes - "(cópia)", "(cópia 2)" e título do pacote |
| C36 | `test/ui/lesson_import_test.dart` `LFILE-05 decks importam como antes` | yes - `.json` de deck, não-JSON e `.apkg` |
| C37 | `test/ui/lesson_import_test.dart` `CRED-01 tela de créditos mostra as fontes` | yes - nome, licença e site lidos do asset real |
| C38 | `test/ui/lessons_page_test.dart` `LES-05 botão não cobre a última lição` | yes - julgado pelo autor da correção, não pelo Verifier (critério novo, do walk): 30 lições, 360x640 com 48 px de barra do sistema, rolada até o fim; falhava antes (552 > 520) |

## Findings

| Finding | Evidence | Fix | Closed |
| --- | --- | --- | --- |
| F1 (READ-05): ん antes de な行 vira "n", e o romaji não é o que se digita: こんにちは = "konnichiha", どんな = "donna", こんな, そんな; no teclado japonês "konnichiha" vira こんいちは e "donna" vira どんあ | `lib/domain/lessons/romaji.dart:33` só usa "n'" antes de vogal ou y; `test/domain/lessons/romaji_test.dart:17` fixa 'konnichiha'; 4 palavras do pacote têm ん+な行 | o teste afirma, para こんにちは e どんな, um romaji que o teclado japonês converte de volta no mesmo kana ("kon'nichiha"/"konnnichiha", "don'na"/"donnna"); ou a usuária aprova "konnichiha" como diferença da spec | d49130a - C13 (`READ-05 romaji no estilo de digitação` afirma kon'nichiha, don'na, kon'na, son'na e sanpo; READ-05 atualizado com a decisão da usuária) |
| F2 (GEN-04): o aviso "Prompt copiado..." é mostrado depois de abrir o Claude, com o app já em segundo plano, e a usuária não o vê | `lib/ui/lessons_page.dart:138-139` (`showSnackBar` depois de `await widget.openUrl`); walk: "O aviso 'Prompt copiado...' (GEN-04) não foi visto"; o teste usa um abridor que volta na hora | o teste prova que o aviso está na tela antes de o Claude abrir (ou ao voltar para o app), por exemplo com um abridor que só termina depois de conferir o aviso | 08a179f - C29 (`GEN-04 tela avisa prompt copiado`: o abridor falso confere que o aviso já está na árvore quando é chamado) |
| F3 (READ-03): no exercício a leitura escondida não aparece ao tocar na palavra | `lib/ui/exercise_page.dart:104-107` esconde kana/romaji pelas opções, sem toque; só `lesson_page.dart:63` e `review_page.dart:134` têm o toque | teste de tela do exercício com "Mostrar kana" desligado: tocar na palavra mostra o kana e o romaji | 877cce6 - C11 (segunda prova `READ-03 exercício: tocar na palavra revela a leitura`, com kana e romaji desligados) |
| F4 (EXE-03, EXE-04): a resposta não passa para a próxima palavra; é preciso tocar em "Continuar", que a spec não tem e que não está aprovado como diferença | `lib/ui/exercise_page.dart:42-60,117-119`; STATE.md registra "Continuar" só como nota de lote; `exercise_page_test.dart:133,154` tocam "Continuar" | a usuária decide: aprovar "Continuar" como diferença da spec, ou o teste prova que, depois de a marca aparecer, a próxima palavra vem sem outro toque | 1140311 - C17, C18 (EXE-03/EXE-04 atualizados: a usuária aprovou "Continuar"; os testes afirmam que a palavra e a marca ficam depois de 5 s e a próxima só vem com o toque) |
| F5 (LES-05, walk): o botão "Gerar lição com Claude" cobre a última lição; user: "Botão cobre a última lição" | `lib/ui/lessons_page.dart` usava `padding: EdgeInsets.only(bottom: 88)`, que tira o padding da barra de navegação do sistema que o botão respeita | critério novo LES-05 (C38) e espaço no fim da lista somado à barra do sistema | 5aab4d7 - C38 (`LES-05 botão não cobre a última lição`) |

**Round 2**: `check_proofs.py` em 5aab4d7 - 43 pass, 0 fail.
