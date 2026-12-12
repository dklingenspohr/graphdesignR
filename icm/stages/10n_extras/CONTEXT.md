# 10n_extras - niedrige Priorität

One job: Theme als Funktion exportieren; xintercept/yintercept aus Spalten.

## Inputs
- Working: `R/codegen.R`, `R/mod_style.R`, `R/mod_aes.R`, `R/geom_catalog.R`, Tests

## Process
1. Stop, falls `10m_data-export/output/check.md` nicht `pass`.
2. Code-Panel: Option "Theme as function" → `my_theme <- function() theme_x() + theme(...)`, Plot nutzt `+ my_theme()`.
3. hline/vline: Zahlenfeld oder Spalte (Aes `xintercept`/`yintercept`).

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, beide Code-Varianten rendern gleich → `pass`.
