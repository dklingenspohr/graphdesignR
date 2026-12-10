# Harte Regeln

## CRAN
- `R CMD check --as-cran`: 0 errors, 0 warnings, 0 notes (Ausnahme: "New submission").
- DESCRIPTION: Title in Title Case, ohne "R package"; Description beginnt nicht mit "This package"/Paketname; Software-Namen in einfachen Anführungszeichen (`'shiny'`, `'ggplot2'`); `Authors@R` mit `cph`/`cre`.
- Jede exportierte Funktion: roxygen mit `@return` (→ `\value`) und `@examples`. Interaktives in `if (interactive())`.
- Nichts in Home-/Arbeitsverzeichnis schreiben; nur `tempdir()`.
- Kein `print()`/`cat()` außer in print-Methoden; Meldungen via `message()`/`warning()`.
- `TRUE`/`FALSE` statt `T`/`F`. Kein `library()`/`require()` im Paketcode, `pkg::fun()` oder `@importFrom`.
- Suggests-Pakete nur hinter `requireNamespace("pkg", quietly = TRUE)` nutzen.
- Tests, die Browser/viel Zeit brauchen: `skip_on_cran()`.
- Kein `options()`/`par()` ändern ohne `on.exit()`-Restore.
- `.Rbuildignore` hält `icm/`, `AGENTS.md`, `CLAUDE.md`, `User Test/` raus.
- Code nur ASCII: Sonderzeichen in Strings als `\uXXXX`-Escape (Editor-Tools wandeln Escapes gern in echte Zeichen um → nach Schreiben `tools::showNonASCIIfile()` prüfen).

## Shiny/CSS
- CSS immer `shiny::tags$style(shiny::HTML(css))` – ohne `HTML()` wird `>` zu `&gt;` und Kind-Selektoren greifen still nicht.
- `plotOutput(..., fill = FALSE)` in bslib-Karten, sonst wird das PNG gestreckt und unscharf.
- UI-Änderungen per Screenshot prüfen: App im Hintergrund auf festem Port starten, `chromote` mit `CHROMOTE_CHROME` = Edge-Pfad; Prozess mit `taskkill /T /F` beenden (sonst läuft R-Kindprozess weiter).

## Code
- **Stil, Kommentare, Banner, Namen: `code-style.md` (handcodeR-Schema) – verbindlich.**
- Englisch: Bezeichner, UI-Texte, Kommentare, Doku.
- snake_case, interne Helfer mit `.`-Präfix. Native Pipe `|>`.
- Neue Dependency in `Imports` nur mit User-OK.
- Generierter Code muss immer `parse()`-bar sein – Test pflicht.
- Kleinste Lösung zuerst; Abkürzungen mit `# ponytail:` markieren.

## Arbeitsweise
- Eine Stage pro Durchlauf. Ideen außerhalb der Stage → `later.md`.
- Commits nur auf User-Wunsch.
