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
- ~~Nicht gewählt: Env-Auswahl, Datei-Upload.~~ - geändert 2026-12-12 (User, Rangliste): data.frames aus `globalenv()` wählbar (nur lesen, Stage 10m). Datei-Upload weiter nicht (braucht `data_expr`).

## Ergebnis raus
- ggplot2-Code über ~~**Show Code**~~ **Code and console-errors** sichtbar (umbenannt 2026-12-12, User, Stage 10k); ggplot2-Warnungen stehen übersetzt nur dort unter dem Code, Zähler-Badge auf der Leiste. ~~**Save** in `globalenv()`~~ – geändert 2026-12-11 (User): CRAN verbietet Schreiben in den Workspace. **Save and Exit as ggplot / PNG** (zwei Knöpfe, User 2026-12-11; Fenster schließen = ggplot) beendet die App; PNG kommt als Rohbytes (Klasse `graphdesignR_png`, Vorschaugröße mit doppelter Pixeldichte, speichern mit `writeBin(as.vector(p), "plot.png")`; Klasse verhindert Byte-Ausgabe in der Konsole). Als ggplot gibt `graphdesignR()` den Plot sichtbar zurück (`p <- graphdesignR(mtcars)`); ohne Zuweisung wird er gezeichnet, Meldung nennt `p <- .Last.value` (User 2026-12-11: niemand soll seinen Plot verlieren). Der zurückgegebene Plot enthält nur die genutzten Spalten (User 2026-12-11: ESS 11,9 GB → 13 MB; kleiner als gerenderter gtable und weiter editierbar).
- ~~Nicht gewählt: Plot-Export, Theme-Export, Einfügen in Editor, Konsolen-Ausgabe.~~ - geändert 2026-12-12 (User, Rangliste): Export SVG zusätzlich zu PNG (PDF gestrichen 2026-12-12, User: nicht nötig), ~~Code in RStudio-Editor (`rstudioapi`, Suggests)~~ wieder gestrichen 2026-12-12 (User: nicht nötig, Kopieren aus dem Code-Feld reicht); ~~Theme als Funktion in 10n~~ gebaut und wieder gestrichen 2026-12-12 (User: kaum Nutzen; `theme_set()` bzw. `p$theme` reichen). Konsolen-Ausgabe weiter nicht.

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
- ~~Layout: Icon-Tabs links (Layers, Aes, Scales, Theme, Labels)~~ – geändert 2026-12-11 (User, Design-Handoff `design-handoff-10.md`): **fünf Menüs nach Arbeitsablauf** Chart, Colours, Axes, Text, Style. Sidebar Standard 25 % der Seite (ohne Mindestbreite, User 2026-12-11), Plot rechts, Code darunter. Alltagswörter in der UI, ggplot-Namen nur in Tooltip und Code. "Active layer" entfällt (Layer-Aufklappkarten). Width/Height in die Toolbar über dem Plot.
- Umbau-Details (2026-12-11, User): Standard-Preset bleibt `theme_grey` (Code für neue Plots unverändert). ~~"Colour by" nur auf Plot-Ebene + "Applies to"-Checkboxen~~ - geändert 2026-12-12 (Stage 10g): Colour by, Size by, Shape by und Einzelfarbe **pro Layer**; Palette, Legendentitel und Entry names bleiben plotweit (eine Scale pro Aes). Tick-Beschriftung: 0°/45°/90° + "Custom…" mit freiem Winkel. Erzeugter Code bleibt für dieselbe Spec identisch.
- Layer-Auswahl (User 2026-12-12, Stage 10g): **sechs Menüs** Layer, Geom (ex Chart), Colours, Axes, Text, Style. Layer-Menü: Liste mit Drag & Drop, Ein-/Ausblenden, Duplizieren, Umbenennen, Löschen, Add layer. Länglicher Layer-Button (Dropdown ohne Add) in der Plot-Toolbar zwischen Size und Save variant; er bestimmt, welchen Layer Geom und Colours bearbeiten, und ist in Axes, Text, Style ausgegraut (plotweit). Facet zieht nach Axes. ~~Ausgeblendete Layer fehlen im Code.~~ Geändert 2026-12-12 (User-Abnahme 10g): Ausgeblendete Layer stehen als `geom_blank()` (gleiche Stat/Position, `show.legend = FALSE`) im Code, damit die Achsen sich beim Ausblenden nicht verschieben; unvollständige ausgeblendete Layer fallen weg. Layer-Namen nur in der App.
- Textstil-Optionen (Größe, fett, kursiv, Farbe, Ausrichtung) stehen **immer direkt über dem Feld, dessen Text sie formatieren**: Label, Werkzeugleiste, kleiner unsichtbarer Abstand (Spacer, keine Linie), Feld; der Spacer verhindert, dass Leiste und Feld sich überschneiden. Nie zugeklappt, nie unter dem Feld, nie gesammelt am Kartenende (User 2026-12-11). Gilt für alle Menüs (Axes, Colours, Text, Style). Ausrichtung (links/zentriert/rechts) wirkt nur im Plot, nie auf das Textfeld; das bleibt linksbündig (User 2026-12-11).
- Schrift (Font) wird **einmal für alle Texte in Style** festgelegt (`theme(base_family)`); keine Schriftauswahl pro Text, nicht in Text, Axes oder Colours (User 2026-12-11).
- Kein Mittelpunkt (`·`, `\u00b7`) als Trenner in UI-Texten, Code oder Doku (User 2026-12-11): Komma, Doppelpunkt oder Abstand nehmen.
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
