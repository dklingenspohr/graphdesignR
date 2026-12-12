# 10j_small-fixes - kleine Bedienfehler aus 09b

One job: Drei kleine Lücken aus 09b schließen.

## Inputs
- Working: `R/mod_layer.R`, `R/mod_aes.R`, `R/geom_catalog.R`, `R/spec.R`, Tests
- Reference: `../09b_geom-coverage/CONTEXT.md` (Bewusst raus)

## Process
1. Stop, falls `10i_import-gaps/output/check.md` nicht `pass`.
2. y nach Wechsel bar/histogram/density → point automatisch wieder setzen (Default-Spalte).
3. Default-Mapping nimmt für x bevorzugt eine Datumsspalte (economics, txhousing).
4. bin_2d: Regler `bins`/`binwidth` (Default `NULL`, generischer Builder überspringt ihn heute).

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün (je ein Test pro Punkt) → `pass`.
