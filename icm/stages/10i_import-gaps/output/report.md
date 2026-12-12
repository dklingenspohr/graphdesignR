# 10i_import-gaps - Bericht

## Umgesetzt
- Feste Farben: `colour`/`fill` aus `aes_params` → Layer-Params als Hex (`.import_layer`). 10g deckt den Regler ab (Einzelfarbe = `.colour_aes` des Geoms); die zweite Farbe (z.B. Boxplot-Rand neben Füllung) kommt in den Code, hat aber keinen Regler.
- Boxplot-Regler `width` (0.05-1, Default 0.9 = ggplot2).
- Import `panel.grid.(major|minor).(x|y)` blank → gleiche Theme-Args, die der Grid-Regler in Style schreibt. Galt bisher auch für x nicht (later.md war zu optimistisch).
- Import `scale_x/y_continuous(name = NULL)` → Achsentitel versteckt (`label_style$hidden`).

## Check (Script)
`devtools::test()` grün. Neuer Test: Raincloud-artiger Plot (Boxplot width/fill/colour, Punkte mit fester Farbe, `name = NULL`, y-Grid aus) importiert ohne Warnung; Layer-Daten (x, y, Farben, alpha, Boxbreite) des erzeugten Codes = Original; Achsentitel weg; Grid-Regler steht auf "vertical".

## Bemerkt, nicht behoben
- `outlier.shape = NA` und andere `geom_params` ohne Regler fallen beim Import still weg (vorher schon so) → later.md.
