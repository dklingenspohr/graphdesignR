# 10l_axes-extras - Bericht

## Umgesetzt
- Zoom: Häkchen "Zoom only" unter Range (Spec `scales$x/y$zoom`). Codegen: Limits wandern aus `scale_*_continuous(limits)` nach `coord_cartesian(xlim, ylim)`, bei Swap nach `coord_flip(...)`; Polar ignoriert sie (coord_polar hat keine). Karte zeigt "zoom". Default bleibt Limits (gleiche Spec → gleicher Code).
- Kategorie-Namen: Tick marks "Custom…" auf einer Kategorie-Achse listet alle Kategorien als `wert = wert` vor; geänderte Zeilen → `scale_x_discrete(labels = c(f = "Front"))`. Unveränderte Liste schreibt nichts. Zahl/Datum-Achse wie bisher (Breaks).
- Render-Check: Kategorie-Namen auf jetzt numerischer Spalte → Hinweis statt ggplot2-Fehler.
- Import: `coord_cartesian/coord_flip(xlim, ylim)` → Range + Zoom only; `scale_x/y_discrete(labels = c(...))` → Kategorie-Namen.

## Check (Script)
`devtools::test()` grün; neue Tests: Zoom-Code (cartesian, flip), Boxplot-Mediane mit Zoom = ohne Limits, Kategorie-Namen-Code + gerenderte Labels, Parser, Render-Hinweis, Import-Rundlauf, Modul (Zoom-Häkchen, Liste ändern, Automatic löscht).

## Offen für User-Abnahme
Mit penguins: Inseln umbenennen (x = island), Boxplot body_mass zoomen ohne Statistik zu ändern.
