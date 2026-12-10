# 05_ggplot-import - bestehender Plot wird zu Spec

One job: `.spec_from_ggplot(p)` – ggplot-Objekt so weit wie möglich in Spec übersetzen, damit `graphdesignR(p)` damit startet.

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md`, `R/geom_catalog.R`

Do NOT load: UI-Module außer `R/graphdesignR.R`.

## Process
1. Stop, falls `04_controls-mvp/output/check.md` nicht `pass`.
2. Übersetzen: `p$data` (Name über `deparse(substitute(p))`-Fallback "data"), `p$mapping` (nur einfache Spaltenverweise), erster Layer (`class(geom)` → Katalog-Name, `aes_params`/`geom_params` die im Katalog sind), `p$labels`, Theme nur als Nicht-Default-`theme()`-Args soweit einfach.
3. Nicht übersetzbares (Ausdrücke in aes, weitere Layer, unbekannte Geoms) → `warning()` mit Liste, nicht stillschweigend verwerfen.
4. `graphdesignR()` ggplot-Zweig aktivieren.
5. Tests: Roundtrip `spec → code → eval → spec_from_ggplot` ≈ Ausgangs-Spec für alle Katalog-Geoms.
6. Grenzen: Multi-Layer-Import erst Stage 07.

## Outputs
- `R/import.R`, `tests/testthat/test-import.R`
- `output/report.md` (Liste: was wird übersetzt, was nicht)
- `output/check.md`

## Check
Script: `devtools::test()` + `check()` grün.
