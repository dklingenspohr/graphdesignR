# graphdesignR

R package to facilitate the design of publication-ready 'ggplot2' graphics.

The goal of the graphdesignR package is to provide an interactive
environment in which 'ggplot2' graphics can be designed without repeatedly
editing, re-running and inspecting code. In empirical research, figures are
rarely produced in a single attempt: chart types, scales, colours, labels and
the overall layout are usually refined over many iterations until a figure
meets the requirements of a paper, thesis or presentation. graphdesignR
offers a Shiny application that can be run within R, in which every setting
is changed through a graphical control and the result is previewed
immediately.

At the same time, the package does not replace code. Every change is
translated into plain 'ggplot2' code, which is displayed in the application
and can be copied into a script. The code is exactly the code that draws the
preview, contains only the settings that differ from the 'ggplot2' defaults,
and requires nothing but `library(ggplot2)` and the data. Figures designed
with graphdesignR therefore remain fully reproducible and independent of the
package.

The package provides one function:

- `graphdesignR()` opens the application, either with example data, with a
  data frame or with an existing ggplot object, and returns the finished
  graphic as a ggplot object, a PNG or an SVG file.

I present a short step-by-step guide as well as the functionality of the
application in more detail below.

![The graphdesignR app with an imported scatter plot](man/figures/app.png)

## How to cite this package

To cite the graphdesignR package, you can use:

> Klingenspohr, D. (2026). graphdesignR: Interactive Graph designer for R
> (Version 0.1.0) [R package].
> <https://github.com/dklingenspohr/graphdesignR>

You can also access the preferred citation as well as the BibTeX entry via R:

```r
citation("graphdesignR")
```

## Installation

To install the latest development version of `graphdesignR` directly from
[GitHub](https://github.com/dklingenspohr/graphdesignR) use:

```r
library(remotes) # Install R packages from remote repositories
remotes::install_github("dklingenspohr/graphdesignR")
```

## How to use this package

First, load the package:

```r
library(graphdesignR) # design ggplot2 graphics interactively
```

In the following, we exemplify the workflow of the package using the `mpg`
data set, which is included in 'ggplot2' and contains fuel economy data of
234 cars.

The workflow of the package follows a simple rule:

1. Start the design process with `graphdesignR()`, providing either a data
   frame or an existing ggplot object as input. Design the graphic in the
   application and return it via one of the `Save and Exit` buttons.
2. Copy the generated code from the application into your script, or
   continue working with the returned object in R.

### Starting from data

To design a new graphic, we provide a data frame and assign the result to an
object:

```r
library(ggplot2) # provides the example data set mpg

p <- graphdesignR(mpg)
```

The application opens with a first plot of the data, which is then designed
with the [six menus](#the-menus-of-the-application). Clicking one of the
`Save and Exit` buttons closes the application and returns the graphic to
`p`. If the assignment was forgotten, `p <- .Last.value` recovers the result
directly afterwards.

### Starting from an existing plot

Often, a first version of a figure already exists in code. We can provide
this ggplot object as input to continue the design process in the
application.

```r
old <- ggplot(mpg, aes(displ, hwy, colour = drv)) +
  geom_point()

p <- graphdesignR(old)
```

graphdesignR takes over the layers (including fixed colours and 'ggdist'
layers), column mappings, labels, scales, zoom, coordinate system, facets and
theme settings of the plot. Anything the application cannot represent is
listed in a warning when the application starts, so that no part of the
original plot is lost without notice. This concerns, for example, mappings
with expressions such as `aes(x = log(price))`, layers with their own data or
a non-default position, facets by several columns or by expressions, and
scales or theme settings without a control in the application. The data must
be part of the plot (`ggplot(data, ...)`); if they are an object in the
workspace, the generated code refers to them by name.

### Starting without data

Called without input, `graphdesignR()` lets us choose the data inside the
application. The selection lists all data frames of the current workspace
under _Your Workspace_, followed by the example data sets `mtcars`, `iris`,
`mpg`, `diamonds` and `economics`. Data from the workspace are only read and
never modified.

```r
graphdesignR()
```

#### Return value

| Button                           | Returned object                                                     | Saving the result                                                                         |
| -------------------------------- | ------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| `ggplot` (or closing the window) | ggplot object containing only the columns the plot uses             | `ggplot2::ggsave("plot.png", p)` in any format and size; the object can be edited further |
| `PNG`                            | PNG file at the preview size and double pixel density, as raw bytes | `writeBin(as.vector(p), "plot.png")`                                                      |
| `SVG`                            | SVG file at the preview size, as raw bytes                          | `writeBin(as.vector(p), "plot.svg")`                                                      |

Because the returned ggplot object only contains the columns it uses, it
remains small even if the underlying data set is large.

## The menus of the application

### Layer

<table><tr><td valign="top">

A graphic consists of one or more layers that are drawn on top of each other,
for example points with a trend line. In the Layer menu, layers can be added,
renamed, duplicated and deleted, and their drawing order is changed by drag
and drop. A layer can be hidden: it is then no longer drawn, but the axes
retain its range, so that the remaining graphic does not change its scale.
The layer button above the plot determines which layer the Geom and Colours
menus refer to.

</td><td width="300" valign="top">

<img src="man/figures/menu_layer.png" width="280" alt="The Layer menu">

</td></tr></table>

### Geom

<table><tr><td valign="top">

The Geom menu defines the chart type of the selected layer and the columns it
displays. The chart types are grouped by purpose (distribution, relationship,
comparison, development over time, heatmaps, reference lines, shapes and
text) and can be searched by name or by their 'ggplot2' name, for example
`smooth` or `col`. All available chart types are listed
[below](#chart-types). Required columns are marked; additional columns such
as groups, labels or the ends of error bars are found under _More options_.
Below the columns, the options of the chart type are set, for instance point
size and shape, transparency, line width, number of bins, smoothing method or
box width. Reference lines take their position either as a number or from a
column.

</td><td width="300" valign="top">

<img src="man/figures/menu_geom.png" width="280" alt="The Geom menu">

</td></tr></table>

### Colours

<table><tr><td valign="top">

Per layer, the Colours menu maps colour, size and shape to a column, or
assigns a fixed colour to the layer. For the whole plot, it defines the
palette (ColorBrewer and viridis, for categorical and continuous data), the
position and direction of the legend, legend titles and the labels of the
legend entries.

</td><td width="300" valign="top">

<img src="man/figures/menu_colours.png" width="280" alt="The Colours menu">

</td></tr></table>

### Axes

<table><tr><td valign="top">

Each axis is edited in a separate card: title and its text style, range,
logarithmic scale, tick marks and their labels, and the angle of the tick
labels. Two options deserve particular attention:

- **Zoom only.** By default, values outside the specified range are removed
  before statistics are computed. With _Zoom only_, the range only crops the
  view (`coord_cartesian()`), so that box plots, densities and trend lines are
  still computed from all observations.
- **Renaming categories.** On a categorical axis, the custom tick marks list
  all categories, so that only the new labels have to be entered (for
  example `f = Front-wheel drive`).

For both axes, the menu also provides swapping x and y, polar coordinates and
the division of the graphic into panels by one or two columns (facets) with
fixed or free ranges.

</td><td width="300" valign="top">

<img src="man/figures/menu_axes.png" width="280" alt="The Axes menu">

</td></tr></table>

### Text

<table><tr><td valign="top">

Title, subtitle and caption are entered with their own style options (size,
bold, italic, colour, alignment). The base size scales all text of the
graphic.

</td><td width="300" valign="top">

<img src="man/figures/menu_text.png" width="280" alt="The Text menu">

</td></tr></table>

### Style

<table><tr><td valign="top">

The Style menu defines the overall appearance. Presets correspond to the
complete themes of 'ggplot2' (Grey as the default, Minimal, Classic, Black
and white, Light, Dark). Under _Custom_, individual elements such as
backgrounds, frame, grid lines, axis lines, tick marks, text colours, legend
box and margins can be switched off or changed in colour and width; these
changes are applied on top of the selected preset. The menu also sets the
direction of the grid lines and one font for all text.

</td><td width="300" valign="top">

<img src="man/figures/menu_style.png" width="280" alt="The Style menu">

</td></tr></table>

## Beyond the basics

### Code and warnings

The bar below the plot shows the generated code. Warnings that 'ggplot2'
issues while drawing, for example about removed rows or a missing grouping,
are listed there in plain language, and a counter on the bar indicates their
presence. If a graphic cannot be drawn at all, for instance because a
required column is missing, the plot area explains which setting has to be
changed.

### Undo and variants

All changes can be undone and redone. Up to four designs can be saved as
variants and compared side by side, which is useful when deciding between
alternative palettes, themes or chart types.

### Size of the preview

The width and height of the preview are set in pixels above the plot. As
font sizes are absolute, the preview should correspond to the size of the
final figure, so that text sizes can be judged realistically.

### Layered graphics

Several chart types can be combined in one graphic. A raincloud plot, for
example, consists of a half-eye, a narrow box plot and dots:

1. Set the first layer to _Half-eye (ggdist)_ with x = `drv` and y = `hwy`.
2. Add a second layer with _Box plot_ and reduce its width.
3. Add a third layer with _Dots (ggdist)_ on the opposite side.

Each layer is selected with the layer button and coloured separately.

## Chart types

Every chart type writes the 'ggplot2' function shown. The pictures are the
examples the application shows when hovering over an entry in the list.

|                                          Picture                                           | In the app                  | Function                       |
| :----------------------------------------------------------------------------------------: | --------------------------- | ------------------------------ |
|                                      **Distribution**                                      |                             |                                |
|            <img src="inst/www/geoms/histogram.png" width="120" alt="Histogram">            | Histogram                   | `geom_histogram()`             |
|           <img src="inst/www/geoms/density.png" width="120" alt="Density curve">           | Density curve               | `geom_density()`               |
|             <img src="inst/www/geoms/boxplot.png" width="120" alt="Box plot">              | Box plot                    | `geom_boxplot()`               |
|               <img src="inst/www/geoms/violin.png" width="120" alt="Violin">               | Violin                      | `geom_violin()`                |
|             <img src="inst/www/geoms/freqpoly.png" width="120" alt="Freqpoly">             | Freqpoly                    | `geom_freqpoly()`              |
|              <img src="inst/www/geoms/dotplot.png" width="120" alt="Dotplot">              | Dotplot                     | `geom_dotplot()`               |
|                   <img src="inst/www/geoms/qq.png" width="120" alt="Qq">                   | Qq                          | `geom_qq()`                    |
|              <img src="inst/www/geoms/qq_line.png" width="120" alt="Qq line">              | Qq line                     | `geom_qq_line()`               |
|                  <img src="inst/www/geoms/rug.png" width="120" alt="Rug">                  | Rug                         | `geom_rug()`                   |
|         <img src="inst/www/geoms/halfeye.png" width="120" alt="Half-eye (ggdist)">         | Half-eye (ggdist)           | `ggdist::stat_halfeye()`       |
|        <img src="inst/www/geoms/slab.png" width="120" alt="Density slab (ggdist)">         | Density slab (ggdist)       | `ggdist::stat_slab()`          |
|            <img src="inst/www/geoms/dots.png" width="120" alt="Dots (ggdist)">             | Dots (ggdist)               | `ggdist::stat_dots()`          |
| <img src="inst/www/geoms/pointinterval.png" width="120" alt="Point and interval (ggdist)"> | Point and interval (ggdist) | `ggdist::stat_pointinterval()` |
|                                      **Relationship**                                      |                             |                                |
|               <img src="inst/www/geoms/point.png" width="120" alt="Points">                | Points                      | `geom_point()`                 |
|          <img src="inst/www/geoms/jitter.png" width="120" alt="Jittered points">           | Jittered points             | `geom_jitter()`                |
|             <img src="inst/www/geoms/smooth.png" width="120" alt="Trend line">             | Trend line                  | `geom_smooth()`                |
|                <img src="inst/www/geoms/count.png" width="120" alt="Count">                | Count                       | `geom_count()`                 |
|             <img src="inst/www/geoms/quantile.png" width="120" alt="Quantile">             | Quantile                    | `geom_quantile()`              |
|               <img src="inst/www/geoms/bin_2d.png" width="120" alt="Bin 2d">               | Bin 2d                      | `geom_bin_2d()`                |
|                  <img src="inst/www/geoms/hex.png" width="120" alt="Hex">                  | Hex                         | `geom_hex()`                   |
|           <img src="inst/www/geoms/density_2d.png" width="120" alt="Density 2d">           | Density 2d                  | `geom_density_2d()`            |
|    <img src="inst/www/geoms/density_2d_filled.png" width="120" alt="Density 2d filled">    | Density 2d filled           | `geom_density_2d_filled()`     |
|                                       **Comparison**                                       |                             |                                |
|           <img src="inst/www/geoms/col.png" width="120" alt="Columns (values)">            | Columns (values)            | `geom_col()`                   |
|             <img src="inst/www/geoms/bar.png" width="120" alt="Bars (counts)">             | Bars (counts)               | `geom_bar()`                   |
|           <img src="inst/www/geoms/pointrange.png" width="120" alt="Pointrange">           | Pointrange                  | `geom_pointrange()`            |
|             <img src="inst/www/geoms/errorbar.png" width="120" alt="Errorbar">             | Errorbar                    | `geom_errorbar()`              |
|             <img src="inst/www/geoms/crossbar.png" width="120" alt="Crossbar">             | Crossbar                    | `geom_crossbar()`              |
|            <img src="inst/www/geoms/linerange.png" width="120" alt="Linerange">            | Linerange                   | `geom_linerange()`             |
|                                       **Over time**                                        |                             |                                |
|                 <img src="inst/www/geoms/line.png" width="120" alt="Line">                 | Line                        | `geom_line()`                  |
|                 <img src="inst/www/geoms/area.png" width="120" alt="Area">                 | Area                        | `geom_area()`                  |
|                 <img src="inst/www/geoms/step.png" width="120" alt="Step">                 | Step                        | `geom_step()`                  |
|               <img src="inst/www/geoms/ribbon.png" width="120" alt="Ribbon">               | Ribbon                      | `geom_ribbon()`                |
|                 <img src="inst/www/geoms/path.png" width="120" alt="Path">                 | Path                        | `geom_path()`                  |
|                                   **Heatmaps and grids**                                   |                             |                                |
|                <img src="inst/www/geoms/tile.png" width="120" alt="Tiles">                 | Tiles                       | `geom_tile()`                  |
|               <img src="inst/www/geoms/raster.png" width="120" alt="Raster">               | Raster                      | `geom_raster()`                |
|              <img src="inst/www/geoms/contour.png" width="120" alt="Contour">              | Contour                     | `geom_contour()`               |
|       <img src="inst/www/geoms/contour_filled.png" width="120" alt="Contour filled">       | Contour filled              | `geom_contour_filled()`        |
|                                    **Reference lines**                                     |                             |                                |
|                <img src="inst/www/geoms/hline.png" width="120" alt="Hline">                | Hline                       | `geom_hline()`                 |
|                <img src="inst/www/geoms/vline.png" width="120" alt="Vline">                | Vline                       | `geom_vline()`                 |
|               <img src="inst/www/geoms/abline.png" width="120" alt="Abline">               | Abline                      | `geom_abline()`                |
|                                    **Shapes and text**                                     |                             |                                |
|             <img src="inst/www/geoms/text.png" width="120" alt="Text labels">              | Text labels                 | `geom_text()`                  |
|                <img src="inst/www/geoms/label.png" width="120" alt="Label">                | Label                       | `geom_label()`                 |
|              <img src="inst/www/geoms/segment.png" width="120" alt="Segment">              | Segment                     | `geom_segment()`               |
|                <img src="inst/www/geoms/curve.png" width="120" alt="Curve">                | Curve                       | `geom_curve()`                 |
|                 <img src="inst/www/geoms/rect.png" width="120" alt="Rect">                 | Rect                        | `geom_rect()`                  |
|              <img src="inst/www/geoms/polygon.png" width="120" alt="Polygon">              | Polygon                     | `geom_polygon()`               |
|                <img src="inst/www/geoms/spoke.png" width="120" alt="Spoke">                | Spoke                       | `geom_spoke()`                 |

The 'ggdist' chart types require the 'ggdist' package
(`install.packages("ggdist")`). The code calls them as `ggdist::...()`, so
that no `library(ggdist)` is needed. Chart types added in newer versions of
'ggplot2' are listed under _Other_.

## License

MIT
