# 02_spec-codegen – Bericht (2026-12-10)

## Gebaut
- `R/spec.R`: `.new_spec(data_name)`, `.new_layer(geom)` – volle Spec-Form laut `architecture.md`.
- `R/codegen.R`:
  - `.spec_to_code(spec)` → character(1), Teile mit `" +\n  "` verbunden.
  - Teil-Formatierer `.fmt_aes`, `.fmt_layer`, `.fmt_labs`, `.fmt_theme` (geben `character(0)` zurück, wenn leer).
  - Helfer `.fmt_args` (alles über `deparse1()`, auch Sprachobjekte), `.fmt_name` (Backticks für nicht-syntaktische Namen), `.drop_empty`, `.drop_defaults`, `.geom_defaults`.
  - `.eval_code(code, data, data_name)`: eval in eigener Umgebung mit ggplot2-Namespace als Parent – kein `library()`, kein Zugriff auf globalenv.
- `tests/testthat/test-codegen.R`: 8 Tests / 15 Erwartungen (Minimal-Spec, aes, Layer-Params, Layer-aes, labs, theme, parse+eval, nicht-syntaktische Namen).

## Beispiele (echte Ausgabe)

`.new_spec()`
```r
ggplot(mtcars) +
  geom_point()
```

mapping x/y/colour, `size = 3, alpha = NA`, Titel, theme_minimal
```r
ggplot(mtcars, aes(x = wt, y = mpg, colour = cyl)) +
  geom_point(size = 3) +
  labs(title = "Fuel use") +
  theme_minimal()
```

Histogramm, `base_size = 14`, theme-Args inkl. `quote(element_text(angle = 45))`
```r
ggplot(mpg) +
  geom_histogram(aes(x = hwy), bins = 20) +
  theme_grey(base_size = 14) +
  theme(legend.position = "bottom", axis.text.x = element_text(angle = 45))
```

## Entscheidungen
- **Default-Erkennung:** ggplot2 4.0.2 holt die meisten Aes-Defaults aus dem Theme (`from_theme()`). Generisch vergleichbar sind nur konstante Defaults (Formals wie `na.rm = FALSE`, `alpha = NA`). Daher Vertrag für Stage 04: Ein unberührtes Control speichert `NULL`, nicht den Default-Wert.
- **theme()-Elemente** werden als Sprachobjekt gespeichert (`quote(element_text(...))`) – ein Formatierungspfad für alles.
- Facet/Coord/Scales: Felder vorhanden, Codegen ignoriert sie bis Stage 08 (`# ponytail:`-Kommentar).

## Offen
- Spec-Validierung (`.check_spec`) bewusst weggelassen; unbekanntes Geom scheitert an `get()`. Ergänzen, wenn UI ungültige Specs erzeugen kann.
