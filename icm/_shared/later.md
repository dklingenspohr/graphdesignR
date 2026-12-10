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
