# 007 Escrita com caneta - Context

**Gathered:** 2026-11-22
**Spec:** `.specs/features/007-escrita-com-caneta/spec.md`
**Status:** Ready for design

---

## Feature Boundary

A usuária escreve à mão (mesa digitalizadora no Windows, dedo no Android, AD-006) e o app reconhece o kanji, mostra leituras e significado (com opção de esconder para treinar a memória), guarda um histórico de todos os kanji já escritos (ela lê um livro em japonês) e mostra a ordem correta dos traços.

Pedido original (2026-11-22), user: "1- Reconheciemento de escrita, que você consiga identificar qual Kanji eu escrevi e traduzir 2- Essa tradução precisa me mostrar como le em japones e como se le em portugues. E eu preciso que eu seja capaz de esconder essas traducoes, pra treinar a memoria. 3- Estou lendo um livro em japones, ent faça um histórico de todos esses Kanjis q eu já escrevi em algum momento. 4- Após o app conseguir identificar o que foi escrito, eu quero que ele me mostre a ordem correta de escrever esse Kanji"

---

## Implementation Decisions

### Reconhecimento

- **Revisto (2026-11-22, AD-013)**: online primeiro. User: "Sobre o escrever e reconhecer, priorize o uso da internet pra ter menos possibilidade de erro." Com internet, reconhecimento de escrita do Google; sem internet ou com erro, o reconhecedor próprio offline (KanjiVG) com aviso. User: "Google online + reserva offline (Recomendado)".
- Online o quadro aceita a palavra inteira; offline, um caractere por vez. User: "Sim, palavra inteira online (Recomendado)".
- Tradução da frase dentro do app, com "Abrir no Google Tradutor" de reserva. User perguntou: "Essa questão de abrir o google tradutor, da pra ser DENTRO do app ou ele vai me redirecionar pro outro app ?"; escolheu "Dentro do app (Recomendado)". Informado que o Google passa internamente por ja→en→pt e que os serviços são gratuitos sem contrato.

Decisão anterior, substituída como motor principal:

- Reconhecedor próprio, offline, em Dart, comparando os traços com modelos do KanjiVG; igual no Windows e no Android. User: "Próprio, offline (Recomendado)".

### Tradução

- Mostra leituras japonesas em kana (on e kun), as mesmas em romaji e o significado em português. User: "Romaji + significado (Recomendado)".

### Candidatos

- Mostra os 5 kanji mais parecidos; o tocado abre a tradução e entra no histórico. User: "Vamos seguir o recomendado, mas é o seguinte, como eu estou lendo um livro, gostaria que ele também traduzise a frase inteira, pra ter mais contexto já que a lingua ;e dificil"
- Pedido novo na mesma resposta: traduzir a frase inteira.

### Frase inteira

- A usuária escreve kanji e kana um a um; eles formam a frase numa linha (apagar/corrigir). Offline: cada palavra da frase com o significado (JMdict). Botão "Traduzir frase" abre o Google Tradutor com a frase (precisa de internet). User: "Montar frase + tradutor online (Recomendado)".
- Consequência: o reconhecedor também reconhece hiragana e katakana.

### Esconder traduções

- Botão liga/desliga "Esconder traduções", lembrado pelo app; escondido, leitura em kana, romaji e significado viram blocos cobertos, cada um revelado ao tocar. User: "Botão esconder + tocar p/ ver (Recomendado)".

### Histórico

- Cada kanji uma vez, com quantas vezes foi escrito e a última data, com busca; tocar abre a tradução. Botão para adicionar os kanji do histórico a um deck e revisar com a repetição espaçada. User: "Lista + virar deck (Recomendado)".

### Ordem dos traços

- Animação traço a traço numerada (repetir, passo a passo) e modo de praticar por cima do modelo apagado, com aviso de ordem ou direção errada. User: "Animação + praticar por cima (Recomendado)".

### Conjunto de kanji

- Jōyō (2.136) + jinmeiyō (kanji de nomes), cerca de 3.000. User: "Jōyō + nomes, ~3.000 (Recomendado)".
- Fato verificado no KANJIDIC2 (2026-11-22): 1.939 dos 2.136 Jōyō têm significado em português; só 5 dos 863 jinmeiyō têm.
- Kanji sem português na fonte: o agente traduz o significado do inglês ao montar os dados, marcado "tradução do app", e o app mostra também o inglês original para a usuária conferir. User: "Usaria o recomendado, mas eu preciso saber se isso de traduzir pra uma lingua e depois pra outra não vai foder o contexto de algumas frases, ent me mostra a em ingles tbm pra ver se o app n ta viajando. Ou pensa em outra solucao". A frase inteira não passa pelo inglês: vai em japonês direto ao Google Tradutor (ja→pt).
- Revisto no Execute (lote 1): sem tradução do app; o kanji sem português no KANJIDIC2 mostra o significado em inglês. User: "Vamo fazer o seguinte, tira essa parte da tradução offline, ela é a que ta mais pesando não é?"

### Lugar no app

- Aba nova "Escrever" na barra lateral (Windows) e na barra inferior (Android), com o histórico dentro dela, e atalho nas atividades do Início. User: "Aba nova 'Escrever' (Recomendado)".

### Frases guardadas

- Ao traduzir ou limpar, a frase vai para uma lista "Frases" no histórico, com a data. User: "Guardar no histórico (Recomendado)".

### Agent's Discretion

(nenhum ainda)

### Declined / Undiscussed Gray Areas → Assumptions

(a preencher)

---

## Specific References

- Leitura de um livro em japonês: o histórico serve para rever os kanji encontrados no livro.

---

## Deferred Ideas

- Aviso de nome com várias leituras (2026-11-22): quando um trecho de kanji não está no dicionário e parece nome, a frase mostra "Pode ser um nome; nomes têm várias leituras" (ex.: 百田 = Hyakuta ou Momota; o Google Tradutor do app e o site leram diferente). User: "como eu saberia qual está correto ? Como posso mitigar isso, ou ao menos mostrar no app que existem outras variantes pra esse kanji/nome" / "Só um aviso" / "Depois da 011 (Recomendado)".

- Melhorar a escrita com a caneta no Windows (pressão / traço mais natural), user (2026-11-22): "notei que ta meio ruim escrever com a caneta, deve ser por conta da pressão, mas depois damos o upgrade nisso."

### Português dos kanji sem PT (Execute, 2026-11-22)

- Traduzir para português, via Google Tradutor, os significados dos kanji sem PT no KANJIDIC2. User: "Faz esse ajuste por enquanto, qualquer coisa usamos o google tradutor mesmo pra esses offline."

### Levar a outro aparelho (Design, 2026-11-22)

- Sem exportação própria do histórico; vai com a sincronização (004). User: "Já planejamos isso, seria alguma integração com o Google Drive/One Drive. Um arquvio sincronizado que salva o progresso"
- Dados no app pré-processados (~5 MB) por script nosso. User: "Pré-processado, ~5 MB (Recomendado)".
