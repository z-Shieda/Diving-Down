# 007-escrita-com-caneta Design

**Spec**: `.specs/features/007-escrita-com-caneta/spec.md`
**Status**: Draft

---

## Approach

Escolhida a abordagem A (dados pré-processados por script nosso, regras em Dart puro atrás de interfaces).

| | A. Pré-processado (escolhida) | B. SVG original do KanjiVG |
| --- | --- | --- |
| Dados | Script Python gera arquivos compactos: traços já amostrados em pontos, kanji e palavras em JSON | SVG de cada caractere no app, lido na hora |
| Tamanho | ~5 MB a mais | ~15 MB a mais |
| Pacote novo | Nenhum | Leitor de SVG |
| Escolha | | - |

Reconhecimento e tradução seguem o AD-013 (Google online primeiro, reserva offline).

---

## Architecture Overview

```mermaid
flowchart TD
 Pen[Quadro: Listener de ponteiro] -->|traço terminado| Gate[RecognitionGate: só o pedido mais novo vale]
 Gate --> FB[FallbackRecognizer]
 FB -->|com internet, até 3 s| G[GoogleHandwriting HTTP]
 FB -->|erro / tempo esgotado| Off[OfflineRecognizer em isolate]
 Off --> Lib[StrokeLibrary: assets/writing/strokes_v1.bin]
 FB --> Filt[CandidateFilter: só kanji e kana, 5 primeiros]
 Filt --> UI[Linha de candidatos]
 UI -->|toque| Sent[Sentence: acrescenta texto]
 UI -->|toque| Hist[WritingHistoryService: +1 por kanji]
 UI -->|toque| Info[KanjiInfo + blocos escondíveis]
 Sent --> Seg[Segmenter: palavra por palavra offline]
 Seg --> Dict[WordDictionary: words_v1.json + lições]
 Sent -->|Traduzir frase| Tr[GoogleTranslator HTTP, 10 s]
 Info --> Ord[Ordem dos traços: animação + PracticeSession]
 Ord --> Lib
 Hist --> DB[(drift v6: written_kanji, written_sentences)]
 Hist -->|Adicionar ao deck| Deck[DeckService/CardService: deck Kanji escritos]
```

Todas as regras que mudam o que o usuário vê (candidatos, filtro, ordem, contagem, busca, segmentação, julgamento do traço, passo "3 de 4", esconder/revelar) ficam em `lib/domain/writing/` e têm teste unitário; a UI só liga as peças.

---

## Code Reuse Analysis

### Existing Components to Leverage

| Component | Location | How to Use |
| --------- | -------- | ---------- |
| `Romaji.fromKana` | `lib/domain/lessons/romaji.dart` | Romaji das leituras on (katakana) e kun (já converte katakana) |
| `Speaker` | `lib/domain/speech/speaker.dart` | Botão de ouvir da tradução (INFO-05) |
| `ListenButtons` | `lib/ui/listen_buttons.dart` | Mesmo botão de ouvir das outras telas |
| `UrlOpener` / `openExternalUrl` | `lib/ui/app.dart`, `home_shell.dart` | "Abrir no Google Tradutor" (FRASE-16) |
| `ReadingSettings` (padrão) | `lib/ui/settings_page.dart` | Modelo do `WritingSettings` com `SharedPreferences` (HIDE-04) |
| `DeckService`, `CardService` | `lib/domain/deck_service.dart`, `card_service.dart` | Criar o deck "Kanji escritos" e acrescentar cartões (DECK-01/02) |
| Verso do cartão de kanji | `lib/domain/catalog/catalog.dart:66-76` | Extrair `kanjiCardBack(.)` e usar no catálogo e no deck do histórico (DECK-03) |
| `HomeShell` / `HomeTab` | `lib/ui/home_shell.dart` | Nova aba `HomeTab.writing` depois de Lições (NAV-01) |
| `LobbyActivities` | `lib/ui/lobby_activities.dart` | Novo atalho "Escrever" (NAV-02) |
| `PackSource.merge` / `CreditsPage` | `lib/ui/credits_page.dart` | Fontes do pacote de escrita entram nos Créditos (NAV-03) |
| Lições (PT) | `assets/lessons/pack_ja_v1.json`, `v2.json` | Significado em português no palavra por palavra (FRASE-04) |
| Migrações drift | `lib/data/database.dart`, `test/data/migration_v5_test.dart` | v5 → v6 com duas tabelas novas, teste no mesmo molde |
| Scripts de dados | `tool/lesson_pack/` | Mesmo jeito de baixar fora do repo e rodar com `-I` |

### Integration Points

| System | Integration Method |
| ------ | ------------------ |
| Google handwriting (`inputtools.google.com/request?ime=handwriting`) | POST JSON com os traços (x, y, t), `language: "ja"`, área de escrita; resposta `["SUCCESS", [[id, [candidatos.]]]]` (verificado em 2026-11-22) |
| Google Tradutor (`translate.googleapis.com/translate_a/single?client=gtx&sl=ja&tl=pt&dt=t&q=`) | GET; junta o 1º campo de cada trecho de `resposta[0]` (verificado em 2026-11-22) |
| Google Tradutor externo | `https://translate.google.com/?sl=ja&tl=pt&op=translate&text=<frase>` via `UrlOpener` |
| Banco | schema 5 → 6: `written_kanji`, `written_sentences` |
| Android | `INTERNET` no `AndroidManifest.xml` principal (hoje só existe `RECORD_AUDIO`) |

---

## Components

### Gerador de dados (build)

- **Purpose**: Gera os três arquivos de dados da escrita a partir de KanjiVG, KANJIDIC2 e JMdict.
- **Location**: `tool/writing_data/build_writing_data.py`, `tool/writing_data/meanings_pt_app.tsv`, `tool/writing_data/README.md`
- **Interfaces**: `py -3 -I build_writing_data.py --data <downloads fora do repo> --out <pasta>`
- **Saídas**:
 - `assets/writing/strokes_v1.bin`: por caractere, ponto de código, nº de traços e, por traço, pontos (x, y em 0-108, um byte cada) amostrados a cada ~2 unidades ao longo das curvas do KanjiVG, na ordem e sentido do KanjiVG.
 - `assets/writing/kanji_v1.json`: `fontes` + por kanji `on`, `kun` (com o ponto do okurigana), `pt` (lista), `pt_app` (bool), `en` (lista). Conjunto: Jōyō + jinmeiyō presentes no KanjiVG.
 - `assets/writing/words_v1.json`: `fontes` + palavras do JMdict com as marcas de frequência da 003: escrita, kana, até 3 significados em inglês.
 - `meanings_pt_app.tsv`: `kanji<TAB>inglês<TAB>português`, traduções feitas pelo agente para os kanji sem PT no KANJIDIC2; versionado para o usuário revisar.
- **Reuses**: download e cuidados de `tool/lesson_pack/build_pack.py`.

### StrokeLibrary

- **Purpose**: Lê `strokes_v1.bin` e entrega os traços de um caractere.
- **Location**: `lib/domain/writing/stroke_library.dart`
- **Interfaces**: `StrokeLibrary.parse(ByteData)`, `List<Stroke>? strokesOf(String char)`, `Iterable<String> get characters`

### OfflineRecognizer

- **Purpose**: Os 5 caracteres mais parecidos com a tinta, sem internet (REC-06 a REC-08).
- **Location**: `lib/domain/writing/offline_recognizer.dart`
- **Interfaces**: `List<String> recognize(Ink ink, {int limit = 5})`
- **Algoritmo**: normaliza a tinta e o modelo para a mesma caixa (mantendo a proporção); reamostra cada traço em 12 pontos; filtra modelos com nº de traços a até ±2 do escrito (alarga se não sobrar ninguém); custo = alinhamento por programação dinâmica entre as sequências de traços (pula traço com penalidade, tolera ordem trocada vizinha), somando distância de pontos e de direção; ordena pelo custo. Roda em `Isolate.run` para não travar o quadro.

### Reconhecimento online e reserva

- **Location**: `lib/domain/writing/recognizer.dart`, `lib/data/google_handwriting.dart`
- **Interfaces**:
 - `abstract class HandwritingRecognizer { Future<List<String>> recognize(Ink ink); }`
 - `GoogleHandwriting(HttpPost post)`: `HttpPost` é uma função injetada (teste usa falsa; app usa `dart:io HttpClient`).
 - `FallbackRecognizer(online, offline, {Duration timeout = 3s})` → `RecognitionResult(candidates, offline: bool)` (REC-10, REC-12).
 - `CandidateFilter.apply(List<String>)`: só textos de kanji/kana, sem repetir, 5 primeiros (REC-13).
 - `RecognitionGate`: número de sequência; resposta de pedido antigo é descartada (REC-14).

### KanjiDictionary e formatação

- **Location**: `lib/domain/writing/kanji_dictionary.dart`
- **Interfaces**: `KanjiInfo? lookup(String kanji)`; `KanjiInfo` com `onKana`, `kunKana` ("ひと(つ)"), `onRomaji`, `kunRomaji` ("hito(tsu)"), `meaningPt`, `meaningFromApp`, `meaningEn`; `firstReading` para o ouvir.
- **Reuses**: `Romaji.fromKana`.

### Segmenter e WordDictionary

- **Location**: `lib/domain/writing/segmenter.dart`, `lib/domain/writing/word_dictionary.dart`
- **Interfaces**: `List<WordPiece> split(String sentence)`; `WordPiece(surface, dictionaryForm, kana, romaji, meaning, meaningIsEnglish)`.
- **Regra**: a partir de cada posição, a maior sequência que casa com uma palavra (lições primeiro, depois JMdict), tentando também a forma do dicionário por regras de conjugação (-masu, -mashita, -masen, -te, -ta, -nai, -i/-ku/-katta/-kunai, verbos godan/ichidan e する/来る); sem palavra, o caractere sozinho com dados do kanji ou romaji do kana (FRASE-03 a FRASE-07).

### Translator

- **Location**: `lib/domain/writing/translator.dart`, `lib/data/google_translator.dart`
- **Interfaces**: `abstract class Translator { Future<String> translate(String ja); }`; `GoogleTranslator(HttpGet get, {timeout = 10s})`; `Uri externalTranslateUri(String ja)` (FRASE-08, FRASE-16, EDGE-04).

### StrokeOrder e PracticeSession

- **Location**: `lib/domain/writing/stroke_order.dart`, `lib/domain/writing/stroke_practice.dart`
- **Interfaces**:
 - `StrokeStepper(total)`: `next`, `previous`, `shown` e o texto "3 de 4" (ORD-03).
 - `PracticeSession(model)`: `PracticeVerdict judge(Stroke drawn)` → `correct`, `outOfOrder(n)`, `reversed`, `retry`; `errors`, `done` (ORD-05 a ORD-09). Casa um traço quando início, fim e forma reamostrada ficam abaixo de limites fixos na caixa 0-1; sentido invertido = casa com o traço virado.

### WritingHistoryService

- **Location**: `lib/domain/writing/writing_history_service.dart`
- **Interfaces**: `recordCandidate(String text, DateTime at)` (+1 por kanji, HIST-01); `Stream/Future<List<WrittenKanjiRow>> list({String query})` com busca sem acento e sem maiúsculas em caractere, kana, romaji e significado (HIST-02/03); `saveSentence(String, DateTime)` com deduplicação (FRASE-10); `sentences` (FRASE-12); `addAllToDeck` → número de cartões novos (DECK-01 a DECK-04).
- **Reuses**: `DeckService`, `CardService`, `kanjiCardBack`.

### WritingSettings

- **Location**: `lib/ui/settings_page.dart` (ao lado de `ReadingSettings`)
- **Interfaces**: `bool hideTranslations`, `set(bool)`; pref `flutter.writing_hide_translations` (HIDE-04).

### Telas

| Arquivo | O que mostra |
| --- | --- |
| `lib/ui/writing_page.dart` | Aba: linha da frase (Apagar, Limpar frase, Traduzir frase, tradução, Abrir no Google Tradutor), palavra por palavra, candidatos, aviso offline, quadro, Desfazer traço/Limpar; na barra: Esconder traduções e Histórico |
| `lib/ui/writing_canvas.dart` | `Listener` de ponteiro; espessura pela pressão quando `kind == stylus` e `pressureMax > pressureMin` (REC-03) |
| `lib/ui/hidden_block.dart` | Bloco coberto que revela ao tocar (HIDE-01/02) |
| `lib/ui/kanji_info_sheet.dart` | Tradução do caractere, marca "tradução do app" + inglês, ouvir, Ordem dos traços, kanji do candidato tocáveis (REC-15) |
| `lib/ui/stroke_order_page.dart` | Animação numerada, Repetir, Anterior/Próximo, Praticar, mensagens e "Pronto!" |
| `lib/ui/writing_history_page.dart` | Abas Kanji / Frases, busca, `ListView.builder` (EDGE-05), Adicionar ao deck, vazios |

---

## Data Models

```dart
// drift, schema 6
class WrittenKanji extends Table {
 TextColumn get kanji => text; // um caractere
 IntColumn get count => integer; // >= 1
 DateTimeColumn get lastWrittenAt => dateTime;
 @override
 Set<Column> get primaryKey => {kanji};
}

class WrittenSentences extends Table {
 IntColumn get id => integer.autoIncrement;
 TextColumn get body => text.unique; // a frase
 DateTimeColumn get savedAt => dateTime;
}

// domínio
class InkPoint { final double x, y; final int t; final double pressure; }
class Stroke { final List<InkPoint> points; }
class Ink { final List<Stroke> strokes; }
```

**Relationships**: sem chave estrangeira; o deck "Kanji escritos" é um deck comum, achado pelo nome.

---

## Error Handling Strategy

| Error Scenario | Handling | User Impact |
| -------------- | -------- | ----------- |
| Google handwriting sem rede, erro HTTP, resposta sem "SUCCESS" ou > 3 s | `FallbackRecognizer` usa o offline | Candidatos offline + "Sem internet: reconhecimento offline." |
| Resposta antiga chega depois da nova | `RecognitionGate` descarta | Nada muda |
| Tradução falha ou > 10 s | `Translator` lança; a tela mostra a mensagem | "Não foi possível traduzir agora. Confira a internet." + Abrir no Google Tradutor |
| Abrir o tradutor externo falha | `UrlOpener` devolve falso | "Não foi possível abrir o tradutor." |
| Kanji fora do conjunto | `lookup` devolve nulo | "Sem leitura e significado no app para este kanji." |
| Asset de dados ausente ou corrompido | Falha no teste de asset (CI), não em produção | - |

---

## Risks & Concerns

| Concern | Location (file:line) | Impact | Mitigation |
| ------- | -------------------- | ------ | ---------- |
| Serviços do Google sem contrato podem mudar | `lib/data/google_handwriting.dart`, `google_translator.dart` (novos) | Reconhecimento online ou tradução param | Reservas do AD-013; parser tolerante; testes com respostas gravadas reais |
| APK sem permissão de internet | `android/app/src/main/AndroidManifest.xml:3` | Online nunca funciona no APK release | Tarefa acrescenta `INTERNET`; walk no Android confere |
| Pressão da caneta no Flutter Windows não verificada | `lib/ui/writing_canvas.dart` (novo) | REC-03 pode não ter efeito na mesa | Critério é WHERE; walk com a mesa confere; sem pressão, grossura fixa |
| Precisão offline (REC-07 ≥ 99%, REC-08 ≥ 95%) | `offline_recognizer.dart` (novo) | Metas podem não bater de primeira | Teste de corpo inteiro (todos os 3.086 caracteres) roda o gate; ajuste de pesos dentro da tarefa |
| Tempo do offline com 3.086 modelos | idem | Quadro trava | Filtro por nº de traços + `Isolate.run`; teste de tempo no PC |
| Traduções do agente para ~1.250 significados | `tool/writing_data/meanings_pt_app.tsv` (novo) | Significado impreciso | Marca "tradução do app" + inglês junto (INFO-03); TSV revisável |
| Lobby da 014 ainda sem a verificação das telas fechada; o atalho novo muda a grade das atividades | `lib/ui/lobby_activities.dart:30-63` | Capturas da 014 deixam de bater | Fechar a 014 antes; atalho "Escrever" na última tarefa; no celular as atividades passam a 3 linhas (2, 2, 1) |
| Verso do cartão de kanji duplicado | `lib/domain/catalog/catalog.dart:66-76` | Formatos divergem | Extrair `kanjiCardBack` e usar nos dois |
| Migração v6 | `lib/data/database.dart:96` | Perda de dados se errar | `createTable` só; teste de migração no molde da v5 |

---

## Tech Decisions (only non-obvious ones)

| Decision | Choice | Rationale |
| -------- | ------ | --------- |
| HTTP | `dart:io HttpClient` atrás de funções injetadas | Sem pacote novo; testável com falsas |
| Formato dos traços | Binário próprio (bytes x,y em 0-108) | ~1,5 MB contra ~5 MB em JSON |
| Contagem do histórico | Por kanji, +1 por toque de candidato | Spec HIST-01 |
| Reconhecedor offline fora da thread da UI | `Isolate.run` | ~3.000 comparações por traço |
| Palavras das lições antes do JMdict | Mesma prioridade na segmentação | Português primeiro (FRASE-04) |
