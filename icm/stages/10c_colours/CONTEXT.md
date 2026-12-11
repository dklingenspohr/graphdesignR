# 10c_colours - Menü 2 Colours & legend

One job: Farbspalte, Palette, Größe/Form nach Spalte und Legende in einem Menü.

## Inputs
- Working: `R/mod_aes.R` (Farb-Teil), `R/mod_scales.R` (Paletten), `R/mod_legend.R`, `R/codegen.R`, `R/spec.R`, `R/ui_helpers.R`, Tests
- Reference: `../../_shared/design-handoff-10.md` (Menü 2), `../../_shared/design-mockups/2_colours.png`

## Process
1. Stop, falls `10b_chart/output/check.md` nicht `pass`.
2. Helfer `.segmented()`, `.tile_picker()`.
3. `mod_colours.R`: Colour by (schreibt colour oder fill je Charttyp; "One colour" → Farbwähler), Paletten-Kacheln (Default, Soft/Set2, Strong/Dark2, Colour-blind safe/viridis; numerisch nur Verläufe), Applies to (abgewählter Layer → `layers[[i]]$mapping$colour = NULL`), Size by/Shape by unter More options, Legende (Show, Position-Segment, Title, Entry names → `scales$colour$labels`).
4. Codegen: Entry names als `labels =` in `scale_colour_*()`; Import liest sie zurück.

## Outputs
- `R/mod_colours.R`, geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Code-Regression, Entry names round-trip. User → `pass`.
