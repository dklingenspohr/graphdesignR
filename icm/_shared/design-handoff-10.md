# Design-Handoff: Neue Menüstruktur graphdesignR

Dec 11, 2026 · @Dennis

## Überblick

Die Sidebar wird von sechs Tabs, die ggplot-Funktionen abbilden (Layers, Aesthetics, Scales, Theme, Labels plus Kopfbereich), auf fünf Menüs umgebaut, die dem Arbeitsablauf folgen. Ziel: neue Nutzer finden jede Einstellung dort, wo sie danach suchen, ohne ggplot zu kennen.

**Quelle:** Design-Canvas „graphdesignR – App UI“, Seite *Vorschlag* ([Canvas öffnen](https://claude.ai/artifact/6aSb1Fy3YthMByeCq3rLhT#page-vorschlag)). Artboards: NeuStruktur, NeuMain, NeuChart, NeuColours, NeuAxes, NeuText, NeuStyle, NeuStyleCustom, NeuTabs. Ausgangsstand: Branch `dev`, Stage 09b.

| Menü | Leitfrage | Ersetzt heute |
| --- | --- | --- |
| 1 Chart | Was zeigt der Plot? | Layers (Karten), Aesthetics (x, y, group, label), Facets |
| 2 Colours & legend | Wie unterscheide ich Gruppen? | Aesthetics (colour, fill, size, shape), Scales (Paletten), Legend |
| 3 Axes | Wie liest man die Werte ab? | Scales (x/y, Coordinates), Labels (Achsentitel, Ticks) |
| 4 Text | Was steht über und unter dem Plot? | Labels (Titel, Untertitel, Caption), Theme (Schrift) |
| 5 Style | Wie sieht der Plot aus? | Theme (Preset, Gitter, Hintergründe) |

**Leitregeln**

1. Reihenfolge der Menüs = Arbeitsablauf.
2. Alles zu einem Ding im Plot an einem Ort (eine Achse, die Farben samt Legende).
3. Alltagswörter in der Oberfläche; ggplot-Namen nur im Tooltip und im Code.
4. Nur zeigen, was zum Charttyp passt; Seltenes unter „More options“.
5. Jede Einstellung hat einen Standard; leer heißt „automatisch“.

Die Auswahl „Active layer“ entfällt. Breite und Höhe wandern aus der Sidebar in die Toolbar über dem Plot.

## Gemeinsame Grundlagen

Alle fünf Menüs nutzen dieselbe Shell, dieselben Tokens und sechs wiederkehrende Controls. Der Look bleibt bslib/Bootstrap 5 wie heute; neu sind nur Karten, Segment-Schalter und Kachel-Auswahlen.

**Shell**

- Sidebar 340 px, Innenabstand 20 px links/rechts, scrollt vertikal; Einklapp-Knopf unten bleibt.
- Tab-Leiste (Artboard NeuTabs): 5 Tabs Chart · Colours · Axes · Text · Style, je Icon 18 px über Label 12 px. Aktiv: Text und 2-px-Unterstrich in Primärblau; inaktiv: Grau.
- Unter der Leiste: Menütitel 18 px/600 und die Leitfrage 13 px grau (z. B. „What should the plot show?“).
- Toolbar über dem Plot: Undo, Redo | Size \[700\] × \[450\] px | Save variant, Compare. Der Kopfbereich mit Width/Height in der Sidebar entfällt.

**Tokens**

| Token | Wert | Verwendung |
| --- | --- | --- |
| Schrift | Segoe UI, system-ui, Roboto, sans-serif | gesamte UI |
| Text | #1d1f21 | Labels, Werte |
| Text sekundär | #5e6369 | Hinweise, Zusammenfassungen, inaktive Tabs |
| Primär | #007bc2 | aktiver Tab, Auswahl, Links, Checkboxen |
| Control-Rahmen | #b8bec4 | Selects, Inputs, Segment-Schalter |
| Trennlinie | #dee2e6 | Kartenrahmen, Abschnittslinien |
| Fläche Segment | #f1f3f5 | Hintergrund Unter-Tabs (Style) |
| Fläche Hinweis | #eef6fb | Info-Boxen |
| Radius | 6 px Controls, 8 px Karten |  |
| Control-Höhe | 36–38 px; kompakt 28–32 px |  |
| Abstände | 12–14 px zwischen Blöcken, 8 px Label–Control |  |
| Schriftgrößen | 16 Label, 15 kompakt, 13 Hinweis, 12 Abschnittstitel (Versalien, 600) |  |

**Wiederkehrende Controls**

| Control | Aussehen | Verhalten | Einsatz |
| --- | --- | --- | --- |
| Aufklappkarte | Rahmen 1 px, Radius 8, Kopf: Titel 600 + Zusammenfassung 13 px grau, Chevron rechts | Zu: zeigt nur Kopf mit Zusammenfassung; Auf: Inhalt darunter | Layer (Chart), Achse (Axes), Labelzeile (Text) |
| Abschnittstitel | 12 px, Versalien, grau, Linie darunter | statisch | alle Menüs |
| „More options“ | Link in Primärblau mit Pfeil ▸, dahinter grau, was drin steckt | klappt seltene Einstellungen auf | Chart, Axes, Colours |
| Segment-Schalter | Gruppe gleich breiter Knöpfe in einem Rahmen; Auswahl blau gefüllt | genau eine Option aktiv | Legendenposition, Gitterrichtung |
| Kachel-Auswahl | 2-spaltiges Raster; Auswahl mit 2-px-Rahmen in Primärblau | eine Kachel aktiv | Paletten, Style-Presets |
| Stepped Slider | wie heute (ui\_helpers.R), mit −/+ | unverändert | Größe, Transparenz |

Jedes Label behält seinen Tooltip; der Tooltip nennt zusätzlich den ggplot-Namen (z. B. „Transparency – alpha in ggplot2“).

## Menü 1 – Chart

Jeder Layer ist eine Aufklappkarte, die Charttyp, Spalten und Aussehen dieses Layers enthält. Damit entfällt „Active layer“: Wer Layer 2 ändern will, klappt Karte 2 auf. Artboard: NeuChart.

**Aufbau von oben nach unten**

1. Layer-Karte (aufgeklappt), Kopf „Layer 1“ mit Icons ↑ ↓ (nur wenn möglich), Löschen, Chevron.
   1. Charttyp-Knopf: Vorschaubild 64×44 px + Name („Points“) + Unterzeile „Chart type“ + Link „Change“. Öffnet die bestehende Geom-Auswahl mit Hover-Vorschau.
   2. Spalten: kompaktes Raster Label links (X, Y fett), Select rechts. Nur die Pflichtspalten des Charttyps (aus geom\_catalog.R); keine roten Sterne mehr.
   3. Aussehen: Stepped Slider „Size“ und „Transparency (%)“, Select „Shape“; je Charttyp die passenden Parameter wie heute.
   4. „More options · group by, text from column“: group, label und die Zusatzspalten (ymin, xend, z, sample …).
2. Weitere Layer zugeklappt: Vorschaubild 48×33 + „Layer 2 · Trend line“ + Zusammenfassung („straight · same X and Y as layer 1“).
3. Knopf „Add layer“, gestrichelter Rahmen, Unterzeile „e.g. a trend line over points“.
4. Abschnitt „Split into panels“: Select „Split by“ (Standard „Don’t split“), Hinweis „One small plot per value of a column“. Layout und freie Achsen erst nach Auswahl einer Spalte.

**Verhalten**

- Neuer Layer übernimmt X und Y von Layer 1 und zeigt das in der Zusammenfassung („same X and Y as layer 1“). Eigene Spalten im Layer überschreiben das.
- Immer nur eine Karte aufgeklappt; Aufklappen einer Karte klappt die andere zu.
- Transparenz wird als 0–100 % gezeigt, intern alpha = 1 − Wert/100.

**Begriffe**

| Heute | Neu |
| --- | --- |
| Geom | Chart type |
| Point, Smooth | Points, Trend line (Anzeigename; Code bleibt geom\_point, geom\_smooth) |
| alpha | Transparency (%) |
| Facets / Panels | Split into panels / Split by |

## Menü 2 – Colours & legend

Alles, was eine Legende erzeugt, steht zusammen mit der Legende in einem Menü: Farbspalte, Palette, Größe/Form nach Spalte und die Legendeneinstellungen. Artboard: NeuColours.

**Aufbau von oben nach unten**

1. „Colour by“ (Select, fett): Spalte oder „One colour“. Hinweis: „Each value of the column gets its own colour.“ Bei „One colour“ erscheint statt der Palette ein Farbwähler.
2. „Palette“: Kachel-Auswahl, 2 Spalten, je Kachel ein 14-px-Farbstreifen aus 5 Farben + Name. Startset: Default, Soft (Set2), Strong (Dark2), Colour-blind safe (viridis). Bei numerischer Spalte nur Verläufe.
3. „Applies to“: eine Checkbox pro Layer („Layer 1 · Points“, „Layer 2 · Trend line“), Standard alle an.
4. „Also tell groups apart by · size, shape“ (zugeklappt): Size by, Shape by; nur für Layer, deren Charttyp das kann.
5. Abschnitt „Legend“:
   1. Checkbox „Show legend“.
   2. Position: Segment-Schalter Right · Bottom · Top · Left · Inside.
   3. Title: Textfeld, vorbelegt mit dem Spaltennamen.
   4. Entry names: je Wert eine Zeile mit Farbpunkt, Originalwert (grau) und Textfeld (z. B. 4 → 4wd).

**Verhalten**

- „Colour by“ schreibt je nach Charttyp colour oder fill (Punkte, Linien: colour; Balken, Boxen, Flächen: fill). Nutzer sehen nur „Colour“.
- Ist nichts gemappt, ist der Abschnitt Legend ausgegraut mit Hinweis wie heute (gd-disabled).
- Palettenwechsel wirkt sofort im Plot; die gewählte Kachel bleibt markiert.

**Herkunft**

| Element | Heute |
| --- | --- |
| Colour by, Size by, Shape by | Aesthetics (pro aktivem Layer) |
| Palette | Scales · Colour palette / Fill palette |
| Applies to | neu, ersetzt „Active layer“ für Farben |
| Show, Position, Title | Layers · Legend (Placement, Titles) |
| Entry names | neu |

## Menü 3 – Axes

Jede Achse ist eine Aufklappkarte mit allem, was zu ihr gehört: Titel, Bereich, Skala, Teilstriche und deren Beschriftung. Heute verteilt sich das auf Aesthetics, Scales und zwei Zeilen in Labels. Artboard: NeuAxes.

**Aufbau von oben nach unten**

1. Karte „X axis · horizontal“ (aufgeklappt). Unterzeile: „Shows displ · change in Chart“ (Link wechselt zu Menü 1 und öffnet die Layer-Karte).
   1. Title: Textfeld, vorbelegt mit dem Spaltennamen.
   2. Range: zwei Zahlenfelder „From … to …“, Platzhalter „auto“.
   3. Checkbox „Logarithmic“ mit Hinweis „for values from 1 to 1,000,000“.
   4. Tick marks: Select „Automatic“ / „Custom…“ (Custom öffnet das heutige Breaks-Feld „Wert = Label“ pro Zeile).
   5. Tick labels: Select „Straight · 0°“, „Tilted · 45°“, „Vertical · 90°“.
   6. ~~„Text style“ zugeklappt~~ – geändert 2026-12-11 (User): Schrift-Werkzeugleiste offen direkt über ihrem Feld, getrennt durch einen kleinen unsichtbaren Spacer (keine Linie), d. h. über dem Title-Feld und über der Zeile Tick labels (Regel in `decisions.md`).
2. Karte „Y axis · vertical“ (zugeklappt), Zusammenfassung „Highway mpg · automatic range“. Gleicher Inhalt wie X.
3. Abschnitt „Both axes“: Checkbox „Swap X and Y · bars lie flat“, Checkbox „Round (polar) · for pie-like charts“.

**Verhalten**

- Zusammenfassung einer zugeklappten Karte = Titel · Bereich („automatic range“ oder „0 – 50“) · „log“ wenn aktiv.
- Bei „Swap X and Y“ behalten die Karten ihre Namen; die Unterzeile der X-Karte zeigt dann „now vertical“.
- Bei „Split into panels“ mit freien Achsen ist Range ausgegraut mit Hinweis „Each panel uses its own range“.

**Herkunft**

| Element | Heute |
| --- | --- |
| Title | Labels · x-axis / y-axis |
| Range, Logarithmic, Tick marks | Scales · x/y axis (Min, Max, Log scale, Breaks) |
| Tick labels, Text style | Labels · x-axis ticks / y-axis ticks |
| Swap, Polar | Scales · Coordinates |

## Menü 4 – Text

Das Menü Text enthält nur die Texte rund um den Plot und die Schrift für alles. Achsen- und Legendentitel stehen bei ihrer Achse bzw. Legende. Artboard: NeuText.

**Aufbau von oben nach unten**

1. Labelzeilen wie heute (Komponente LabelRow): Title (aufgeklappt, mit Schrift-Werkzeugleiste direkt über dem Textfeld, dazwischen kleiner unsichtbarer Spacer: Größe −/+, B, I, Farbe, Ausrichtung; ~~Schriftfamilie~~, Schrift nur in Style), Subtitle, Caption (zugeklappt).
2. Abschnitt „Size of all text“ (~~Font for all text~~: Font steht einmalig in Menü 5 Style, User 2026-12-11):
   1. ~~Font: Select „Default font“ + installierte Schriften.~~ → Menü 5.
   2. Size: Zahlenfeld 11 pt, Hinweis „all text grows with it“.
3. Info-Box (#eef6fb): „Axis titles are under Axes, the legend title under Colours. A click on any text in the plot opens the right place.“

**Verhalten**

- Leere Labelzeile zeigt keine Zusammenfassung; gefüllte zeigt den Text gekürzt.
- Klick auf einen Text im Plot springt ins passende Menü und klappt die Zeile auf (neue Funktion, siehe letzter Abschnitt).

**Herkunft**

| Element | Heute |
| --- | --- |
| Title, Subtitle, Caption | Labels |
| Font, Size | Theme · Font family, Base font size |

## Menü 5 – Style

Style hat zwei Unter-Tabs: Presets für fertige Designs und Custom für die Gestaltung im Detail. Custom baut immer auf dem gewählten Preset auf. Artboards: NeuStyle (Presets), NeuStyleCustom (Custom).

**Unter-Tabs**

Segment-Schalter in voller Breite, Fläche #f1f3f5, Radius 8; aktiver Tab weiß mit Schatten und 600, inaktiver grau. Auswahl bleibt pro Sitzung erhalten.

**Presets**

- Hinweis: „Ready-made designs. Pick one; fine-tune it under Custom.“
- Font: Select „Default font“ + sans/serif/mono, eintippbar; einmalig für alle Texte (`base_family`), gilt für Presets und Custom (User 2026-12-11).
- Kachel-Auswahl 2 × 3, je Kachel 64 px hohe Mini-Vorschau (Hintergrund, Gitter, Rahmen des Themes, drei Farbpunkte) + Name.
- Kacheln: Minimal, Classic, Grey (ggplot), Black & white, Light, Dark (= theme\_minimal, \_classic, \_grey, \_bw, \_light, \_dark).

**Custom**

- Info-Box: „Starts from Minimal. Changes here override it.“ + Link „Reset“ (verwirft alle Custom-Änderungen).
- Jede Zeile: Name | Checkbox (an/aus) | Farbfeld | Zahl (Stärke in mm bzw. Größe). Nicht zutreffende Spalten bleiben leer.

| Gruppe | Zeile | An/aus | Farbe | Zahl | ggplot-Element |
| --- | --- | --- | --- | --- | --- |
| Backgrounds | Whole plot | ja | #ffffff | – | plot.background |
| Backgrounds | Behind the data | ja | #ffffff | – | panel.background |
| Backgrounds | Frame around data | nein | #333333 | 0.5 | panel.border |
| Grid lines | Main lines | ja | #ebebeb | 0.5 | panel.grid.major |
| Grid lines | Fine lines | ja | #f5f5f5 | 0.25 | panel.grid.minor |
| Grid lines | Richtung Both · Horizontal · Vertical | – | – | – | panel.grid.\*.x / .y |
| Axes | Axis lines | nein | #333333 | 0.5 | axis.line |
| Axes | Tick marks | nein | #333333 | 2.75 (Länge) | axis.ticks, axis.ticks.length |
| Text | All text | – | #000000 | – | text |
| Text | Tick labels | – | #4d4d4d | – | axis.text |
| Legend & spacing | Legend box | nein | #ffffff | – | legend.background |
| Legend & spacing | Space around plot | – | – | 5.5 | plot.margin |

Die Werte in der Tabelle sind die Startwerte für Minimal; bei einem anderen Preset übernimmt Custom dessen Werte.

**Verhalten**

- Preset-Wechsel nach Custom-Änderungen fragt: „Keep your custom changes?“ (Keep / Discard).
- Im Code erscheint das Preset als `theme_minimal()` und darunter ein `theme(...)` nur mit den geänderten Elementen.

## Umsetzung im Code

Der Umbau ist vor allem eine Neuordnung der UI-Module; die Spec in `R/spec.R` bleibt fast unverändert, weil sie schon nach ggplot-Teilen aufgebaut ist (mapping, layers, labs, theme, facet, coord, scales). Neu in der Spec sind nur Legenden-Einträge und die Custom-Theme-Elemente.

| Neues Modul | Baut auf | Liest/schreibt in der Spec |
| --- | --- | --- |
| `mod_chart.R` (Menü 1) | `mod_layer.R` + Positions-Teil von `mod_aes.R` + `mod_facet.R` | `layers[[i]]$geom/mapping/params`, `mapping$x/y`, `facet` |
| `mod_colours.R` (Menü 2) | Farb-Teil von `mod_aes.R`, Paletten aus `mod_scales.R`, `mod_legend.R` | `mapping$colour/fill/size/shape`, `scales$colour/fill`, Legenden-Felder in `theme$args`, neu: `scales$colour$labels` |
| `mod_axes.R` (Menü 3) | x/y und coord aus `mod_scales.R`, Achsen-Zeilen aus `mod_labels.R` | `scales$x/y`, `labs$x/y`, `label_style`, `coord` |
| `mod_text.R` (Menü 4) | Titel-Zeilen aus `mod_labels.R`, Schrift aus `mod_theme.R` | `labs$title/subtitle/caption`, `theme$base_size/base_family` |
| `mod_style.R` (Menü 5) | `mod_theme.R` | `theme$base`, `theme$args` (Custom) |

**Weitere Dateien**

- `app_ui.R`: fünf `nav_panel`s statt sechs; Kopfbereich mit Width/Height und `active_layer` entfällt; Size-Felder in die Plot-Toolbar.
- `app_server.R`: Module neu verdrahten; `active_layer`-Logik entfernen.
- `ui_helpers.R`: neue Helfer `.card()`, `.more_options()`, `.segmented()`, `.tile_picker()`; `.stepped_slider()` bleibt.
- `codegen.R`: `theme(...)` nur mit geänderten Custom-Elementen; Legenden-Einträge als `labels =` in `scale_colour_*()`.
- `geom_catalog.R`: Anzeigenamen (Points, Trend line …) ergänzen; Code-Namen bleiben.

**„Applies to“ in der Spec:** „Colour by“ schreibt in `mapping$colour` (Plot-Ebene). Ein abgewählter Layer bekommt `layers[[i]]$mapping$colour = NULL`, was im Code als `aes(colour = NULL)` im Layer erscheint.

**Vorschlag für die Stages** (Pipeline laut `AGENTS.md`, jede Stage mit eigenem Check):

1. 10a Shell: fünf Tabs, Toolbar mit Size, bestehende Module unverändert in die neuen Tabs hängen. Liefert die neue Ordnung schnell und mit geringem Risiko.
2. 10b Chart: Layer-Karten mit X/Y und More options, „Active layer“ entfernen.
3. 10c Colours & legend inkl. „Applies to“.
4. 10d Axes: Achsen-Karten.
5. 10e Text.
6. 10f Style mit Presets und Custom.

Die Grundsatzentscheidung gehört vorher in `icm/_shared/decisions.md`.

## Neue Funktionen, offene Fragen, Abnahme

Fünf Punkte des Designs gibt es heute noch nicht. Sie sind für die neue Ordnung nicht nötig und können einzeln nach `icm/_shared/later.md`, falls der Umbau schlank bleiben soll.

| Neue Funktion | Menü | Aufwand (Schätzung) |
| --- | --- | --- |
| „Applies to“-Checkboxen pro Layer | Colours | klein |
| Legenden-Einträge umbenennen | Colours | klein |
| Paletten als Kacheln mit Farbstreifen | Colours | klein |
| Custom-Theme mit Farbe/Stärke pro Element | Style | mittel |
| Klick auf Text im Plot öffnet das passende Menü | Text, Axes, Colours | groß (braucht Klick-Koordinaten → Element) |

**Offene Fragen**

- Standard-Preset: Die Spec startet mit `theme_grey`, die Mockups zeigen Minimal. Welches soll vorausgewählt sein?
- Brauchen Layer unterschiedliche Farbspalten? Dann bekommt die Layer-Karte unter „More options“ ein eigenes „Colour by“, das „Applies to“ übersteuert.
- Bleibt die Oberfläche englisch? Das Design nimmt Englisch an.
- Teilstrich-Beschriftung: Reichen 0°/45°/90°, oder wird der freie Winkel von heute gebraucht?

**Abnahme**

- [ ] Die Sidebar zeigt genau fünf Tabs in der Reihenfolge Chart, Colours, Axes, Text, Style.
- [ ] Kein Control heißt Geom, Aesthetics, alpha, Facets, Breaks oder Coordinates; der ggplot-Name steht im Tooltip.
- [ ] Jede Einstellung von heute ist in genau einem der fünf Menüs erreichbar (Abgleich mit Artboard NeuStruktur).
- [ ] Alle Einstellungen der x-Achse (Titel, Bereich, Log, Teilstriche, Beschriftung) liegen in einer Karte.
- [ ] Farbspalte, Palette und Legende liegen im Menü Colours.
- [ ] „Active layer“ gibt es nicht mehr; zwei Layer lassen sich getrennt einstellen.
- [ ] Width/Height stehen in der Toolbar über dem Plot.
- [ ] Style hat die Unter-Tabs Presets und Custom; Reset stellt das Preset wieder her.
- [ ] Der erzeugte Code ist für dieselbe Plot-Spec identisch mit dem von heute (Regressionstest über `codegen.R`).
