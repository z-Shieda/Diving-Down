# 002 — Repetição espaçada e tema escuro Design

**Spec**: `.specs/features/002-repeticao-espacada/spec.md`
**Status**: Approved — 2026-11-10 - user: "Aprovo o design e quero adiantar o Anki"; abordagem A (SM-2 adaptado), user: "Quero a opcao A." (AD-008)

---

## Approaches

As duas entregam a mesma spec. Diferem em como a próxima data de cada cartão é calculada.

| | A. SM-2 adaptado, escrito no projeto (recomendada) | B. FSRS com o pacote `fsrs` 2.0.1 |
|---|---|---|
| Como funciona | Cada cartão tem intervalo e fator de facilidade; a resposta multiplica o intervalo. É o modelo clássico do Anki | Modelo de memória que estima estabilidade e dificuldade para manter 90% de chance de lembrar |
| Precisão | Boa, com regras fixas | Melhor: costuma pedir menos revisões para a mesma retenção (afirmação geral do projeto FSRS, não medida aqui) |
| Dependência | Nenhuma | `fsrs` 2.0.1, licença MIT, 160/160 pontos no pub.dev, publicado em 2025-06-20, depende só de `meta` |
| SRS-04 (Errei volta no dia seguinte) | Regra direta | Precisa de correção: sem etapas de reaprendizado, o pacote calcula o intervalo pela estabilidade, que pode passar de 1 dia (`fsrs.dart:711-714`) |
| SRS-05 (Fácil > Bom > Difícil) | Regra direta | Precisa de correção: o intervalo só depende da estabilidade arredondada (`fsrs.dart:878-888`), e o pacote não impede empate |
| SRS-06 (Difícil no mínimo 1 dia) | Regra direta | Garantido (`fsrs.dart:885`) |
| SRS-07 (cada Bom aumenta o intervalo) | Regra direta | Precisa de correção para garantir aumento estrito depois do arredondamento |
| Testes | Valores exatos, escritos à mão | Valores vindos dos pesos internos do pacote |
| Ajuste por usuária | Não tem | O pacote aceita pesos, mas otimizá-los exige histórico e não está no escopo |

**Recomendação: A.** As regras aprovadas na spec saem diretas, sem camada de correção por cima de outro algoritmo, e cada intervalo pode ser testado com o número exato. A escolha não prende o projeto: a agenda é calculada do histórico (SRS-08), então trocar para FSRS depois recalcula todos os cartões sem migrar dados.

**Verificação do pacote:** feita por leitura do código-fonte de `fsrs` 2.0.1. Uma simulação dos intervalos foi bloqueada pelo controle de permissões do ambiente e não rodou, então as linhas "precisa de correção" descrevem o que o código permite, não valores observados. Se a escolha for B, a primeira tarefa roda essa medição como teste do projeto.


---

## Architecture Overview

A agenda não é guardada: é calculada do histórico de revisões sempre que um deck é lido (SRS-08, AD-008). Todas as regras ficam em `lib/domain/`; as telas só mostram e chamam.

```mermaid
flowchart LR
  UI[Telas] --> DQ[DailyQueueService]
  DQ --> SCH[Scheduler SM-2, função pura]
  DQ --> DB[(AppDatabase v2)]
  UI --> RS[ReviewSession]
  UI --> SV[ReviewService.record]
  SV --> DB
```

## Scheduler (SM-2 adaptado)

Estado de um cartão: `interval` em dias (novo = 0) e `ease` (novo = 2.5). Para cada resposta que conta, com `h = max(1, round(interval × 1.2))`:

| Resposta | Novo intervalo | Novo `ease` |
|---|---|---|
| Errei | 1 | `max(1.3, ease − 0.20)` |
| Difícil | `h` | `max(1.3, ease − 0.15)` |
| Bom | `g = max(h + 1, round(interval × ease))` | igual |
| Fácil | `max(g + 1, round(interval × ease × 1.3))` | `ease + 0.15` |

Cartão novo, primeira resposta: Errei 1, Difícil 1, Bom 2, Fácil 3, pela mesma fórmula. Próxima data = data local da resposta + intervalo, em dias de calendário (não em horas, por causa do horário de verão). Atraso não muda o cálculo. Cada `max` existe para garantir SRS-05, SRS-06 e SRS-07 mesmo com arredondamento.

Leitura do histórico: revisões em ordem de `reviewedAt` e `id`, ignorando as de treino (DAY-07) e as de um cartão em dia local que já teve resposta contada (SRS-03).

## Components

| Componente | Local | Responsabilidade |
|---|---|---|
| `Grade` | `lib/data/database.dart` | Enum `again`, `hard`, `good`, `easy` |
| `Scheduler` | `lib/domain/scheduler.dart` | `next(state, grade)` e `fromHistory(reviews)`, sem banco nem relógio |
| `DailyQueueService` | `lib/domain/daily_queue_service.dart` | `queueFor(deckId)` e `countFor(deckId)`, com relógio injetado. Usa uma consulta por deck, não por cartão |
| `ReviewSession` | `lib/domain/review_session.dart` (modifica) | `answer(Grade)`; Errei vai para o fim, os outros saem; placar |
| `ReviewService` | `lib/domain/review_service.dart` (modifica) | `record(cardId, grade, {practice})` |
| `DeckService` | `lib/domain/deck_service.dart` (modifica) | `setNewCardsPerDay` com a regra NEW-03 |
| `ExportService`, `ImportService` | `lib/domain/` (modifica) | Versão 2; importação aceita 1 e 2 |
| `ThemeController` | `lib/ui/settings_page.dart` (modifica) | Igual ao `LocaleController`: chave `interface_theme`, escuro sem escolha guardada |
| Telas | `lib/ui/` (modifica) | Quatro botões, "Nada para revisar hoje", "N para hoje", limite no menu ⋮, opção de tema |
| Abertura nativa | `android/app/src/main/res/` | Fundo escuro fixo em `LaunchTheme` e `NormalTheme`. O Windows só mostra a janela depois do primeiro quadro (`windows/runner/flutter_window.cpp:31`), sem mudança |

## Data Model (schema versão 2)

| Tabela | Mudança |
|---|---|
| `Decks` | `+ newCardsPerDay` int, padrão 20 |
| `Reviews` | `− correct`; `+ grade` text (enum `Grade`); `+ isPractice` bool, padrão falso |

Migração 1→2, em `onUpgrade`: `addColumn` em `Decks`; `alterTable` com `TableMigration` em `Reviews`, transformando `correct` em `grade` (verdadeiro = `good`, falso = `again`). O teste MIG-01 cria um arquivo real no schema 1 com SQL, abre com o app na versão 2 e confere os dados.

## Export Format (versão 2)

Igual à versão 1, com estas diferenças:

```json
{
  "versao_formato": 2,
  "deck": { "nome": "Japonês N5", "idioma": "ja", "limite_novos": 20 },
  "cartoes": [ { "frente": "漢字", "verso": "kanji", "leitura": null } ],
  "revisoes": [
    { "cartao": 0, "resposta": "bom", "treino": false, "data": "2026-11-09T17:30:05.000Z" }
  ]
}
```

`resposta`: `errei`, `dificil`, `bom` ou `facil`. Versão 1 continua aceita: `acertou` verdadeiro vira `bom`, falso vira `errei`, limite 20, treino falso. Recusas novas: versão diferente de 1 e 2 (EXP-09), `resposta` desconhecida (EXP-10), `treino` não booleano, `limite_novos` fora de 0 a 999.

## Tests da 001 afetados

A spec aprovada troca "Acertei" pelos quatro botões. Os testes da 001 mantêm os nomes, para as provas da 001 continuarem valendo, e mudam só as chamadas: `correct: true` vira `Grade.good`, o botão "Acertei" vira "Bom". O caso "versão 2 recusada" de EXP-03 passa a usar versão 3.

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
|---|---|---|---|
| Recriar a tabela `Reviews` na migração pode perder dados reais | `lib/data/database.dart` | Perda de histórico | Teste MIG-01 com arquivo real no schema 1; a migração roda em transação |
| Calcular a agenda a cada leitura fica lento com histórico grande | `DailyQueueService` | Lista de decks lenta | Uma consulta por deck e índice em `Reviews.cardId` |
| A mudança para "Bom" reescreve testes da 001 | `test/` | Prova perder o sentido | Mesmos nomes; asserções mantêm o resultado esperado |
| Com tema claro, a abertura nativa fica escura por um instante | Android | Pequeno contraste visual | Aceito na spec |
| O fuso do aparelho muda o dia de revisões antigas | `Scheduler` | Agenda desloca até 1 dia em viagens | Aceito: a spec define o dia pelo horário do aparelho |

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Agenda guardada ou calculada | Calculada | SRS-08; dispensa migrar ao trocar de algoritmo |
| Guardar `grade` e remover `correct` | Coluna única | Evita dois campos contando a mesma coisa |
| Tema guardado em `shared_preferences` | Igual ao idioma | Já existe no projeto |

## Sources

- `fsrs` no pub.dev: https://pub.dev/packages/fsrs
- Repositório: https://github.com/open-spaced-repetition/dart-fsrs
