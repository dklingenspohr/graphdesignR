# 10_undo-snapshots - Ausprobieren ohne Angst

One job: Undo/Redo über Spec-Historie und Snapshots, mit denen man Varianten nebeneinander vergleicht.

## Inputs
- Working: `R/app_server.R`, `R/app_ui.R`, `tests/testthat/`
- Reference: `../../_shared/architecture.md`

Do NOT load: Geom-Katalog, Codegen-Interna.

## Process
1. Stop, falls `09_layers-generic/output/check.md` nicht `pass`.
2. Historie: Liste vergangener Specs (nach Debounce gepusht), Undo/Redo-Buttons; Obergrenze 50 Einträge (`# ponytail:` Kommentar).
3. Snapshots: "Save variant" speichert aktuelle Spec mit Name; Vergleichsansicht zeigt 2–4 Varianten als Plot-Raster; Klick auf Variante lädt sie.
4. Snapshots nur in der Session (Persistenz → `later.md`).
5. `testServer`-Tests: Undo stellt vorige Spec wieder her; Snapshot laden setzt Spec.
6. Danach Version auf 0.2.0, `NEWS.md` ergänzen, zurück zu `07_cran-check`.

## Outputs
- Erweiterte App-Dateien, Tests, `NEWS.md`
- `output/report.md`, `output/check.md`

## Check
Script: `test()` + `check()`. Dann User: 3 Varianten speichern, vergleichen, Undo nutzen → `pass`.
