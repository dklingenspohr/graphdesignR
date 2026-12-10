# 09_addin-docs - Addin, Doku, README

One job: Paket vollständig dokumentieren. (RStudio-Addin auf User-Wunsch gestrichen.)

## Inputs
- Working: `R/`, `inst/`, `README.md`, `DESCRIPTION`, `NEWS.md`
- Reference: `../../_shared/rules.md` (CRAN-Doku-Regeln)

Do NOT load: Modul-Interna.

## Process
1. Stop, falls `08_undo-snapshots/output/check.md` nicht `pass`.
2. ~~Addin~~ – gestrichen (User: „benutzt so oder so niemand“).
3. roxygen für alle Exporte: `@param`, `@return`, `@examples` (`if (interactive())`). Interne Funktionen `@noRd`.
4. README: Zweck, Installation, 3 Aufrufe (`graphdesignR()`, `graphdesignR(mtcars)`, `graphdesignR(p)`).
5. `NEWS.md`: v0.1.0-Eintrag.
6. Grenzen: keine Vignette, kein pkgdown (→ `later.md`).

## Outputs
- `man/`, `README.md`, `NEWS.md`
- `output/report.md`, `output/check.md`

## Check
Script: `devtools::document()` ohne Warnung, `devtools::check()` 0/0/0.
