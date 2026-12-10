# 05_ggplot-import – Bericht (2026-12-10)

## Gebaut
- `R/import.R`:
  - `.spec_from_ggplot(p, data_name)` – übersetzt in Spec, sammelt alles Nicht-Übersetzbare und meldet es in **einer** Warnung (sofort, `immediate. = TRUE`) plus Attribut `not_imported` für die App.
  - `.import_mapping()` – nur einfache Spaltenverweise (`aes(x = wt)`); Ausdrücke wie `factor(cyl)` → übersprungen. Quosure via `unclass()` gelesen (kein `rlang`-Import nötig).
  - `.import_layer()` / `.geom_name()` – Geom per Klassenpaar Geom+Stat (GeomBar+StatBin = histogram, GeomBar+StatCount = bar); Katalog-Parameter aus `aes_params/geom_params/stat_params`, Defaults → weggelassen; unbekannte feste Aes (`stroke = 2`) gemeldet.
  - `.import_theme()` – Basis-Theme = Kandidat mit wenigsten abweichenden Elementen (bei vollständigem Theme), Basisgröße aus `text$size`; Abweichungen `legend.position` und `panel.grid = element_blank()` übernommen, Rest gemeldet.
  - `.find_data_name()` – sucht Datenobjekt per `identical()` in der Aufrufer-Umgebung, dann in Beispieldaten, sonst `"data"`.
- `graphdesignR(p)` aktiviert; Fehler bei Plot ohne globale Daten.
- Start-Spec durch Runner/Server/UI gereicht: alle Module starten mit den Spec-Werten (Geom, Parameter-Slider, Aes, Theme, Labels).
- App zeigt nicht Importiertes als Benachrichtigung (bleibt bis geschlossen), über der Code-Leiste platziert.

## Übersetzt / nicht übersetzt
| Wird übernommen | Wird gemeldet |
|---|---|
| erster Layer (12 Katalog-Geoms) | weitere Layer |
| Katalog-Parameter (size, alpha, bins, method, …) | andere feste Aes (stroke, …) |
| Spaltenverweise in globalem/Layer-aes | Ausdrücke in aes (`factor(cyl)`) |
| title, subtitle, caption, x, y | andere Labels (colour, fill, …) |
| Basis-Theme + Größe, legend.position, panel.grid aus | übrige theme()-Elemente |
| – | Facets, Koordinatensystem ≠ cartesian, Scales, unbekannte Geoms (→ point) |

## Ergebnis
- `devtools::test()` 136 Erwartungen grün (Roundtrip aller 12 Geoms, Labels/Theme, Warnungen, Namenssuche, UI-Startwerte).
- `devtools::check()` 0/0/0.
- Ende-zu-Ende im Browser: `graphdesignR(p)` mit `my_cars`, size/alpha, `theme_bw(13)`, Legende unten, Titel → Code und Controls korrekt; Benachrichtigung listet `aes(colour = factor(cyl))`.

## Gefundene Fallen
- Warnung vor blockierendem `runApp()` wäre erst nach App-Ende erschienen → `immediate. = TRUE`.
- `CoordFlip` erbt von `CoordCartesian` → exakte Klasse prüfen.
