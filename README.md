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
press _Esc_ in the console to return to R.

## A tour of the app

The sidebar has five menus, in the order people usually work. Every control
writes to the plot on the right and to the code below it; nothing else is
hidden in the app. Each control's tooltip names the 'ggplot2' function or
argument it sets.

| Menu        | What you set there                                                                                                                              |
| ----------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| **Layer**   | The list of layers: add, drag to reorder, hide, copy, rename and delete. |
| **Geom**    | For the chosen layer: any 'ggplot2' geom, its columns and parameters such as size, transparency and shape. |
| **Colours** | For the chosen layer: colour by a column or one colour, size and shape by a column. For the whole plot: palette and the legend with position, direction, titles and entry names. |
| **Axes**    | One card per axis with title, range, log scale, tick marks, tick label angle and text style; swap the axes or make the plot round; split into panels (facets). |
| **Text**    | Title, subtitle and caption with size, face, colour and alignment; the size of all text.                                                        |
| **Style**   | Presets (Minimal, Classic, Grey, Black & white, Light, Dark) and the one font for all text; under Custom, backgrounds, frame, grid lines, axis lines, tick marks, text colours, legend box and margin, each on top of the preset. |

Above the plot:

- **Undo / Redo** step back and forth through your changes. **Size** sets the
  preview size in pixels. The **layer button** next to it shows the layer
  Geom and Colours change and switches to another one; in Axes, Text and
  Style it is greyed out, as those change the whole plot.
- **Save variant** keeps the current design (up to four). **Compare** shows
  all variants side by side; pick one to continue with it.

Below the plot, **Code and console-errors** shows the 'ggplot2' code for the current design.
Warnings 'ggplot2' gives while drawing (rows left out, a missing group, ...) appear
there too, in plain words; a count on the bar tells when there are any.
The code only needs `library(ggplot2)` and your data to run.

Press **Save and Exit as ggplot** (or close the window) and `graphdesignR()`
returns the finished plot as a ggplot object: `p <- graphdesignR(mtcars)`
keeps it. Forgot the `p <-`? The plot is printed, and `p <- .Last.value`
right afterwards still keeps it. It holds only the columns it uses, so even a plot of a very large
dataset stays small. **PNG** or **SVG** return the plot as that file
at the preview size instead; save it with `writeBin(as.vector(p), "plot.png")`
(or `.svg`).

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
