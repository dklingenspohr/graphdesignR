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
Rangliste User 2026-12-12: "Jetzt"-Punkte sind Stages 10h–10o (`icm/CONTEXT.md`). Hier bleibt nur, was wartet.

- [ ] Spec speichern/laden (JSON/RDS) – warten, bis die Spec nach Stage 10 stabil ist (sonst alte Dateien migrieren)
- [ ] Datei-Upload (CSV/XLSX/RDS) – bedingt: braucht `data_expr` (read_*() vor `ggplot()`), readxl wäre neue Dependency
- [ ] Daten-Ausdruck vor `ggplot()` (Spec `data_expr`, Freitext z.B. `subset(...)`), da ggplot gefilterte Pipe-Daten ohne Code speichert – warten: Freitext wird ausgewertet, braucht Konzept für Sicherheit und Fehlermeldungen
- [ ] Simple/Expert-Toggle (aus Stage 06 verschoben): Simple = Kernoptionen, Expert = weitere `theme()`-Elemente – warten, bis alle Menüs fertig; Custom-Tabelle deckt Expert evtl. schon ab
- [ ] Klick auf Plot-Element/Text öffnet passendes Menü/Regler (braucht Klick-Koordinaten → Theme-Element) – warten: schwer, unzuverlässig
- [ ] Mehrsprachige UI (DE) – warten, bis UI-Texte stabil
- [ ] Pipe-Stil / styler-Formatierung als Code-Option – warten: kaum Nutzen, ändert erzeugten Code

Erledigt durch Planung: "Colour by" pro Layer ist Teil von Stage 10g (decisions.md 2026-12-12).
- [ ] Import meldet `geom_params` ohne Regler nicht (z.B. `outlier.shape = NA` fällt still weg) – aus 10i
