# 10j_small-fixes - Bericht

## Umgesetzt
- `.switch_geom(s, i, geom, data)`: Wechsel auf ein Geom, das y braucht, setzt ein fehlendes y wieder (erste numerische Spalte ungleich x). Nur wenn weder Plot noch Layer ein y haben, also nach bar/histogram/density.
- `.default_mapping()`: Datumsspalte (Date/POSIXt, oder numerische Spalte `date`/`time`) kommt auf x; y überspringt Datumsteile (year, month, day). economics: date/pce, txhousing: date/sales. Daten ohne Datum unverändert.
- bin_2d und hex: Felder `bins`/`binwidth` (leer = ggplot2-Default 30 Bins, schreibt nichts).

## Check (Script)
`devtools::test()` grün; je ein Test: bar → point bringt y zurück und rendert, Default-Mapping economics/txhousing/mtcars, bin_2d mit/ohne bins → Code rendert.
