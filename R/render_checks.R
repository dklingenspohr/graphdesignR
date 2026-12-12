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

    # Reference lines take their position as a number in the layer card.
    pos <- c(hline = "yintercept", vline = "xintercept")[layer$geom]
    if (!is.na(pos) && is.null(layer$params[[pos]])) {
      return(sprintf("Cannot render: a %s line needs a position. Enter %s under Geom.",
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
