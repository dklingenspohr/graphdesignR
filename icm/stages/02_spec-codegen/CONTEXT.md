# 02_spec-codegen - Spec wird zu ggplot2-Code

One job: `.new_spec()` und `.spec_to_code(spec)` bauen; Code-String enthält nur Nicht-Defaults und ist parse-/eval-bar.

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md` (Spec-Format), `../../_shared/rules.md`

Do NOT load: Shiny-Code, Stages 03+.

## Process
1. Stop, falls `01_scaffold/output/check.md` nicht `pass`.
2. `R/spec.R`: `.new_spec(data_name = "mtcars")` mit allen Feldern aus `architecture.md` + Defaults.
3. `R/codegen.R`: `.spec_to_code(spec)` → character(1). Reihenfolge: `ggplot(data, aes())` + geom + labs + theme_base + theme().
4. Default-Unterdrückung: Argument gleich Default oder `NULL` → weglassen. Leere `labs()`/`theme()` → weglassen.
5. Werte sicher formatieren (`deparse()`/`encodeString()`), Spaltennamen mit Sonderzeichen in Backticks.
6. Tests: Minimal-Spec → erwarteter String; jeder Feldtyp einmal; `parse(text = code)` klappt; `eval` liefert `ggplot`-Objekt; Spaltenname mit Leerzeichen.
7. Grenzen: nur Felder aus v0.1 (1 Layer, aes, labs, theme). Facet/Coord/Scales als Felder vorhanden, aber Codegen erst Stage 06.

## Outputs
- `R/spec.R`, `R/codegen.R`, `tests/testthat/test-codegen.R`
- `output/report.md` mit 3 Beispiel-Specs + generiertem Code
- `output/check.md`

## Check
Script: `devtools::test()` grün und `devtools::check()` ohne neue Befunde.
