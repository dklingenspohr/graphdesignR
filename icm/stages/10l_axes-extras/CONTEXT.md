# 10l_axes-extras - diskrete Labels und Zoom

One job: In den Axes-Karten diskrete Achsenwerte umbenennen und per `coord_cartesian` zoomen.

## Inputs
- Working: `R/mod_axes.R`, `R/codegen.R`, `R/import.R`, `R/spec.R`, Tests

## Process
1. Stop, falls `10k_warnings/output/check.md` nicht `pass`.
2. Diskrete Achse: Tabelle Wert → Anzeigename → `scale_x_discrete(labels = c(GER = "Germany"))`, nur geänderte Werte. Import liest das zurück.
3. Zoom: Range-Regler bekommt Wahl "Zoom (keep data)" vs. "Limit (drop data)"; Zoom → `coord_cartesian(xlim, ylim)`, Hinweis im Tooltip, warum es Unterschiede gibt. Mit Swap/Polar abstimmen (coord_flip/coord_polar).

## Outputs
- geänderte Dateien, Tests; `output/report.md`, `output/check.md`

## Check
Script: Tests grün, Import → Code Rundlauf. User: Kategorien umbenennen, Boxplot zoomen ohne Statistik zu ändern → `pass`.
