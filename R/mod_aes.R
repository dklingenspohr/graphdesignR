# graphdesignR aesthetics module - map data columns to aesthetics
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Aesthetics                                                                   #
# ---------------------------------------------------------------------------- #
# names of all aesthetics and helpers shared by the column selects            #
# ============================================================================ #

#' @noRd
.aes_names <- function() {
  c("x", "y", "colour", "fill", "size", "shape", "group", "label", .aes_extra())
}

#' @noRd
.aes_extra <- function() {
  # Shown in a layer card only while its chart type needs them (error bars,
  # segments, contours, qq), so cards stay short for the common ones.
  # Reference lines take a number (Geom) or one line per value of a column.
  c("ymin", "ymax", "xmin", "xmax", "xend", "yend", "z", "sample", "angle", "radius",
    "xintercept", "yintercept")
}

# ============================================================================ #
# Aesthetics Helpers                                                           #
# ---------------------------------------------------------------------------- #
# labels and choices shared by ui and server                                   #
# ============================================================================ #

#' @noRd
.aes_need <- function(groups, mapped) {
  # groups as ggplot2 writes them: "x" or alternatives "ymin|xmin". Returns
  # per aesthetic its badge text and whether its group is still unmapped.
  out <- list()
  for (g in groups) {
    alts <- intersect(strsplit(g, "|", fixed = TRUE)[[1]], .aes_names())
    miss <- !any(alts %in% mapped)
    for (a in alts) {
      # A plain requirement beats an alternative naming the same aesthetic.
      if (identical(out[[a]]$text, "required")) next
      others <- setdiff(alts, a)
      out[[a]] <- list(text = if (length(others)) paste("required, or", paste(others, collapse = " / "))
                              else "required",
                       others = others, missing = miss)
    }
  }
  out
}

#' @noRd
.layer_column_choices <- function(data, inherited) {
  # A layer leaves a column empty to take layer 1's; saying which column
  # that is shows what the layer really uses.
  # "(none)" drops even an inherited column: aes(x = NULL) in the code.
  from <- if (is.null(inherited)) "(same as layer 1: none)" else paste0("(same as layer 1: ", inherited, ")")
  c("(none)" = .no_column(), structure("", names = from), names(data))
}

#' @noRd
.no_column <- function() {
  # Select value for a layer's NA mapping; a select cannot hold NA, and no
  # sensible data frame column is called this.
  ".gd_none"
}

#' @noRd
.foreign_column <- function(v, data) {
  # A column select of the old UI can still report after a dataset switch,
  # undo or variant load; its column is not in the current data and must not
  # reach the spec. "" and "(none)" are always valid.
  is.character(v) && length(v) == 1 && nzchar(v) && !identical(v, .no_column()) && !v %in% names(data)
}

#' @noRd
.column_value <- function(v) {
  if (length(v) == 1 && is.na(v)) .no_column() else .or_empty(v)
}

#' @noRd
.column_choices <- function(data) {
  # Empty string is the "not mapped" sentinel - no data frame column can be
  # named "" and the server turns it into NULL.
  c("(none)" = "", names(data))
}

#' @noRd
.or_empty <- function(x) {
  .or_default(x, "")
}

#' @noRd
.or_default <- function(x, default) {
  # Base R's %||% needs R >= 4.4; the package supports R >= 4.1.
  if (is.null(x)) default else x
}

# nolint end
