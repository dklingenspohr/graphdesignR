# Entscheidungen (aus Setup-Interview 2026-12-10)

Änderung nur mit User-Bestätigung. Jede Zeile = verbindlich.

## Produkt
- Problem: ggplot2-Code ändern → neu ausführen → anschauen ist langsam. App ersetzt Schleife durch Schaltflächen + Live-Vorschau.
- Zielgruppe: Einsteiger **und** Fortgeschrittene → später Simple/Expert-Toggle (Stage 06).
- UI-Sprache: Englisch.
- Paketname: `graphdesignR`. Lizenz: MIT. `Depends: R (>= 4.1)` (native Pipe `|>` und `\(x)` erlaubt).

## Daten rein
- `graphdesignR(data)` – data.frame-Argument.
- Eingebaute Beispieldaten (nur aus Base-R `datasets` + `ggplot2`, keine Extra-Dependency).
- Start entweder neu (`graphdesignR(df)`) oder mit bestehendem Plot (`graphdesignR(p)`, `p` = ggplot-Objekt).
- Nicht gewählt: Env-Auswahl, Datei-Upload.

## Ergebnis raus
- Nur ggplot2-Code. Ausgabe über **Copy-Button** (Zwischenablage).
- Nicht gewählt: Plot-Export, ggplot-Objekt zurückgeben, Theme-Export, Einfügen in Editor, Konsolen-Ausgabe.

## Laufzeit
- Shiny-App (Browser/Viewer). Kein RStudio-Addin (2026-12-10 gestrichen, User: wird nicht genutzt).

## Funktionsumfang (Gesamt)
- Alle ggplot2-Geoms, mehrere Layer, erweiterte Geoms.
- Geom-Controls: **Hybrid** – kuratierte Controls für ~15 häufige Geoms, Rest generisch aus ggplot2-Introspektion.
- Design-Bereiche: Aesthetics & Facets, Themes & `theme()`, Scales & Farben, Labels & Koordinaten. Nicht alles gleichzeitig sichtbar – Anordnung darf ausprobiert werden.
- Undo/Redo + Snapshots von Varianten vergleichen.

## Release (v0.1.0) – erst fertig designen
- Geändert 2026-12-10 (User): kein schlanker MVP-Release. Erst Ausbau (Scales/Facets/Coords, Multi-Layer, generische Geoms, Undo/Snapshots), dann Addin/Doku, dann erster CRAN-Release v0.1.0 mit vollem Umfang.
- Grundstock (Stages 01–05): 1 Layer, kuratierte Geoms, Aes, Labels, Theme-Basics, Code-Output, Copy, Import.

## UI / Verhalten
- ~~Layout: Icon-Tabs links (Layers, Aes, Scales, Theme, Labels)~~ – geändert 2026-12-11 (User, Design-Handoff `design-handoff-10.md`): **fünf Menüs nach Arbeitsablauf** Chart · Colours · Axes · Text · Style. Sidebar Standard 25 % der Seite (ohne Mindestbreite, User 2026-12-11), Plot rechts, Code darunter. Alltagswörter in der UI, ggplot-Namen nur in Tooltip und Code. "Active layer" entfällt (Layer-Aufklappkarten). Width/Height in die Toolbar über dem Plot.
- Umbau-Details (2026-12-11, User): Standard-Preset bleibt `theme_grey` (Code für neue Plots unverändert). "Colour by" nur auf Plot-Ebene + "Applies to"-Checkboxen; kein eigenes Colour by pro Layer. Tick-Beschriftung: 0°/45°/90° + "Custom…" mit freiem Winkel. Erzeugter Code bleibt für dieselbe Spec identisch.
- Rendering: live, debounce ~300 ms.
- Plot-Vorschau: Breite/Höhe einstellbar (damit Schriftgrößen realistisch).
- Code-Generierung: **Spec → Code-String → eval**. Angezeigter Code ist exakt, was gerendert wird.
- Code-Stil: nur Nicht-Default-Argumente erscheinen.

## Technik
- Plain package (usethis/devtools) + Shiny-Module. Kein golem/rhino.
- Imports: `shiny`, `ggplot2`, `bslib`. Alles andere `Suggests` (z.B. `rstudioapi`, `colourpicker`, `viridisLite`).
- Tests: `testthat` (Spec→Code, Code parse-/eval-bar) + `shiny::testServer` (Module). vdiffr/shinytest2 → `later.md`.
- Checks: Logik-Stages per Script (`devtools::test()`/`check()`), UI-Stages zusätzlich User-Abnahme.
- Beteiligte: User + Claude Code. `CLAUDE.md` = Pointer auf `AGENTS.md`.
- ICM-Workspace in `icm/`, per `.Rbuildignore` ausgeschlossen.
