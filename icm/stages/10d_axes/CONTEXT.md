# 10d_axes - Menü 3 Axes

One job: Eine Aufklappkarte pro Achse mit Titel, Range, Log, Tick marks, Tick labels, Text style; darunter Swap/Polar.

## Inputs
- Working: `R/mod_scales.R` (x/y, coord), `R/mod_labels.R` (Achsenzeilen), Tests
- Reference: `../../_shared/design-handoff-10.md` (Menü 3), `../../_shared/design-mockups/3_axes.png`

## Process
1. Stop, falls `10c_colours/output/check.md` nicht `pass`.
2. `mod_axes.R`: Karten X/Y; Unterzeile "Shows <spalte> · change in Chart" (Link wechselt zu Chart); Tick labels: Straight 0°, Tilted 45°, Vertical 90°, Custom… (freier Winkel, User 2026-12-11); Zusammenfassung zugeklappt = Titel · Bereich · log.
3. Range ausgegraut bei freien Facet-Achsen; Swap → "now vertical".

## Outputs
- `R/mod_axes.R`, geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Code-Regression. User → `pass`.
