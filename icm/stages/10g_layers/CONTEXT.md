# 10g_layers - Layer-Menü und Layer-Auswahl

One job: Layer werden in einem eigenen Menü verwaltet und über einen Toolbar-Button ausgewählt; Geom und Colours bearbeiten nur den gewählten Layer.

## Inputs
- Working: `R/app_ui.R`, `R/app_server.R`, `R/mod_layer.R`, neues `R/mod_layers.R`, `R/mod_colours.R`, `R/spec.R`, `R/codegen.R`, `R/render_checks.R`, `R/ui_helpers.R`, Tests
- Reference: `../../_shared/decisions.md` (UI / Verhalten, 2026-12-12)

## Process
1. Spec: Layer bekommen `name` ("" = automatisch) und `hidden` (FALSE). Ausgeblendete Layer: Codegen schreibt `geom_blank()` (Achsen bleiben), Render-Checks prüfen nur Spalten.
2. Menü "Layer" ganz links: eine Zeile pro Layer (Griff, Vorschaubild, Namensfeld, Auge, Duplizieren, Löschen), Drag & Drop per HTML5, Klick wählt aus, "Add layer" unten.
3. Toolbar: Dropdown-Button zwischen Size und Save variant, zeigt gewählten Layer; ausgegraut in Axes, Text, Style.
4. Chart → "Geom": nur die Einstellungen des gewählten Layers (keine Aufklappkarten, kein Hoch/Runter/Löschen mehr).
5. Colours pro Layer: Colour by, Einzelfarbe, Size by, Shape by in der Layer-Mapping; "Applies to" entfällt. Palette, Titel, Entry names plotweit.
6. Facet nach Axes.

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Codegen gleicher Spec → gleicher Code (ausgeblendet = `geom_blank()`, Achsen unverändert). User: Layer umsortieren, ausblenden, duplizieren, umbenennen; zwei Layer getrennt färben → `pass`.
