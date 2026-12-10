# 07_layers-generic - mehrere Layer, alle Geoms

One job: Spec auf beliebig viele Layer erweitern und alle ggplot2-Geoms verfügbar machen (Hybrid: kuratiert + generisch).

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md`, `R/geom_catalog.R`

Do NOT load: Undo.

## Process
1. Stop, falls `06_more-controls/output/check.md` nicht `pass`.
2. `mod_layer` mehrfach instanziierbar: Layer hinzufügen, löschen, Reihenfolge ändern; je Layer eigenes aes-Override.
3. Generischer Pfad: alle `geom_*`/`stat_*` aus `ls(asNamespace("ggplot2"))`; Parameter aus `formals()` + `Geom$default_aes`; Inputs nach Typ (numeric → numericInput, logical → checkbox, sonst textInput). Kuratierte Geoms behalten ihre schönen Controls. `jitter` kuratiert ergänzen (width, height, size, alpha; Import: `GeomPoint` + `PositionJitter`; Vorschau-PNG in `data-raw/geom_previews.R`).
4. Codegen + Import (Stage 05) auf mehrere Layer erweitern.
5. Tests: 3-Layer-Spec → Code → eval; jedes generische Geom erzeugt parse-baren Code.
6. Grenzen: keine Extension-Pakete (ggrepel etc.) → `later.md`.

## Outputs
- Erweiterte `mod_layer.R`, `geom_catalog.R`, `codegen.R`, `import.R`, Tests
- `output/report.md`, `output/check.md`

## Check
Script: `test()` + `check()`. Dann User: Boxplot + Jitter-Punkte + Text-Layer bauen → `pass`.
