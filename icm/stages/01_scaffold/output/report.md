# 01_scaffold – Bericht (2026-12-10)

## Gebaut
- Name `graphdesignR` auf CRAN frei (Abgleich `available.packages()`, keine Treffer `^graphdesign`). Paket `available` nicht installiert.
- `usethis::create_package(".")` mit `usethis.allow_nested_project = TRUE` (`.git` ließ usethis Verschachtelung vermuten; Zielordner ist derselbe).
- `DESCRIPTION`: Title "Interactive Design of 'ggplot2' Graphics", Description nach CRAN-Regeln, `Authors@R` Dennis Klingenspohr [aut, cre, cph] + ORCID 0009-0000-7876-5634, `Depends: R (>= 4.1)`, `Imports: bslib, ggplot2, shiny`, `Suggests: testthat (>= 3.0.0)`, Version 0.0.0.9000.
- MIT-Lizenz (`LICENSE`, `LICENSE.md`), testthat 3, roxygen markdown, `NEWS.md`.
- `R/graphdesignR-package.R` im handcodeR-Stil (Header, Banner, nolint).
- `tests/testthat/test-package.R`: Smoke-Test, damit `R CMD check` Tests findet.

## Abweichungen / Hinweise
- Je ein `@importFrom` für bslib/ggplot2/shiny als Platzhalter gegen die NOTE "Imports not imported" – mit `# ponytail:` markiert, entfernen, sobald Stage 02–04 sie wirklich nutzt.
- `NEWS.md`-Überschrift mit Versionsnummer statt "(development version)", sonst NOTE "No news entries found".
- NOTE "unable to verify current time" ist Umgebung (kein Zeitserver erreichbar), nicht Paket → Check mit `_R_CHECK_SYSTEM_CLOCK_=FALSE`.
- Nebenbei (User-Wunsch): Code-Stil aus handcodeR v1.0.0 übernommen → `icm/_shared/code-style.md`; interne Funktionsnamen in Architektur und Stages auf `.`-Präfix umgestellt.

## Offen
- Nichts für diese Stage.
