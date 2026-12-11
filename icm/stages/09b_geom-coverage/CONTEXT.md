# 09b_geom-coverage - möglichst viele Geoms nutzbar machen

One job: Die 15 Geoms, die laut Geom-Test (2026-12-11, `User Test/geom_status.md`) nicht über die App zum Rendern zu bringen sind, mit wenig Code nutzbar machen; Fehlerhinweise reparieren.

## Inputs
- Working: `R/mod_aes.R`, `R/geom_catalog.R`, `R/render_checks.R`, `R/mod_layer.R`, `tests/testthat/`
- Reference: `User Test/geom_status.md`, `../../_shared/architecture.md`

Do NOT load: Theme, Labels, Legend, Undo.

## Process
1. Stop, falls `09_addin-docs/output/check.md` nicht `pass`.
2. **Hinweis-Bug (render_checks.R):** In `.explain_error()` Zeilenumbrüche/Mehrfach-Leerzeichen vor dem Regex-Matching zu einem Leerzeichen zusammenfassen (sonst "needs ymin and."). Neue Regel für `requires two of the following aesthetics` (rect). Neue Regel für `there is no package called 'X'` → "install.packages('X')" (hexbin, quantreg, mgcv).
3. **Zusatz-Aesthetics (mod_aes.R + geom_catalog.R) – schaltet 11 Geoms frei:**
   - `.generic_geoms()` liest pro Geom `geom$required_aes` + `stat$required_aes` (Alternativen wie `ymin|xmin` aufsplitten) → Feld `extra` = alle Namen außerhalb von `.aes_names()`.
   - `.aes_names()` um `ymin, ymax, xmin, xmax, xend, yend, z, sample, angle, radius` erweitern. Diese Selects stehen in einem Wrapper-Div und sind per vorhandener `gd-ui`-Klassennachricht (`d-none`) nur sichtbar, wenn ein Layer im aktuellen Ziel (Plot bzw. aktiver Layer) sie in `extra` hat. Codegen/Spec sind schon generisch über Mapping-Namen – keine Änderung erwartet, prüfen.
   - Freigeschaltet: contour, contour_filled (z), crossbar, errorbar, linerange, pointrange, ribbon (ymin/ymax), rect (xmin/xmax/ymin/ymax), segment, curve (xend/yend), spoke (angle/radius), qq, qq_line (sample).
   - qq/qq_line: x/y beim Wechsel droppen wie bei bar/histogram (`drop = c("x","y")` auch für generische Geoms auswerten), sonst Konflikt mit `sample`.
4. **Referenzlinien (geom_catalog.R) – schaltet hline, vline, abline frei:** Kleine Override-Liste für Argumente ohne Default: `hline$yintercept`, `vline$xintercept`, `abline$slope`, `abline$intercept` als `.ctl_numeric(NA)` (NA-Default ⇒ jeder eingegebene Wert wird geschrieben, leer ⇒ NULL). `.render_problem()`: fehlt der Wert → "Enter yintercept in the layer card." Codegen `.drop_defaults` mit NA-Default prüfen.
5. **Text-Params → Selects (geom_catalog.R):** Eine Map `Parametername → erlaubte Werte` für bekannte Aufzählungen: `direction` (hv, vh, mid), `binaxis` (x, y), `stackdir` (up, down, center, centerwhole), `method` bei dotplot (dotdensity, histodot), `contour_var` (density, ndensity, count), `outline.type` (both, upper, lower, full), `rule` (evenodd, winding). Treffer → `.ctl_select`, Rest bleibt Textfeld. `rug$sides` bleibt Textfeld (beliebige Kombination).
6. **Tests:** (a) `.explain_error` mit umbrochener ggplot2-Meldung liefert vollständigen Aes-Namen. (b) Für jedes neu freigeschaltete Geom ein Spec mit passendem Mapping auf einem Test-data.frame (Spalten x, y, lo, hi, xe, ye, z-Gitter) → Code → `ggplot_build` ohne Fehler. (c) testServer: Wechsel auf errorbar blendet ymin/ymax ein. Danach Geom-Test aus `User Test/geom_status.md` wiederholen.

## Bewusst raus (→ `later.md`)
- Aes-Mapping für xintercept/yintercept aus Spalten (Param-Feld reicht).
- ggplot2-Warnungen in der App anzeigen (boxplot "forgot group?", raster auf Nicht-Gitter, col-Überlappung): braucht Warnungs-Kanal im Renderer.
- y automatisch zurücksetzen nach Wechsel bar/histogram/density → point.
- Default-Mapping bevorzugt Datumsspalten für x.
- bin_2d bins/binwidth-Controls (Default `NULL`, generischer Builder überspringt).
- map, sf*, function: bleiben ausgeschlossen (brauchen Geodaten/Funktionen, nicht per Spalte wählbar).

## Outputs
- Geänderte `R/mod_aes.R`, `R/geom_catalog.R`, `R/render_checks.R`, Tests
- Aktualisierte `User Test/geom_status.md`
- `output/report.md`, `output/check.md`

## Check
Script: `devtools::test()` + `devtools::check()` 0/0/0; Geom-Test erneut: Ziel: alle 43 Geoms über App-Controls renderbar. Dann User: errorbar auf eigenen Daten + hline per Zahl im Browser → `pass`.
