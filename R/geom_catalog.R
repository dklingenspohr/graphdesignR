# graphdesignR geom catalog - curated geoms with their controls
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Curated Geoms                                                                #
# ---------------------------------------------------------------------------- #
# required aesthetics and the few parameters worth a control, per geom         #
# ============================================================================ #

#' @noRd
.geom_catalog <- function() {
  # Defaults mirror what ggplot2 draws when the argument is absent, so a
  # control resting on its default writes NULL and adds no code.
  # drop: aesthetics the geom's stat refuses together with x (stat_count and
  # stat_bin error on x + y), removed from the mapping when switching to it.
  alpha <- .ctl_num(1, 0, 1, 0.05)
  list(
    point     = list(label = "Point",     aes = c("x", "y"),
                     params = list(size  = .ctl_num(1.5, 0.5, 10, 0.5), alpha = alpha,
                                   shape = .ctl_select(19, c("Solid circle" = 19, "Circle" = 1,
                                                             "Triangle" = 17, "Square" = 15,
                                                             "Diamond" = 18, "Filled circle" = 21)))),
    line      = list(label = "Line",      aes = c("x", "y"),
                     params = list(linewidth = .ctl_num(0.5, 0.1, 5, 0.1),
                                   linetype  = .ctl_select("solid", c("solid", "dashed", "dotted",
                                                                      "dotdash", "longdash", "twodash")),
                                   alpha = alpha)),
    col       = list(label = "Column (values)", aes = c("x", "y"),
                     params = list(width = .ctl_num(0.9, 0.1, 1, 0.05), alpha = alpha)),
    bar       = list(label = "Bar (counts)",    aes = c("x"), drop = "y",
                     params = list(width = .ctl_num(0.9, 0.1, 1, 0.05), alpha = alpha)),
    histogram = list(label = "Histogram", aes = c("x"), drop = "y",
                     params = list(bins = .ctl_num(30, 1, 200, 1), alpha = alpha)),
    boxplot   = list(label = "Boxplot",   aes = c("y"),
                     params = list(notch = .ctl_check(FALSE), varwidth = .ctl_check(FALSE),
                                   alpha = alpha)),
    violin    = list(label = "Violin",    aes = c("x", "y"),
                     params = list(trim = .ctl_check(TRUE), alpha = alpha)),
    density   = list(label = "Density",   aes = c("x"), drop = "y",
                     params = list(adjust = .ctl_num(1, 0.1, 5, 0.1), alpha = alpha)),
    area      = list(label = "Area",      aes = c("x", "y"),
                     params = list(alpha = alpha)),
    smooth    = list(label = "Smooth",    aes = c("x", "y"),
                     params = list(method = .ctl_select("", c("auto" = "", "lm", "loess", "glm")),
                                   se = .ctl_check(TRUE),
                                   linewidth = .ctl_num(1, 0.1, 5, 0.1))),
    tile      = list(label = "Tile",      aes = c("x", "y"),
                     params = list(alpha = alpha)),
    text      = list(label = "Text",      aes = c("x", "y", "label"),
                     params = list(size = .ctl_num(3.87, 1, 15, 0.5), alpha = alpha,
                                   check_overlap = .ctl_check(FALSE)))
  )
}

#' @noRd
.geom_choices <- function() {
  cat <- .geom_catalog()
  structure(names(cat), names = vapply(cat, `[[`, character(1), "label"))
}

# ============================================================================ #
# Control Definitions                                                          #
# ---------------------------------------------------------------------------- #
# plain lists describing one input; the ui builder turns them into widgets     #
# ============================================================================ #

#' @noRd
.ctl_num <- function(default, min, max, step) {
  list(type = "num", default = default, min = min, max = max, step = step)
}

#' @noRd
.ctl_select <- function(default, choices) {
  # selectInput always returns strings; numeric choices are cast back so the
  # generated code says shape = 17, not shape = "17".
  list(type = "select", default = default, choices = choices, numeric = is.numeric(choices))
}

#' @noRd
.ctl_check <- function(default) {
  list(type = "check", default = default)
}

#' @noRd
.build_ctl_input <- function(id, label, ctl, value = ctl$default) {
  tipped <- .with_tip(label, paste0("param.", label))
  switch(ctl$type,
    num    = .slider_steps(id, tipped, min = ctl$min, max = ctl$max,
                           step = ctl$step, value = value),
    select = shiny::selectInput(id, tipped, choices = ctl$choices, selected = value),
    check  = shiny::checkboxInput(id, tipped, value = value)
  )
}

#' @noRd
.ctl_value <- function(ctl, raw) {
  # A value equal to the default is stored as NULL, see architecture.md.
  # Sliders arrive as integer when the value is whole (JSON), so numbers are
  # cast to double before comparing - identical(1L, 1) is FALSE.
  numeric <- identical(ctl$type, "num") || (identical(ctl$type, "select") && ctl$numeric)
  value   <- if (numeric) as.numeric(raw) else raw
  if (identical(value, ctl$default)) NULL else value
}

# nolint end
