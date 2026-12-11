# graphdesignR

Design 'ggplot2' graphics with point-and-click controls instead of editing
code over and over. graphdesignR opens a 'shiny' app that previews every
change right away and shows the matching, reproducible 'ggplot2' code, ready
to copy into your script.

![The graphdesignR app with an imported scatter plot](man/figures/app.png)

## Installation

```r
# install.packages("remotes")
remotes::install_github("dklingenspohr/graphdesignR")
```

## Usage

```r
library(graphdesignR)

# Choose one of the example datasets inside the app
graphdesignR()

# Work on your own data
graphdesignR(mtcars)

# Continue designing an existing plot
library(ggplot2)
p <- ggplot(mtcars, aes(wt, mpg, colour = factor(cyl))) + geom_point()
graphdesignR(p)
```

The app opens in the RStudio viewer or your browser. Close the app window or
press *Esc* in the console to return to R.

## A tour of the app

At the top of the sidebar, **Width / Height** set the size of the preview in
pixels. With two or more layers, **Active layer** picks the layer you are
working on: the Aesthetics tab and the layer settings change only that layer.
Scales, theme, labels and facets always apply to the whole plot, as in
'ggplot2'. Below are five tabs. Every control writes to the plot on the right and
to the code below it; nothing else is hidden in the app.

| Tab | What you set there |
|---|---|
| **Layers** | Stack layers with any 'ggplot2' geom (common ones first, all others below), reorder or delete them, and set size, alpha, shape and other parameters. Below the layers: the legend, with titles, entry labels, position and direction (available once something creates a legend). |
| **Aesthetics** | Map columns to x, y, colour, fill, size, shape and more; with several layers for the active layer only, which shows what it takes over from the plot. A star marks what the geom needs. Facets: wrap or grid, with shared or free axes. |
| **Scales** | Colour and fill palettes (with previews), axis limits, log axes, custom breaks and coordinate system (flipped, polar). |
| **Theme** | Base theme, text size, font family, grid lines and background colours. |
| **Labels** | Title, subtitle, caption and axis titles, each with size, face, colour, font, alignment and angle; the same for tick labels. |

Above the plot:

- **Undo / Redo** step back and forth through your changes.
- **Save variant** keeps the current design (up to four). **Compare** shows
  all variants side by side; pick one to continue with it.

Below the plot, **Code** shows the 'ggplot2' code for the current design.
**Copy** puts it on the clipboard. The code only needs `library(ggplot2)` and
your data to run.

## Starting from an existing plot

`graphdesignR(p)` takes over the layers, column mappings, labels, scales,
coordinate system, facets and theme settings of `p`. Anything the app cannot
represent is listed in a warning, so nothing gets lost silently, for example:

- mappings with expressions such as `aes(x = log(price))`,
- layers with their own data or a non-default position,
- facets by several columns or by expressions,
- scales and theme settings that have no control in the app.

The data must be part of the plot (`ggplot(data, ...)`). If the data is an
object in your workspace, the generated code uses its name.

## License

MIT
