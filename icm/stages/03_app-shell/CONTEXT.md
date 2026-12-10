# 03_app-shell - App-Hülle mit Plot und Code

One job: `graphdesignR()` startet App mit Layout, Daten, Live-Plot, Code-Panel und Copy-Button – Controls noch minimal (nur x/y-Auswahl zum Testen).

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md` (Module-Vertrag, Vereinfachungen), `../../_shared/decisions.md` (UI/Verhalten, Daten rein)

Do NOT load: Geom-Katalog, Import, Stages 04+.

## Process
1. Stop, falls `02_spec-codegen/output/check.md` nicht `pass`.
2. `R/graphdesignR.R`: `graphdesignR(x = NULL)`. data.frame → `data_name` via `deparse(substitute(x))`; `NULL` → Beispieldaten-Dropdown (mtcars, iris, ggplot2::mpg, ggplot2::diamonds, ggplot2::economics). ggplot → `stop("not yet")` bis Stage 05.
3. `R/app_ui.R`: `bslib::page_sidebar`; Sidebar = `bslib::accordion` mit Panels Layers/Aes/Scales/Theme/Labels (leer erlaubt); Main = Plot-Karte (Breite/Höhe-Inputs) + Code-Karte (`verbatimTextOutput` + Copy-Button).
4. `R/app_server.R`: `spec <- reactiveVal(.new_spec(...))`, debounce 300 ms, `renderPlot` via eval des Codes, Fehler im Plot als lesbare Meldung statt Crash.
5. Copy-Button: inline JS `navigator.clipboard.writeText`.
6. `testServer`-Test: Spec ändern → Code-Output ändert sich.
7. Grenzen: keine echten Controls außer x/y.

## Outputs
- `R/graphdesignR.R`, `R/app_ui.R`, `R/app_server.R`, Tests
- `output/report.md` + Screenshot-Beschreibung, wie App zu starten ist
- `output/check.md`

## Check
Script: `devtools::test()` + `devtools::check()`. Dann User: `devtools::load_all(); graphdesignR()` und `graphdesignR(mtcars)` öffnen, Layout + Copy prüfen → `pass`/`fail` in `check.md`.
