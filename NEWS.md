# graphdesignR 0.1.0

* First release.
* `graphdesignR()` opens a 'shiny' app to design 'ggplot2' graphics with
  point-and-click controls and shows the reproducible code.
* Starts from example datasets, a data frame or an existing ggplot object.
* Layers with any 'ggplot2' geom, aesthetics, scales, coordinate systems,
  facets, theme, labels and legend.
* Undo/redo and up to four saved variants to compare.
* Six menus in the order of work: Layer, Geom, Colours, Axes, Text, Style.
* Chart types grouped by purpose with search and example pictures; half-eye,
  slab, dots and point-interval from 'ggdist' when it is installed.
* Zoom without dropping data (`coord_cartesian()`), renamed categories on
  axes, reference lines from a column.
* Warnings from 'ggplot2' shown in plain words next to the code.
* Without arguments, the data frames of the workspace can be chosen.
* Save and Exit returns a ggplot object, a PNG or an SVG file.
