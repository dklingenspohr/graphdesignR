# 08_undo-snapshots – Bericht

## Gebaut
- **Undo/Redo** (`.setup_history()` in `R/app_server.R`): ein Schritt pro beruhigter (debounced) Spec, max. 50 Schritte; neue Änderung nach Undo verwirft den Redo-Zweig. Buttons in einer Leiste über dem Plot, ausgegraut wenn nichts zu tun ist.
- **Varianten** (`.setup_variants()`): „Save variant“ speichert bis zu 4 Specs (älteste fällt raus), „Compare (n)“ öffnet ein Popup mit den Varianten nebeneinander; „Continue with this“ lädt eine, Papierkorb löscht. Nur für die Session.
- **Wiederherstellen** (`restore()`): setzt die Spec, baut die Sidebar-Tabs Aesthetics/Scales/Theme/Labels per `removeUI`/`insertUI` aus der Spec neu (`.section_contents()` – dieselbe Funktion wie beim Start), Layer-Karten und Label-Buttons zeichnen sich über `resync` neu, Datensatz-Picker folgt ohne Mapping-Reset.
- **Legende** (User-Wunsch während der Stage): Abschnitt „Legend“ im Layers-Tab unter den Layer-Karten, drei Karten im Layer-Stil: „Titles“ (Titel je colour/fill/size/shape → `labs()`, Stil über `legend.title`; Titelfeld nur sichtbar, wenn die Aesthetic global oder in einem Layer gemappt ist), „Entries“ (Stil über `legend.text`), „Placement“ (Position inkl. Hidden, Richtung). Theme- und Labels-Tab haben keine Legenden-Controls mehr. Import für alles.
- **Varianten-Popup**: Name zentriert über dem Plot, „Continue with this“ zentriert darunter, Papierkorb oben rechts.
- **Spec-Normalisierung**: Module entfernen Einträge statt `NULL`/`""` zu speichern (mapping, facet, scales, theme args, label_style, labs `""` → `NULL`). Nötig, damit neu aufgebaute Controls keine Schein-Änderungen erzeugen und Undo/Redo nicht zerbricht.

## Dateien
`R/app_server.R`, `R/app_ui.R`, `R/mod_labels.R`, `R/mod_layer.R`, `R/mod_facet.R`, `R/mod_theme.R`, `R/mod_scales.R`, `R/mod_aes.R`, `R/import.R`, `R/spec.R`, `R/ui_helpers.R`, Tests in `test-modules.R`.

## Offen / bewusst weggelassen
- Varianten ohne eigene Namen und ohne Speichern auf Platte (→ `later.md`: Spec speichern/laden).
- Kein Tastenkürzel Strg+Z (kollidiert mit Undo in Textfeldern).
