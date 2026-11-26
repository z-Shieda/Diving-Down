# 007-escrita-com-caneta Specification

**Approved**: 2026-11-22 - user: "Ok aprovado"

**Revised**: 2026-11-22 - no Design: histórico sem exportação própria, vai com a sincronização (004), user: "Já planejamos isso, seria alguma integração com o Google Drive/One Drive. Um arquvio sincronizado que salva o progresso"; conjunto offline limitado aos kanji que o KanjiVG tem (2.910 de 2.999); sem pressão da caneta, user: "Não precisa se preocupar com pressao da caneta, funcionando ta bom."

**Revised**: 2026-11-22 - no Execute (lote 1): sem tradução do app para os kanji sem português no KANJIDIC2; eles mostram o significado em inglês, sem a marca "tradução do app", user: "Vamo fazer o seguinte, tira essa parte da tradução offline, ela é a que ta mais pesando não é?"
**Revised**: 2026-11-22 - no Execute (lote 3): kanji fora do conjunto do app fica sem a ordem dos traços (os dados de traços só cobrem o conjunto), user: "Aceitar assim (Recomendado)"
**Revised**: 2026-11-22 - depois da Release v0.17.0: Ctrl+Z desfaz o último traço (REC-16), user: "habilite o atalho control Z na hora de desenhar, pra que se o traço tiver zoado a gente consegue consertar de forma rapida, sem largar o teclado ou mouse."

## Problem Statement

A usuária lê um livro em japonês e encontra kanji que não sabe ler. Hoje o app não tem como descobrir um kanji a partir do desenho: ela quer escrever o kanji na mesa digitalizadora (Windows) ou com o dedo (Android, AD-006), ver como se lê e o que significa, esconder essas respostas para treinar a memória, guardar um histórico de tudo o que já escreveu, montar a frase do livro para ter contexto e aprender a ordem certa dos traços.

## Goals

- [ ] A usuária escreve um kanji ou uma palavra e a encontra entre os 5 candidatos: com internet pelo reconhecimento do Google; sem internet, um kanji do Jōyō ou de nomes pelo reconhecedor offline.
- [ ] Todo kanji escolhido fica no histórico, com contagem e data, e pode virar deck de revisão.
- [ ] A frase do livro, montada a partir da escrita, sai traduzida dentro do app (Google Tradutor, online) e palavra por palavra (offline).
- [ ] Todo kanji reconhecido mostra a ordem dos traços animada e um modo de praticar por cima.

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Kanji fora do Jōyō e do jinmeiyō (~10.000 raros) | User: "Jōyō + nomes, ~3.000 (Recomendado)" |
| Reconhecimento pelo Windows Ink ou Google ML Kit | Online usa o Google (AD-013); offline, o reconhecedor próprio. User: "Google online + reserva offline (Recomendado)" |
| Tradução de frase offline | Não há modelo offline pequeno para os dois sistemas; user: "Montar frase + tradutor online (Recomendado)" |
| Traduzir para português as ~20 mil palavras do JMdict | User: "PT do app + inglês no resto (Recomendado)" |
| Pressão da caneta engrossando a linha | User: "Não precisa se preocupar com pressao da caneta, funcionando ta bom." |
| Vários caracteres de uma vez no reconhecedor offline | Offline é um caractere por vez; online já reconhece a palavra inteira. User: "Sim, palavra inteira online (Recomendado)" |
| Pontuação, números e letras latinas no quadro | O pedido é kanji; a frase só precisa de kanji e kana para traduzir |
| Fotografar a página do livro (OCR) | Não pedido |
| Editar e anotar PDF | Pedido futuro já anotado no STATE |
| Mudar a revisão (002) ou o formato dos cartões | O deck do histórico usa o que já existe |
| Levar o histórico e as frases para outro aparelho | Vai com a sincronização (004). User: "Já planejamos isso, seria alguma integração com o Google Drive/One Drive. Um arquvio sincronizado que salva o progresso" |
| 89 kanji de nomes sem traços no KanjiVG (formas antigas e variantes) | Sem ordem dos traços não cumprem ORD-10; online ainda podem aparecer como kanji fora do app (INFO-07) |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Motor de reconhecimento | Com internet, o reconhecimento de escrita do Google (o do teclado Google, sem chave); sem internet ou se ele falhar, código próprio em Dart comparando os traços com o KanjiVG; igual no Windows e no Android (AD-013) | Primeiro user: "Próprio, offline (Recomendado)"; depois user: "Sobre o escrever e reconhecer, priorize o uso da internet pra ter menos possibilidade de erro." e "Google online + reserva offline (Recomendado)" | y |
| Vários caracteres de uma vez | Online, o quadro aceita uma palavra ou trecho inteiro e os candidatos vêm como textos; offline, um caractere por vez | User: "Sim, palavra inteira online (Recomendado)" | y |
| Serviços do Google sem contrato | O app avisa no erro e cai na reserva (offline no reconhecimento; abrir o Google Tradutor na tradução); traços e frases vão ao Google sem dado da usuária | Serviços gratuitos sem chave podem mudar sem aviso; explicado à usuária antes da escolha | y |
| Conteúdo da tradução | Leituras on e kun em kana, as mesmas em romaji e o significado em português | User: "Romaji + significado (Recomendado)" | y |
| Candidatos | Os 5 mais parecidos; o tocado abre a tradução e entra no histórico | User: "Vamos seguir o recomendado, mas é o seguinte, como eu estou lendo um livro, gostaria que ele também traduzise a frase inteira" | y |
| Conjunto de kanji | Jōyō (2.136) + jinmeiyō (863) do KANJIDIC2 que o KanjiVG tem (2.910), mais hiragana e katakana (176) | User: "Jōyō + nomes, ~3.000 (Recomendado)"; a frase precisa de kana; contagem do KanjiVG r20260714 em 2026-11-22 | y |
| Frase inteira | Caracteres escolhidos formam a frase; palavra por palavra offline; "Traduzir frase" mostra a tradução ja→pt do Google dentro do app, com "Abrir no Google Tradutor" de reserva | User: "Montar frase + tradutor online (Recomendado)"; depois perguntou "da pra ser DENTRO do app ou ele vai me redirecionar pro outro app ?" e escolheu "Dentro do app (Recomendado)" | y |
| Esconder traduções | Botão liga/desliga lembrado pelo app; escondido, cada parte vira um bloco coberto revelado ao tocar | User: "Botão esconder + tocar p/ ver (Recomendado)" | y |
| Histórico | Cada kanji uma vez, com contagem e última data, busca, e botão para virar deck | User: "Lista + virar deck (Recomendado)" | y |
| Ordem dos traços | Animação numerada (repetir, passo a passo) e praticar por cima com aviso de ordem e direção | User: "Animação + praticar por cima (Recomendado)" | y |
| Kanji sem português na fonte (~1.050) | O app mostra o significado em inglês do KANJIDIC2, sem tradução feita pelo app | Antes o agente traduziria, marcado "tradução do app"; depois user: "Vamo fazer o seguinte, tira essa parte da tradução offline, ela é a que ta mais pesando não é?" | y |
| Lugar no app | Aba "Escrever" na barra lateral (Windows) e inferior (Android), histórico dentro dela, atalho nas atividades do Início | User: "Aba nova 'Escrever' (Recomendado)" | y |
| Frases guardadas | Ao traduzir ou limpar, a frase vai para a lista "Frases" do histórico, com a data | User: "Guardar no histórico (Recomendado)" | y |
| Palavra por palavra | Palavra das lições do app (600, em português) aparece em português; as outras com o significado do JMdict marcado "(inglês)" | User: "PT do app + inglês no resto (Recomendado)" | y |
| Quando reconhece | Os candidatos se atualizam ao fim de cada traço, sem botão "Reconhecer"; online, só o pedido mais recente vale | Cada traço a mais melhora o palpite e a usuária vê na hora | n |
| Candidatos online | Só textos feitos de kanji e kana (símbolos como "/" e "ー" sozinho saem), os 5 primeiros na ordem do Google | O quadro é para kanji e kana | n |
| Espera do online | 3 segundos; sem resposta, usa o offline | Não deixar o quadro parado | n |
| Candidato com vários kanji | Cada kanji dele entra no histórico (+1); a tradução abre a do primeiro kanji, com os outros tocáveis | O histórico é por kanji | n |
| Kanji fora do conjunto vindo do online | Entra na frase e no histórico; a tradução mostra "Sem leitura e significado no app para este kanji." com a ordem dos traços se o KanjiVG tiver | Kanji raro do livro também é registrado | n |
| Controles do quadro | "Desfazer traço" (tira o último) e "Limpar" (tira todos) | O mínimo para corrigir um erro de traço | n |
| Grossura do traço | Fixa para caneta, dedo e mouse; pressão fora | User: "Não precisa se preocupar com pressao da caneta, funcionando ta bom." | y |
| Leituras kun com okurigana | Okurigana entre parênteses: `ひと.つ` vira "ひと(つ)" e "hito(tsu)"; o hífen de prefixo/sufixo fica | Mostra o que é do kanji e o que é terminação | n |
| Quais leituras | Todas as on e kun do KANJIDIC2, sem as leituras de nome (nanori) | Nanori são muitas e raras em texto corrido | n |
| Romaji | O conversor que o app já usa (003), com o apóstrofo da 003 | Mesmo romaji no app inteiro | n |
| Candidato de kana | Entra na frase e mostra kana e romaji; não entra no histórico de kanji | O histórico é de kanji | n |
| Contagem do histórico | +1 a cada vez que a usuária toca o kanji nos candidatos | "quantas vezes escreveu" | n |
| Frase repetida | Mesmo texto já na lista: atualiza a data, não duplica | Evita lista cheia de cópias ao traduzir duas vezes | n |
| Separar palavras da frase | Maior palavra do dicionário que casa a partir de cada posição, com formas básicas de verbos e adjetivos (-masu, -te, -ta, -nai, -i/-ku/-katta); caractere sem palavra aparece sozinho | Método simples e previsível, testável | n |
| Dicionário do palavra por palavra | Entradas do JMdict com marcas de frequência (como a 003) mais as palavras das lições | ~20 mil palavras comuns, tamanho razoável no app | n |
| Esconder vale para | Leituras e significados dos kanji e do palavra por palavra | É o mesmo treino de memória | n |
| Deck do histórico | "Adicionar ao deck" cria o deck "Kanji escritos" na primeira vez e depois só acrescenta os que faltam; cartões no formato dos cartões de kanji do catálogo (005) | Reaproveita a revisão que já existe | n |
| Apagar do histórico | Fora desta feature | Não pedido | n |
| Tocar numa frase da lista | Carrega a frase de volta na linha, com palavra por palavra e "Traduzir frase" | Rever o trecho do livro | n |
| Exportação | Sem exportação própria; o histórico e as frases vão com a sincronização (004) | User: "Já planejamos isso, seria alguma integração com o Google Drive/One Drive. Um arquvio sincronizado que salva o progresso" | y |
| Prática por cima: acerto | Traço certo = começa perto do início do traço do modelo, termina perto do fim e segue a forma; certo fica colorido | Critério de ordem e direção que dá para testar | n |
| Créditos | KanjiVG (CC BY-SA 3.0), KANJIDIC2 e JMdict na tela de Créditos | Licenças pedem atribuição | n |
| Textos | Português e inglês (AD-005) | Decisão do projeto | y |

**Open questions:** none - all resolved or logged above.

---

## User Stories

### P1: Escrever e reconhecer ⭐ MVP

**User Story**: Como leitora de um livro em japonês, quero escrever um kanji à mão e ver os mais parecidos, para descobrir qual é sem saber a leitura.

**Why P1**: Sem reconhecimento nada mais da feature funciona.

**Acceptance Criteria**:

1. WHEN a usuária toca na aba "Escrever" THEN o app SHALL mostrar o quadro de escrita vazio, sem candidatos. <!-- REC-01 -->
2. WHEN a usuária termina um traço no quadro THEN o app SHALL desenhar o traço e mostrar os 5 candidatos mais parecidos, do mais parecido para o menos. <!-- REC-02 -->
4. WHEN a usuária toca "Desfazer traço" THEN o app SHALL tirar o último traço e recalcular os candidatos com os que sobraram. <!-- REC-04 -->
5. WHEN a usuária toca "Desfazer traço" no último traço restante, ou "Limpar" THEN o app SHALL deixar o quadro vazio e sem candidatos. <!-- REC-05 -->
6. WHILE sem internet the app SHALL reconhecer pelo reconhecedor offline, só entre os kanji do Jōyō e do jinmeiyō do KANJIDIC2 que o KanjiVG tem e os hiragana e katakana. <!-- REC-06 -->
7. WHEN o reconhecedor recebe os traços do próprio modelo de um caractere do conjunto THEN o app SHALL pôr esse caractere em 1º lugar, para pelo menos 99% dos caracteres. <!-- REC-07 -->
8. WHEN o reconhecedor recebe os traços do modelo de um caractere com tremor e deslocamento (sorteio fixo) THEN o app SHALL pôr esse caractere entre os 5, para pelo menos 95% dos caracteres. <!-- REC-08 -->
9. WHEN a usuária toca um candidato THEN o app SHALL limpar o quadro e acrescentar o texto do candidato ao fim da frase. <!-- REC-09 -->
10. WHILE com internet, WHEN a usuária termina um traço THEN o app SHALL pedir os candidatos ao reconhecimento de escrita do Google, em japonês. <!-- REC-10 -->
11. WHILE com internet the app SHALL aceitar vários caracteres no quadro e mostrar candidatos de vários caracteres (ex.: 勉強). <!-- REC-11 -->
12. IF o Google não responde em 3 segundos ou responde com erro THEN o app SHALL mostrar os candidatos do reconhecedor offline e o aviso "Sem internet: reconhecimento offline." <!-- REC-12 -->
13. The app SHALL mostrar só candidatos feitos de kanji e kana, tirando os símbolos que o Google devolve. <!-- REC-13 -->
14. IF chega a resposta de um traço anterior depois da de um traço mais novo THEN o app SHALL ignorar a resposta anterior. <!-- REC-14 -->
15. WHEN a usuária toca um candidato de vários kanji THEN o app SHALL abrir a tradução do primeiro kanji, com os outros kanji do candidato tocáveis. <!-- REC-15 -->
16. WHEN a usuária aperta Ctrl+Z na tela de escrever THEN o app SHALL tirar o último traço e recalcular os candidatos, como "Desfazer traço". <!-- REC-16 -->

**Independent Test**: Escrever 日 no quadro e ver 日 entre os 5 candidatos; tocá-lo e ver 日 na linha da frase. Com internet, escrever 勉強 de uma vez e ver 勉強 entre os candidatos; sem internet, ver o aviso e os candidatos offline.

---

### P1: Tradução do kanji ⭐ MVP

**User Story**: Como leitora, quero ver como o kanji se lê em japonês e em romaji e o que significa, para entender o trecho do livro.

**Why P1**: É o pedido principal (itens 1 e 2).

**Acceptance Criteria**:

1. WHEN a usuária toca um kanji nos candidatos THEN o app SHALL mostrar o kanji, as leituras on e kun em kana, as mesmas leituras em romaji e o significado em português. <!-- INFO-01 -->
2. WHEN uma leitura kun tem okurigana (`ひと.つ`) THEN o app SHALL mostrá-la como "ひと(つ)" em kana e "hito(tsu)" em romaji. <!-- INFO-02 -->
3. IF o kanji não tem significado em português no KANJIDIC2 THEN o app SHALL mostrar o significado em inglês do KANJIDIC2, sem a marca "tradução do app". <!-- INFO-03 -->
7. IF o kanji não está no conjunto do app THEN o app SHALL mostrar "Sem leitura e significado no app para este kanji.", sem a ordem dos traços. <!-- INFO-07 -->
4. WHEN a usuária toca um kana nos candidatos THEN o app SHALL mostrar o kana e o romaji dele. <!-- INFO-04 -->
5. WHEN a usuária toca o botão de ouvir na tradução THEN o app SHALL falar a primeira leitura com a voz do sistema (009). <!-- INFO-05 -->
6. The app SHALL mostrar o significado em português quando o KANJIDIC2 o tiver e, sem ele, o significado em inglês, para todo kanji do conjunto. <!-- INFO-06 -->

**Independent Test**: Tocar 日 e ver ニチ/ジツ, ひ/か, "nichi, jitsu", "hi, ka" e "dia; sol".

---

### P1: Esconder as traduções ⭐ MVP

**User Story**: Como estudante, quero esconder leituras e significado e revelar um por um, para testar minha memória antes de olhar.

**Why P1**: Pedido explícito (item 2).

**Acceptance Criteria**:

1. WHEN a usuária liga "Esconder traduções" THEN o app SHALL cobrir as leituras em kana, as leituras em romaji e o significado (inglês incluído), cada um num bloco próprio. <!-- HIDE-01 -->
2. WHILE "Esconder traduções" está ligado, WHEN a usuária toca um bloco coberto THEN o app SHALL revelar só aquele bloco. <!-- HIDE-02 -->
3. WHEN a usuária abre a tradução de outro caractere THEN o app SHALL mostrar de novo cobertos todos os blocos, se "Esconder traduções" estiver ligado. <!-- HIDE-03 -->
4. WHEN o app é fechado e aberto de novo THEN o app SHALL manter "Esconder traduções" como estava. <!-- HIDE-04 -->
5. WHILE "Esconder traduções" está ligado the app SHALL cobrir também leituras e significados do palavra por palavra. <!-- HIDE-05 -->
6. WHEN a usuária desliga "Esconder traduções" THEN o app SHALL mostrar todos os blocos descobertos. <!-- HIDE-06 -->

**Independent Test**: Ligar, tocar 日: três blocos cobertos; tocar o do romaji: só ele aparece.

---

### P1: Histórico de kanji ⭐ MVP

**User Story**: Como leitora, quero ver todos os kanji que já escrevi, para rever os do livro.

**Why P1**: Pedido explícito (item 3).

**Acceptance Criteria**:

1. WHEN a usuária toca um candidato THEN o app SHALL gravar cada kanji dele no histórico com contagem 1 e a data e hora, ou somar 1 à contagem e atualizar a data se já estiver lá. <!-- HIST-01 -->
2. WHEN a usuária abre o histórico THEN o app SHALL listar cada kanji uma vez, com significado, contagem e última data, do mais recente para o mais antigo. <!-- HIST-02 -->
3. WHEN a usuária digita na busca do histórico THEN o app SHALL mostrar só os kanji cujo caractere, leitura em kana, leitura em romaji ou significado contém o texto, sem diferença de maiúsculas e acentos. <!-- HIST-03 -->
4. WHEN a usuária toca um kanji do histórico THEN o app SHALL abrir a tradução dele. <!-- HIST-04 -->
5. IF o histórico está vazio THEN o app SHALL mostrar "Nenhum kanji escrito ainda." <!-- HIST-05 -->
6. IF a busca não acha nada THEN o app SHALL mostrar "Nada encontrado." <!-- HIST-06 -->
7. The app SHALL manter o histórico de kanji depois de fechar e abrir. <!-- HIST-07 -->

**Independent Test**: Escolher 日 duas vezes e 月 uma; o histórico mostra 月 (1) e 日 (2), com 月 em cima.

---

### P1: Ordem dos traços ⭐ MVP

**User Story**: Como estudante, quero ver a ordem certa dos traços do kanji que escrevi, para aprender a escrevê-lo direito.

**Why P1**: Pedido explícito (item 4).

**Acceptance Criteria**:

1. WHEN a usuária toca "Ordem dos traços" na tradução THEN o app SHALL animar os traços do caractere um por um, na ordem do KanjiVG, cada um com seu número. <!-- ORD-01 -->
2. WHEN a usuária toca "Repetir" THEN o app SHALL recomeçar a animação do primeiro traço. <!-- ORD-02 -->
3. WHEN a usuária toca "Próximo" ou "Anterior" THEN o app SHALL parar a animação e mostrar os traços até o seguinte ou o anterior, com o total ("3 de 4"). <!-- ORD-03 -->
4. WHEN a usuária toca "Praticar" THEN o app SHALL mostrar o modelo apagado para a usuária escrever por cima. <!-- ORD-04 -->
5. WHILE pratica, WHEN a usuária escreve o próximo traço certo THEN o app SHALL pintar esse traço e esperar o seguinte. <!-- ORD-05 -->
6. WHILE pratica, IF o traço escrito casa com outro traço do modelo THEN o app SHALL apagá-lo e mostrar "Fora da ordem: esse é o traço N." <!-- ORD-06 -->
7. WHILE pratica, IF o traço escrito casa com o próximo traço mas no sentido contrário THEN o app SHALL apagá-lo e mostrar "Sentido invertido." <!-- ORD-07 -->
8. WHILE pratica, IF o traço escrito não casa com nenhum traço do modelo THEN o app SHALL apagá-lo e mostrar "Tente de novo." <!-- ORD-08 -->
9. WHEN a usuária completa o último traço THEN o app SHALL mostrar "Pronto!" com o número de erros e o botão "Praticar de novo". <!-- ORD-09 -->
10. The app SHALL ter ordem dos traços para todo caractere do conjunto. <!-- ORD-10 -->

**Independent Test**: Abrir 十, ver o traço 1 (horizontal) e o 2 (vertical); praticar escrevendo o vertical primeiro e ver "Fora da ordem: esse é o traço 2."

---

### P2: Frase do livro

**User Story**: Como leitora, quero montar a frase do livro com o que escrevo e traduzi-la, para ter o contexto que o kanji sozinho não dá.

**Why P2**: Pedido na discussão; a feature funciona sem ela.

**Acceptance Criteria**:

1. WHILE a frase tem caracteres the app SHALL mostrá-la numa linha acima do quadro. <!-- FRASE-01 -->
2. WHEN a usuária toca "Apagar" na linha da frase THEN o app SHALL tirar o último caractere. <!-- FRASE-02 -->
3. WHEN a frase muda THEN o app SHALL mostrar abaixo dela as palavras separadas, cada uma com escrita, leitura em kana, romaji e significado. <!-- FRASE-03 -->
4. WHEN uma palavra da frase está nas lições do app THEN o app SHALL mostrar o significado em português das lições. <!-- FRASE-04 -->
5. WHEN uma palavra não está nas lições mas está no dicionário THEN o app SHALL mostrar o significado do JMdict com a marca "(inglês)". <!-- FRASE-05 -->
6. WHEN um trecho da frase está conjugado (-masu, -te, -ta, -nai, -i/-ku/-katta) THEN o app SHALL achar a palavra pela forma do dicionário. <!-- FRASE-06 -->
7. IF um caractere não forma palavra do dicionário THEN o app SHALL mostrá-lo sozinho, com leitura e significado do kanji, ou só romaji se for kana. <!-- FRASE-07 -->
8. WHEN a usuária toca "Traduzir frase" THEN o app SHALL mostrar dentro do app, abaixo da frase, a tradução de japonês para português do Google Tradutor. <!-- FRASE-08 -->
16. WHEN a usuária toca "Abrir no Google Tradutor" THEN o app SHALL abrir o Google Tradutor (app ou navegador) com a frase, de japonês para português. <!-- FRASE-16 -->
17. WHEN a frase muda depois de traduzida THEN o app SHALL tirar a tradução mostrada. <!-- FRASE-17 -->
9. IF não há frase THEN o app SHALL deixar "Traduzir frase" desativado. <!-- FRASE-09 -->
10. WHEN a usuária toca "Traduzir frase" ou "Limpar frase" com uma frase na linha THEN o app SHALL gravá-la na lista "Frases" com a data, ou só atualizar a data se o mesmo texto já estiver lá. <!-- FRASE-10 -->
11. WHEN a usuária toca "Limpar frase" THEN o app SHALL esvaziar a linha da frase. <!-- FRASE-11 -->
12. WHEN a usuária abre "Frases" no histórico THEN o app SHALL listar as frases da mais recente para a mais antiga, com a data. <!-- FRASE-12 -->
13. WHEN a usuária toca uma frase da lista THEN o app SHALL carregá-la na linha da frase, com o palavra por palavra. <!-- FRASE-13 -->
14. IF a lista "Frases" está vazia THEN o app SHALL mostrar "Nenhuma frase ainda." <!-- FRASE-14 -->
15. The app SHALL separar as palavras e mostrar os significados sem internet. <!-- FRASE-15 -->

**Independent Test**: Montar 日本語を勉強します, ver 日本語 / を / 勉強 / します (勉強する) com significados, tocar "Traduzir frase" e ver o Google Tradutor abrir.

---

### P2: Histórico vira deck

**User Story**: Como estudante, quero revisar os kanji do livro com a repetição espaçada, para não esquecê-los.

**Why P2**: Parte da escolha do histórico; depende do histórico (P1).

**Acceptance Criteria**:

1. WHEN a usuária toca "Adicionar ao deck" no histórico e o deck "Kanji escritos" não existe THEN o app SHALL criar esse deck com um cartão por kanji do histórico. <!-- DECK-01 -->
2. WHEN a usuária toca "Adicionar ao deck" e o deck "Kanji escritos" existe THEN o app SHALL acrescentar só os kanji que ainda não têm cartão nele. <!-- DECK-02 -->
3. The app SHALL criar os cartões com o kanji na frente e, no verso, o significado e as leituras, no formato dos cartões de kanji do catálogo (005). <!-- DECK-03 -->
4. WHEN termina de adicionar THEN o app SHALL mostrar "N kanji adicionados ao deck Kanji escritos." (N pode ser 0). <!-- DECK-04 -->
5. IF o histórico está vazio THEN o app SHALL deixar "Adicionar ao deck" desativado. <!-- DECK-05 -->

**Independent Test**: Com 日 e 月 no histórico, adicionar: deck com 2 cartões; escrever 火, adicionar de novo: "1 kanji adicionados…" e o deck com 3.

---

### P2: Navegação, dados e créditos

**User Story**: Como usuária, quero achar a escrita fácil e ver de onde vêm os dados.

**Why P2**: Integra a feature ao resto do app.

**Acceptance Criteria**:

1. The app SHALL mostrar a aba "Escrever" na barra lateral (Windows) e na barra inferior (Android), depois de "Lições". <!-- NAV-01 -->
2. WHEN a usuária toca "Escrever" nas atividades do Início THEN o app SHALL abrir a aba "Escrever". <!-- NAV-02 -->
3. The app SHALL mostrar KanjiVG (CC BY-SA 3.0), KANJIDIC2 e JMdict na tela de Créditos. <!-- NAV-03 -->
4. The app SHALL mostrar todos os textos novos em português e em inglês. <!-- NAV-04 -->

**Independent Test**: Tocar "Escrever" nas atividades do Início e cair na aba; ver KanjiVG nos Créditos.

---

## Edge Cases

- IF a usuária toca "Desfazer traço" com o quadro vazio THEN o app SHALL deixar o botão desativado. <!-- EDGE-01 -->
- IF um traço tem um ponto só (toque) THEN o app SHALL contá-lo como traço (pontos de 氵 e ヽ). <!-- EDGE-02 -->
- IF a usuária escreve mais traços que o maior caractere do conjunto THEN o app SHALL continuar mostrando os 5 mais parecidos. <!-- EDGE-03 -->
- IF a tradução falha (sem internet, erro ou 10 segundos sem resposta) THEN o app SHALL mostrar "Não foi possível traduzir agora. Confira a internet." e manter a frase e o botão "Abrir no Google Tradutor". <!-- EDGE-04 -->
- IF o Google Tradutor não pode ser aberto THEN o app SHALL mostrar "Não foi possível abrir o tradutor." e manter a frase. <!-- EDGE-06 -->
- WHEN o histórico tem 3.000 kanji THEN o app SHALL rolar a lista sem carregar tudo de uma vez. <!-- EDGE-05 -->

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| REC-01 | P1: Escrever e reconhecer | Design | Pending |
| REC-02 | P1: Escrever e reconhecer | Design | Pending |
| REC-04 | P1: Escrever e reconhecer | Design | Pending |
| REC-05 | P1: Escrever e reconhecer | Design | Pending |
| REC-06 | P1: Escrever e reconhecer | Design | Pending |
| REC-07 | P1: Escrever e reconhecer | Design | Pending |
| REC-08 | P1: Escrever e reconhecer | Design | Pending |
| REC-09 | P1: Escrever e reconhecer | Design | Pending |
| REC-10 | P1: Escrever e reconhecer | Design | Pending |
| REC-11 | P1: Escrever e reconhecer | Design | Pending |
| REC-12 | P1: Escrever e reconhecer | Design | Pending |
| REC-13 | P1: Escrever e reconhecer | Design | Pending |
| REC-14 | P1: Escrever e reconhecer | Design | Pending |
| REC-15 | P1: Escrever e reconhecer | Design | Pending |
| REC-16 | P1: Escrever e reconhecer | Execute | Done |
| INFO-01 | P1: Tradução do kanji | Design | Pending |
| INFO-02 | P1: Tradução do kanji | Design | Pending |
| INFO-03 | P1: Tradução do kanji | Design | Pending |
| INFO-04 | P1: Tradução do kanji | Design | Pending |
| INFO-05 | P1: Tradução do kanji | Design | Pending |
| INFO-06 | P1: Tradução do kanji | Design | Pending |
| INFO-07 | P1: Tradução do kanji | Design | Pending |
| HIDE-01 | P1: Esconder as traduções | Design | Pending |
| HIDE-02 | P1: Esconder as traduções | Design | Pending |
| HIDE-03 | P1: Esconder as traduções | Design | Pending |
| HIDE-04 | P1: Esconder as traduções | Design | Pending |
| HIDE-05 | P1: Esconder as traduções | Design | Pending |
| HIDE-06 | P1: Esconder as traduções | Design | Pending |
| HIST-01 | P1: Histórico de kanji | Design | Pending |
| HIST-02 | P1: Histórico de kanji | Design | Pending |
| HIST-03 | P1: Histórico de kanji | Design | Pending |
| HIST-04 | P1: Histórico de kanji | Design | Pending |
| HIST-05 | P1: Histórico de kanji | Design | Pending |
| HIST-06 | P1: Histórico de kanji | Design | Pending |
| HIST-07 | P1: Histórico de kanji | Design | Pending |
| ORD-01 | P1: Ordem dos traços | Design | Pending |
| ORD-02 | P1: Ordem dos traços | Design | Pending |
| ORD-03 | P1: Ordem dos traços | Design | Pending |
| ORD-04 | P1: Ordem dos traços | Design | Pending |
| ORD-05 | P1: Ordem dos traços | Design | Pending |
| ORD-06 | P1: Ordem dos traços | Design | Pending |
| ORD-07 | P1: Ordem dos traços | Design | Pending |
| ORD-08 | P1: Ordem dos traços | Design | Pending |
| ORD-09 | P1: Ordem dos traços | Design | Pending |
| ORD-10 | P1: Ordem dos traços | Design | Pending |
| FRASE-01 | P2: Frase do livro | Design | Pending |
| FRASE-02 | P2: Frase do livro | Design | Pending |
| FRASE-03 | P2: Frase do livro | Design | Pending |
| FRASE-04 | P2: Frase do livro | Design | Pending |
| FRASE-05 | P2: Frase do livro | Design | Pending |
| FRASE-06 | P2: Frase do livro | Design | Pending |
| FRASE-07 | P2: Frase do livro | Design | Pending |
| FRASE-08 | P2: Frase do livro | Design | Pending |
| FRASE-09 | P2: Frase do livro | Design | Pending |
| FRASE-10 | P2: Frase do livro | Design | Pending |
| FRASE-11 | P2: Frase do livro | Design | Pending |
| FRASE-12 | P2: Frase do livro | Design | Pending |
| FRASE-13 | P2: Frase do livro | Design | Pending |
| FRASE-14 | P2: Frase do livro | Design | Pending |
| FRASE-15 | P2: Frase do livro | Design | Pending |
| FRASE-16 | P2: Frase do livro | Design | Pending |
| FRASE-17 | P2: Frase do livro | Design | Pending |
| DECK-01 | P2: Histórico vira deck | Design | Pending |
| DECK-02 | P2: Histórico vira deck | Design | Pending |
| DECK-03 | P2: Histórico vira deck | Design | Pending |
| DECK-04 | P2: Histórico vira deck | Design | Pending |
| DECK-05 | P2: Histórico vira deck | Design | Pending |
| NAV-01 | P2: Navegação, dados e créditos | Design | Pending |
| NAV-02 | P2: Navegação, dados e créditos | Design | Pending |
| NAV-03 | P2: Navegação, dados e créditos | Design | Pending |
| NAV-04 | P2: Navegação, dados e créditos | Design | Pending |
| EDGE-01 | Edge Cases | Design | Pending |
| EDGE-02 | Edge Cases | Design | Pending |
| EDGE-03 | Edge Cases | Design | Pending |
| EDGE-04 | Edge Cases | Design | Pending |
| EDGE-05 | Edge Cases | Design | Pending |
| EDGE-06 | Edge Cases | Design | Pending |

**Coverage:** 76 total, 0 mapped to tasks, 76 unmapped (Tasks ainda não feita).

---

## Implicit-requirement sweep

| Dimension | Covered by |
| --------- | ---------- |
| Input validation & bounds | EDGE-01, EDGE-02, EDGE-03, REC-06, FRASE-09, DECK-05 |
| Failure / partial-failure states | REC-12, EDGE-04, EDGE-06; importação tudo ou nada já existente (001) |
| Idempotency / retry / duplicate handling | HIST-01, FRASE-10, DECK-02 |
| Auth boundaries & rate limits | N/A because o app é de uma usuária só, sem conta nem servidor |
| Concurrency / ordering | REC-14 (respostas online fora de ordem); gravações são sequenciais |
| Data lifecycle / expiry | HIST-07; levar a outro aparelho na 004; apagar do histórico fora do escopo |
| Observability | N/A because app pessoal offline, sem telemetria |
| External-dependency failure | REC-12 (reconhecimento do Google), EDGE-04 e EDGE-06 (Google Tradutor); palavra por palavra offline (FRASE-15) |
| State-transition integrity | REC-04, REC-05, HIDE-01 a HIDE-06, ORD-05 a ORD-09 |

---

## Sources

- Pedido da usuária (2026-11-22), em `context.md`.
- Teste dos serviços do Google (2026-11-22): o reconhecimento de escrita (`inputtools.google.com`, `ime=handwriting`) devolveu 一 em 1º para um traço reto; a tradução (`translate.googleapis.com`, `client=gtx`) traduziu 日本語を勉強します como "estudar japonês", passando internamente por ja→en→pt.
- Decisões da discussão, em `context.md`.
- KANJIDIC2 (EDRDG, CC BY-SA 4.0): conjunto Jōyō/jinmeiyō, leituras e significados; 1.939 dos 2.136 Jōyō e 5 dos 863 jinmeiyō com português (contagem de 2026-11-22).
- KanjiVG (Ulrich Apel, CC BY-SA 3.0): traços, ordem e sentido de cada caractere.
- JMdict (EDRDG, CC BY-SA 4.0): palavras do palavra por palavra.

---

## Success Criteria

- [ ] A usuária acha no 1º toque, entre os 5 candidatos, os kanji que escreve do livro na maior parte das vezes (walk no Windows com a mesa).
- [ ] Candidatos aparecem em menos de 1 s depois do traço com internet e em menos de 300 ms offline, num PC comum.
- [ ] O histórico mostra todo kanji escolhido, e o deck "Kanji escritos" revisa todos eles.
