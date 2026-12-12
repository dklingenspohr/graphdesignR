# 10o_ggdist - Geoms aus ggdist

One job: Geoms aus Fremdpaketen möglich machen, zuerst ggdist (`stat_halfeye` u.a.).

## Inputs
- Working: `R/geom_catalog.R`, `R/codegen.R`, `R/import.R`, `DESCRIPTION`, Tests
- Reference: `../10h_geom-picker/` (Auswahl muss mehr Geoms tragen)

## Process
1. Stop, falls `10n_extras/output/check.md` nicht `pass`.
2. Katalog kennt Paket pro Geom; ggdist in Suggests; nicht installiert → Geom ausgegraut mit `install.packages("ggdist")`-Hinweis.
3. Codegen: `library(ggdist)` vor `ggplot()`, nur wenn ein ggdist-Layer da ist.
4. Regler `adjust`, `width`, `.width`, `justification`. Import erkennt ggdist-Layer.

## Outputs
- geänderte Dateien, Tests (`skip_if_not_installed("ggdist")`); `output/report.md`, `output/check.md`

## Check
Script: Tests grün, `devtools::check()` 0/0/0 mit und ohne ggdist. User: Raincloud komplett in der App bauen → `pass`.
