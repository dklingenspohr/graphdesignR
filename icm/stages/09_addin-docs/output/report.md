# 09_addin-docs – Bericht

## Gebaut
- **Addin**: erst gebaut, dann auf User-Wunsch komplett entfernt (inkl. `rstudioapi` in Suggests, Test, Doku).
- **Roxygen** `graphdesignR()`: Details auf aktuellen Umfang, neue Abschnitte „The app“ (alle fünf Tabs, Undo, Varianten, Code) und „Importing a plot“ (was nicht übernommen wird).
- **README.md** neu (war UTF-16, jetzt ASCII): Zweck, Screenshot (`man/figures/app.png`, 87 KB), Installation via GitHub, drei Aufrufe, Rundgang durch die Tabs als Tabelle, Import-Grenzen, Lizenz.
- **NEWS.md**: Eintrag 0.1.0. **DESCRIPTION**: Version 0.1.0.

## Offen / bewusst weggelassen
- Keine Vignette, kein pkgdown (steht in `later.md`).
- Installationshinweis nennt nur GitHub; `install.packages()` ergänzen, sobald auf CRAN.
