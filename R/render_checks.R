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
    mapping <- .drop_empty(mapping)
    cols    <- c(unlist(mapping, use.names = FALSE), .facet_vars(spec$facet))
    absent  <- setdiff(cols, names(data))
    if (length(absent)) {
      return(sprintf("Cannot render: the column %s does not exist in %s. Pick another column under Aesthetics.",
                     .quote_list(absent), spec$data_name))
    }

    entry <- catalog[[layer$geom]]
    if (is.null(entry)) next
    missing <- setdiff(entry$aes, names(mapping))
    if (length(missing)) {
      return(sprintf("Cannot render: the %s geom needs %s. Pick a column for %s under Aesthetics.",
                     entry$label, .quote_list(missing), .quote_list(missing)))
    }
    extra <- intersect(entry$drop, names(mapping))
    if (length(extra)) {
      return(sprintf("Cannot render: the %s geom computes %s itself and only takes x. Set %s to (none) under Aesthetics.",
                     entry$label, .quote_list(extra), .quote_list(extra)))
    }
    if (!is.null(mapping$shape) && is.numeric(data[[mapping$shape]])) {
      return(sprintf("Cannot render: shape needs a categorical column, but %s is numeric. Choose a text or factor column for shape.",
                     .quote_list(mapping$shape)))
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
.explain_error <- function(msg) {
  msg   <- .strip_ansi(msg)
  rules <- list(
    c("requires the following missing aesthetics: ([^.\n]+)",
      "Cannot render: this geom needs \\1. Pick a column for it under Aesthetics."),
    c("must only have an? .?x.? or .?y.? aesthetic",
      "Cannot render: this geom takes x or y, not both. Set one of them to (none) under Aesthetics."),
    c("[Cc]ontinuous variable cannot be mapped to (the )?.?shape",
      "Cannot render: shape needs a categorical column. Choose a text or factor column for shape."),
    c("[Dd]iscrete values? supplied to (a )?continuous scale|[Cc]ontinuous values? supplied to (a )?discrete scale",
      "Cannot render: a column's type does not fit this geom (numbers vs. categories). Try another column."),
    c("object '([^']+)' not found",
      "Cannot render: '\\1' was not found in the data. Pick another column under Aesthetics.")
  )
  for (r in rules) {
    hit <- regmatches(msg, regexpr(r[1], msg, perl = TRUE))
    if (length(hit)) return(sub(r[1], r[2], hit, perl = TRUE))
  }
  # Unknown error: keep ggplot2's own lines, they are still the best hint.
  lines <- trimws(strsplit(msg, "\n", fixed = TRUE)[[1]])
  paste("Cannot render:", paste(lines[nzchar(lines)], collapse = " "))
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
