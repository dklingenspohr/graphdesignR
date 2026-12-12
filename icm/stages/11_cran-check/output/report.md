# 11_cran-check - Bericht

## Gemacht
- `devtools::check(args = "--as-cran")` auf sauberer Kopie (ohne fremde Dateien im Projektordner): 0/0/0. Lokal ohne CRAN-incoming-Prüfung, die "New submission"-NOTE kommt erst auf win-builder/CRAN.
- ASCII-Regel: zwei Gedankenstriche in Kommentaren (`codegen.R`, `spec.R`) ersetzt; `tools::showNonASCIIfile()` über `R/` leer.
- `spelling`: `Language: en-GB` in DESCRIPTION (UI schreibt britisch: colour), `inst/WORDLIST` (Esc, ORCID, RStudio, ggdist, ggplot) → keine Fehler.
- URLs (urlchecker braucht pandoc, fehlt; per curl): ORCID 200, `https://github.com/dklingenspohr/graphdesignR` **404** (Repo privat) in `inst/CITATION`.
- `.Rbuildignore`: `^Rplots\.pdf$` ergänzt.
- NEWS.md um Stages 10g-10o ergänzt. `cran-comments.md` angelegt.

## Blocker vor Einreichung (Stand nach User-Antwort 2026-12-12)
1. ~~Ordner "HS Free Speech ..." im Paketordner~~ - vom User gelöscht; `--as-cran` jetzt auch im echten Paketordner 0/0/0.
2. GitHub-URL 404 - User stellt Repo vor Einreichung öffentlich, URL bleibt.
3. ~~`10f_style/output/check.md` fehlt~~ - User-Abnahme nachgetragen (pass).
4. win-builder (devel) - macht User selbst (`devtools::check_win_devel()`), Ergebnis in `cran-comments.md` eintragen.

## Definition of Done v0.1.0
- [x] Start mit Beispieldaten, data.frame, ggplot-Objekt (test-app, test-import; User-Abnahmen 03/05).
- [ ] Einsteiger: Scatter mit Farbe, Titel, Theme < 1 min (nur User prüfbar).
- [x] Code in frischer Umgebung = gleicher Plot (`.eval_code` in leerer Umgebung, Tests; 10o: Code ohne library(ggdist) in frischer Sitzung).
- [x] Scales, Facets, Coords, Layer, Undo/Snapshots (Stages 06-08 pass).
- [ ] `--as-cran` 0/0/0 lokal [x], win-builder devel [ ] offen.
