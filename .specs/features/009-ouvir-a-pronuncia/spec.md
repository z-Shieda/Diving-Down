# 009 Ouvir a pronúncia Specification

**Approved**: 2026-11-16 - user: "aprovado"

## Problem Statement

A usuária estuda japonês lendo cartões, lições e kana, mas não ouve como as palavras soam. Sem o som, ela aprende a leitura pelo romaji e pode fixar uma pronúncia errada. O app precisa falar as palavras em japonês com a voz do próprio aparelho, sem internet (AD-002).

Pedido no roteiro (2026-11-12), user: "Ouvir a pronúncia"; fila aprovada: "009 ouvir a pronúncia (voz sintetizada, offline)".

## Goals

- [ ] Ouvir, com um toque, a palavra em japonês na revisão, nas lições, na aba Kana e na lista de cartões
- [ ] Ouvir a mesma palavra devagar com um segundo botão
- [ ] Funcionar sem internet no Android e no Windows; sem voz japonesa, saber como instalá-la

## Out of Scope

| Feature | Reason |
| ------- | ------ |
| Voz em inglês e português | user: "Só japonês" |
| Tocar sozinho ao mostrar a resposta ou o cartão | user: "Só no botão (Recomendado)" |
| Áudio gravado por pessoas (arquivos de áudio) | O pedido é voz sintetizada e offline; áudio gravado exige baixar ou embutir arquivos |
| Falar e medir a pronúncia da usuária | Feature 010 (atividades com voz) |
| Exercício de ouvir e escolher a palavra | Feature 011 (exercício de ouvir) |
| Escolher entre vozes ou ajustar o tom | Não pedido; usa a voz japonesa padrão do aparelho |
| Voz nos extras っ/ッ pequeno e ー do quadro | user: "Sem botão neles (Recomendado)" |
| Instalar a voz japonesa pelo app | O app só explica o caminho; a instalação é do sistema |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --------------------- | -------------- | --------- | ---------- |
| Telas com botão de ouvir | Revisão, Lições (palavra e exercício), Aba Kana (quadro e quiz), Lista de cartões | user: "Revisão de cartões,Lições,Aba Kana,Lista de cartões" | y |
| Quando toca | Só ao tocar num botão de ouvir | user: "Só no botão (Recomendado)" | y |
| Idiomas | Só decks de japonês e conteúdo japonês (lições, kana) | user: "Só japonês" | y |
| Velocidade | Botão "Ouvir" (normal) e botão "Ouvir devagar" (tartaruga) | user: "Normal + botão lento (Recomendado)" | y |
| Revisão | Botões só depois de mostrar a resposta | user: "Só depois da resposta (Recomendado)" | y |
| Cartões de kanji do catálogo | Fala on, depois kun, depois a palavra de exemplo: 日 → "にち、じつ。ひ、か。きょう" | user: "Leituras e exemplo (Recomendado)" | y |
| Sem voz japonesa | Aviso com o caminho de instalação do sistema atual | user: "Aviso com passo a passo (Recomendado)" | y |
| っ/ッ pequeno e ー no quadro | Sem botão | user: "Sem botão neles (Recomendado)" | y |
| Velocidade de "Ouvir devagar" | Metade da velocidade normal do aparelho | Diferença clara sem distorcer a palavra; ajustável depois | n |
| Texto falado de um cartão comum | A leitura, quando o cartão tem uma; senão, a frente | A leitura é a pronúncia certa; a frente com kanji deixa a voz escolher | n |
| Leituras on em katakana | Faladas como estão (ニチ soa igual a にち) | A voz lê katakana e hiragana do mesmo jeito | n |
| Cartão sem nenhum caractere japonês no texto falado | Sem botões | Uma voz japonesa lendo "dog" não ensina nada | n |
| Exercício da lição e quiz de kana | Botões só depois de responder, até "Continuar" | Mesmo motivo da revisão: ouvir antes entrega a resposta | n |
| Lição (tela de palavras) | Botões ao lado da palavra mostrada, falando o kana dela | A palavra já está à mostra; não há o que entregar | n |
| Quiz de kana com palavra (きって, コーヒー) | Fala a palavra da pergunta | É o que a pergunta mostra; ver 008 | n |
| Lista de cartões | Os dois botões em cada linha | Mesmo par em todo lugar | n |
| Tocar de novo durante uma fala | Para a fala atual e começa a nova | Toques seguidos não empilham áudio | n |
| Sair da tela durante uma fala | A fala para | Som de uma tela que já fechou confunde | n |
| Texto do aviso sem voz (pt) | "A voz em japonês não está instalada neste aparelho." + passos. Android: "Configurações > Sistema > Idiomas e entrada > Saída de texto para voz > ⚙ do mecanismo > Instalar dados de voz > Japonês". Windows: "Configurações > Hora e idioma > Fala > Gerenciar vozes > Adicionar vozes > Japonês" | Nomes dos menus variam por fabricante; o texto final segue o que a Design confirmar | n |

**Open questions:** none - all resolved or logged above. Linhas com `n` são padrões do agente para a usuária corrigir.

---

## User Stories

### P1: Ouvir na revisão ⭐ MVP

**User Story**: Como estudante de japonês, quero ouvir a palavra do cartão depois de ver a resposta, para aprender a pronúncia certa.

**Why P1**: A revisão é onde a usuária passa mais tempo; é a fatia mínima que entrega o som.

**Acceptance Criteria**:

1. WHILE a resposta de um cartão de deck em japonês está à mostra na revisão the system SHALL mostrar os botões "Ouvir" e "Ouvir devagar" (VOZ-01)
2. WHILE a resposta do cartão ainda não foi mostrada the system SHALL não mostrar botões de ouvir na revisão (VOZ-02)
3. WHEN a usuária toca "Ouvir" THEN the system SHALL falar o texto do cartão com a voz japonesa do aparelho na velocidade normal (VOZ-03)
4. WHEN a usuária toca "Ouvir devagar" THEN the system SHALL falar o mesmo texto na metade da velocidade normal (VOZ-04)
5. The system SHALL usar como texto falado de um cartão a leitura, quando o cartão tem uma, e a frente quando não tem (VOZ-05)
6. WHERE o cartão é de um deck de kanji do catálogo the system SHALL falar as leituras on, depois as kun, depois o kana da palavra de exemplo, no formato "にち、じつ。ひ、か。きょう" para 日 (VOZ-06)
7. The system SHALL começar uma fala somente quando a usuária toca um botão de ouvir (VOZ-07)
8. WHERE o deck não é de japonês the system SHALL não mostrar botões de ouvir (VOZ-08)
9. IF o texto falado do cartão não tem nenhum kana nem kanji THEN the system SHALL não mostrar botões de ouvir (VOZ-09)
10. The system SHALL falar com a voz instalada no aparelho, sem pedido à internet (VOZ-10)

**Independent Test**: Num deck de japonês, revisar um cartão, mostrar a resposta, tocar "Ouvir" e "Ouvir devagar" e ouvir a palavra nas duas velocidades, com o aparelho em modo avião.

---

### P1: Sem voz japonesa e controle da fala ⭐ MVP

**User Story**: Como estudante, quero saber o que fazer quando o aparelho não tem voz japonesa, e que o som não se acumule nem continue depois de sair da tela.

**Why P1**: O Windows costuma vir sem voz japonesa; sem isso o botão parece quebrado.

**Acceptance Criteria**:

1. IF o aparelho não tem voz japonesa instalada THEN the system SHALL, ao tocar um botão de ouvir, mostrar o aviso "A voz em japonês não está instalada neste aparelho." com os passos de instalação do sistema atual (Android ou Windows) e não tocar som (VOZ-11)
2. IF o mecanismo de voz do aparelho falha ao falar THEN the system SHALL mostrar o mesmo aviso de VOZ-11 e a tela SHALL continuar utilizável (VOZ-12)
3. WHEN a usuária toca um botão de ouvir durante uma fala THEN the system SHALL parar a fala atual e começar a nova (VOZ-13)
4. WHEN a usuária sai da tela durante uma fala THEN the system SHALL parar a fala (VOZ-14)
5. The system SHALL mostrar os textos dos botões e do aviso em português e inglês, conforme o idioma do app (VOZ-15)

**Independent Test**: No Windows sem voz japonesa, tocar "Ouvir" e ver o aviso com os passos do Windows; com a voz, tocar duas vezes seguidas e ouvir só uma fala; sair no meio e o som parar.

---

### P2: Ouvir nas lições

**User Story**: Como estudante, quero ouvir as palavras da lição e do exercício.

**Why P2**: Completa o estudo guiado; a revisão já entrega o essencial.

**Acceptance Criteria**:

1. WHEN uma palavra da lição está na tela de palavras THEN the system SHALL mostrar "Ouvir" e "Ouvir devagar", que falam o kana da palavra (VOZ-16)
2. WHILE uma pergunta do exercício já foi respondida e "Continuar" ainda não foi tocado the system SHALL mostrar "Ouvir" e "Ouvir devagar", que falam o kana da palavra da pergunta (VOZ-17)
3. WHILE uma pergunta do exercício ainda não foi respondida the system SHALL não mostrar botões de ouvir (VOZ-18)

**Independent Test**: Abrir uma lição, ouvir uma palavra; no exercício, responder e ouvir a palavra antes de "Continuar".

---

### P2: Ouvir na aba Kana

**User Story**: Como estudante, quero ouvir o som de cada kana no quadro e no quiz.

**Why P2**: Liga a forma do kana ao som; o quadro já existe (008).

**Acceptance Criteria**:

1. WHEN a usuária toca um kana do quadro que tem som próprio THEN o detalhe do kana SHALL mostrar "Ouvir" e "Ouvir devagar", que falam esse kana, incluindo dakuten, combinações e katakana estendido (ex.: ファ) (VOZ-19)
2. WHEN a usuária toca っ, ッ pequeno ou ー no quadro THEN o detalhe SHALL não mostrar botões de ouvir (VOZ-20)
3. WHILE uma pergunta do quiz de kana já foi respondida e "Continuar" ainda não foi tocado the system SHALL mostrar "Ouvir" e "Ouvir devagar", que falam o kana ou a palavra da pergunta (VOZ-21)
4. WHILE uma pergunta do quiz de kana ainda não foi respondida the system SHALL não mostrar botões de ouvir (VOZ-22)

**Independent Test**: Tocar あ e ファ no quadro e ouvir; tocar っ e não ver botão; no quiz, responder e ouvir.

---

### P2: Ouvir na lista de cartões

**User Story**: Como estudante, quero ouvir qualquer cartão do deck sem precisar revisá-lo.

**Why P2**: Consulta rápida fora da revisão.

**Acceptance Criteria**:

1. WHEN a lista de cartões de um deck de japonês é mostrada THEN each linha cujo texto falado tem kana ou kanji SHALL ter "Ouvir" e "Ouvir devagar", que falam o texto do cartão (regras VOZ-05 e VOZ-06) (VOZ-23)
2. WHERE o deck não é de japonês the system SHALL não mostrar botões de ouvir na lista (VOZ-24)

**Independent Test**: Abrir o deck Kanji básicos, tocar "Ouvir" no 日 e ouvir "にち、じつ。ひ、か。きょう".

---

### P1: Falhas achadas no walk ⭐ MVP

**User Story**: Como estudante, quero que o aviso apareça também quando o aparelho diz ter a voz japonesa mas não tem os dados dela, e quero alcançar os botões do último cartão da lista.

**Why P1**: O walk de 2026-11-16 no emulador achou os dois casos; no Android sem a voz baixada o botão parecia quebrado.

**Acceptance Criteria**:

1. IF a única voz japonesa listada pelo aparelho está marcada como sem dados instalados (Android: `features` contém `notInstalled`) THEN the system SHALL tratar como sem voz japonesa e mostrar o aviso de VOZ-11 (VOZ-25)
2. IF o mecanismo de voz informa erro de síntese depois que a fala começou THEN the system SHALL mostrar o aviso de VOZ-11 (VOZ-26)
3. WHEN a lista de cartões é rolada até o fim THEN the system SHALL deixar os botões de ouvir do último cartão tocáveis, sem o botão "Adicionar cartão" por cima (VOZ-27)

**Independent Test**: No emulador sem dados de voz japonesa, em modo avião, tocar "Ouvir" no 日 e ver o aviso; rolar a lista do Kanji básicos até o fim e tocar "Ouvir" no último cartão.

---

## Edge Cases

- IF o aparelho não tem voz japonesa THEN the system SHALL mostrar o aviso de VOZ-11 (coberto por VOZ-11)
- IF o texto falado não tem kana nem kanji THEN the system SHALL não mostrar botões (coberto por VOZ-09)
- WHEN a usuária toca rápido várias vezes THEN the system SHALL tocar só a última fala (coberto por VOZ-13)

Dimensões implícitas: falha de dependência externa (mecanismo de voz) → VOZ-11, VOZ-12; concorrência/ordem → VOZ-13; ciclo de vida → VOZ-14. Validação de entrada, idempotência, autenticação, observabilidade e integridade de estados: N/A porque a feature só lê textos já gravados e não grava dados.

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| -------------- | ----- | ----- | ------ |
| VOZ-01 | P1: Ouvir na revisão | Design | Pending |
| VOZ-02 | P1: Ouvir na revisão | Design | Pending |
| VOZ-03 | P1: Ouvir na revisão | Design | Pending |
| VOZ-04 | P1: Ouvir na revisão | Design | Pending |
| VOZ-05 | P1: Ouvir na revisão | Design | Pending |
| VOZ-06 | P1: Ouvir na revisão | Design | Pending |
| VOZ-07 | P1: Ouvir na revisão | Design | Pending |
| VOZ-08 | P1: Ouvir na revisão | Design | Pending |
| VOZ-09 | P1: Ouvir na revisão | Design | Pending |
| VOZ-10 | P1: Ouvir na revisão | Design | Pending |
| VOZ-11 | P1: Sem voz japonesa e controle da fala | Design | Pending |
| VOZ-12 | P1: Sem voz japonesa e controle da fala | Design | Pending |
| VOZ-13 | P1: Sem voz japonesa e controle da fala | Design | Pending |
| VOZ-14 | P1: Sem voz japonesa e controle da fala | Design | Pending |
| VOZ-15 | P1: Sem voz japonesa e controle da fala | Design | Pending |
| VOZ-16 | P2: Ouvir nas lições | Design | Pending |
| VOZ-17 | P2: Ouvir nas lições | Design | Pending |
| VOZ-18 | P2: Ouvir nas lições | Design | Pending |
| VOZ-19 | P2: Ouvir na aba Kana | Design | Pending |
| VOZ-20 | P2: Ouvir na aba Kana | Design | Pending |
| VOZ-21 | P2: Ouvir na aba Kana | Design | Pending |
| VOZ-22 | P2: Ouvir na aba Kana | Design | Pending |
| VOZ-23 | P2: Ouvir na lista de cartões | Design | Pending |
| VOZ-24 | P2: Ouvir na lista de cartões | Design | Pending |
| VOZ-25 | P1: Falhas achadas no walk | Tasks | Pending |
| VOZ-26 | P1: Falhas achadas no walk | Tasks | Pending |
| VOZ-27 | P1: Falhas achadas no walk | Tasks | Pending |

**Coverage:** 27 total (VOZ-25 a VOZ-27 vieram do walk de 2026-11-16), 27 mapped to tasks, 0 unmapped

---

## Sources

- `.specs/STATE.md` Handoff, "Roteiro aprovado (2026-11-12)" - define a feature: voz sintetizada, offline
- `.specs/features/009-ouvir-a-pronuncia/context.md` - respostas da usuária de 2026-11-16
- `lib/domain/catalog/catalog.dart` - formato dos cartões de kanji (frente = kanji, sem leitura; on, kun e exemplo no verso)

---

## Success Criteria

- [ ] Com o aparelho em modo avião, "Ouvir" fala a palavra do cartão no Android e no Windows (com voz japonesa instalada)
- [ ] Sem voz japonesa, o primeiro toque mostra como instalá-la, sem erro na tela
