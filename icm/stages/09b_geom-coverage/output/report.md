# 09b_geom-coverage - Bericht

## Ergebnis
App-getriebener Re-Test (testServer, nur UI-Inputs): **43 von 43 Geoms renderbar** (vorher 28). Hinweise jetzt vollständig.

## Änderungen
- `R/geom_catalog.R`: generische Geoms bekommen `extra` (aus `required_aes` von Geom + Stat, gefiltert auf `.aes_extra()`), `drop = c("x","y")` bei `sample` (qq), Zahlenfelder für hline `yintercept`, vline `xintercept`, abline `slope`/`intercept` (`.ctl_numeric(NA)`), Selects statt Textfeld für bekannte Aufzählungen (direction, binaxis, stackdir, method, contour_var, outline.type, rule, size.unit) – nur wenn der Default in der Liste steht.
- `R/mod_aes.R`: `.aes_extra()` (ymin, ymax, xmin, xmax, xend, yend, z, sample, angle, radius) in `.aes_names()`; Selects in Wrapper-Div, per `gd-ui` nur sichtbar, wenn ein Layer des Ziels sie braucht oder sie noch gemappt sind (`.aes_shown()`).
- `R/mod_layer.R`: Geom-Wechsel entfernt Zusatz-Aes, die das neue Geom nicht braucht.
- `R/render_checks.R`: Umbrüche vor Regex zusammenfassen (Bug "needs ymin and."); Regeln für rect ("two of …") und fehlende Pakete; Vorab-Check hline/vline ohne Position.
- `R/ui_helpers.R`: Tooltips für neue Aes und Params.
- Tests: Zusatz-Aes-Geoms rendern, Referenzlinien, Sichtbarkeit/Drop beim Geom-Wechsel, umbrochene Fehlermeldungen.

## Checks
- `devtools::test()` grün; `devtools::check(args = "--as-cran")` 0/0/0.
- Browser (headless Edge, shinytest2): ymin-Feld versteckt → bei errorbar sichtbar → nach Wechsel zu point wieder versteckt; Code `aes(..., ymin = cty, ymax = hwy) + geom_errorbar()`.
- Nebenbefund (nicht aus 09b): shiny warnt über doppelte HTML-IDs `legend-legend_colour`, `legend-legend_size`.

## Offen
User-Check: errorbar auf eigenen Daten + hline per Zahl im Browser → dann `check.md` = `pass`.
