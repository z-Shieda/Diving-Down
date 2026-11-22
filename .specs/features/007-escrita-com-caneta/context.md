# 007 Escrita com caneta - Context

**Gathered:** 2026-11-22
**Spec:** `.specs/features/007-escrita-com-caneta/spec.md`
**Status:** Ready for design

---

## Feature Boundary

O usuário escreve à mão (mesa digitalizadora no Windows, dedo no Android, AD-006) e o app reconhece o kanji, mostra leituras e significado (com opção de esconder para treinar a memória), guarda um histórico de todos os kanji já escritos (ela lê um livro em japonês) e mostra a ordem correta dos traços.

Pedido original (2026-11-22)

---

## Implementation Decisions

### Reconhecimento

- **Revisto (2026-11-22, AD-013)**: online primeiro. Com internet, reconhecimento de escrita do Google; sem internet ou com erro, o reconhecedor próprio offline (KanjiVG) com aviso.
- Online o quadro aceita a palavra inteira; offline, um caractere por vez.
- Tradução da frase dentro do app, com "Abrir no Google Tradutor" de reserva. User perguntou: "Essa questão de abrir o google tradutor, da pra ser DENTRO do app ou ele vai me redirecionar pro outro app ?"; escolha: "Dentro do app". Informado que o Google passa internamente por ja→en→pt e que os serviços são gratuitos sem contrato.

Decisão anterior, substituída como motor principal:

- Reconhecedor próprio, offline, em Dart, comparando os traços com modelos do KanjiVG; igual no Windows e no Android.

### Tradução

- Mostra leituras japonesas em kana (on e kun), as mesmas em romaji e o significado em português.

### Candidatos

- Mostra os 5 kanji mais parecidos; o tocado abre a tradução e entra no histórico.
- Pedido novo na mesma resposta: traduzir a frase inteira.

### Frase inteira

- O usuário escreve kanji e kana um a um; eles formam a frase numa linha (apagar/corrigir). Offline: cada palavra da frase com o significado (JMdict). Botão "Traduzir frase" abre o Google Tradutor com a frase (precisa de internet).
- Consequência: o reconhecedor também reconhece hiragana e katakana.

### Esconder traduções

- Botão liga/desliga "Esconder traduções", lembrado pelo app; escondido, leitura em kana, romaji e significado viram blocos cobertos, cada um revelado ao tocar.

### Histórico

- Cada kanji uma vez, com quantas vezes foi escrito e a última data, com busca; tocar abre a tradução. Botão para adicionar os kanji do histórico a um deck e revisar com a repetição espaçada.

### Ordem dos traços

- Animação traço a traço numerada (repetir, passo a passo) e modo de praticar por cima do modelo apagado, com aviso de ordem ou direção errada.

### Conjunto de kanji

- Jōyō (2.136) + jinmeiyō (kanji de nomes), cerca de 3.000.
- Fato verificado no KANJIDIC2 (2026-11-22): 1.939 dos 2.136 Jōyō têm significado em português; só 5 dos 863 jinmeiyō têm.
- Kanji sem português na fonte: o agente traduz o significado do inglês ao montar os dados, marcado "tradução do app", e o app mostra também o inglês original para o usuário conferir. A frase inteira não passa pelo inglês: vai em japonês direto ao Google Tradutor (ja→pt).
- Revisto no Execute (lote 1): sem tradução do app; o kanji sem português no KANJIDIC2 mostra o significado em inglês.

### Lugar no app

- Aba nova "Escrever" na barra lateral (Windows) e na barra inferior (Android), com o histórico dentro dela, e atalho nas atividades do Início.

### Frases guardadas

- Ao traduzir ou limpar, a frase vai para uma lista "Frases" no histórico, com a data.

### Agent's Discretion

(nenhum ainda)

### Declined / Undiscussed Gray Areas → Assumptions

(a preencher)

---

## Specific References

- Leitura de um livro em japonês: o histórico serve para rever os kanji encontrados no livro.

---

## Deferred Ideas

- Aviso de nome com várias leituras (2026-11-22): quando um trecho de kanji não está no dicionário e parece nome, a frase mostra "Pode ser um nome; nomes têm várias leituras" (ex.: 百田 = Hyakuta ou Momota; o Google Tradutor do app e o site leram diferente).

- Melhorar a escrita com a caneta no Windows (pressão / traço mais natural), user (2026-11-22): "notei que ta meio ruim escrever com a caneta, deve ser por conta da pressão, mas depois damos o upgrade nisso."

### Português dos kanji sem PT (Execute, 2026-11-22)

- Traduzir para português, via Google Tradutor, os significados dos kanji sem PT no KANJIDIC2.

### Levar a outro aparelho (Design, 2026-11-22)

- Sem exportação própria do histórico; vai com a sincronização (004).
- Dados no app pré-processados (~5 MB) por script nosso.
