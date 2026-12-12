# 10i_import-gaps - Raincloud-Lücken schließen

One job: Was der Raincloud-Import (2026-12-12) verliert, kommt an: feste Farben pro Layer, Boxplot-Breite, Grid pro Achse, versteckte Achsentitel.

## Inputs
- Working: `R/import.R`, `R/geom_catalog.R`, `R/mod_style.R`, `R/mod_axes.R`, `R/codegen.R`, Tests
- Reference: `../../_shared/later.md` (Raincloud-Einträge)

## Process
1. Stop, falls `10h_geom-picker/output/check.md` nicht `pass`.
2. Feste Füll-/Linienfarbe pro Layer (`fill = "#21908C"` ohne Spalte): Regler kommt in 10g ("Einzelfarbe"), hier Import von `aes_params` → Layer-Spec. Prüfen, ob 10g alles abdeckt.
3. Boxplot-Regler `width` im Katalog.
4. Import: `panel.grid.major.y`/`.minor.y` blank → Grid-Regler "vertical" (analog x → "horizontal").
5. Import: `scale_*_continuous(name = NULL)` → Achsentitel versteckt.

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün; Raincloud-Plot importieren → Code → gleiches Bild (Farben, Grid, Titel, Boxbreite) → `pass`.
