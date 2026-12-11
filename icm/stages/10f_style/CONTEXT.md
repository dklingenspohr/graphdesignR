# 10f_style - Menü 5 Style

One job: Unter-Tabs Presets (Kacheln mit Mini-Vorschau) und Custom (Tabelle An/aus · Farbe · Zahl pro Theme-Element).

## Inputs
- Working: `R/mod_theme.R`, `R/codegen.R`, `R/import.R`, `R/spec.R`, Tests
- Reference: `../../_shared/design-handoff-10.md` (Menü 5), `../../_shared/design-mockups/5_style.png`

## Process
1. Stop, falls `10e_text/output/check.md` nicht `pass`.
2. `mod_style.R`: Presets Minimal, Classic, Grey (ggplot, vorausgewählt – User 2026-12-11), Black & white, Light, Dark. Custom-Zeilen laut Handoff-Tabelle, Startwerte aus dem gewählten Preset; Reset; Preset-Wechsel nach Custom-Änderung fragt Keep/Discard.
3. Codegen: Preset + `theme(...)` nur mit geänderten Elementen.
4. Alte Tabs/Module entfernen, die nichts mehr anzeigen; README + roxygen `@section The app` (graphdesignR.R) auf die fünf Menüs umschreiben; Abnahme-Liste aus dem Handoff abhaken.

## Outputs
- `R/mod_style.R`, geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, `devtools::check()` 0/0/0, Code-Regression. User: Abnahme-Liste Handoff → `pass`.
