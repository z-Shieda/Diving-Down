# LESSONS - auto-maintained by scripts/lessons.py

> Machine-owned. Do NOT hand-edit. Changes are overwritten on the next `lessons.py` write.
> Canonical state lives in `.specs/lessons.json`. Edit lessons only via the script.
> promote_threshold=2 distinct features · window_days=45 · quarantine_threshold=2

## Confirmed (load these at Plan/Checks)

Corroborated across multiple features. Safe to apply as guidance.

_none_

## Candidates (under observation - do NOT load as guidance yet)

Seen once or not yet corroborated. Tracked, not trusted.

### L-001 - Point a check that claims an exact on-screen message at the widget test that asserts that text
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 001-decks-e-cartoes
- evidence: verification.md F3 (test/ui)
- last seen: 2026-11-10T22:36:38Z

### L-002 - Prove a rule triggered by a user gesture with a widget test that performs the gesture
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 001-decks-e-cartoes
- evidence: verification.md F4 (test/ui)
- last seen: 2026-11-10T22:36:38Z

### L-003 - Prove full translation by comparing every value between languages, not only key parity
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/l10n` · harmful: 0
- features: 001-decks-e-cartoes
- evidence: verification.md F5 (test/l10n)
- last seen: 2026-11-10T22:36:38Z

### L-004 - Recompute day-dependent counts when the app resumes and at midnight
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/ui` · harmful: 0
- features: 002-repeticao-espacada
- evidence: verification.md C28/DAY-08 (lib/ui)
- last seen: 2026-11-11T00:29:23Z

### L-005 - Cap computed intervals so date arithmetic cannot overflow
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/domain` · harmful: 0
- features: 002-repeticao-espacada
- evidence: verification.md C18/SRS-07 (lib/domain)
- last seen: 2026-11-11T00:29:24Z

### L-006 - Enumerate every form and transient surface when a criterion names a class of screens
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 002-repeticao-espacada
- evidence: verification.md C5/THEME-05 (test/ui)
- last seen: 2026-11-11T00:29:24Z

### L-007 - Prove random ordering with an injected seed and the exact expected order
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 002-repeticao-espacada
- evidence: verification.md C25/DAY-05 (test/ui)
- last seen: 2026-11-11T00:29:24Z

### L-008 - Strip HTML comments and the contents of style and script blocks, not only tags
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/domain/anki` · harmful: 0
- features: 006-importar-anki
- evidence: verification.md CONT-01 comentário e style/script (lib/domain/anki)
- last seen: 2026-11-11T21:46:55Z

### L-009 - Decode the full named entity table, not a hand-picked subset
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/domain/anki` · harmful: 0
- features: 006-importar-anki
- evidence: verification.md CONT-02 entidades (lib/domain/anki)
- last seen: 2026-11-11T21:46:55Z

### L-010 - Scan markup with a quote-aware reader that falls back when a quote never closes
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/domain/anki` · harmful: 0
- features: 006-importar-anki
- evidence: verification.md CONT-03 img com apóstrofo (lib/domain/anki)
- last seen: 2026-11-11T21:46:56Z

### L-011 - Use at least two records when a criterion picks the first one
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 006-importar-anki
- evidence: verification.md C8/MAP-01 (test/ui)
- last seen: 2026-11-11T21:46:56Z

### L-012 - When a criterion names a convention such as typing romaji, fix the exact output for the ambiguous cases in the spec
- signal: `spec_precision_gap` · recurrence: 1 feature(s) · scope: `domain` · harmful: 0
- features: 003-licoes-guiadas
- evidence: READ-05 lib/domain/lessons/romaji.dart:33 (domain)
- last seen: 2026-11-12T00:52:10Z

### L-013 - When an action sends the app to the background, test that its feedback is on screen before the external call starts
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `ui` · harmful: 0
- features: 003-licoes-guiadas
- evidence: GEN-04 lib/ui/lessons_page.dart:138 (ui)
- last seen: 2026-11-12T00:52:10Z

### L-014 - A reading rule that applies to several screens needs a widget test on each screen that shows the reading
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `ui` · harmful: 0
- features: 003-licoes-guiadas
- evidence: READ-03 lib/ui/exercise_page.dart:104 (ui)
- last seen: 2026-11-12T00:52:10Z

### L-015 - Specify how the screen advances after feedback, by tap or by timer, and ask the user before building it
- signal: `spec_precision_gap` · recurrence: 1 feature(s) · scope: `ui` · harmful: 0
- features: 003-licoes-guiadas
- evidence: EXE-03/EXE-04 lib/ui/exercise_page.dart:42 (ui)
- last seen: 2026-11-12T00:52:10Z

### L-016 - When a criterion fixes an ordered list of content, assert the whole sequence, not its first item or a self-declared rank
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `assets` · harmful: 0
- features: 005-conteudo-pronto
- evidence: KANJI-01 test/assets/catalog_test.dart:94 (assets)
- last seen: 2026-11-13T01:33:53Z

### L-017 - An example in a criterion must be the real output, or the spec must say which rule picks it
- signal: `spec_precision_gap` · recurrence: 1 feature(s) · scope: `assets` · harmful: 0
- features: 005-conteudo-pronto
- evidence: KANJI-03 spec.md:107 (assets)
- last seen: 2026-11-13T01:33:53Z

### L-018 - When a rule applies to every item of a fixed set, check every item against an independent hand-written table
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `assets` · harmful: 0
- features: 005-conteudo-pronto
- evidence: KANA-03 test/assets/catalog_test.dart:63 (assets)
- last seen: 2026-11-13T01:33:53Z

### L-019 - Run the task's gate on the final tree right before each commit, never chained to an earlier green run: a lazy ListView in a screen stops building off-screen widgets and silently reddens earlier widget tests.
- signal: `gate_fail` · recurrence: 1 feature(s) · scope: `ui` · harmful: 0
- features: 008-aba-de-kana
- evidence: T11 lib/ui/kana_page.dart (ListView lazy) (ui)
- last seen: 2026-11-13T23:28:19Z

### L-020 - Treat a whitespace-only optional field as empty wherever its presence changes behaviour
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/domain` · harmful: 0
- features: 009-ouvir-a-pronuncia
- evidence: lib/domain/speech/speech_text.dart:20 (verification.md F1) (lib/domain)
- last seen: 2026-11-16T23:53:46Z

### L-021 - A script-detection rule for Japanese must cover halfwidth katakana U+FF66-FF9F
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/domain` · harmful: 0
- features: 009-ouvir-a-pronuncia
- evidence: lib/domain/speech/speech_text.dart:34 (verification.md F2) (lib/domain)
- last seen: 2026-11-16T23:53:46Z

### L-022 - The test a proof names must hold the whole criterion on its own; when the halves live in separate tests, merge them into one end-to-end test under the proof name
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test` · harmful: 0
- features: 009-ouvir-a-pronuncia
- evidence: C3, C10, C11 (verification.md F3) (test)
- last seen: 2026-11-16T23:53:46Z

### L-023 - Testes de tela que mostram conteúdo do dia (kanji do dia, data) passam um now fixo; DateTime.now real muda o layout e quebra o teste em outra data.
- signal: `gate_fail` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 007-escrita-com-caneta
- evidence: test/ui/lobby_review_test.dart (test/ui)
- last seen: 2026-11-22T18:11:15Z

### L-024 - Regras de casamento de traços (ordem, sentido) são testadas no conjunto inteiro de caracteres, não só num exemplo de traços longos e afastados.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `lib/domain/writing` · harmful: 0
- features: 007-escrita-com-caneta
- evidence: C40,C41 (lib/domain/writing)
- last seen: 2026-11-22T18:11:15Z

### L-025 - Regras de conjugação do segmentador testam cada verbo irregular em kana (来る/くる) e godan ambíguos (った/って), não só os exemplos da spec.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `lib/domain/writing` · harmful: 0
- features: 007-escrita-com-caneta
- evidence: C50 (lib/domain/writing)
- last seen: 2026-11-22T18:11:16Z

### L-026 - Critério que começa com um toque (WHEN toca X) é provado pelo toque ou pelo lançador com banco real, não pela regra pura com a lista montada à mão.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 011-exercicio-de-ouvir
- evidence: F1/F2 C1,C2 (test/ui)
- last seen: 2026-11-23T10:28:58Z

### L-027 - Teste de regra renomeado não pode conter, na mesma ordem, as palavras da linha de prova do check, senão a prova casa com o teste errado.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `tasks.md` · harmful: 0
- features: 011-exercicio-de-ouvir
- evidence: C2 proof line (tasks.md)
- last seen: 2026-11-23T10:28:58Z

### L-028 - Toda fala pedida pelo Speaker que o usuário precisa ouvir passa onFailure, inclusive a primeira falada pelo lançador antes de abrir a página.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/ui` · harmful: 0
- features: 011-exercicio-de-ouvir
- evidence: F4 EDGE-04 (lib/ui)
- last seen: 2026-11-23T10:28:59Z

### L-029 - A test for 'opens on screen X' must start on another screen, or it passes when X is already the default.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 012-estatisticas-e-lembrete
- evidence: C34 / test/ui/reminder_lifecycle_test.dart (test/ui)
- last seen: 2026-11-24T01:08:20Z

### L-030 - State that depends on 'studied today' must refresh on every study write (e.g. drift tableUpdates), not only on navigation or lifecycle events.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/ui` · harmful: 0
- features: 012-estatisticas-e-lembrete
- evidence: LEMB-08 / F3 (lib/ui)
- last seen: 2026-11-24T01:08:20Z

### L-031 - A notification-tap criterion covers both a cold start and an app already alive in the background; wire the plugin tap callback, not only the launch details.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/data` · harmful: 0
- features: 012-estatisticas-e-lembrete
- evidence: LEMB-09 / F1 (lib/data)
- last seen: 2026-11-24T01:08:20Z

### L-032 - Before adding a control to a list row, check the row still leaves the title tappable at 360-390 px; more than two trailing icons belong in a menu.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/ui` · harmful: 0
- features: 013-digitar-a-leitura
- evidence: DIG-19 / AD-014 (lib/ui)
- last seen: 2026-11-25T01:14:21Z

### L-033 - When a row of tiles grows, add a criterion that labels never break mid-word at the real desktop window sizes; tests at 800x600 with Ahem miss it.
- signal: `ac_gap` · recurrence: 1 feature(s) · scope: `lib/ui` · harmful: 0
- features: 013-digitar-a-leitura
- evidence: DIG-29 / walk (lib/ui)
- last seen: 2026-11-25T01:14:21Z

### L-034 - Text-input normalisers need tests with spaces inside and at the end, and with each spelling variant the spec names (e.g. Hepburn tch).
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `lib/domain/typing` · harmful: 0
- features: 013-digitar-a-leitura
- evidence: DIG-08 / F1, DIG-05 / F2 (lib/domain/typing)
- last seen: 2026-11-25T01:14:21Z

### L-035 - A layout criterion with two branches needs a test that exercises both branches and asserts the exact structure, not only the absence of the defect.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `test/ui` · harmful: 0
- features: 013-digitar-a-leitura
- evidence: C30 / F3 (test/ui)
- last seen: 2026-11-25T01:14:21Z

### L-036 - Speaker que chama processos: testar pedido novo e stop no meio da síntese e do start do tocador, com runner falso que espera um Completer.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `lib/data` · harmful: 0
- features: 015-versao-linux
- evidence: F1/F2 C11 C12 (lib/data)
- last seen: 2026-11-27T21:13:22Z

### L-037 - Texto vindo do import (Anki <br> vira \n) pode ter quebras de linha; toda saída para motor externo de voz precisa normalizar quebras.
- signal: `spec_precision_gap` · recurrence: 1 feature(s) · scope: `lib/data` · harmful: 0
- features: 015-versao-linux
- evidence: F3 LNX-43 (lib/data)
- last seen: 2026-11-27T21:13:22Z

### L-038 - Script que grava .desktop: testar caminho com espaço, % e $ e rodar desktop-file-validate no teste.
- signal: `weak_test` · recurrence: 1 feature(s) · scope: `tool/linux` · harmful: 0
- features: 015-versao-linux
- evidence: F5 C22 (tool/linux)
- last seen: 2026-11-27T21:13:22Z

### L-039 - check_proofs marca walk como pass com qualquer linha Walked, até 'none'; conferir o conteúdo do Walked antes de aceitar as provas de walk.
- signal: `gate_fail` · recurrence: 1 feature(s) · harmful: 0
- features: 015-versao-linux
- evidence: F6 proofs.md
- last seen: 2026-11-27T21:13:22Z

### L-040 - Entrega nova (pacote do Linux) precisa entrar no passo de publicação e ter check que confere o asset na Release.
- signal: `ac_gap` · recurrence: 1 feature(s) · harmful: 0
- features: 015-versao-linux
- evidence: F7 C29
- last seen: 2026-11-27T21:13:22Z

## Quarantined (failed when applied - ignore)

A confirmed lesson that recurred alongside failure. Kept for the maintainer to review.

_none_
