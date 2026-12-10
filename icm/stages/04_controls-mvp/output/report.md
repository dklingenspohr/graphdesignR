# 04_controls-mvp – Bericht (2026-12-10)

## Gebaut
- `R/geom_catalog.R`: 12 kuratierte Geoms (point, line, col, bar, histogram, boxplot, violin, density, area, smooth, tile, text) mit Pflicht-Aes und 1–3 Parametern; Control-Definitionen `.ctl_num/.ctl_select/.ctl_check`, `.build_ctl_input()`, `.ctl_value()` (Default → `NULL`).
- `R/mod_layer.R`: Geom-Auswahl, Parameter-Controls per `renderUI`; Geom-Wechsel setzt Parameter zurück; ein Observer pro Geom/Parameter.
- `R/mod_aes.R`: x, y, colour, fill, size, shape, group, label; Pflicht-Aes des Geoms mit `*` markiert; Spalten folgen dem Datensatz.
- `R/mod_labels.R`: title, subtitle, caption, x-, y-Achse.
- `R/mod_theme.R`: 8 Basis-Themes, Basis-Schriftgröße, Legendenposition, Gitterlinien an/aus, Winkel x-Achsenbeschriftung.
- `app_ui.R`/`app_server.R`: Module eingebunden, Layers-Panel standardmäßig offen. Dataset-Wechsel setzt nur Mappings zurück, Geom/Theme/Labels bleiben.
- Tests: `test-modules.R` (Katalog rendert jedes Geom, Default→NULL inkl. Integer-Fall, alle 4 Module per `testServer`), `test-app.R` angepasst.

## Bugs unterwegs gefunden
- **Lazy Evaluation in for-Schleife**: alle Param-Observer verglichen gegen den Default des letzten Katalog-Controls → `force(ctl)`.
- **Slider sendet Integer** (`1L`), `identical(1L, 1)` = FALSE → `alpha = 1L` im Code. Zahlen-Controls jetzt immer `as.numeric()`. Nur im echten Browser sichtbar, jetzt Regressionstest.
- `testServer` + `ignoreInit`: erster `setInputs` wird verschluckt → Tests rufen `session$flushReact()` vorab (wie der Browser-Startwert).

## Ergebnis
- `devtools::test()` grün, `devtools::check()` 0/0/0.
- Browser-Check (Edge headless): colour = cyl, Titel, theme_minimal → Plot und Code korrekt:
  ```r
  ggplot(mtcars, aes(x = mpg, y = cyl, colour = cyl)) +
    geom_point() +
    labs(title = "Fuel use") +
    theme_minimal()
  ```

## Runde 2 nach User-Feedback
1. Alle Slider mit −/+ Buttons (`.slider_steps()` in `R/ui_helpers.R`, JS `gdStep()` rastet auf Schrittgitter ein).
2. Bar/Histogram-Fehler (`stat_count()/stat_bin()` erlauben nicht x + y): Katalogfeld `drop = "y"` für bar, histogram, density; Geom-Wechsel entfernt y. Aes-Modul folgt jetzt generell `spec$mapping` (Vorarbeit für Import/Undo). Fehlermeldungen ohne ANSI-Farbcodes.
3. Sidebar-Toggle solide (`--bs-tertiary-bg`), `.sidebar` endet über dem Toggle (`margin-bottom`) – Inhalt und Scrollbar laufen nicht mehr dahinter.
4. Label-Styling: pro Label ausklappbares "Style" mit Größe, Farbe (natives `<input type=color>` + Reset), Schnitt, Ausrichtung → `theme(plot.title = element_text(...))`. Farbe nur als strikter Hex-Wert akzeptiert.
5. Tooltips (`bslib::tooltip`) auf allen 5 Kategorien und allen Controls; Texte zentral in `.help_texts()`.
- Pflicht-Stern bei Aes per Custom-Message statt `updateSelectInput(label =)` – letzteres hätte Tooltip zerstört.
- Bugs: numericInput sendet Integer (`size = 18L`) → `as.numeric`; Write-Tool wandelte `−` in echtes Zeichen → Check-WARNING, per Skript ersetzt.
- Browser-Check: 3× Plus → `size = 3`; Histogram → y weg aus Code und Menü, kein Fehler; Titel-Style → `element_text(size = 18, colour = "#cc3300")`; Tooltip erscheint bei Hover.

## Runde 3: verständliche Render-Fehler
- `R/render_checks.R`: `.render_problem()` prüft vor dem Rendern (Spalte fehlt im Datensatz → Pflicht-Aes fehlt → y bei x-only-Geom → numerische Spalte auf shape) und liefert einen Satz "Cannot render: ... <Hinweis>".
- `.explain_error()` übersetzt ggplot2-Fehler per Muster (missing aesthetics, x-or-y-only, continuous shape, discrete/continuous scale, object not found); Unbekanntes → ggplot2-Text ohne ANSI-Codes.
- Tests nutzen echte ggplot2-Fehler (`test-render.R`) – fängt Umformulierungen künftiger ggplot2-Versionen. Zwei Muster mussten an ggplot2 4.0.2-Wortlaut angepasst werden ("to the shape", "to a continuous scale").
- 78 Erwartungen grün, check 0/0/0.

## Runde 4: Label-Layout
- Jedes Label als umrandete Box; "Style ▾"-Toggle in der Kopfzeile neben dem Namen, Style-Optionen klappen innerhalb der Box auf.

## Für User-Abnahme
Scatterplot mit Farbe, Titel, theme_minimal bauen; Code kopieren, in frischer Session (`library(ggplot2)`) ausführen → identischer Plot.

## Offen
- UI folgt der Spec nur bei Datensatz-/Geom-Wechsel. Wenn Spec von außen gesetzt wird (Import Stage 05, Undo Stage 10), müssen Module ihre Inputs aus der Spec synchronisieren → dort lösen.
- Feste Farben (z.B. alle Punkte `steelblue`) noch nicht möglich – gehört zu Scales/Farben (Stage 08).
