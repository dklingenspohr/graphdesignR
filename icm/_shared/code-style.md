# Code-Stil (übernommen aus handcodeR version_1.0.0)

Quelle: <https://github.com/liserman/handcodeR/tree/version_1.0.0>, `R/handcode.R`, `R/provide.R`. Verbindlich für alle Dateien in `R/`.

## Datei-Gerüst
```r
# graphdesignR <zweck der datei>
# Dennis Klingenspohr, 2026
# nolint start

<code>

# nolint end
```

## Sektions-Banner (80 Spalten, `#` an beiden Enden)
```r
# ============================================================================ #
# Spec To Code                                                                 #
# ---------------------------------------------------------------------------- #
# turns a spec list into a parseable ggplot2 code string                       #
# ============================================================================ #
```
- Überschrift Title Case (`&` erlaubt), Beschreibung eine Zeile, klein beginnend.
- Eine Leerzeile nach dem Banner. Sektionen nach Rolle: Input Validation, Server Setup, Data Preparation, App Shell Builder, … Helpers.

## Roxygen
- Reihenfolge: Titel, `#'`, Beschreibung, `@details`, `@param` (Signatur-Reihenfolge), `@return`, `@examples`, `@seealso`, `@export`.
- `@param`: Typ zuerst, dann Beschreibung, Default am Ende: `#' @param x Data frame or ggplot object. Default \code{NULL}.`
- Folgezeilen mit 3 Leerzeichen nach `#'` einrücken.
- Markup: `\code{}`, `\link{}`, `\enumerate{}`/`\item`; Beispiele in `if (interactive())`.
- Interne Helfer: nur `#' @noRd` direkt über der Funktion.

## Kommentare
- `# ` + Satz, der das **Warum**/den Vertrag erklärt, nicht das Was. Steht direkt über der Zeile.
- Längere Begründung als Block am Anfang des Funktionskörpers.
- Gern mit Anlass: `# CRAN policy: …`, `# Shared by both entry points: …`.
- `# ponytail:` für bewusste Abkürzungen bleibt erlaubt (gleiche Form).

## Code
- 2 Leerzeichen Einrückung; Folgeargumente unter offene Klammer ausrichten; `ui =`/`server =` auffüllen, damit `=` bündig.
- `<-` für Zuweisung, `=` für benannte Argumente.
- Immer explizit `shiny::`, `bslib::`, `ggplot2::`.
- Fehler: `stop("lowercase message ending with a period.")`, Guard-Klauseln einzeilig `if (...) stop(...)`, Prüfungen in eigenen `.check_*`-Funktionen.
- Eine Leerzeile zwischen Funktionen.

## Namen
- snake_case. Exportierte Funktionen ohne Präfix (`graphdesignR`). **Interne Helfer mit Punkt**.
- Präfixe nach Rolle: `.check_*` (Validierung), `.init_*` (State), `.setup_*` (Server-Verdrahtung), `.build_*_ui` (UI), `.<x>_server` (Server-Fabrik), `.run_*_app` (Start), `.make_*_handler`, `.prepare_*`.
- Shiny-Module: `.mod_<name>_ui(id)` / `.mod_<name>_server(id, spec)`.
- App-Aufbau: UI-Builder + Server-Fabrik (gibt `function(input, output, session)` zurück) + Runner (`shiny::runApp(shiny::shinyApp(ui = ..., server = ...))`).
