# 10f_style - Bericht

## Ergebnis

Menü 5 Style nach Handoff und Mockup `5_style.png`: Unter-Tabs Presets und Custom.

- **Presets:** Hinweis, Font (einmalig für alle Texte), 2 × 3 Kacheln Minimal, Classic, Grey (ggplot), Black & white, Light, Dark. Die Mini-Vorschau wird aus den Theme-Elementen selbst gezeichnet (Hintergrund, Gitter, Rahmen oder Achsenlinien, drei Punkte). Grey bleibt vorausgewählt.
- **Custom:** Info-Box „Starts from <Preset>. Changes here override it.“ + Reset; Zeilen Name | An/aus | Farbe | Zahl für alle 11 Zeilen der Handoff-Tabelle, dazu Both/Horizontal/Vertical unter den Gitterlinien. Startwerte kommen aus dem gewählten Preset plus bisherigen Änderungen (`calc_element`).
- **Code:** Preset als `theme_minimal()`, darunter `theme(...)` nur mit den Elementen, die in Custom wirklich geändert wurden.
- **Preset-Wechsel** nach Custom-Änderungen fragt „Keep your custom changes?“ (Keep / Discard).
- **Reset** entfernt nur Custom-Elemente; Legenden-Einstellungen aus Colours bleiben.
- **Import:** Ein geladener Plot mit z. B. `panel.border` oder `plot.margin` zeigt diese Werte in Custom, statt sie zu überspringen.

## Änderungen

- neu `R/mod_style.R` (ersetzt `R/mod_theme.R`, gelöscht): `.mod_style_ui`, `.mod_style_presets_ui`, `.preset_tile`, `.mod_style_server`, `.custom_rows`, `.custom_keys`, `.has_custom`, `.drop_custom`, `.built_theme`, `.row_value`, `.row_args`, `.grid_dir`, `.custom_table`; `.set_theme`/`.set_theme_arg` hierher verschoben.
- `R/app_ui.R`: Style-Menü mit Unter-Tab-Schalter außerhalb des Restore-Slots (Unter-Tab bleibt bei Undo erhalten), Slot `Style` für Font + Kacheln, Custom-Tabelle als Server-Output; CSS `.gd-subtabs`, `.gd-mini`, `.gd-custom-row`.
- `R/app_server.R`: `.mod_style_server("style", spec, resync)`.
- `R/import.R`: Custom-Elemente beim Import über ihre Zeile.
- `R/ui_helpers.R`: Tooltips theme.base/grid/panel_bg/plot_bg entfernt.
- `README.md`, `R/graphdesignR.R`: Tour auf die fünf Menüs umgeschrieben (README hatte noch die alten Tabs und „Active layer“).
- Tests: Style-Modul (Presets, Zeilen, unveränderte Startwerte schreiben nichts, Gitterrichtung, Keep/Discard, Reset, Rücklesen), Import von Custom-Elementen, angepasste App/Import-Tests.

## Checks

- `devtools::test()` grün.
- `devtools::check(--as-cran)` 0 errors / 0 warnings / 0 notes.
- Screenshot Presets, Custom, Keep-Dialog geprüft. Dabei gefunden und behoben: Beim ersten Anzeigen der Tabelle meldeten die Zahlenfelder ihre Startwerte und schalteten ausgeschaltete Zeilen ein (Frame, Axis lines, Tick marks). Test deckt das ab.

## Nachbesserungen (User 2026-12-11)

- Farbfelder ohne Rahmen, nur die Farbfläche (gilt für alle Farbfelder).
- Kein Ausgrauen der Sidebar beim Neuzeichnen (`.sidebar .recalculating`).
- Custom-Tabelle wurde bei jedem Klick neu gezeichnet (`reactive()` invalidiert auch bei gleichem Wert); schnelles Hin- und Herklicken bei Both/Horizontal/Vertical sprang dadurch zurück. Jetzt `reactiveVal`-Schlüssel, Tabelle nur bei Preset, Basisgröße, Reset, Undo. Im Browser mit schnellen Klicks geprüft.
- Aus- und wieder Einschalten einer Zeile (z. B. Whole plot) nahm die Standardfarbe (Weiß, unsichtbar) statt der gewählten; jede Zeile merkt sich jetzt Farbe und Stärke bis zum nächsten Neuzeichnen. Test deckt das ab.
- Legend box wirkt unabhängig (im Browser geprüft), aber nur mit Legende; Hinweis „Shows once the plot has a legend (Colours).“ unter der Zeile.
- Test `.layer_summary` an das neue Label „Y-Axis“ in `mod_layer.R` angepasst.

## Bekannt

- Die Tabelle zeigt geerbte Werte (z. B. Fine lines folgt Main lines) erst nach dem nächsten Neuzeichnen (Preset, Reset, Undo); beim Tippen wird bewusst nicht neu gezeichnet.
- Themes Line draw und Void (Import) haben keine Kachel; Custom zeigt dann den Funktionsnamen.
- Zahlenfelder zeigen das Dezimalkomma der Browser-Sprache.

## Abnahme (Handoff)

- [x] Fünf Tabs Chart, Colours, Axes, Text, Style.
- [x] Keine Controls namens Geom, Aesthetics, alpha, Facets, Breaks, Coordinates; ggplot-Name im Tooltip.
- [x] Jede Einstellung in genau einem Menü.
- [x] x-Achse komplett in einer Karte.
- [x] Farbspalte, Palette, Legende in Colours.
- [x] Kein „Active layer“.
- [x] Width/Height in der Toolbar.
- [x] Style mit Presets und Custom; Reset stellt das Preset wieder her.
- [x] Code-Regression über `test-codegen.R` grün.

## Offen

User-Check.
