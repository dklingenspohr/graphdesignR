# Später-Liste

Nicht umsetzen ohne User-OK. Neues unten anhängen.

## Infrastruktur
- [ ] GitHub Actions R-CMD-check (multi-OS)
- [ ] pkgdown-Website
- [ ] Vignette "Getting started"
- [ ] Code-Coverage (covr + Badge)

## Tests
- [ ] vdiffr Snapshot-Tests der Plots
- [ ] shinytest2 End-to-End (skip_on_cran)

## Features
- [ ] Spec speichern/laden (JSON/RDS)
- [ ] Datei-Upload (CSV/XLSX/RDS)
- [ ] data.frames aus Global Environment wählbar
- [ ] Plot-Export (ggsave PNG/PDF/SVG)
- [ ] Code direkt in RStudio-Editor einfügen (rstudioapi)
- [ ] Theme als wiederverwendbare Funktion exportieren
- [ ] Pipe-Stil / styler-Formatierung als Code-Option
- [ ] Kontextuelle Controls (Klick auf Plot-Element)
- [ ] Mehrsprachige UI (DE)
- [ ] Simple/Expert-Toggle (aus Stage 06 verschoben): Simple = Kernoptionen, Expert = weitere `theme()`-Elemente (Ränder, Legendenrahmen …)
- [ ] Zoom per `coord_cartesian(xlim, ylim)` (ohne Daten zu verwerfen)
- [ ] Labels diskreter Achsen umbenennen (`scale_x_discrete(labels = c(GER = "Germany"))`)
- [ ] Daten-Ausdruck vor `ggplot()` (Spec `data_expr`, Freitext z.B. `subset(...)`), da ggplot gefilterte Pipe-Daten ohne Code speichert
- [ ] ggplot2-Warnungen in der App zeigen (boxplot/violin "forgot group?", raster auf Nicht-Gitter, col-Überlappung) – aus 09b
- [ ] y nach Wechsel bar/histogram/density → point automatisch zurücksetzen – aus 09b
- [ ] Default-Mapping bevorzugt Datumsspalte für x (economics, txhousing) – aus 09b
- [ ] bin_2d `bins`/`binwidth`-Controls (Default NULL wird vom generischen Builder übersprungen) – aus 09b
- [ ] xintercept/yintercept auch als Aes aus Spalten (jetzt nur Zahlenfeld) – aus 09b
- [ ] Eigenes "Colour by" pro Layer (übersteuert "Applies to") – aus Umbau 10, User 2026-12-11: vorerst nur Plot-Ebene
- [ ] Klick auf Text im Plot öffnet passendes Menü/Zeile (braucht Klick-Koordinaten → Theme-Element) – aus Design-Handoff 10
