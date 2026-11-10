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

## Quarantined (failed when applied - ignore)

A confirmed lesson that recurred alongside failure. Kept for the maintainer to review.

_none_
