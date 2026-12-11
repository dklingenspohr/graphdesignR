# graphdesignR entry point - launch the interactive ggplot2 design app
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Exported Entry Point                                                         #
# ---------------------------------------------------------------------------- #
# the only function users call; routes input to the matching app setup         #
# ============================================================================ #

#' Interactive Design of ggplot2 Graphics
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
#' Close the app window, or press Esc in the console, to return to R.
#'
#' @section The app:
#' The sidebar sets the preview size and holds five tabs:
#' \describe{
#'   \item{Layers}{Any number of layers with any ggplot2 geom; reorder,
#'      delete and set parameters such as size, alpha and shape. Below the
#'      layers, the legend: titles, entry labels, position and direction.}
#'   \item{Aesthetics}{Column mappings and facets (wrap or grid, shared or
#'      free axes). With two or more layers, the mappings belong to the
#'      layer chosen as active layer above the tabs.}
#'   \item{Scales}{Colour and fill palettes, axis limits, log axes, breaks and
#'      the coordinate system.}
#'   \item{Theme}{Base theme, text size, font family, grid lines and
#'      backgrounds.}
#'   \item{Labels}{Title, subtitle, caption, axis titles and tick labels, each
#'      with size, face, colour, font, alignment and angle.}
#' }
#' Above the plot, changes can be undone and redone, and up to four variants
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
#'    choose from example datasets inside the app. Default \code{NULL}.
#' @return Called for its side effect of launching the app. Returns
#'    \code{NULL} invisibly once the app is closed.
#' @examples
#' if (interactive()) {
#'   graphdesignR()
#'   graphdesignR(mtcars)
#'
#'   library(ggplot2)
#'   p <- ggplot(mtcars, aes(wt, mpg)) + geom_point() + theme_minimal()
#'   graphdesignR(p)
#' }
#' @export
graphdesignR <- function(x = NULL) {
  .check_input(x)
  if (.is_ggplot(x)) {
    # The plot keeps its data but not the data's name; look it up in the
    # caller's environment so the generated code stays runnable.
    data_name <- .find_data_name(x$data, parent.frame())
    spec      <- .spec_from_ggplot(x, data_name)
    .run_app(structure(list(x$data), names = data_name), picker = FALSE, spec = spec)
    return(invisible(NULL))
  }
  # The generated code must name the data the way the user does, which is only
  # possible when a plain object name was passed in.
  arg       <- substitute(x)
  data_name <- if (is.name(arg)) as.character(arg) else "data"
  datasets  <- if (is.null(x)) .example_datasets() else structure(list(x), names = data_name)
  .run_app(datasets, picker = is.null(x))
  invisible(NULL)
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
.example_datasets <- function() {
  # Names are exactly what the generated code uses; all resolve once
  # library(ggplot2) is attached, which the generated code needs anyway.
  list(mtcars    = datasets::mtcars,
       iris      = datasets::iris,
       mpg       = ggplot2::mpg,
       diamonds  = ggplot2::diamonds,
       economics = ggplot2::economics)
}

#' @noRd
.default_mapping <- function(data) {
  # Start with something drawable instead of an empty plot: the first two
  # numeric columns, falling back to the first two columns of any type.
  num  <- names(data)[vapply(data, is.numeric, logical(1))]
  cols <- if (length(num) >= 2) num else names(data)
  list(x = cols[1], y = if (length(cols) >= 2) cols[2] else NULL)
}

# nolint end
