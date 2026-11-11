# 006 — Importar do Anki Design

**Spec**: `.specs/features/006-importar-anki/spec.md`
**Status**: Documento técnico, sem aprovação separada. O usuário aprovou as tarefas que saem dele

---

## Architecture Overview

Duas etapas separadas: ler o arquivo (sem tocar no banco do app) e gravar (em uma transação, depois de o usuário escolher os campos). Todas as regras ficam em `lib/domain/anki/`; a tela só mostra e chama.

```mermaid
flowchart LR
 F[Arquivo .apkg] --> R[ApkgReader]
 R --> C[AnkiCollection em memória]
 C --> UI[AnkiImportPage: campos e idioma]
 UI --> S[AnkiImportService.importWith]
 C --> S
 S --> DB[(AppDatabase, 1 transação)]
```

## Formatos do `.apkg`

Um `.apkg` é um zip. O reader escolhe o banco nesta ordem; a ordem importa porque, no formato atual, `collection.anki2` é só um aviso de uma nota pedindo para atualizar o Anki.

| Entrada no zip | Formato | Tipos de nota e decks |
|---|---|---|
| `collection.anki21b` | SQLite comprimido em zstd, schema 18 | Tabelas `notetypes`, `fields`, `decks`; `\x1f` separa subdecks |
| `collection.anki21` | SQLite | JSON em `col.models` e `col.decks`; `::` separa subdecks |
| `collection.anki2` | SQLite | Igual a `collection.anki21` |

Comum aos três: `notes(id, mid, flds)` com campos separados por `\x1f`; `cards(id, nid, did, ord)`; `revlog(id, cid, ease, type)`, em que `id` é a data em milissegundos e `type` 3 é deck filtrado.

Detalhes confirmados no arquivo do usuário:

- O zstd não traz o tamanho no cabeçalho.
- Colunas como `decks.name` e `fields.name` usam a collation `unicase`: o reader registra essa collation ao abrir o banco.
- A tabela `fields` tem linhas órfãs (16 das 21): a leitura filtra pelos tipos de nota que existem e têm notas.

Cloze: em `notetypes.config` (protobuf), o campo `kind` vem primeiro quando diferente do padrão, então cloze começa com os bytes `08 01`; no JSON antigo, `type` é 1. O arquivo do usuário confirma o caso normal (começa em `1a`). O caso cloze vem do formato conhecido do Anki, sem arquivo real para conferir: os testes usam um blob sintético.

## Components

| Componente | Local | Responsabilidade |
|---|---|---|
| `AnkiText.clean` | `lib/domain/anki/anki_text.dart` | Remove HTML, `[sound:.]` e `<img>`; decodifica entidades. Função pura |
| `AnkiCollection` e modelos | `lib/domain/anki/anki_collection.dart` | Dados lidos: tipos de nota, notas com caminho do deck e revisões do primeiro cartão |
| `ApkgReader.read(bytes)` | `lib/domain/anki/apkg_reader.dart` | Abre o zip, escolhe o banco, descomprime, lê para `AnkiCollection` em arquivo temporário e apaga o temporário |
| `AnkiImportService` | `lib/domain/anki/anki_import_service.dart` | `preview(collection)` e `importWith(collection, mapping, language)`, em uma transação |
| `AnkiImportPage` | `lib/ui/anki_import_page.dart` | Tela de campos e idioma, progresso e resultado |
| `DeckFiles.open` | `lib/ui/decks_page.dart` (modifica) | Devolve nome e bytes; `.apkg` abre a tela nova, `.json` segue como antes |

Regras:

- Mapeamento por tipo de nota. Sugestão: campos de ordem 0, 1 e 2.
- Decks: um por `did` com cartões, nome com " - " no lugar do separador, regra de "(cópia)" reaproveitada do `ImportService._freeName`, tornada pública.
- Cartões: inseridos por `notes.id` crescente, com `createdAt` = `notes.id` em milissegundos (SUB-05; a fila do dia já ordena por `createdAt` e `id`).
- Uma nota com vários cartões: vale o cartão de menor `ord`, para o deck e para as revisões (CONT-07, HIS-04).
- Revisões: `ease` 1 a 4 viram `Grade`; `type` 3 grava `isPractice`; `ease` 0 é ignorada. `reviewedAt` = `revlog.id`. A agenda sai do `Scheduler`, sem código novo (HIS-05).
- A leitura roda em `Isolate.run`, para a tela não travar (IMP-02).

## Pacotes

| Pacote | Versão | Uso |
|---|---|---|
| `archive` | 4.6.0 (MIT, Dart puro) | `ZipDecoder` e `ZstdDecoder` |
| `sqlite3` | 3.5.2 | Já vem com o drift; entra como dependência direta para abrir o banco do Anki e registrar `unicase` com `createCollation` |

Sem mudança no banco do app nem no formato de exportação.

## Error Handling

| Situação | Tratamento | O que o usuário vê |
|---|---|---|
| Não é zip, ou zip sem banco do Anki | `RuleError.invalidImport` com motivo novo | "Arquivo inválido: <motivo>" |
| Banco corrompido ou zstd inválido | Idem | Idem |
| Nenhuma nota importável | Idem | "Arquivo inválido: nenhum cartão para importar" |
| Erro na gravação | Transação desfeita | Mensagem de erro; nenhum dado muda |

## Tests

Os testes geram `.apkg` sintéticos em `test/support/apkg_fixture.dart`, com o `sqlite3` e o `ZstdEncoder`, nos três formatos. O arquivo do usuário não entra no repositório (conteúdo de terceiros): ele é usado só no walk final.

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
|---|---|---|---|
| `.apkg` com muita mídia, inteiro em memória | `ApkgReader` | Falta de memória em decks grandes no Android | A mídia nunca é descomprimida: só as entradas `collection.*` são lidas. O zip continua em memória; a spec aceita sem limite no MVP |
| `sqlite3` abrindo arquivo externo | `ApkgReader` | Banco malformado | Abertura em modo leitura em arquivo temporário; erro vira "Arquivo inválido" |
| Formato do Anki pode mudar | `ApkgReader` | Versões futuras não abrem | Versão desconhecida é recusada com motivo |
| Cloze sem arquivo real | `ApkgReader` | Cloze entrar como cartão comum | Teste com blob sintético, e notas com `{{c1::` também contam como cloze |
| Trocar `DeckFiles.open` de `String` para bytes | `lib/ui/decks_page.dart` | Testes da 001 mudam o simulador do seletor | Muda só a interface do simulador; asserções iguais |

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Biblioteca de zstd | `archive` | Dart puro, sem código nativo para compilar no Android e no Windows, e já cobre o zip |
| Ler e gravar em etapas separadas | Sim | O usuário escolhe os campos antes de qualquer gravação; cancelar não muda nada |

## Sources

- `archive` no pub.dev: https://pub.dev/packages/archive
- Inspeção de `All Decks.apkg`, registrada em `context.md`
