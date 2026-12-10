# 07_layers-generic – Bericht

## Gebaut
- **Mehrere Layer** (`R/mod_layer.R` neu geschrieben): Layer-Karten (Geom, Parameter, „Layer aesthetics“ als Override pro Layer), „Add layer“, nach oben/unten, löschen. Karten werden nur bei Formänderung des Stapels neu gebaut (Anzahl, Geoms, Daten, Umsortieren); die zuletzt bearbeitete Karte bleibt offen. Input-IDs tragen den Layer-Index (`g2`, `p2_jitter_width`, `a2_colour`), Observer entstehen einmal pro ID.
- **Alle Geoms** (`R/geom_catalog.R`): kuratiert (13, neu: `jitter` mit width/height/size/alpha) + generisch aus ggplot2 (`.generic_geoms()`, einmal pro Session gecacht): jedes `geom_*` außer map/sf/function/errorbarh/Aliasen. Controls aus den Formals mit einfachem Default (Zahl → Zahlenfeld, logisch → Checkbox, Text → Textfeld) plus alpha. Dropdown gruppiert: „Common“ / „All ggplot2 geoms“. Vorschaubild nur für kuratierte (`inst/www/geoms/jitter.png` neu).
- **Import**: alle Layer; Geom-Erkennung über Tabelle Geom-Klasse + Stat-Klasse (+ Position für jitter vs. point), `geom_bar(stat = "identity")` → col. Jitter-width/height aus dem Position-Objekt. Gemeldet statt still verworfen: abweichende Position (z.B. dodge), eigene Layer-Daten.
- Pflicht-Aes-Sternchen gelten für alle Layer.

## Bugs gefunden und behoben
- `geom_jitter` wurde beim Import still zu Punkten (Geom-Klasse ist `GeomPoint`).
- Leere Layer-Aesthetics schrieben `y = NULL` in die Layer-Mapping und überschrieben das globale `y` → „Boxplot needs y“. Jetzt wird der Eintrag entfernt; Render-Check ignoriert leere Overrides; unveränderte Specs werden nicht geschrieben.
- ggplot2 4 benennt `p$layers` → Import entfernt die Namen.

## Dateien
`R/mod_layer.R`, `R/geom_catalog.R`, `R/import.R`, `R/mod_aes.R`, `R/render_checks.R`, `R/app_ui.R`, `R/app_server.R`, `R/ui_helpers.R`, `data-raw/geom_previews.R`, `inst/www/geoms/jitter.png`, Tests in `test-modules.R`, `test-import.R`.

## Offen / bewusst weggelassen
- `stat_*()`-Funktionen nicht separat angeboten (decken sich mit Geoms); Positionen (dodge, stack, fill) haben noch keinen Control.
- Generische Geoms ohne Pflicht-Aes-Prüfung: ggplot2s eigene Fehlermeldung wird übersetzt angezeigt.
- Feste Farben pro Layer (z.B. alle Punkte `steelblue`) weiter offen.
