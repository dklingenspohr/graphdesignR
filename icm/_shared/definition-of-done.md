# Definition of Done

## Pro Stage
1. Job aus Stage-`CONTEXT.md` erfüllt, nicht mehr.
2. `devtools::test()` grün, `devtools::check()` ohne neue Errors/Warnings/Notes.
3. Neue Funktionen haben Tests (Logik) bzw. `testServer`-Test (Module).
4. `output/report.md`: was gebaut, welche Dateien, offene Punkte.
5. `output/check.md`: Zeile 1 `pass` oder `fail: <grund>`.
6. UI-Stage: User hat App gesehen und `pass` gegeben (in `check.md` vermerkt).

## v0.1.0 (CRAN-reif)
- `graphdesignR()` startet mit Beispieldaten, mit data.frame und mit ggplot-Objekt.
- Einsteiger baut Scatterplot mit Farbe, Titel, Theme in < 1 min ohne Code zu tippen.
- Kopierter Code in frischer R-Session (+ Daten) erzeugt identischen Plot.
- Addin startet App aus RStudio.
- Scales, Facets, Coords, mehrere Layer, Undo/Snapshots funktionieren (Stages 06–08 `pass`).
- `R CMD check --as-cran` 0/0/0 auf lokalem Windows + win-builder (devel).
