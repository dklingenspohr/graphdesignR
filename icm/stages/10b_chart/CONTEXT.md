# 10b_chart - Menü 1 Chart

One job: Layer als Aufklappkarten (Charttyp, Spalten, Aussehen, More options), "Active layer" entfernen, "Split into panels".

## Inputs
- Working: `R/mod_layer.R`, `R/mod_aes.R`, `R/mod_facet.R`, `R/app_ui.R`, `R/app_server.R`, `R/ui_helpers.R`, `R/geom_catalog.R`, Tests
- Reference: `../../_shared/design-handoff-10.md` (Menü 1, Wiederkehrende Controls), `../../_shared/design-mockups/1_chart.png`

## Process
1. Stop, falls `10a_shell/output/check.md` nicht `pass`.
2. Helfer in `ui_helpers.R`: `.card()`, `.more_options()`.
3. Neues `mod_chart.R` (aus mod_layer + Positions-Teil mod_aes + mod_facet): Karte pro Layer, nur eine offen; Charttyp-Knopf mit Vorschaubild + "Change" (bestehende Geom-Auswahl mit Hover); X/Y + Pflichtspalten, Rest unter More options (group, label, Zusatzspalten); Size, Transparency (%) (intern alpha = 1 − %/100), Shape. Neuer Layer zeigt "same X and Y as layer 1".
4. `geom_catalog.R`: Anzeigenamen (Points, Trend line …), Code-Namen bleiben.
5. Facets: "Split by" (Standard "Don't split"), Layout/freie Achsen erst nach Wahl.
6. `active_layer` + `.setup_active_layer` entfernen.

## Outputs
- `R/mod_chart.R`, geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Codegen-Regression (gleiche Spec → gleicher Code). User: zwei Layer getrennt eingestellt ohne Active layer → `pass`.
