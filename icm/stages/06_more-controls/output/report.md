# 06_more-controls – Bericht

## Gebaut
- **Scales** (`R/mod_scales.R`, neuer Tab-Inhalt „Scales“):
  - colour/fill-Palette: ColorBrewer (16) + Viridis (5), Farbstreifen im Dropdown (selectize-Render-Hook `gdSwatch`, Hex aus ggplot2-eigenen Scales → keine neue Dependency).
  - `discrete`-Flag folgt dem gemappten Spaltentyp → `brewer`/`distiller` bzw. `viridis_d`/`viridis_c`.
  - x/y: Min/Max (`limits`, `NA` erlaubt), Log (`scale_x_log10()` bzw. `transform = "log10"`), Breaks als Text „Wert = Label“ pro Zeile.
  - Koordinaten: cartesian / flip / polar.
- **Facets** (`R/mod_facet.R`, unten im Aesthetics-Tab): none / wrap (eine Spalte) / grid (rows, cols), Achsen shared/free/free_x/free_y. Datensatzwechsel setzt Facet zurück; Render-Check meldet fehlende Facet-Spalten.
- **Theme**: `base_family` (sans/serif/mono + Freitext), Grid dreistufig (all / major / none), Panel- und Plot-Hintergrund. Winkel-Slider entfernt.
- **Labels**: neue Zeilen „x-axis ticks“/„y-axis ticks“ (`axis.text.x/y`) mit Size, Face, Colour, Font, Alignment, Angle (15°-Schritte; x-Ticks werden beim Drehen automatisch rechtsbündig). Zeile „Font“ für alle Labels.
- **Codegen**: Reihenfolge ggplot → Layer → Scales → Coord → Facet → labs → Theme. `label_style` in fester Element-Reihenfolge.
- **Import**: Scales (über `scale$call` bzw. Scale-Felder), Coord (Klasse), Facets (eine einfache Spalte pro Seite), Text-Elemente → `label_style` (nur vom Basis-Theme abweichende Felder; Farbnamen → Hex), `panel.grid.major+minor` blank → Grid none, Hintergründe, `labs(x = "")` → Label ausgeblendet. Nicht Lesbares (z.B. `name =` in Scales, `coord_radial`, Facet-Ausdrücke, Zoom-Limits) steht in der Warnung.

## Bugs gefunden und behoben
- Theme-Import verglich mit `all.equal()` – bei ggplot2-4-S7-Elementen immer `TRUE`, Textstile kamen nie an. Jetzt `identical()`.
- `observeEvent(spec()$data_name, …)` feuert bei jeder Spec-Änderung: setzte Facets sofort zurück und baute im Aesthetics-Tab bei jedem Klick alle Dropdowns neu. Jetzt nur bei echtem Wechsel.

## Dateien
`R/spec.R`, `R/codegen.R`, `R/import.R`, `R/mod_scales.R` (neu), `R/mod_facet.R` (neu), `R/mod_theme.R`, `R/mod_labels.R`, `R/mod_aes.R`, `R/app_ui.R`, `R/app_server.R`, `R/render_checks.R`, `R/ui_helpers.R`, `DESCRIPTION` (+ `grDevices`), Tests in `test-codegen.R`, `test-import.R`, `test-modules.R`.

## Offen / bewusst weggelassen
- **Simple/Expert-Toggle nicht gebaut** – User wollte direkt zu Stage 07 → `later.md`.
- Zoom (`coord_cartesian(xlim/ylim)`) weggelassen; Min/Max deckt das meist ab. Import meldet Zoom als nicht importiert.
- Jitter → Stage 07 (User-Abnahme zeigte: `geom_jitter` wurde still zu Punkten; dort mit Positions-Import beheben).
- Achsen-Breaks nur für stetige Achsen; Umbenennen diskreter Kategorien fehlt.
