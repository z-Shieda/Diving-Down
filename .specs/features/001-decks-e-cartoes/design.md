# 001 — Decks e cartões Design

**Spec**: `.specs/features/001-decks-e-cartoes/spec.md`
**Status**: Approved — abordagem A (drift), 2026-11-09 - user: "Sim, fique com essa opcao" (AD-007)

---

## Approaches

As três entregam a mesma spec. Diferem em como os dados são guardados.

| | A. drift (recomendada) | B. sqflite + sqflite_common_ffi | C. Arquivo JSON único |
|---|---|---|---|
| Como guarda | SQLite com consultas tipadas, código gerado | SQLite com SQL escrito à mão | Um arquivo JSON reescrito a cada mudança |
| Android + Windows | Mesmo código nos dois (`drift_flutter`) | `sqflite` no Android, `sqflite_common_ffi` no Windows: dois jeitos de abrir o banco | Mesmo código |
| Testes | Banco em memória no `flutter test` | Banco ffi no `flutter test` | Arquivo temporário |
| Importação "tudo ou nada" (EXP-03) | Transação do banco | Transação do banco | Precisa ser feita à mão |
| Histórico de revisões para a 002 | Consulta direta | Consulta direta | Lê o arquivo inteiro sempre |
| Custo | Um passo extra: `dart run build_runner build` | Mapear linha↔objeto à mão; SQL só falha em tempo de execução | Fica lento e frágil quando o histórico cresce |

**Recomendação: A.** É um código só para os dois sistemas, os erros de consulta aparecem na compilação e a transação resolve o "tudo ou nada" da importação. Essa escolha valeria para todas as features e viraria o AD-007.

Nas três abordagens:

- **As regras ficam fora das telas.** Validação, fila da revisão, nome "(cópia)" e importação ficam em classes Dart puras, testadas com `flutter test`. As telas só mostram dados e chamam essas classes.
- **O estado das telas usa o `ChangeNotifier` do próprio Flutter.** Nenhuma biblioteca de estado entra agora.
- **O arquivo de exportação/importação usa o `file_picker` (`saveFile`/`pickFiles`).** Ele funciona no Android e no Windows.
- **A tradução usa o `flutter_localizations` + arquivos `.arb` (pt, en)**, conforme AD-005.

## Data Model

Escrito na T03 (2026-11-09): o design aprovado citava "as tabelas do design" sem defini-las. Os campos saem direto da spec.

| Tabela | Coluna | Tipo | Regra |
|---|---|---|---|
| `Decks` | `id` | int, auto | chave |
| | `name` | text | DECK-01/02/04 (validação na `DeckService`) |
| | `language` | text (enum `DeckLanguage`: `ja`, `en`, `pt`) | DECK-03 (Q3) |
| | `createdAt` | datetime | |
| `Cards` | `id` | int, auto | chave |
| | `deckId` | int → `Decks.id` | |
| | `front` | text | CARD-02 |
| | `back` | text | CARD-02 |
| | `reading` | text, nulo permitido | CARD-03 (Q1) |
| | `createdAt` | datetime | |
| `Reviews` | `id` | int, auto | chave |
| | `cardId` | int → `Cards.id` | REV-05 |
| | `correct` | bool (`true` = acertei) | REV-05 |
| | `reviewedAt` | datetime | REV-05 |

Chaves estrangeiras ligadas (`PRAGMA foreign_keys = ON`). Apagar em cascata é feito pelos serviços, em transação (EDIT-03, EDIT-05). Schema versão 1. No app, o banco abre com `driftDatabase(name: 'diving_down')`; nos testes, com `NativeDatabase` em memória ou em arquivo temporário.

## Export Format (versão 1)

Escrito antes do Lote 1 (2026-11-09): a T10 citava "o formato do design.md" sem que ele existisse. O conteúdo sai da spec (EXP-01, Q2). Arquivo JSON em UTF-8, extensão `.json`.

```json
{
  "versao_formato": 1,
  "deck": { "nome": "Japonês N5", "idioma": "ja" },
  "cartoes": [
    { "frente": "ありがとう", "verso": "obrigado", "leitura": "arigatou" },
    { "frente": "漢字", "verso": "kanji", "leitura": null }
  ],
  "revisoes": [
    { "cartao": 0, "acertou": true, "data": "2026-11-09T17:30:05.000Z" }
  ]
}
```

- `idioma`: `ja`, `en` ou `pt` (o `name` do enum `DeckLanguage`).
- `leitura`: texto ou `null`.
- `revisoes[].cartao`: posição (base 0) do cartão em `cartoes`. Ids do banco não saem no arquivo; a importação cria ids novos.
- `revisoes[].data`: ISO 8601 em UTC (`DateTime.toUtc().toIso8601String()`).
- Datas de criação não saem no arquivo; a importação grava a hora da importação.

**Recusa na importação (EXP-03):** o arquivo inteiro é recusado, em transação, sem gravar nada, quando: não é JSON válido ou a raiz não é um objeto; `versao_formato` é diferente de `1`; `deck.nome` falta ou fica vazio depois de tirar os espaços; `deck.idioma` não é `ja`, `en` ou `pt`; algum cartão não tem `frente` ou `verso`, ou tem só espaços (mesma regra da CARD-02); `leitura` não é texto nem `null`; alguma revisão aponta para uma posição que não existe, `acertou` não é booleano ou `data` não é ISO 8601. O `RuleError` carrega um código e o motivo, que a T18 mostra como "Arquivo inválido: <motivo>".

**Nome na importação (EXP-04, EXP-05):** se o nome existe (mesma comparação da DECK-04: sem diferenciar maiúsculas e espaços nas pontas), tenta `<nome> (cópia)`, depois `<nome> (cópia 2)`, `(cópia 3)` e assim por diante.

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
|---|---|---|---|
| SQLite rodando no `flutter test` no Windows. A doc do drift diz que, a partir da 2.32 com sqlite3 3.x, o SQLite vem embutido. Não testei no seu PC. | T02 | Testes de banco não rodam | A T02 roda um teste real de banco no seu PC antes de qualquer outra tarefa |
| Bibliotecas e versões mudam | `pubspec.yaml` | Instruções da doc não batem com a versão instalada | Fixar as versões na T01 e conferir no `pub.dev` |
| Teclado de escrita à mão (CARD-05) não tem teste automático | — | Critério sem prova automática | Prova manual, registrada no `tasks.md` |

## Sources

- drift — plataformas suportadas: https://drift.simonbinder.eu/docs/platforms/
- drift_flutter: https://pub.dev/documentation/drift_flutter
- sqflite_common_ffi: https://pub.dev/documentation/sqflite_common_ffi/latest/
- file_picker (compatibilidade de `saveFile`): https://pub.dev/packages/file_picker
