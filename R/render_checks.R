# graphdesignR render checks - explain why a plot cannot be drawn
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Pre-Render Checks                                                            #
# ---------------------------------------------------------------------------- #
# catch known problems from spec and data before ggplot2 fails cryptically     #
# ============================================================================ #

#' @noRd
.render_problem <- function(spec, data) {
  # Returns one user-facing sentence for the first problem found, or NULL.
  # Order matters: a missing column explains a missing aesthetic, not the
  # other way round.
  catalog <- .geom_catalog()
  for (layer in spec$layers) {
    # Layer mappings override the global ones, as in ggplot2.
    mapping <- spec$mapping
    layer_map <- .drop_empty(layer$mapping)
    mapping[names(layer_map)] <- layer_map
    mapping <- .drop_na(.drop_empty(mapping))
    cols    <- c(unlist(mapping, use.names = FALSE), .facet_vars(spec$facet))
    absent  <- setdiff(cols, names(data))
    if (length(absent)) {
      return(sprintf("Cannot render: the %s %s not exist in %s. Pick another column under Geom or Colours.",
                     if (length(absent) > 1) "columns" else "column",
                     paste(.quote_list(absent), if (length(absent) > 1) "do" else "does"), spec$data_name))
    }
    # A hidden layer only keeps the axes; incomplete ones are left out of the code.
    if (isTRUE(layer$hidden)) next

    ext <- .ext_geoms()[[layer$geom]]
    if (!is.null(ext) && !requireNamespace(ext$pkg, quietly = TRUE)) {
      return(sprintf("Cannot render: %s comes from the package %s. Install it with install.packages(\"%s\").",
                     ext$label, ext$pkg, ext$pkg))
    }
    # Reference lines take their position as a number in the layer card.
    pos <- c(hline = "yintercept", vline = "xintercept")[layer$geom]
    if (!is.na(pos) && is.null(layer$params[[pos]]) && is.null(mapping[[pos]])) {
      return(sprintf("Cannot render: a %s line needs a position. Enter %s under Geom, or pick a column for it under More options.",
                     if (pos == "yintercept") "horizontal" else "vertical", pos))
    }

    entry <- catalog[[layer$geom]]
    if (is.null(entry)) next
    missing <- setdiff(entry$aes, names(mapping))
    if (length(missing)) {
      return(sprintf("Cannot render: the chart type %s needs %s. Pick a column for %s in its layer under Geom.",
                     entry$label, .quote_list(missing), .quote_list(missing)))
    }
    extra <- intersect(entry$drop, names(mapping))
    if (length(extra)) {
      return(sprintf("Cannot render: the chart type %s computes %s itself and only takes x. Set %s to (none) in its layer under Geom.",
                     entry$label, .quote_list(extra), .quote_list(extra)))
    }
    if (!is.null(mapping$shape) && is.numeric(data[[mapping$shape]])) {
      return(sprintf("Cannot render: shape needs a categorical column, but %s is numeric. Choose a text or factor column for shape.",
                     .quote_list(mapping$shape)))
    }
  }
  # A log axis cannot show 0 or less; ggplot2 fails with a cryptic message.
  for (a in c("x", "y")) {
    sc <- spec$scales[[a]]
    col <- data[[.or_empty(spec$mapping[[a]])]]
    if (is.null(sc$breaks) && !is.null(names(sc$labels)) && is.numeric(col)) {
      return(sprintf("Cannot render: the %s axis has new names for categories, but %s holds numbers. Set Tick marks to Automatic under Axes.", a, spec$mapping[[a]]))
    }
    if (isTRUE(sc$log) && any(sc$limits <= 0, na.rm = TRUE)) {
      return(sprintf("Cannot render: a logarithmic %s axis needs a range above 0. Change the range or untick Logarithmic under Axes.", a))
    }
  }
  NULL
}

# ============================================================================ #
# Error Translation                                                            #
# ---------------------------------------------------------------------------- #
# fallback for errors only ggplot2 can detect, mapped to a hint by pattern      #
# ============================================================================ #

#' @noRd
.explain_warning <- function(msg) {
  # ggplot2 still draws, but something is likely not what was meant. Same
  # idea as .explain_error: known texts in plain words, the rest as is.
  msg <- trimws(gsub("\\s*\n\\s*", " ", .strip_ansi(msg)))
  rules <- list(
    c("^Removed ([0-9]+) rows? containing.*",
      "\\1 rows are not drawn: they have missing values or lie outside the axis range (Axes)."),
    c("^Continuous (x|y) aesthetic.*did you forget.*group.*",
      "\\1 is a number column, so all values form one group. For one box or violin per value, choose a categorical column for \\1."),
    c(".*aesthetics were dropped during statistical transformation: ([a-z_, ]+)\\..*",
      "\\1 was ignored: this chart type summarises the data, and a number column cannot split it into groups. Colour by a categorical column instead."),
    c("^Orientation is not uniquely specified.*",
      "Both x and y are numbers, so the chart is drawn vertically. Make x a category for one shape per group."),
    c("^Raster pixels are placed at uneven.*",
      "Raster needs evenly spaced x and y values; the cells were shifted. Tiles handle uneven spacing."),
    c(".*requires non-overlapping x intervals.*",
      "Bars overlap: x values lie closer together than the bar width. Make the bars narrower or use points.")
  )
  for (r in rules) if (grepl(r[1], msg, perl = TRUE)) return(sub(r[1], r[2], msg, perl = TRUE))
  msg
}

#' @noRd
.explain_error <- function(msg, mapped = character(0)) {
  # ggplot2 wraps long messages; one line keeps a list of aesthetics whole
  # for the patterns below ("ymin and\n  ymax" was cut to "ymin and").
  msg <- gsub("\\s*\n\\s*", " ", .strip_ansi(msg))
  # "missing aesthetics: y" although y is set means the layer's statistic
  # dropped it (a dotplot bins along x by default); asking to pick a column
  # for y would send the user in circles.
  miss <- regmatches(msg, regexec("requires the following missing aesthetics: ([^.\n]+)", msg))[[1]]
  if (length(miss) == 2) {
    need <- trimws(strsplit(gsub("`", "", miss[2]), ",| and ")[[1]])
    need <- need[nzchar(need)]
    if (length(need) && all(need %in% mapped)) {
      return(sprintf(paste("Cannot render: %s is set, but this layer drops it while computing.",
                           "A dotplot, for example, bins along x unless binaxis is \"y\":",
                           "set binaxis to y in the layer, or set %s to (none) under Geom."),
                     .quote_list(need), .quote_list(need)))
    }
  }
  rules <- list(
    c("requires the following missing aesthetics: ([^.\n]+)",
      "Cannot render: this geom needs \\1. Pick a column for it under Geom."),
    c("requires two of the following aesthetics: ([^.]+)",
      "Cannot render: this geom needs two of \\1. Pick columns for them under Geom."),
    c("[Tt]he package .?([A-Za-z0-9.]+).? is required|there is no package called .([A-Za-z0-9.]+).",
      "Cannot render: this geom needs the package \\1\\2. Install it with install.packages(\"\\1\\2\")."),
    c("must only have an? .?x.? or .?y.? aesthetic",
      "Cannot render: this geom takes x or y, not both. Set one of them to (none) under Geom."),
    c("[Cc]ontinuous variable cannot be mapped to (the )?.?shape",
      "Cannot render: shape needs a categorical column. Choose a text or factor column for shape."),
    c("[Dd]iscrete values? supplied to (a )?continuous scale|[Cc]ontinuous values? supplied to (a )?discrete scale",
      "Cannot render: a column's type does not fit this geom (numbers vs. categories). Try another column."),
    c("object '([^']+)' not found",
      "Cannot render: '\\1' was not found in the data. Pick another column under Geom or Colours.")
  )
  for (r in rules) {
    hit <- regmatches(msg, regexpr(r[1], msg, perl = TRUE))
    if (length(hit)) return(sub(r[1], r[2], hit, perl = TRUE))
  }
  # Unknown error: keep ggplot2's own text, it is still the best hint.
  paste("Cannot render:", trimws(msg))
}

#' @noRd
.quote_list <- function(x) {
  paste0("'", x, "'", collapse = " and ")
}

#' @noRd
.strip_ansi <- function(x) {
  # ggplot2/cli messages carry terminal colour codes that show up as garbage
  # in the browser.
  gsub("\033\\[[0-9;]*m", "", x)
}

# nolint end
