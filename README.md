# graphdesignR

Design 'ggplot2' graphics with point-and-click controls instead of editing
code over and over. graphdesignR opens a 'shiny' app that previews every
change right away and shows the matching, reproducible 'ggplot2' code, ready
to copy into your script.

![The graphdesignR app with an imported scatter plot](man/figures/app.png)

- **No lock-in:** the code is plain 'ggplot2'. It needs only
  `library(ggplot2)` and your data, and it is exactly the code that draws the
  preview.
- **Short code:** only settings you changed appear; defaults stay out.
- **Everyday words:** controls say "Colour by" or "Zoom only". Each tooltip
  names the 'ggplot2' function or argument behind it, so you learn the code
  as you go.

## Installation

```r
# install.packages("remotes")
remotes::install_github("dklingenspohr/graphdesignR")
```

## Getting started

```r
library(graphdesignR)

# Pick a data frame from your workspace or an example dataset in the app
graphdesignR()

# Start with your own data
p <- graphdesignR(mtcars)

# Continue designing an existing plot
library(ggplot2)
old <- ggplot(mpg, aes(displ, hwy, colour = drv)) + geom_point()
p <- graphdesignR(old)
```

The app opens in the RStudio viewer or your browser. Its sidebar has six
menus in the order people usually work. The plot is on the right, and the
code is in the bar below the plot.

## The work steps

### 1. Layer: what is drawn, and in which order

A plot is a stack of layers, for example points with a trend line on top.

- Add, rename, duplicate and delete layers. Drag a layer to change the
  drawing order.
- The eye hides a layer. A hidden layer is not drawn, but the axes keep its
  range, so the picture does not jump.
- The **layer button** above the plot chooses which layer the Geom and
  Colours menus change.

### 2. Geom: chart type and columns of the chosen layer

- Choose the chart type from a list grouped by purpose. Type to search by
  name or by 'ggplot2' name (`smooth`, `col`). Hover an entry to see an
  example picture. All chart types are listed [below](#chart-types).
- Choose the columns for x, y and whatever else the chart type needs. A badge
  marks the required ones. Extra columns such as group, label or error-bar
  ends are under *More options*.
- Set the chart type's own options: size, transparency, shape, line width,
  bins, smoothing method, box width and so on.

### 3. Colours: colour, size and shape

- Per layer: colour by a column, or give the layer one fixed colour. Size by
  and shape by a column also work per layer.
- For the whole plot: palette tiles (brewer and viridis, for categories or
  numbers), the legend position and direction, the legend title and new names
  for the legend entries.

### 4. Axes: one card per axis

- Title with its text style, range and log scale.
- **Zoom only:** crop the view to the range and keep all data, so box plots
  and trend lines do not change (`coord_cartesian()`). Without it, values
  outside the range are dropped.
- Tick marks: automatic or your own (`10 = Low`). On a category axis, the
  list starts with every category, so you only type the new names
  (`GER = Germany`).
- Tick label angle (0°, 45°, 90° or your own) and text style.
- For both axes: swap x and y, make the plot round (polar), split into panels
  by one or two columns (facets) with fixed or free ranges.

### 5. Text: title, subtitle, caption

Each text has its style toolbar right above its field: size, bold, italic,
colour and alignment. The base size scales all text of the plot.

### 6. Style: the overall look

- **Presets:** Grey (the 'ggplot2' default), Minimal, Classic, Black & white,
  Light, Dark.
- **Custom:** a table of plot elements (backgrounds, frame, main and fine
  grid lines, axis lines, tick marks, text colours, legend box, margin). Each
  row can be switched off and has a colour and a width or size. Changes sit
  on top of the preset, and *Reset* goes back to it.
- Grid lines in both directions, horizontal only or vertical only.
- One font for all text of the plot.

## Around the plot

| Where                          | What it does                                                                                     |
| ------------------------------ | ------------------------------------------------------------------------------------------------ |
| **Undo / Redo**                | Step back and forth through your changes.                                                        |
| **Size**                       | Width and height of the preview in pixels, so text sizes look as they will in the final picture. |
| **Save variant / Compare**     | Keep up to four designs and see them side by side; pick one to continue with it.                 |
| **Code and console-errors**    | The 'ggplot2' code of the current design. Warnings from 'ggplot2' (rows left out, a missing group, ...) appear here in plain words, and a count on the bar shows when there are any. |
| **Save and Exit**              | Ends the app and returns the plot as a ggplot object, a PNG or an SVG file.                       |

If the plot cannot be drawn, for example because a required column is
missing, the plot area says what to change instead of showing an error.

## Workflows

**Quick plot from scratch.** Run `graphdesignR()`, pick a data frame, then go
through the menus from top to bottom: chart type and columns in Geom, colour
in Colours, titles in Text and Axes, look in Style. Copy the code from the
code bar into your script.

**Polish an existing plot.** Pass your ggplot to `graphdesignR(p)`. Layers,
column mappings, labels, scales, zoom, facets and theme settings are taken
over. Change what you like and copy the new code, or return the plot.

**Layered plots.** Add layers in the Layer menu, for example a raincloud plot
from a half-eye, a narrow box plot and dots. Choose each layer with the layer
button and set its chart type and colour separately. Hide a layer to see the
plot without it.

**Compare designs.** Save a variant, change palette, theme or chart type,
save again, then *Compare* to decide side by side.

**Get the plot back into R.** Assign the result and save it:

```r
p <- graphdesignR(mtcars)            # Save and Exit as ggplot
ggplot2::ggsave("plot.png", p)       # any format and size, still editable

p <- graphdesignR(mtcars)            # Save and Exit as PNG or SVG
writeBin(as.vector(p), "plot.png")   # the file at the preview size
```

Forgot the `p <-`? Run `p <- .Last.value` right afterwards. A returned
ggplot keeps only the columns it uses, so even a plot of a very large dataset
stays small.

## Data

- `graphdesignR(df)` works on that data frame; the code uses its name.
- `graphdesignR()` without arguments offers the data frames in your
  workspace (*Your Workspace*) and the examples `mtcars`, `iris`, `mpg`,
  `diamonds` and `economics`. Your data is only read, never changed.
- A date column goes on the x axis first, as data over time reads left to
  right.

## Chart types

Every chart type writes the 'ggplot2' function shown. Columns marked as
needed must be chosen before the plot can be drawn; `ymin|xmin` means either
one.

### Distribution

| In the app                  | Function                     | Needs              | Good for                                   |
| --------------------------- | ---------------------------- | ------------------ | ------------------------------------------ |
| Histogram                   | `geom_histogram()`           | x                  | how values of one number column spread     |
| Density curve               | `geom_density()`             | x                  | the same as a smooth curve                 |
| Box plot                    | `geom_boxplot()`             | y                  | median, quartiles and outliers per group   |
| Violin                      | `geom_violin()`              | x, y               | the full shape of each group               |
| Freqpoly                    | `geom_freqpoly()`            | x or y             | histograms of several groups as lines      |
| Dotplot                     | `geom_dotplot()`             | x                  | every value as a dot, small data           |
| Qq                          | `geom_qq()`                  | sample             | checking a distribution against normal     |
| Qq line                     | `geom_qq_line()`             | sample             | the reference line for Qq                  |
| Rug                         | `geom_rug()`                 | x or y             | single values as ticks along the axis      |
| Half-eye (ggdist)           | `ggdist::stat_halfeye()`     | y                  | density with median and intervals          |
| Density slab (ggdist)       | `ggdist::stat_slab()`        | y                  | density per group, raincloud plots         |
| Dots (ggdist)               | `ggdist::stat_dots()`        | y                  | every value as a dot, rainclouds           |
| Point and interval (ggdist) | `ggdist::stat_pointinterval()` | y                | median with 66% and 95% intervals          |

### Relationship

| In the app        | Function                     | Needs | Good for                                    |
| ----------------- | ---------------------------- | ----- | ------------------------------------------- |
| Points            | `geom_point()`               | x, y  | scatter plots                               |
| Jittered points   | `geom_jitter()`              | x, y  | points that would overlap                   |
| Trend line        | `geom_smooth()`              | x, y  | a fitted line (lm, loess, ...) with band    |
| Count             | `geom_count()`               | x, y  | overlapping points sized by their number    |
| Quantile          | `geom_quantile()`            | x, y  | quantile regression lines                   |
| Bin 2d            | `geom_bin_2d()`              | x, y  | many points as counted squares              |
| Hex               | `geom_hex()`                 | x, y  | many points as counted hexagons             |
| Density 2d        | `geom_density_2d()`          | x, y  | density contour lines of points             |
| Density 2d filled | `geom_density_2d_filled()`   | x, y  | the same as filled bands                    |

### Comparison

| In the app       | Function             | Needs                   | Good for                               |
| ---------------- | -------------------- | ----------------------- | -------------------------------------- |
| Columns (values) | `geom_col()`         | x, y                    | bars with heights from a column        |
| Bars (counts)    | `geom_bar()`         | x                       | bars counting rows per category        |
| Pointrange       | `geom_pointrange()`  | x, y, ymin, ymax        | estimate with its interval             |
| Errorbar         | `geom_errorbar()`    | x, ymin, ymax           | error bars                             |
| Crossbar         | `geom_crossbar()`    | x, y, ymin, ymax        | estimate with interval as a box        |
| Linerange        | `geom_linerange()`   | x, ymin, ymax           | intervals as lines                     |

### Over time

| In the app | Function          | Needs            | Good for                                  |
| ---------- | ----------------- | ---------------- | ----------------------------------------- |
| Line       | `geom_line()`     | x, y             | values over time, sorted by x             |
| Area       | `geom_area()`     | x, y             | a line filled down to zero, stackable     |
| Step       | `geom_step()`     | x, y             | values that change in steps               |
| Ribbon     | `geom_ribbon()`   | x, ymin, ymax    | a band between two values, e.g. a range   |
| Path       | `geom_path()`     | x, y             | points joined in data order               |

### Heatmaps and grids

| In the app     | Function                 | Needs    | Good for                              |
| -------------- | ------------------------ | -------- | ------------------------------------- |
| Tiles          | `geom_tile()`            | x, y     | heatmaps, also with uneven spacing    |
| Raster         | `geom_raster()`          | x, y     | fast heatmaps on an even grid         |
| Contour        | `geom_contour()`         | x, y, z  | contour lines of a surface            |
| Contour filled | `geom_contour_filled()`  | x, y, z  | the same as filled bands              |

### Reference lines

| In the app | Function         | Needs                                  | Good for                        |
| ---------- | ---------------- | -------------------------------------- | ------------------------------- |
| Hline      | `geom_hline()`   | a number, or a column of y positions   | horizontal lines (targets, means) |
| Vline      | `geom_vline()`   | a number, or a column of x positions   | vertical lines (dates, limits)  |
| Abline     | `geom_abline()`  | intercept and slope                    | any straight line, e.g. y = x   |

### Shapes and text

| In the app  | Function           | Needs                   | Good for                              |
| ----------- | ------------------ | ----------------------- | ------------------------------------- |
| Text labels | `geom_text()`      | x, y, label             | text at points                        |
| Label       | `geom_label()`     | x, y, label             | text in a box                         |
| Segment     | `geom_segment()`   | x, y, xend, yend        | straight lines between two points     |
| Curve       | `geom_curve()`     | x, y, xend, yend        | curved lines between two points       |
| Rect        | `geom_rect()`      | xmin, xmax, ymin, ymax  | rectangles, e.g. shaded periods       |
| Polygon     | `geom_polygon()`   | x, y                    | filled shapes                         |
| Spoke       | `geom_spoke()`     | x, y, angle, radius     | direction and strength (wind)         |

The 'ggdist' chart types need the 'ggdist' package
(`install.packages("ggdist")`); the code calls them as `ggdist::...()`, so no
`library(ggdist)` is needed. A newer 'ggplot2' may add chart types; the app
lists them under *Other*.

## Starting from an existing plot

`graphdesignR(p)` takes over layers (including fixed colours and 'ggdist'
layers), column mappings, labels, scales, zoom, coordinate system, facets and
theme settings of `p`. Anything the app cannot represent is listed in a
warning when the app starts, so nothing gets lost silently, for example:

- mappings with expressions such as `aes(x = log(price))`,
- layers with their own data or a non-default position,
- facets by several columns or by expressions,
- scales and theme settings that have no control in the app.

The data must be part of the plot (`ggplot(data, ...)`). If the data is an
object in your workspace, the generated code uses its name.

## License

MIT
