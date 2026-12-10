# 08_more-controls - Scales, Facets, Coords, Expert-Modus

One job: Restliche Design-Bereiche ergänzen und Simple/Expert-Toggle einführen, damit nicht alles gleichzeitig sichtbar ist.

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md`, `../../_shared/decisions.md` (Zielgruppe, Design-Bereiche)

Do NOT load: Import-Interna, Undo.

## Process
1. Stop, falls `07_cran-check/output/check.md` (v0.1) nicht `pass`.
2. `mod_scales`: Farbpaletten (viridis via ggplot2-eigene `scale_*_viridis_*`, brewer), Achsenlimits, log10, Achsenbeschriftung.
3. `mod_facet`: none / wrap / grid, Variablen, `scales = "free"`.
4. `mod_coord`: cartesian / flip / polar, `xlim`/`ylim`-Zoom.
5. Codegen für facet/coord/scales; Tests.
6. Simple/Expert-Toggle: Simple zeigt Kernoptionen, Expert zusätzlich weitere `theme()`-Elemente (Fonts, Ränder, Legendenrahmen …). Zwei Varianten der Accordion-Anordnung kurz mit User ausprobieren, eine wählen.
7. Grenzen: kein Multi-Layer (→ 09).

## Outputs
- `R/mod_scales.R`, `R/mod_facet.R`, `R/mod_coord.R`, Erweiterungen in `codegen.R`, `mod_theme.R`, Tests
- `output/report.md` (inkl. gewählter Layout-Variante + Begründung)
- `output/check.md`

## Check
Script: `test()` + `check()`. Dann User: Facet-Plot mit Palette und gedrehten Koordinaten bauen, Expert-Modus durchklicken → `pass`.
