# 10h_geom-picker - Geom-Auswahl neu

One job: Das Geom-Dropdown (43 Geoms in "Common"/"All ggplot2 geoms") wird eine Auswahl, die mehr Geoms verträgt: nach Zweck gruppiert, mit Suche und Vorschau.

## Inputs
- Working: `R/mod_layer.R`, `R/geom_catalog.R`, `R/ui_helpers.R`, `R/app_ui.R`, Tests
- Reference: `../../_shared/decisions.md` (UI / Verhalten), `../../_shared/later.md` (Rework Layer-Auswahl)

## Process
1. Stop, falls `10g_layers/output/check.md` nicht `pass`.
2. Katalog: jedes Geom bekommt einen Zweck (Verteilung, Zusammenhang, Vergleich, Zeit, Anteile, Referenz, Sonstiges) und ein Mini-Vorschaubild.
3. Auswahl im Geom-Menü: Gruppen nach Zweck, Suchfeld (Alltagsname + ggplot-Name), Klick wählt. Häufige Geoms zuerst.
4. Spec und Codegen bleiben unverändert (nur die Auswahl-UI ändert sich).

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Codegen gleicher Spec → gleicher Code, jedes Geom im Katalog hat einen Zweck. User: Geom per Suche und per Gruppe finden → `pass`.
