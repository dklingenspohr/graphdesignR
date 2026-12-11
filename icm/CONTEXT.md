# graphdesignR - the pipeline

Paketgerüst → Spec/Code-Kern → App-Hülle → Controls → Import → Ausbau → Doku → CRAN v0.1.0 (erster Release erst mit fertigem Design).

| Stage | Job | Check |
|---|---|---|
| `01_scaffold` | Paketgerüst, CRAN-sauber, leer | Script |
| `02_spec-codegen` | Spec-Liste → ggplot2-Code-String (nur Nicht-Defaults) | Script |
| `03_app-shell` | App-Layout, Daten, Plot-Vorschau, Code-Panel, Copy-Button | Script + User |
| `04_controls-mvp` | MVP-Controls: Geom (1 Layer, kuratiert), Aes, Labels, Theme-Basics | Script + User |
| `05_ggplot-import` | Bestehendes ggplot-Objekt → Spec | Script |
| `06_more-controls` | Scales/Farben, Facets, Coords, Fonts/Achsentext/Grid, Simple/Expert-Toggle | Script + User |
| `07_layers-generic` | Mehrere Layer + alle Geoms (Hybrid generisch) | Script + User |
| `08_undo-snapshots` | Undo/Redo + Varianten-Snapshots vergleichen | Script + User |
| `09_addin-docs` | roxygen-Doku, README, Beispiele (Addin gestrichen) | Script |
| `09b_geom-coverage` | 15 nicht nutzbare Geoms freischalten (Zusatz-Aes, Referenzlinien, Hinweis-Fix) | Script + User |
| `10_cran-check` | `R CMD check --as-cran` 0/0/0, Release v0.1.0 vorbereiten | Script + User |

Spätere Releases: `10_cran-check` erneut durchlaufen.

Jede Stage hält Inputs, Prozess, Output und Check in ihrem eigenen `CONTEXT.md`.

Factory: `_shared/decisions.md`, `_shared/architecture.md`, `_shared/rules.md`, `_shared/code-style.md` (gilt für jede Stage, die R-Code schreibt), `_shared/definition-of-done.md`, `_shared/later.md`.
Product: Paketcode in `R/`, `tests/`, `inst/`; je Stage `output/report.md` + `output/check.md`.

Status-Regel: Stage ist fertig, wenn `output/check.md` existiert und Zeile 1 `pass` lautet. Leerer Ordner zählt nicht.
