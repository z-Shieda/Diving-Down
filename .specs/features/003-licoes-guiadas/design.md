# 003 — Lições guiadas Design

**Spec**: `.specs/features/003-licoes-guiadas/spec.md`
**Status**: Approved - 2026-11-11 - user: "Tudo aprovado. Pode fazer os subagentes, upe do github e ao final de tudo abra o programa que eu quero ver tudo que foi feito"

---

## Architecture Overview

As lições do pacote vêm de um arquivo JSON embutido no app (asset). As lições importadas e o progresso ficam no banco. Uma lição usa o mesmo formato nos dois casos. Todas as regras ficam em `lib/domain/lessons/`; as telas só mostram e chamam.

```mermaid
flowchart LR
  A[assets/lessons/pack_ja_v1.json] --> R[LessonRepository]
  DB[(AppDatabase v3)] --> R
  R --> UI[Telas: lista, apresentação, exercício]
  UI --> X[ExerciseSession]
  UI --> C[LessonCompletionService]
  C --> DB
  F[Arquivo de lição .json] --> I[LessonImportService] --> DB
  G[Gerar com Claude] --> P[LessonPrompts] --> CB[Área de transferência + claude.ai]
```

## Formato do arquivo de lição (versão 1)

O mesmo formato serve para o pacote, para o arquivo que o Claude gera e para a importação. O campo `tipo` separa lição de deck, então o botão Importar sabe o que fazer com cada `.json`.

```json
{
  "tipo": "licao",
  "versao_formato": 1,
  "titulo": "Lição 1 - Cumprimentos",
  "idioma": "ja",
  "palavras": [
    { "escrita": "今日", "kana": "きょう", "traducao": "hoje",
      "exemplo": "今日は暑いです。", "exemplo_traducao": "Hoje está quente." }
  ]
}
```

- `escrita`, `kana` e `traducao` são obrigatórios e não podem ficar vazios (LFILE-03). Sem kanji, `escrita` é igual a `kana` (WORD-02).
- `exemplo` e `exemplo_traducao` são opcionais: sem eles, a tela não mostra a frase.
- O romaji não vai no arquivo: o app calcula a partir do `kana` (READ-05).
- Recusas: não é JSON, `tipo` diferente de "licao", versão diferente de 1, título vazio, idioma diferente de "ja", lista de palavras vazia, palavra sem campo obrigatório.

## Pacote de conteúdo

- **Arquivo:** `assets/lessons/pack_ja_v1.json`, com 30 lições de 10 palavras, todas no formato acima, mais `pacote` e `fontes` na raiz.
- **Montagem:** um script em `tool/lesson_pack/` baixa o JMdict (`JMdict_e.gz`) e os arquivos do Tatoeba e escolhe as palavras pelas marcas de frequência do JMdict (`nf01` a `nf06`, `news1`, `ichi1`, `spec1`), incluindo expressões (`exp`). Ele também acha frases de exemplo em japonês com tradução para o português (`links.tar.bz2`). Os dados baixados ficam fora do git.
- **Traduções:** o JMdict só tem inglês. As traduções para o português e as traduções das frases sem português no Tatoeba são escritas na montagem, a partir dos significados em inglês, e revisadas por um teste de formato. A usuária confere uma amostra no walk.
- **Ordem:** das mais frequentes para as menos, em grupos de 10 com um título de tema quando o grupo tiver um (cumprimentos, números...); senão, "Lição N".
- **Licença:** o pacote é derivado do JMdict, então fica sob CC BY-SA 4.0, com atribuição ao EDRDG e ao Tatoeba (CC BY 2.0 FR). O código do app não muda de licença.
- **Atualização:** a licença do EDRDG pede dados atualizados. O script regenera o pacote a qualquer momento; o README do `tool/lesson_pack/` diz como.

## Components

| Componente | Local | Responsabilidade |
|---|---|---|
| `Romaji.fromKana` | `lib/domain/lessons/romaji.dart` | Kana para romaji no estilo de digitação: `っ` dobra a consoante, `ん` vira "n" (e "n'" antes de vogal, y ou な行), vogais longas ficam escritas ("ou", "ei"), katakana `ー` repete a vogal |
| `Lesson`, `LessonWord`, `LessonFile.parse` | `lib/domain/lessons/lesson_file.dart` | Modelo e leitura do formato, com motivos de recusa |
| `LessonRepository` | `lib/domain/lessons/lesson_repository.dart` | Lista ordenada: pacote primeiro, importadas depois; marca de concluída |
| `ExerciseSession` | `lib/domain/lessons/exercise_session.dart` | Ordem aleatória (`Random` injetado), 4 opções sem repetição, placar |
| `LessonCompletionService` | `lib/domain/lessons/lesson_completion_service.dart` | Cria o deck e os cartões, grava as revisões e a conclusão, em uma transação |
| `LessonImportService` | `lib/domain/lessons/lesson_import_service.dart` | Grava a lição importada, com a regra de "(cópia)" |
| `LessonPrompts` | `lib/domain/lessons/lesson_prompts.dart` | Os três prompts: regras e formato do arquivo |
| `ReadingSettings` | `lib/ui/settings_page.dart` (modifica) | "Mostrar romaji" e "Mostrar kana", guardados como o tema |
| Telas | `lib/ui/lessons_page.dart`, `lesson_page.dart`, `exercise_page.dart`, `credits_page.dart` | Lista, apresentação, exercício, créditos |
| Importar | `lib/ui/decks_page.dart` (modifica) | `.json` com `"tipo": "licao"` vai para a lição; os outros seguem como antes |

## Data Model (schema versão 3)

| Tabela | Colunas |
|---|---|
| `Lessons` (importadas) | `id`, `title`, `language`, `createdAt` |
| `LessonWords` | `id`, `lessonId` → `Lessons.id`, `position`, `writing`, `kana`, `translation`, `example` (nulo), `exampleTranslation` (nulo) |
| `CompletedLessons` | `lessonKey` (texto, chave), `completedAt` |

`lessonKey` é `pack:<n>` para o pacote e `imported:<id>` para as importadas. A migração 2→3 só cria tabelas e não toca nos dados existentes; o teste confere com um banco real no schema 2.

## Gerar com o Claude

- Copia o prompt com `Clipboard.setData` e abre `https://claude.ai/new` com `url_launcher` (pacote novo, versão fixa) em aplicativo externo. No Android, o sistema abre o app do Claude quando ele está instalado e trata o link.
- Não está confirmado se o link aceita o prompt preenchido. O plano é colar; se o walk mostrar que `?q=` funciona, entra como melhoria.
- Os prompts ficam em português, como constantes no domínio: são instruções para o Claude, não textos da interface. Cada prompt pede um arquivo `.json` para baixar, exatamente no formato da lição.

## Revisão (READ-06)

Na revisão, quando a leitura do cartão é só kana, a tela mostra também o romaji calculado, seguindo "Mostrar romaji". "Mostrar kana" desligado esconde a leitura e o romaji, revelados ao tocar.

## Error Handling

| Situação | Tratamento | O que a usuária vê |
|---|---|---|
| Arquivo de lição inválido | `RuleError.invalidImport` com motivo novo | "Arquivo inválido: <motivo>" |
| Claude não abre | O prompt continua copiado | "Não foi possível abrir o Claude. O prompt está copiado." |
| Asset do pacote ilegível | Falha de build: um teste lê o asset real | Não chega à usuária |

## Risks & Concerns

| Concern | Location | Impact | Mitigation |
|---|---|---|---|
| Tradução escrita na montagem pode ter erro | `assets/lessons/pack_ja_v1.json` | Palavra com tradução errada | Teste de formato; a usuária confere uma amostra no walk; o pacote é regenerável |
| Obrigação de atualização do EDRDG | `tool/lesson_pack/` | Licença | Script documentado para regenerar; créditos com links |
| Marcas de frequência do JMdict são aproximadas | Seleção do pacote | Ordem nem sempre ideal | Aceito: é a fonte aberta disponível |
| `url_launcher` no Windows e no Android | Botão do Claude | Link pode não abrir | GEN-05: o prompt fica copiado e a tela avisa |
| Migração para schema 3 | `lib/data/database.dart` | Perda de dados | Só cria tabelas; teste com banco real no schema 2 |

## Tech Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Pacote como asset, não no banco | Asset | Atualizar o pacote é trocar um arquivo; o banco guarda só o que é da usuária |
| Romaji calculado | Do kana | Um só jeito de romanizar, inclusive para lições do Claude e cartões antigos |
| Prompts em português, fora dos `.arb` | Constantes no domínio | São instruções para o Claude, com o formato do arquivo; traduzir mudaria a saída |

## Sources

- Licença EDRDG (JMdict, KANJIDIC): https://www.edrdg.org/edrdg/licence.html, CC BY-SA 4.0; app de celular precisa de tela de créditos
- JMdict: http://ftp.edrdg.org/pub/Nihongo/JMdict_e.gz; marcas de frequência na página do projeto JMdict no DokuWiki do EDRDG
- Tatoeba: https://tatoeba.org/en/downloads, CC BY 2.0 FR (parte em CC0); links em https://downloads.tatoeba.org/exports/links.tar.bz2
