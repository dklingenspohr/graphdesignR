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
#' The app is started in one of two ways:
#' \enumerate{
#'   \item Without arguments, a set of example datasets (\code{mtcars},
#'      \code{iris}, \code{mpg}, \code{diamonds}, \code{economics}) can be
#'      chosen inside the app.
#'   \item With a data frame, the app works on that data. The generated code
#'      refers to the data by the name of the object passed in.
#' }
#'
#' @param x Data frame to plot, or \code{NULL} to choose from example
#'    datasets inside the app. Default \code{NULL}.
#' @return Called for its side effect of launching the app. Returns
#'    \code{NULL} invisibly once the app is closed.
#' @examples
#' if (interactive()) {
#'   graphdesignR()
#'   graphdesignR(mtcars)
#' }
#' @export
graphdesignR <- function(x = NULL) {
  .check_input(x)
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
  # ggplot2 >= 4.0 objects are S7 ("ggplot2::ggplot"), older ones S3 ("ggplot").
  if (inherits(x, c("ggplot", "ggplot2::ggplot"))) stop("importing ggplot objects is not supported yet.")
  if (!is.null(x) && !is.data.frame(x)) stop("x must be a data frame or NULL.")
  if (is.data.frame(x) && ncol(x) == 0) stop("x must have at least one column.")
}

# ============================================================================ #
# Data Helpers                                                                 #
# ---------------------------------------------------------------------------- #
# example data offered when the app is started without arguments              #
# ============================================================================ #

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
