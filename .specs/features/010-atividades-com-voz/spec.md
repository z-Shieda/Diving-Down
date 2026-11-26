# 010 Atividades com voz Specification

**Approved**: 2026-11-16 - user: "Sim"

## Problem Statement

A usuária estuda japonês sozinha e não tem quem diga se a pronúncia dela está certa. A 009 deixou ouvir a pronúncia; falta o caminho inverso: falar a palavra e ver quanto o aparelho entendeu. Pedido, user: "Atividades com voz, o app me mostra palavras e solicita que eu fale, e mostra a % que eu acertei da pronúncia."

## Goals

- [ ] Abrir uma rodada de fala de qualquer deck japonês com um toque na lista de decks
- [ ] Cada palavra falada recebe uma % de 0 a 100, calculada por uma regra fixa e testável
- [ ] A rodada funciona no Android e no Windows

## Out of Scope

| Feature | Reason |
| --- | --- |
| Avaliação fonética (tom, mora, sotaque) | A % é a semelhança entre o texto reconhecido e a palavra, decidido no roteiro (2026-11-12) |
| Salvar a % ou mostrar histórico | User: "Só mostra (Recomendado)"; estatísticas são a 012 |
| Mudar a agenda de revisão (SRS) | Mesma decisão: a rodada não grava nada |
| Microfone dentro da revisão, das lições ou do quiz de kana | User: "Botão em cada deck (Recomendado)" |
| Gravar e reproduzir a própria voz | Não pedido |
| Decks que não são `ja` | Só japonês tem reconhecimento previsto no roteiro |

---

## Assumptions & Open Questions

| Assumption / decision | Chosen default | Rationale | Confirmed? |
| --- | --- | --- | --- |
| Onde fica a atividade | Botão "Falar" em cada deck `ja` da lista de decks | User: "Botão em cada deck (Recomendado)" | y |
| Palavras da rodada | 10 cartões sorteados entre os já revisados pelo menos uma vez | User: "10 já estudados (Recomendado)" | y |
| O que acontece com a % | Só mostra; nada é salvo, agenda não muda | User: "Só mostra (Recomendado)" | y |
| Reconhecimento só online | Prefere offline; sem ele usa o online do sistema e avisa; exceção ao AD-002 só aqui | User: "Usa com internet (Recomendado)" | y |
| Tentativas | Até 3 por palavra; vale a melhor % | User: "Até 3, vale a melhor (Recomendado)" | y |
| Depois de falar | Mostra o texto reconhecido e os botões Ouvir/Ouvir devagar da 009 | User: "O que foi ouvido + Ouvir (Recomendado)" | y |
| Palavra mostrada | Frente e leitura conforme as opções de leitura; tradução oculta | User: "Frente + leitura (Recomendado)" | y |
| Cálculo da % | Normaliza os dois textos (NFKC, katakana → hiragana, sem espaços e pontuação), compara cada alternativa reconhecida com cada texto-alvo e fica com a maior semelhança: `round(100 × (1 − distância de Levenshtein / maior comprimento))` | Regra determinística e testável; a "semelhança" do roteiro precisa de valor exato | y - aprovada com a spec, user: "Sim" |
| Textos-alvo de um cartão | A frente e a leitura (quando há); num cartão do Kanji básicos, a frente e cada leitura on (em hiragana) e kun do catálogo | O reconhecedor devolve kanji ou kana; um kanji solto tem várias leituras certas | y - aprovada com a spec, user: "Sim" |
| Cartões elegíveis | Cartões revisados pelo menos uma vez cujo texto da 009 (`SpeechText.forCard`) não é nulo | Só entra o que tem japonês para falar (mesma regra dos botões de ouvir) | y - aprovada com a spec, user: "Sim" |
| Menos de 10 elegíveis | A rodada usa todos os que houver | Deck pequeno ainda dá para treinar | y - aprovada com a spec, user: "Sim" |
| Faixas de cor | 80-100 verde, 50-79 amarelo, 0-49 vermelho | Leitura rápida do resultado | y - aprovada com a spec, user: "Sim" |
| Nada ouvido | Mostra "Não ouvi nada. Tente de novo." e não gasta tentativa | Silêncio não é pronúncia errada | y - aprovada com a spec, user: "Sim" |
| Palavra pulada sem tentativa | Aparece com "—" no resultado e fica fora da média | 0% puniria pular | y - aprovada com a spec, user: "Sim" |
| Sair no meio da rodada | Sai sem confirmação | Nada é salvo, não há o que perder | y - aprovada com a spec, user: "Sim" |
| Windows | Reconhecimento pelo sistema (pacote de fala em japonês); a viabilidade do plugin é confirmada no Design, e se não houver caminho a usuária decide | O roteiro deixou o Windows "a pesquisar" | y - aprovada com a spec, user: "Sim" |

**Open questions:** none - all resolved or logged above (required before the spec is confirmed).

---

## User Stories

### P1: Falar as palavras de um deck e ver a % ⭐ MVP

**User Story**: Como estudante de japonês, quero falar palavras que já estudei e ver quanto o aparelho entendeu, para saber se minha pronúncia está clara.

**Why P1**: É o pedido inteiro.

**Acceptance Criteria**:

1. WHERE um deck tem idioma `ja` the system SHALL mostrar o botão "Falar" na linha desse deck da lista de decks (FALA-01)
2. WHERE um deck não tem idioma `ja` the system SHALL não mostrar o botão "Falar" (FALA-02)
3. WHEN a usuária toca em "Falar" num deck com 10 ou mais cartões elegíveis THEN the system SHALL abrir uma rodada com 10 cartões distintos sorteados entre os elegíveis (FALA-03)
4. WHEN a usuária toca em "Falar" num deck com 1 a 9 cartões elegíveis THEN the system SHALL abrir uma rodada com todos eles (FALA-04)
5. IF o deck não tem cartão elegível THEN the system SHALL mostrar "Revise alguns cartões com japonês deste deck antes de praticar a fala." e não abrir a rodada (FALA-05)
6. WHILE uma palavra está na tela the system SHALL mostrar a frente do cartão, a leitura conforme as opções de leitura e o contador "Palavra N de M", sem o verso (FALA-06)
7. WHEN a usuária toca no microfone THEN the system SHALL ouvir em japonês (ja-JP) e mostrar "Ouvindo…" até o reconhecimento terminar (FALA-07)
8. WHEN o reconhecimento termina com texto THEN the system SHALL mostrar a % da tentativa, o texto reconhecido e os botões "Ouvir" e "Ouvir devagar" da palavra (FALA-08)
9. The system SHALL calcular a % como `round(100 × (1 − d / n))`, onde `d` é a distância de Levenshtein e `n` o maior comprimento, entre os textos normalizados (NFKC, katakana → hiragana, sem espaços e pontuação), com a maior entre cada alternativa reconhecida e cada texto-alvo: せんせい ouvido como せんせい → 100; せんせ → 75; センセイ → 100; 先生 com frente 先生 → 100; ねこ com alvo せんせい → 0 (FALA-09)
10. The system SHALL usar como textos-alvo a frente e a leitura do cartão, e num cartão do Kanji básicos também cada leitura on (em hiragana) e kun do catálogo: 日 ouvido como ひ → 100 e como にち → 100 (FALA-10)
11. The system SHALL pintar a % de verde de 80 a 100, amarelo de 50 a 79 e vermelho de 0 a 49 (FALA-11)
12. WHILE a palavra tem menos de 3 tentativas the system SHALL deixar tentar de novo pelo microfone (FALA-12)
13. WHEN a terceira tentativa termina THEN the system SHALL desativar o microfone dessa palavra (FALA-13)
14. The system SHALL mostrar como % da palavra a maior entre as tentativas dela (FALA-14)
15. WHEN a usuária toca em "Próxima" THEN the system SHALL mostrar a palavra seguinte, com ou sem tentativa (FALA-15)
16. WHEN a usuária passa da última palavra THEN the system SHALL mostrar o resultado com cada palavra e a sua %, "—" nas puladas, e a média das palavras com tentativa, arredondada (FALA-16)
17. IF todas as palavras foram puladas THEN the system SHALL mostrar "—" no lugar da média (FALA-17)
18. The system SHALL não gravar a % nem mudar revisões, agenda ou cartões ao longo da rodada (FALA-18)
19. The system SHALL só escutar depois de um toque no microfone (FALA-19)

**Independent Test**: num deck `ja` com cartões revisados, tocar em "Falar", falar せんせい para 先生 e ver 100% em verde, o texto ouvido e os botões de ouvir; pular o resto e ver o resultado com a média.

---

### P2: Falhas do microfone e do reconhecimento

**User Story**: Como estudante, quero entender por que a fala não funcionou e o que fazer, para não ficar presa numa tela muda.

**Why P2**: O MVP funciona num aparelho preparado; isto cobre os outros.

**Acceptance Criteria**:

1. IF o reconhecimento termina sem texto THEN the system SHALL mostrar "Não ouvi nada. Tente de novo." e não contar a tentativa (FALA-20)
2. IF a permissão do microfone é negada THEN the system SHALL mostrar um aviso com "O app precisa do microfone para ouvir você." e os passos para liberar no sistema atual, e manter a rodada aberta (FALA-21)
3. IF o aparelho não reconhece japonês nem offline nem online THEN the system SHALL mostrar um aviso com "O reconhecimento de fala em japonês não está disponível neste aparelho." e os passos do sistema atual para instalar o japonês (FALA-22)
4. WHILE o reconhecimento de japonês só existe online the system SHALL mostrar na rodada "Usando o reconhecimento online: precisa de internet." (FALA-23)
5. IF o reconhecimento online falha por falta de internet THEN the system SHALL mostrar "Sem internet. O reconhecimento de japonês deste aparelho precisa de conexão." e não contar a tentativa (FALA-24)
6. WHEN a usuária sai da rodada enquanto ouve THEN the system SHALL parar de ouvir (FALA-25)

**Independent Test**: com o reconhecimento simulado devolvendo cada falha, conferir a mensagem exata e que a tentativa não foi gasta.

---

### P3: Textos em português e inglês

**User Story**: Como usuária com o app em inglês, quero a rodada de fala no mesmo idioma.

**Why P3**: AD-005 exige as duas traduções em toda tela nova.

**Acceptance Criteria**:

1. The system SHALL mostrar todos os textos da rodada de fala em português e em inglês conforme o idioma do app (FALA-26)

**Independent Test**: trocar o idioma do app e conferir "Falar" / "Speak" e as mensagens.

---

## Edge Cases

- IF o deck tem cartões revisados mas nenhum com japonês (ex.: só romaji) THEN the system SHALL mostrar a mensagem da FALA-05
- WHEN a % calculada tem casa decimal THEN the system SHALL arredondar para o inteiro mais próximo (FALA-09)
- IF o reconhecedor devolve várias alternativas THEN the system SHALL usar a de maior % (FALA-09)

---

## Requirement Traceability

| Requirement ID | Story | Phase | Status |
| --- | --- | --- | --- |
| FALA-01 | P1 | Specify | Pending |
| FALA-02 | P1 | Specify | Pending |
| FALA-03 | P1 | Specify | Pending |
| FALA-04 | P1 | Specify | Pending |
| FALA-05 | P1 | Specify | Pending |
| FALA-06 | P1 | Specify | Pending |
| FALA-07 | P1 | Specify | Pending |
| FALA-08 | P1 | Specify | Pending |
| FALA-09 | P1 | Specify | Pending |
| FALA-10 | P1 | Specify | Pending |
| FALA-11 | P1 | Specify | Pending |
| FALA-12 | P1 | Specify | Pending |
| FALA-13 | P1 | Specify | Pending |
| FALA-14 | P1 | Specify | Pending |
| FALA-15 | P1 | Specify | Pending |
| FALA-16 | P1 | Specify | Pending |
| FALA-17 | P1 | Specify | Pending |
| FALA-18 | P1 | Specify | Pending |
| FALA-19 | P1 | Specify | Pending |
| FALA-20 | P2 | Specify | Pending |
| FALA-21 | P2 | Specify | Pending |
| FALA-22 | P2 | Specify | Pending |
| FALA-23 | P2 | Specify | Pending |
| FALA-24 | P2 | Specify | Pending |
| FALA-25 | P2 | Specify | Pending |
| FALA-26 | P3 | Specify | Pending |

**Coverage:** 26 total, 0 mapped to tasks, 26 unmapped ⚠️

---

## Sources

- Pedido em `.specs/STATE.md` (Novas ideias, 2026-11-12) e roteiro aprovado - escopo e a % como semelhança
- `.specs/features/010-atividades-com-voz/context.md` - as 7 decisões da usuária
- `lib/domain/speech/speech_text.dart` (009) - regra de texto com japonês e kanji do catálogo
- `lib/ui/settings_page.dart` `ReadingSettings` - opções de leitura

---

## Success Criteria

- [ ] Uma rodada de 10 palavras do Kanji básicos ou de um deck de lição termina no Android e no Windows
- [ ] Falar certo uma palavra comum (ex.: せんせい) dá 80% ou mais nos dois sistemas
