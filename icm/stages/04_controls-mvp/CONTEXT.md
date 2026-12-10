# 04_controls-mvp - MVP-Controls als Shiny-Module

One job: Module für Geom (1 Layer, kuratiert), Aes, Labels und Theme-Basics bauen, die `spec` füllen.

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md` (Module-Vertrag), `../../_shared/decisions.md` (MVP)

Do NOT load: Import, Multi-Layer, Undo.

## Process
1. Stop, falls `03_app-shell/output/check.md` nicht `pass`.
2. `R/geom_catalog.R`: kuratierte Geoms v0.1 – point, line, col, bar, histogram, boxplot, violin, density, area, smooth, tile, text. Pro Geom: benötigte Aes + 2–4 wichtigste Parameter (z.B. size, alpha, bins, method) mit Default.
3. `mod_layer`: Geom-Dropdown, Parameter-Controls aus Katalog dynamisch (`renderUI`).
4. `mod_aes`: x, y, colour, fill, size, shape, group – Spalten-Dropdowns, "none" erlaubt, Pflicht-Aes je Geom markieren.
5. `mod_labels`: title, subtitle, caption, x, y.
6. `mod_theme`: Basis-Theme (grey, minimal, classic, bw, light, dark, void), base_size, legend.position, Gridlines an/aus, Achsentext-Winkel.
7. Codegen erweitern, falls Felder fehlen; Tests je Modul via `testServer`.
8. Grenzen: kein Scales/Facets/Coords, kein Expert-Modus (→ Stage 06).

## Outputs
- `R/geom_catalog.R`, `R/mod_layer.R`, `R/mod_aes.R`, `R/mod_labels.R`, `R/mod_theme.R`, Tests
- `output/report.md`
- `output/check.md`

## Check
Script: `devtools::test()` + `check()`. Dann User: Scatterplot mit Farbe, Titel, theme_minimal bauen; Code kopieren, in frischer Session ausführen → identischer Plot → `pass`.
