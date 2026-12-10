# graphdesignR

R-Paket (CRAN-Ziel): `graphdesignR()` öffnet Shiny-App, in der man ggplot2-Plots per Schaltflächen gestaltet, live sieht und den reproduzierbaren ggplot2-Code kopiert.

## Where things live

| Ort | Inhalt |
|---|---|
| `icm/CONTEXT.md` | Pipeline-Übersicht: welche Stage, welcher Job, Status |
| `icm/stages/NN_name/` | Ein Arbeitsschritt: `CONTEXT.md` (Vertrag) + `output/` (Bericht + `check.md`) |
| `icm/_shared/` | Stabile Regeln: Entscheidungen, Architektur, CRAN-Regeln, Definition of Done, Später-Liste |
| `R/`, `tests/`, `inst/`, `man/` | Das Paket selbst (Produkt der Stages) |

`icm/`, `AGENTS.md`, `CLAUDE.md` stehen in `.Rbuildignore` – nie ins Paket-Tarball.

## Route by what just happened

| If | Go to | Then stop at |
|---|---|---|
| Neue Session, nichts bekannt | `icm/CONTEXT.md` → erste Stage ohne `output/check.md` mit `pass` | Check dieser Stage |
| Stage-Check `fail` | dieselbe Stage, `output/check.md` lesen | erneuter Check |
| Stage-Check `pass` | nächste Stage laut `icm/CONTEXT.md` | deren Check |
| Neue Idee / Wunsch außerhalb MVP | `icm/_shared/later.md` eintragen | – (nicht umsetzen) |
| Grundsatzentscheidung ändert sich | `icm/_shared/decisions.md` anpassen, betroffene Stages markieren | User-Bestätigung |

## The one rule

Nothing moves to the next stage until the last one's check passes.
