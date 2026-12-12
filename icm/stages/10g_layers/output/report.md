# 10g_layers - Bericht

## Umgesetzt
- Sechs Menüs: **Layer**, **Geom** (ex Chart), Colours, Axes, Text, Style.
- `R/mod_layers.R` (neu): Liste mit Zeile pro Layer (Griff, Vorschaubild, Namensfeld, Auge, Kopieren, Löschen), Klick wählt, Drag & Drop per HTML5 (kein neues Paket), "Add layer". Alle Zeilenaktionen laufen über ein Input `layers-act`.
- Toolbar: Dropdown `#gd-lpick` zwischen Size und Save variant, zeigt gewählten Layer mit Bild; ausgegraut (`gd-disabled`) in Axes, Text, Style. Ohne "Add layer".
- Gewählter Layer = `sel` (reactiveVal in `.app_server`), nicht in der Spec: Undo/Varianten ändern die Auswahl nicht, sie wird nur bei weniger Layern gekürzt.
- Geom zeigt nur den gewählten Layer (keine Aufklappkarten, Hoch/Runter/Löschen entfernt, `.move_layer` gelöscht). Hinweis, wenn der Layer ausgeblendet ist.
- Spec: Layer haben `name` ("" = "Layer 2: Points") und `hidden`. Ausgeblendete Layer werden `geom_blank()` mit gleicher Stat/Position und Stat-Params (`.fmt_hidden_layer`), damit die Achsen stehen bleiben; unvollständige fallen weg (`.layer_complete`). Render-Checks prüfen bei ihnen nur Spalten.
- Colours pro Layer: Colour by, Einzelfarbe, Size by, Shape by schreiben in die Layer-Mapping/-Params. Plotweite Zuordnung aus Import wandert beim ersten Edit in die Layer (`.own_legend_aes`). Palette, Titel, Entry names bleiben plotweit (`.sync_colour_scales`). "Applies to" entfällt (`.apply_colour`, `.colour_off` gelöscht).
- Facet nach Axes; Axes-Link "change in Geom"; Fehlertexte nennen Geom.
- README, Roxygen, Tooltips, `decisions.md`, `icm/CONTEXT.md` nachgezogen.

## Check (Script)
`devtools::test()` grün, inkl. neuer Tests: Layer-Liste (add, move, hide, name, dup, del, veraltete Zeile), Geom nur gewählter Layer, Colours folgen Auswahl, Toolbar-Pick im App-Server. JS per `node --check` geprüft, App startet.

## Offen für User-Abnahme
Layer umsortieren (Drag & Drop), ausblenden, duplizieren, umbenennen; zwei Layer getrennt färben; Button grau in Axes/Text/Style.

## Nachbesserung nach User-Test 2026-12-12
Alle 5 Punkte liefen. Befund: Points + Trendline, Points ausgeblendet → Achsen sprangen (Smooth hat eigenen Bereich). Fix: ausgeblendet = `geom_blank()` statt weglassen (Jitter ohne Position, sonst springt der Bereich zufällig). Test: y-Bereich mit ausgeblendetem Layer = mit sichtbarem.
