# 01_scaffold - leeres CRAN-sauberes Paketgerüst

One job: Paketgerüst anlegen, das `R CMD check` ohne Befund besteht – noch ohne Features.

## Inputs
- Working: Repo-Root (`README.md`, `.Rbuildignore` existieren schon)
- Reference: `../../_shared/decisions.md` (Technik), `../../_shared/rules.md` (CRAN)

Do NOT load: `architecture.md`, andere Stages.

## Process
1. Stop, falls R/devtools/usethis nicht installiert – User fragen.
2. Prüfen, ob Name `graphdesignR` auf CRAN frei ist (`available::available()` falls da, sonst CRAN-Paketliste). Belegt → stop, User fragen.
3. `usethis::create_package(".", open = FALSE)` – bestehende `.Rbuildignore`-Einträge behalten.
4. DESCRIPTION: Title, Description (CRAN-Regeln), `Authors@R` (User nach Name/E-Mail fragen, nicht raten), `Depends: R (>= 4.1)`, `Imports: shiny, ggplot2, bslib`.
5. `usethis::use_mit_license()`, `usethis::use_testthat(3)`, `usethis::use_roxygen_md()`, `usethis::use_news_md()`.
6. Platzhalter `R/graphdesignR-package.R` (`"_PACKAGE"`), keine weiteren Funktionen.
7. Grenzen: kein CI, kein pkgdown (→ `later.md`).

## Outputs
- Paketdateien im Repo-Root
- `output/report.md` → was angelegt
- `output/check.md`

## Check
Script: `devtools::check()` → 0 errors / 0 warnings / 0 notes (außer "New submission"). Ergebnis in `output/check.md`.
