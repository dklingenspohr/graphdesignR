# graphdesignR - the pipeline

Paketgerüst → Spec/Code-Kern → App-Hülle → Controls → Import → Ausbau → Doku → UI-Umbau (6 Menüs) → Ausbau-Runde 2 (10h–10o) → CRAN v0.1.0 (erster Release erst mit fertigem Design).

| Stage | Job | Check |
|---|---|---|
| `01_scaffold` | Paketgerüst, CRAN-sauber, leer | Script |
| `02_spec-codegen` | Spec-Liste → ggplot2-Code-String (nur Nicht-Defaults) | Script |
| `03_app-shell` | App-Layout, Daten, Plot-Vorschau, Code-Panel, Copy-Button | Script + User |
| `04_controls-mvp` | MVP-Controls: Geom (1 Layer, kuratiert), Aes, Labels, Theme-Basics | Script + User |
| `05_ggplot-import` | Bestehendes ggplot-Objekt → Spec | Script |
| `06_more-controls` | Scales/Farben, Facets, Coords, Fonts/Achsentext/Grid, Simple/Expert-Toggle | Script + User |
| `07_layers-generic` | Mehrere Layer + alle Geoms (Hybrid generisch) | Script + User |
| `08_undo-snapshots` | Undo/Redo + Varianten-Snapshots vergleichen | Script + User |
| `09_addin-docs` | roxygen-Doku, README, Beispiele (Addin gestrichen) | Script |
| `09b_geom-coverage` | 15 nicht nutzbare Geoms freischalten (Zusatz-Aes, Referenzlinien, Hinweis-Fix) | Script + User |
| `10a_shell` | 5 Menü-Tabs (Chart, Colours, Axes, Text, Style), Size in Plot-Toolbar, Module unverändert umgehängt | Script + User |
| `10b_chart` | Layer-Aufklappkarten mit Charttyp, X/Y, Aussehen, More options; "Active layer" entfällt | Script + User |
| `10c_colours` | Colour by, Paletten-Kacheln, Applies to, Size/Shape by, Legende inkl. Entry names | Script + User |
| `10d_axes` | Achsen-Karten (Titel, Range, Log, Ticks, Tick labels, Text style), Swap/Polar | Script + User |
| `10e_text` | Title/Subtitle/Caption + Schrift für alles | Script + User |
| `10f_style` | Presets-Kacheln + Custom-Tabelle (Farbe/Stärke pro Element) | Script + User |
| `10g_layers` | Layer-Menü (Liste, Drag & Drop, Ausblenden, Duplizieren, Umbenennen), Layer-Button in Toolbar, Chart → Geom, Colours pro Layer, Facet → Axes | Script + User |
| `10h_geom-picker` | Geom-Auswahl nach Zweck mit Suche und Vorschau (vor neuen Geoms) | Script + User |
| `10i_import-gaps` | Raincloud-Lücken: feste Farbe pro Layer importieren, Boxplot width, Grid pro Achse, `name = NULL` | Script |
| `10j_small-fixes` | y nach Geom-Wechsel zurücksetzen, Datumsspalte als Default-x, bin_2d bins/binwidth | Script |
| `10k_warnings` | ggplot2-Warnungen in der App zeigen | Script + User |
| `10l_axes-extras` | Labels diskreter Achsen umbenennen, Zoom per `coord_cartesian` | Script + User |
| `10m_data-export` | data.frames aus Global Env, Export PDF/SVG, Code in RStudio-Editor | Script + User |
| `10n_extras` | Theme als Funktion, xintercept/yintercept aus Spalten (niedrige Prio) | Script |
| `10o_ggdist` | Geoms aus Fremdpaketen, zuerst ggdist | Script + User |
| `11_cran-check` | `R CMD check --as-cran` 0/0/0, Release v0.1.0 vorbereiten | Script + User |

Spätere Releases: `11_cran-check` erneut durchlaufen.

Jede Stage hält Inputs, Prozess, Output und Check in ihrem eigenen `CONTEXT.md`.

Factory: `_shared/decisions.md`, `_shared/architecture.md`, `_shared/rules.md`, `_shared/code-style.md` (gilt für jede Stage, die R-Code schreibt), `_shared/definition-of-done.md`, `_shared/later.md`, `_shared/design-handoff-10.md` + `_shared/design-mockups/` (Vorgabe für 10a–10f).
Product: Paketcode in `R/`, `tests/`, `inst/`; je Stage `output/report.md` + `output/check.md`.

Status-Regel: Stage ist fertig, wenn `output/check.md` existiert und Zeile 1 `pass` lautet. Leerer Ordner zählt nicht.
