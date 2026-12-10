# 07_cran-check - Release-Prüfung für CRAN

One job: Paket so prüfen, dass Einreichung ohne Rückfragen durchgeht; Einreichung macht der User.

## Inputs
- Working: ganzes Paket
- Reference: `../../_shared/rules.md`, `../../_shared/definition-of-done.md` (Abschnitt v0.1.0 bzw. v0.2.0)

Do NOT load: `icm/stages/*` außer dieser.

## Process
1. Stop, falls vorherige Stage (06 bzw. 10) nicht `pass`.
2. `devtools::check(args = "--as-cran")` lokal.
3. `devtools::spell_check()`, `urlchecker::url_check()` (falls installiert).
4. `devtools::check_win_devel()` – nur nach User-OK (sendet an win-builder, Mail an Maintainer).
5. `cran-comments.md` anlegen/aktualisieren (Test-Umgebungen, Ergebnis, "New submission").
6. Definition-of-Done-Liste Punkt für Punkt abhaken.
7. Grenzen: kein `devtools::release()`/`submit_cran()` – macht User selbst.

## Outputs
- `cran-comments.md`
- `output/report.md` (Check-Logs-Zusammenfassung, DoD-Liste)
- `output/check.md`

## Check
Script: alle Checks 0/0/0. Dann User: DoD-Liste gelesen, Einreichung freigegeben → `pass`.
