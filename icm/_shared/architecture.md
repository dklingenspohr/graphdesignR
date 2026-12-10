# Architektur

## Kernidee: Spec → Code → eval

```
UI-Inputs ──► spec (R-Liste) ──► .spec_to_code(spec) ──► Code-String ──┬─► Code-Panel + Copy
                                                                       └─► eval(parse(text = code)) ──► renderPlot
ggplot-Objekt ──► .spec_from_ggplot(p) ──► spec   (Import, Stage 05)
```

Eine Wahrheit: `spec`. UI schreibt nur in `spec`, Plot und Code lesen nur aus `spec`.

## Spec-Format (v0.1, erweiterbar)

```r
spec <- list(
  data_name = "mtcars",                     # Symbol im generierten Code
  mapping   = list(x = "wt", y = "mpg"),    # global aes, Spaltennamen als String
  layers    = list(                         # beliebig viele; Reihenfolge = Zeichenreihenfolge
    list(geom = "point", mapping = list(), params = list(size = 2))
  ),
  labs      = list(title = NULL, subtitle = NULL, caption = NULL, x = NULL, y = NULL),
  theme     = list(base = "theme_grey", base_size = 11, base_family = "",
                   args = list()),          # args -> theme(...): legend, grid, Hintergründe
  label_style = list(),  # pro Label (title, subtitle, caption, x, y, x_ticks, y_ticks):
                         # size, colour, face, hjust, angle, family, hidden
  facet     = list(type = "none"),          # wrap: var | grid: rows, cols; scales = "free"...
  coord     = list(type = "cartesian"),     # flip / polar
  scales    = list()                        # colour/fill: palette = "brewer:Set2", discrete
                                            # x/y: limits, log, breaks, labels
)
```

Regeln:
- `NULL` oder Default-Wert ⇒ erscheint nicht im Code.
- Unberührtes Control speichert `NULL`, nie den Default-Wert: ggplot2 ≥ 4.0 leitet die meisten Aes-Defaults aus dem Theme ab (`from_theme()`), Codegen erkennt nur konstante Defaults.
- `theme()`-Elemente als Sprachobjekt speichern: `args = list(axis.text.x = quote(element_text(angle = 45)))`.
- Vorschau-Breite/-Höhe gehören **nicht** in `spec` (kein Teil des Codes).
- Neue Felder: immer mit Default in `.new_spec()`, sonst bricht Codegen.
- `labs(x = "")` gibt es in der Spec nicht: leer = `NULL` (auto); Ausblenden läuft über `label_style$x$hidden` (Import übersetzt `""` dorthin).
- Theme-Vergleiche mit `identical()`, nie `all.equal()`: ggplot2 ≥ 4.0-Elemente sind S7-Objekte, `all.equal()` hält sie immer für gleich.
- `observeEvent(spec()$feld, …)` feuert bei jeder Spec-Änderung, nicht nur bei Änderung von `feld` – auf echten Wechsel selbst prüfen.

## Dateien (Ziel)

| Datei | Inhalt |
|---|---|
| `R/graphdesignR.R` | exportierte `graphdesignR(x = NULL)`; erkennt data.frame vs. ggplot |
| `R/spec.R` | `.new_spec()`, `.spec_set()` Helfer |
| `R/codegen.R` | `.spec_to_code()`, Hilfen für Argument-Formatierung |
| `R/import.R` | `.spec_from_ggplot()` |
| `R/app_ui.R`, `R/app_server.R` | Gerüst, bslib-Layout |
| `R/mod_*.R` | ein Modul pro Accordion-Sektion (`mod_layer`, `mod_aes`, `mod_labels`, `mod_theme`, …) |
| `R/geom_catalog.R` | kuratierte Geom-Liste + Control-Definitionen |
| `R/addin.R`, `inst/rstudio/addins.dcf` | Addin |

Interne Funktionen tragen `.`-Präfix, Module heißen `.mod_<name>_ui/_server`, App = `.build_app_ui()` + `.app_server()` + `.run_app()` (siehe `code-style.md`).

## Module-Vertrag
- Jedes Modul: `.mod_x_ui(id)`, `.mod_x_server(id, spec)` wobei `spec` ein `reactiveVal` ist.
- Modul liest `spec()`, schreibt nur sein eigenes Teilfeld.
- Plot/Code im Hauptserver: `shiny::debounce(reactive(spec()), 300)`.

## Bewusste Vereinfachungen
- Copy-Button: inline JS `navigator.clipboard.writeText` – keine Dependency.
- Plot-Größe: `renderPlot(width = \() input$w, height = \() input$h)`.
- Eval-Umgebung: `new.env(parent = asNamespace("ggplot2"))` mit `data_name` → Daten gebunden.
