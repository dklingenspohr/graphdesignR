# graphdesignR entry point - launch the interactive ggplot2 design app
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Exported Entry Point                                                         #
# ---------------------------------------------------------------------------- #
# the only function users call; routes input to the matching app setup         #
# ============================================================================ #

#' Interactive Design of ggplot2 Graphs
#'
#' Launch a Shiny app in which a ggplot2 graphic is built and styled with
#' point-and-click controls. Every change is previewed immediately and the
#' matching, reproducible ggplot2 code is shown and can be copied.
#'
#' @details
#' The app is started in one of three ways:
#' \enumerate{
#'   \item Without arguments, a set of example datasets (\code{mtcars},
#'      \code{iris}, \code{mpg}, \code{diamonds}, \code{economics}) can be
#'      chosen inside the app.
#'   \item With a data frame, the app works on that data. The generated code
#'      refers to the data by the name of the object passed in.
#'   \item With a ggplot object, the app starts from that plot. Its layers,
#'      column mappings, labels, scales, coordinate system, facets and theme
#'      settings are taken over; a warning lists everything that could not be
#'      imported.
#' }
#'
#' The generated code only needs \code{library(ggplot2)} and the data to run.
#' Press \strong{Save and Exit as ggplot} (or \strong{PNG}, \strong{SVG}) below the plot, or
#' close the app window, to return to R with the finished plot. Press Esc in the console to quit without a result.
#'
#' @section The app:
#' The sidebar holds six menus in the order of work:
#' \describe{
#'   \item{Layer}{The list of layers: add, drag to reorder, hide, copy,
#'      rename and delete.}
#'   \item{Geom}{For the chosen layer: any ggplot2 geom, its columns and
#'      parameters such as size, transparency and shape.}
#'   \item{Colours}{For the chosen layer: colour by a column or one colour,
#'      size and shape by a column. For the whole plot: palettes and the
#'      legend with position, direction, titles and entry names.}
#'   \item{Axes}{One card per axis with title, range, log scale, tick marks,
#'      tick label angle and text style; swap the axes or make the plot round;
#'      split into panels (facets).}
#'   \item{Text}{Title, subtitle and caption with size, face, colour and
#'      alignment; the size of all text.}
#'   \item{Style}{Presets (Minimal, Classic, Grey, Black & white, Light,
#'      Dark) and the one font for all text; under Custom, backgrounds,
#'      frame, grid lines, axis lines, tick marks, text colours, legend box
#'      and margin on top of the preset.}
#' }
#' Above the plot, changes can be undone and redone, the layer that Geom and
#' Colours change is chosen, and up to four variants
#' can be saved and compared side by side. Below the plot, the code can be
#' copied.
#'
#' @section Importing a plot:
#' Mappings with expressions (such as \code{aes(x = log(price))}), layers with
#' their own data or a non-default position, facets by several columns, and
#' scales or theme settings without a control in the app are not taken over.
#' They are listed in a warning when the app starts.
#'
#' @param x Data frame or ggplot object to start from, or \code{NULL} to
#'    choose inside the app from the data frames in your workspace and
#'    example datasets. Default \code{NULL}.
#' @return The finished plot as a ggplot object once the app is
#'    closed with Save and Exit or by closing its window; \code{NULL} if the
#'    plot cannot be built. Assign it to keep it:
#'    \code{p <- graphdesignR(mtcars)}. Called without assignment, the plot is
#'    printed and stays available as \code{.Last.value} until the next
#'    command: \code{p <- .Last.value}. To keep it small, its data holds only
#'    the columns the plot uses. With Save and Exit as PNG or SVG, the
#'    file at the preview size (PNG at double pixel density) as raw bytes of
#'    class \code{graphdesignR_file}; save it with
#'    \code{writeBin(as.vector(p), "plot.png")} (or \code{.svg}).
#' @examples
#' if (interactive()) {
#'   graphdesignR()
#'   p <- graphdesignR(mtcars)
#'
#'   library(ggplot2)
#'   p <- ggplot(mtcars, aes(wt, mpg)) +
#'     geom_point() +
#'     theme_minimal()
#'   graphdesignR(p)
#' }
#' @export
graphdesignR <- function(x = NULL) {
  .check_input(x)
  if (.is_ggplot(x)) {
    # The plot keeps its data but not the data's name; look it up in the
    # caller's environment so the generated code stays runnable.
    data_name <- .find_data_name(x$data, parent.frame())
    spec <- .spec_from_ggplot(x, data_name)
    return(.returned(.run_app(structure(list(x$data), names = data_name), picker = FALSE, spec = spec)))
  }
  # The generated code must name the data the way the user does, which is only
  # possible when a plain object name was passed in.
  arg <- substitute(x)
  data_name <- if (is.name(arg)) as.character(arg) else "data"
  # Without data, the caller's own data frames come first, then the examples.
  datasets <- if (is.null(x)) {
    c(.env_datasets(parent.frame()), .example_datasets())
  } else {
    structure(list(x), names = data_name)
  }
  .returned(.run_app(datasets, picker = is.null(x)))
}

#' @noRd
.returned <- function(p) {
  # R cannot tell whether the call is assigned. So the result is visible
  # (unassigned, the plot is drawn and can be exported from there) and a
  # message says how to keep it: .Last.value holds it until the next command.
  if (is.null(p)) {
    return(p)
  }
  if (inherits(p, "graphdesignR_file")) {
    # A file, not a ggplot: ggsave() cannot take it, writeBin() saves it.
    type <- attr(p, "type")
    message(sprintf(
      "\n%s file returned. Not assigned? Run p <- .Last.value now to keep it.\n\nSave it with writeBin(as.vector(p), \"plot.%s\").",
      toupper(type), type
    ))
  } else {
    message("\nPlot returned. Not assigned? Run p <- .Last.value now to keep it.\n\nSave it with ggplot2::ggsave(\"plot.png\", p).")
  }
  p
}

# ============================================================================ #
# Input Validation                                                             #
# ---------------------------------------------------------------------------- #
# stop() checks that only the graphdesignR() entry point performs              #
# ============================================================================ #

#' @noRd
.check_input <- function(x) {
  if (.is_ggplot(x)) {
    if (!is.data.frame(x$data)) stop("the plot must have its data in ggplot(data, ...).")
    return(invisible())
  }
  if (!is.null(x) && !is.data.frame(x)) stop("x must be a data frame, a ggplot object or NULL.")
  if (is.data.frame(x) && ncol(x) == 0) stop("x must have at least one column.")
}

# ============================================================================ #
# Data Helpers                                                                 #
# ---------------------------------------------------------------------------- #
# example data offered when the app is started without arguments              #
# ============================================================================ #

#' @noRd
.is_ggplot <- function(x) {
  # ggplot2 >= 4.0 objects are S7 ("ggplot2::ggplot"), older ones S3 ("ggplot").
  inherits(x, c("ggplot", "ggplot2::ggplot"))
}

#' @noRd
.env_datasets <- function(env) {
  # Data frames in the caller's environment (the workspace, usually), read
  # only. An example of the same name is shadowed there too, so the user's
  # object wins and the code still runs as shown.
  objs <- mget(ls(env), envir = env, inherits = FALSE)
  Filter(is.data.frame, objs)
}

#' @noRd
.example_datasets <- function() {
  # Names are exactly what the generated code uses; all resolve once
  # library(ggplot2) is attached, which the generated code needs anyway.
  list(
    mtcars = datasets::mtcars,
    iris = datasets::iris,
    mpg = ggplot2::mpg,
    diamonds = ggplot2::diamonds,
    economics = ggplot2::economics
  )
}

#' @noRd
.column_descriptions <- function(data, data_name) {
  # What a column holds, shown beside it in the column lists: the example
  # datasets' help pages (shortened), else a label attribute as haven and
  # labelled set it. Columns without either get no box.
  ex <- .example_descriptions()[[data_name]]
  out <- if (!is.null(ex) && identical(data, .example_datasets()[[data_name]])) ex else list()
  for (n in names(data)) {
    lab <- attr(data[[n]], "label", exact = TRUE)
    if (is.character(lab) && length(lab) == 1 && nzchar(lab)) out[[n]] <- lab
  }
  out
}

#' @noRd
.example_descriptions <- function() {
  list(
    mtcars = list(
      mpg = "Miles per (US) gallon", cyl = "Number of cylinders", disp = "Displacement (cubic inches)",
      hp = "Gross horsepower", drat = "Rear axle ratio", wt = "Weight (1000 lbs)",
      qsec = "Quarter mile time (seconds)", vs = "Engine: 0 = V-shaped, 1 = straight",
      am = "Transmission: 0 = automatic, 1 = manual", gear = "Number of forward gears",
      carb = "Number of carburetors"
    ),
    iris = list(
      Sepal.Length = "Sepal length (cm)", Sepal.Width = "Sepal width (cm)",
      Petal.Length = "Petal length (cm)", Petal.Width = "Petal width (cm)",
      Species = "Iris species: setosa, versicolor or virginica"
    ),
    mpg = list(
      manufacturer = "Manufacturer name", model = "Model name", displ = "Engine displacement (litres)",
      year = "Year of manufacture", cyl = "Number of cylinders", trans = "Type of transmission",
      drv = "Drive train: f = front-wheel, r = rear-wheel, 4 = four-wheel drive",
      cty = "City miles per gallon", hwy = "Highway miles per gallon", fl = "Fuel type",
      class = "Type of car"
    ),
    diamonds = list(
      carat = "Weight of the diamond (carat)", cut = "Quality of the cut, from Fair to Ideal",
      color = "Diamond colour, from D (best) to J (worst)",
      clarity = "How clear the diamond is, from I1 (worst) to IF (best)",
      depth = "Total depth percentage: z / mean(x, y)",
      table = "Width of the top relative to the widest point", price = "Price (US dollars)",
      x = "Length (mm)", y = "Width (mm)", z = "Depth (mm)"
    ),
    economics = list(
      date = "Month of data collection", pce = "Personal consumption expenditures (billions of dollars)",
      pop = "Total population (thousands)", psavert = "Personal savings rate",
      uempmed = "Median duration of unemployment (weeks)", unemploy = "Number of unemployed (thousands)"
    )
  )
}

#' @noRd
.default_mapping <- function(data) {
  # Start with something drawable instead of an empty plot: the first two
  # numeric columns, falling back to the first two columns of any type.
  # A date column goes on x first: data over time is read left to right.
  num <- names(data)[vapply(data, is.numeric, logical(1))]
  date <- names(data)[vapply(data, function(v) inherits(v, c("Date", "POSIXt")), logical(1))]
  # ponytail: a numeric column named date/time counts too (txhousing's decimal year)
  date <- c(date, intersect(c("date", "time"), num))
  cols <- if (length(num) >= 2) num else names(data)
  # Its y skips parts of the date (year, month), they would plot time against time.
  if (length(date)) cols <- unique(c(date[1], setdiff(num, c("year", "month", "day")), num, names(data)))
  list(x = cols[1], y = if (length(cols) >= 2) cols[2] else NULL)
}

# nolint end
