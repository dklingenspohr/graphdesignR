# 10a_shell - fünf Menüs als neue Ordnung

One job: Sidebar auf die fünf Menü-Tabs Chart · Colours · Axes · Text · Style umstellen und Width/Height in die Plot-Toolbar verschieben; bestehende Module **unverändert** einhängen.

## Inputs
- Working: `R/app_ui.R`, `R/app_server.R`, `R/ui_helpers.R` (Tooltips), `tests/testthat/`
- Reference: `../../_shared/design-handoff-10.md` (Abschnitte Überblick, Gemeinsame Grundlagen/Shell), `../../_shared/design-mockups/`

Do NOT load: Modul-Interna (`mod_*.R`) außer ihren `_ui`-Signaturen.

## Process
1. Stop, falls `09b_geom-coverage/output/check.md` nicht `pass`.
2. Tabs: Icon 18 px über Label 12 px, aktiv Primärblau + Unterstrich; darunter Menütitel (18 px/600) und Leitfrage (13 px grau).
3. Zuordnung (Übergang, Module noch nicht zerlegt): Chart = Active layer + Layers + Aesthetics + Facets; Colours = Legend; Axes = Scales (inkl. Paletten bis 10c); Text = Labels; Style = Theme.
4. Restore-Slots (`gd-sec-*`) nach Modul benennen, nicht nach Tab.
5. Toolbar über dem Plot: Undo, Redo | Size [700] × [450] px | Save variant, Compare. Kopfbereich Width/Height in der Sidebar entfällt.
6. Tooltips `section.*` für die neuen Tabs.

## Outputs
- Geänderte `R/app_ui.R`, `R/app_server.R`, `R/ui_helpers.R`, Tests
- `output/report.md`, `output/check.md`

## Check
Script: `devtools::test()` grün; App startet; UI enthält genau 5 Tabs in Reihenfolge Chart, Colours, Axes, Text, Style; `plot_w`/`plot_h` liegen in der Plot-Karte. Dann User: App im Browser angesehen → `pass`.
