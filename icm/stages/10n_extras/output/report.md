# 10n_extras - Bericht

## Umgesetzt
- "Theme as function" gebaut, nach Rückfrage wieder entfernt (User 2026-12-12: kaum Nutzen; `theme_set()` oder `p$theme` decken es ab).
- hline/vline: Position aus Zahl (Geom) oder Spalte (More options, "Lines at (column)"). `xintercept`/`yintercept` in `.aes_extra()`, nicht als Pflicht-Aes; Zahlenfeld nicht mehr rot-pflichtig. Ist eine Spalte gewählt, fällt die Zahl aus dem Code (sonst ggplot2-Warnung). Render-Check und `.layer_complete` akzeptieren beides.

## Check (Script)
`devtools::test()` grün; neue Tests: hline aus Spalte rendert eine Linie pro Wert, Zahl fällt weg, Hinweis wenn beides fehlt.
