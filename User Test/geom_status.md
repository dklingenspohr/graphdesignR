# Geom status – graphdesignR (2026-12-11)

**Update nach Stage 09b:** alle 43 Geoms über App-Controls renderbar (Re-Test: scratchpad geomtest/rerun.R). Die 15 "NOT fixable" sind jetzt "fixed": Zusatz-Aesthetics (ymin/ymax/xmin/xmax/xend/yend/z/sample/angle/radius) erscheinen im Aesthetics-Tab, sobald das Geom sie braucht; hline/vline/abline haben Zahlenfelder in der Layer-Karte. Tabelle unten = Stand VOR dem Fix.

Test: real app server (shiny::testServer), fixes only via app inputs. Datasets: mtcars, iris, mpg, diamonds, economics, penguins, faithfuld, txhousing.
Details per batch: scratchpad geomtest/results_A..D.md

| # | geom | group | error on first try? | status | fix via app / why not |
|---|---|---|---|---|---|
| 1 | point | curated | no | works | |
| 2 | jitter | curated | no | works | |
| 3 | line | curated | no | works | |
| 4 | col | curated | no | works | |
| 5 | bar | curated | no | works | y auto-dropped |
| 6 | histogram | curated | no | works | y auto-dropped |
| 7 | boxplot | curated | no | works | |
| 8 | violin | curated | no | works | |
| 9 | density | curated | no | works | |
| 10 | area | curated | no | works | |
| 11 | smooth | curated | no | works | |
| 12 | tile | curated | no | works | |
| 13 | text | curated | yes – needs label | fixed | Aesthetics → label |
| 14 | abline | generic | no | renders, line invisible | no slope/intercept control; y = x off data |
| 15 | bin_2d | generic | no | works | only alpha control |
| 16 | count | generic | no | works | |
| 17 | density_2d | generic | no | works | |
| 18 | density_2d_filled | generic | no | works | |
| 19 | hex | generic | no | works | needs hexbin (installed) |
| 20 | path | generic | no | works | |
| 21 | polygon | generic | no | works | |
| 22 | quantile | generic | no | works | needs quantreg (installed) |
| 23 | raster | generic | no | works | meaningless on non-grid data, no hint |
| 24 | rug | generic | no | works | |
| 25 | step | generic | no | works | |
| 26 | label | generic | yes – needs label | fixed | Aesthetics → label |
| 27 | dotplot | generic | yes – y dropped | fixed | binaxis = y, or y = (none) |
| 28 | freqpoly | generic | yes – x or y, not both | fixed | y = (none) |
| 29 | contour | generic | yes – needs z | NOT fixable | no z select |
| 30 | contour_filled | generic | yes – needs z | NOT fixable | no z select |
| 31 | crossbar | generic | yes – ymin/ymax | NOT fixable | no ymin/ymax selects |
| 32 | errorbar | generic | yes – ymin/ymax | NOT fixable | no ymin/ymax selects |
| 33 | linerange | generic | yes – ymin/ymax | NOT fixable | no ymin/ymax selects |
| 34 | pointrange | generic | yes – ymin/ymax | NOT fixable | no ymin/ymax selects |
| 35 | ribbon | generic | yes – ymin/ymax | NOT fixable | no ymin/ymax selects |
| 36 | rect | generic | yes – raw ggplot2 error | NOT fixable | no xmin/xmax/ymin/ymax selects |
| 37 | curve | generic | yes – xend/yend | NOT fixable | no xend/yend selects |
| 38 | segment | generic | yes – xend/yend | NOT fixable | no xend/yend selects |
| 39 | spoke | generic | yes – angle/radius | NOT fixable | no angle/radius selects |
| 40 | hline | generic | yes – yintercept | NOT fixable | no yintercept select or param |
| 41 | vline | generic | yes – xintercept | NOT fixable | no xintercept select or param |
| 42 | qq | generic | yes – sample | NOT fixable | no sample select |
| 43 | qq_line | generic | yes – sample | NOT fixable | no sample select |

Summary: 24 work first try, 4 fixed via app, 15 not fixable via app (19 errored on first try).
