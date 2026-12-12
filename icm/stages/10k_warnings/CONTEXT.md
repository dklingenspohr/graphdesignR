# 10k_warnings - ggplot2-Warnungen in der App

One job: Warnungen beim Rendern (boxplot/violin "forgot group?", raster auf Nicht-Gitter, col-Überlappung, entfernte Zeilen) erscheinen in der App statt nur in der Konsole.

## Inputs
- Working: `R/render_checks.R`, `R/app_server.R`, `R/app_ui.R`, Tests

## Process
1. Stop, falls `10j_small-fixes/output/check.md` nicht `pass`.
2. Renderer sammelt Warnungen (`withCallingHandlers`, `muffleWarning`).
3. Anzeige unter dem Plot, in Alltagssprache übersetzt wie `.explain_error()`; unbekannte Warnungen im Originaltext.

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Boxplot mit numerischem x zeigt Hinweis. User: Hinweis verständlich → `pass`.
