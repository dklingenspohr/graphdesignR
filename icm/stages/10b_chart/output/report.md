# 10b_chart - Bericht

## Ergebnis
Menü Chart nach Artboard NeuChart: jede Ebene ist eine Aufklappkarte (immer nur eine offen), darin Charttyp mit Vorschaubild + "Change", Spalten (X/Y fett, nur was der Charttyp braucht), Aussehen, "More options". "Active layer" gibt es nicht mehr. Darunter "Add layer" (gestrichelt) und "Split into panels".

## Änderungen
- `R/mod_layer.R` (neu aufgebaut, Dateiname bleibt – kein eigenes `mod_chart.R`, weniger Umbau): Karte pro Layer; Spalten-Selects `a<i>_<aes>`. Layer 1 schreibt `spec$mapping` (alle anderen erben), Layer 2+ ihr eigenes Mapping, leer = "(same as layer 1: displ)". Zusammenfassung zugeklappt: "X displ · Y hwy" bzw. "same X and Y as layer 1". Transparency (%) 0–100, intern `alpha = 1 − %/100`, 0 % schreibt nichts. Pflichtspalten: roter Rahmen solange leer, Hinweis nur bei Alternativen ("or X from"); keine "required"-Badges/Sterne mehr.
- `R/mod_aes.R`: nur noch Colour/Fill/Size/Shape by für den ganzen Plot, vorläufig im Menü Colours (ersetzt in 10c). Active-Layer-Logik, `.aes_label`, `.layer_choices`, `.aes_required`, `.aes_shown` entfernt.
- `R/mod_facet.R`: "Split by" (Standard "Don't split"); erst danach Layout (Wrap into rows / Side by side / Stacked), "Also split by", "Axes per panel". Spec-Form unverändert (wrap var / grid rows+cols), Hin- und Rückweg getestet.
- `R/app_server.R`, `R/app_ui.R`: `.setup_active_layer` + Auswahl entfernt; CSS für Karten, Spaltenraster, More options, Add layer.
- `R/ui_helpers.R`: `.more_options()`; `.with_tip(gg =)` hängt "In ggplot2: alpha." an den Tooltip; JS `gdChangeGeom()`, `gd-ui` setzt auch Text.
- `R/geom_catalog.R`: Anzeigenamen (Points, Trend line, Box plot, Bars (counts) …); `.build_ctl_input(title =)` für Alltagsnamen (Line width, Confidence band …).
- `R/render_checks.R`, `R/mod_legend.R`: Hinweise nennen "chart type" und das richtige Menü.
- Tests: Spalten pro Layer/Erben, Transparenz, Zusatzspalten je Charttyp, Split into panels.

## Checks
- `devtools::test()` grün; `devtools::check(--as-cran)` 0/0/0.
- Code-Regression: Codegen unverändert; alle bisherigen Codegen-/Import-Tests grün.
- Screenshots (headless Edge): zwei Layer, Accordion, Layer-2-Selects mit Erb-Eintrag, Split by drv → `facet_wrap(~drv)`.

## Bekannt / bewusst offen
- Imports mit Colour usw. nur in einem Layer bleiben im Code, sind aber erst ab 10c ("Applies to") wieder einstellbar.
- Doppelte IDs `legend-legend_colour/size` (Altbefund) → 10c.

## Offen
User-Check: zwei Layer getrennt einstellen ohne Active layer → `check.md` = `pass`.
