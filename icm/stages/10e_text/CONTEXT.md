# 10e_text - Menü 4 Text

One job: Title/Subtitle/Caption-Zeilen und "Font for all text" in einem Menü.

## Inputs
- Working: `R/mod_labels.R` (Titelzeilen), `R/mod_theme.R` (Schrift), Tests
- Reference: `../../_shared/design-handoff-10.md` (Menü 4), `../../_shared/design-mockups/4_text.png`

## Process
1. Stop, falls `10d_axes/output/check.md` nicht `pass`.
2. `mod_text.R`: LabelRows Title, Subtitle, Caption; Font (Default + installierte), Size (base_size, Hinweis "all text grows with it"); Info-Box "Axis titles are under Axes, the legend title under Colours." (Klick-auf-Text → later.md).

## Outputs
- `R/mod_text.R`, geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Code-Regression. User → `pass`.
