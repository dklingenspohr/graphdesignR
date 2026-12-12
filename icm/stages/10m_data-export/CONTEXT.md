# 10m_data-export - Daten aus Environment, Export, Editor

One job: data.frames aus dem Global Environment wählbar; Plot als PDF/SVG; Code in den RStudio-Editor einfügen.

## Inputs
- Working: `R/app_ui.R`, `R/app_server.R`, `R/graphdesignR.R`, `DESCRIPTION`, Tests
- Reference: `../../_shared/rules.md` (CRAN: nichts in den Workspace schreiben)

## Process
1. Stop, falls `10l_axes-extras/output/check.md` nicht `pass`.
2. Daten-Picker listet zusätzlich data.frames aus `globalenv()` (nur lesen).
3. Save and Exit: PNG um PDF und SVG erweitern (gleiche Rohbytes-Mechanik, SVG über `svglite` falls vorhanden, sonst `grDevices::svg`).
4. Code-Panel: Knopf "Insert into editor" über `rstudioapi` (Suggests), nur sichtbar, wenn RStudio läuft.

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, `devtools::check()` 0/0/0. User: eigenes data.frame wählen, PDF speichern, Code einfügen → `pass`.
