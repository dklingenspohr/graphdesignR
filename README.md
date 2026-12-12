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
  example picture. All chart types are listed with a picture [below](#chart-types).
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

Every chart type writes the 'ggplot2' function shown. The pictures are the
examples the app shows when you hover an entry in the list.

### Distribution

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/histogram.png" width="120" alt="Histogram"> | Histogram | `geom_histogram()` |
| <img src="inst/www/geoms/density.png" width="120" alt="Density curve"> | Density curve | `geom_density()` |
| <img src="inst/www/geoms/boxplot.png" width="120" alt="Box plot"> | Box plot | `geom_boxplot()` |
| <img src="inst/www/geoms/violin.png" width="120" alt="Violin"> | Violin | `geom_violin()` |
| <img src="inst/www/geoms/freqpoly.png" width="120" alt="Freqpoly"> | Freqpoly | `geom_freqpoly()` |
| <img src="inst/www/geoms/dotplot.png" width="120" alt="Dotplot"> | Dotplot | `geom_dotplot()` |
| <img src="inst/www/geoms/qq.png" width="120" alt="Qq"> | Qq | `geom_qq()` |
| <img src="inst/www/geoms/qq_line.png" width="120" alt="Qq line"> | Qq line | `geom_qq_line()` |
| <img src="inst/www/geoms/rug.png" width="120" alt="Rug"> | Rug | `geom_rug()` |
| <img src="inst/www/geoms/halfeye.png" width="120" alt="Half-eye (ggdist)"> | Half-eye (ggdist) | `ggdist::stat_halfeye()` |
| <img src="inst/www/geoms/slab.png" width="120" alt="Density slab (ggdist)"> | Density slab (ggdist) | `ggdist::stat_slab()` |
| <img src="inst/www/geoms/dots.png" width="120" alt="Dots (ggdist)"> | Dots (ggdist) | `ggdist::stat_dots()` |
| <img src="inst/www/geoms/pointinterval.png" width="120" alt="Point and interval (ggdist)"> | Point and interval (ggdist) | `ggdist::stat_pointinterval()` |

### Relationship

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/point.png" width="120" alt="Points"> | Points | `geom_point()` |
| <img src="inst/www/geoms/jitter.png" width="120" alt="Jittered points"> | Jittered points | `geom_jitter()` |
| <img src="inst/www/geoms/smooth.png" width="120" alt="Trend line"> | Trend line | `geom_smooth()` |
| <img src="inst/www/geoms/count.png" width="120" alt="Count"> | Count | `geom_count()` |
| <img src="inst/www/geoms/quantile.png" width="120" alt="Quantile"> | Quantile | `geom_quantile()` |
| <img src="inst/www/geoms/bin_2d.png" width="120" alt="Bin 2d"> | Bin 2d | `geom_bin_2d()` |
| <img src="inst/www/geoms/hex.png" width="120" alt="Hex"> | Hex | `geom_hex()` |
| <img src="inst/www/geoms/density_2d.png" width="120" alt="Density 2d"> | Density 2d | `geom_density_2d()` |
| <img src="inst/www/geoms/density_2d_filled.png" width="120" alt="Density 2d filled"> | Density 2d filled | `geom_density_2d_filled()` |

### Comparison

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/col.png" width="120" alt="Columns (values)"> | Columns (values) | `geom_col()` |
| <img src="inst/www/geoms/bar.png" width="120" alt="Bars (counts)"> | Bars (counts) | `geom_bar()` |
| <img src="inst/www/geoms/pointrange.png" width="120" alt="Pointrange"> | Pointrange | `geom_pointrange()` |
| <img src="inst/www/geoms/errorbar.png" width="120" alt="Errorbar"> | Errorbar | `geom_errorbar()` |
| <img src="inst/www/geoms/crossbar.png" width="120" alt="Crossbar"> | Crossbar | `geom_crossbar()` |
| <img src="inst/www/geoms/linerange.png" width="120" alt="Linerange"> | Linerange | `geom_linerange()` |

### Over time

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/line.png" width="120" alt="Line"> | Line | `geom_line()` |
| <img src="inst/www/geoms/area.png" width="120" alt="Area"> | Area | `geom_area()` |
| <img src="inst/www/geoms/step.png" width="120" alt="Step"> | Step | `geom_step()` |
| <img src="inst/www/geoms/ribbon.png" width="120" alt="Ribbon"> | Ribbon | `geom_ribbon()` |
| <img src="inst/www/geoms/path.png" width="120" alt="Path"> | Path | `geom_path()` |

### Heatmaps and grids

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/tile.png" width="120" alt="Tiles"> | Tiles | `geom_tile()` |
| <img src="inst/www/geoms/raster.png" width="120" alt="Raster"> | Raster | `geom_raster()` |
| <img src="inst/www/geoms/contour.png" width="120" alt="Contour"> | Contour | `geom_contour()` |
| <img src="inst/www/geoms/contour_filled.png" width="120" alt="Contour filled"> | Contour filled | `geom_contour_filled()` |

### Reference lines

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/hline.png" width="120" alt="Hline"> | Hline | `geom_hline()` |
| <img src="inst/www/geoms/vline.png" width="120" alt="Vline"> | Vline | `geom_vline()` |
| <img src="inst/www/geoms/abline.png" width="120" alt="Abline"> | Abline | `geom_abline()` |

### Shapes and text

| Picture | In the app | Function |
| :---: | --- | --- |
| <img src="inst/www/geoms/text.png" width="120" alt="Text labels"> | Text labels | `geom_text()` |
| <img src="inst/www/geoms/label.png" width="120" alt="Label"> | Label | `geom_label()` |
| <img src="inst/www/geoms/segment.png" width="120" alt="Segment"> | Segment | `geom_segment()` |
| <img src="inst/www/geoms/curve.png" width="120" alt="Curve"> | Curve | `geom_curve()` |
| <img src="inst/www/geoms/rect.png" width="120" alt="Rect"> | Rect | `geom_rect()` |
| <img src="inst/www/geoms/polygon.png" width="120" alt="Polygon"> | Polygon | `geom_polygon()` |
| <img src="inst/www/geoms/spoke.png" width="120" alt="Spoke"> | Spoke | `geom_spoke()` |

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
