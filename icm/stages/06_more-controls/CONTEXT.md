# 06_more-controls - Scales, Facets, Coords, Expert-Modus

One job: Restliche Design-Bereiche ergänzen und Simple/Expert-Toggle einführen, damit nicht alles gleichzeitig sichtbar ist.

## Inputs
- Working: `R/`, `tests/testthat/`
- Reference: `../../_shared/architecture.md`, `../../_shared/decisions.md` (Zielgruppe, Design-Bereiche)

Do NOT load: Import-Interna, Undo.

## Process
1. Stop, falls `05_ggplot-import/output/check.md` nicht `pass`.
2. `mod_scales`: Farbpaletten (viridis via ggplot2-eigene `scale_*_viridis_*`, brewer, Paletten-Picker mit Farbstreifen), Achsenlimits, log10, Breaks + Break-Labels (Tabelle Wert → Text). Spec: `scales$<aes> = list(type, palette, breaks, labels, limits, trans)`.
3. `mod_facet`: none / wrap / grid, Variablen, `scales = "free"`.
4. `mod_coord`: cartesian / flip / polar, `xlim`/`ylim`-Zoom.
5. Codegen für facet/coord/scales; Tests.
6. Text & Theme-Erweiterungen:
   - Leere Labels: `""` = bewusst leer (≠ `NULL` = auto); `.fmt_labs` behält `""`, UI-Schalter „Empty“.
   - Schriftart: `theme$base_family` (sans/serif/mono + Freitext) und `family` in `label_style`.
   - Achsen-Texte `axis.text.x/y` als Zeilen im Labels-Tab (size, face, colour, angle, family) via `.label_elements()`; Winkel-Slider aus Theme-Tab dorthin verschieben.
   - Grid dreistufig (all / major only / none), Toggles Panel- und Plot-Hintergrund.
7. Import (`import.R`) für alles aus 2–6: Scales über `scale$call`, Coord über Klasse, Facet, `element_text`/`element_blank` bekannter Elemente → `label_style` bzw. Theme-Controls, `panel.grid.major/minor` getrennt.
8. Simple/Expert-Toggle: Simple zeigt Kernoptionen, Expert zusätzlich weitere `theme()`-Elemente (Ränder, Legendenrahmen …). Anordnung in den Sidebar-Tabs kurz mit User ausprobieren.
9. Grenzen: kein Multi-Layer (→ 07).

## Outputs
- `R/mod_scales.R`, `R/mod_facet.R`, `R/mod_coord.R`, Erweiterungen in `codegen.R`, `mod_theme.R`, Tests
- `output/report.md` (inkl. gewählter Layout-Variante + Begründung)
- `output/check.md`

## Check
Script: `test()` + `check()`. Dann User: Facet-Plot mit Palette und gedrehten Koordinaten bauen, Expert-Modus durchklicken, Test-Plot aus `User Test/Test.R` (BA-Plot) importieren – bis auf Jitter (→ 07) und Daten-Pipe (→ later) muss alles ankommen → `pass`.
