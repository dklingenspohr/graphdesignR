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
  # label is what people see (Points, Trend line); the list name stays the
  # ggplot2 name that reaches the code (geom_point, geom_smooth).
  # Defaults mirror what ggplot2 draws when the argument is absent, so a
  # control resting on its default writes NULL and adds no code.
  # drop: aesthetics the geom's stat refuses together with x (stat_count and
  # stat_bin error on x + y), removed from the mapping when switching to it.
  alpha <- .ctl_num(1, 0, 1, 0.05)
  shape <- .ctl_select(19, c("Solid circle" = 19, "Circle" = 1, "Triangle" = 17, "Square" = 15,
                             "Diamond" = 18, "Filled circle" = 21))
  list(
    point     = list(label = "Points",     aes = c("x", "y"),
                     params = list(size = .ctl_num(1.5, 0.5, 10, 0.5), alpha = alpha, shape = shape)),
    # ponytail: ggplot2's own default is 40% of the data resolution, which is
    # 0.4 on category axes; on number axes the slider's 0.4 is only nominal.
    jitter    = list(label = "Jittered points",    aes = c("x", "y"),
                     params = list(width  = .ctl_num(0.4, 0, 2, 0.05),
                                   height = .ctl_num(0.4, 0, 2, 0.05),
                                   size   = .ctl_num(1.5, 0.5, 10, 0.5), alpha = alpha,
                                   shape  = shape)),
    line      = list(label = "Line",      aes = c("x", "y"),
                     params = list(linewidth = .ctl_num(0.5, 0.1, 5, 0.1),
                                   linetype  = .ctl_select("solid", c("solid", "dashed", "dotted",
                                                                      "dotdash", "longdash", "twodash")),
                                   alpha = alpha)),
    col       = list(label = "Columns (values)", aes = c("x", "y"),
                     params = list(width = .ctl_num(0.9, 0.1, 1, 0.05), alpha = alpha)),
    bar       = list(label = "Bars (counts)",   aes = c("x"), drop = "y",
                     params = list(width = .ctl_num(0.9, 0.1, 1, 0.05), alpha = alpha)),
    histogram = list(label = "Histogram", aes = c("x"), drop = "y",
                     params = list(bins = .ctl_num(30, 1, 200, 1), alpha = alpha)),
    boxplot   = list(label = "Box plot",   aes = c("y"),
                     params = list(width = .ctl_num(0.9, 0.05, 1, 0.05),
                                   notch = .ctl_check(FALSE), varwidth = .ctl_check(FALSE),
                                   alpha = alpha)),
    violin    = list(label = "Violin",    aes = c("x", "y"),
                     params = list(trim = .ctl_check(TRUE), alpha = alpha)),
    density   = list(label = "Density curve",   aes = c("x"), drop = "y",
                     params = list(adjust = .ctl_num(1, 0.1, 5, 0.1), alpha = alpha)),
    area      = list(label = "Area",      aes = c("x", "y"),
                     params = list(alpha = alpha)),
    smooth    = list(label = "Trend line",    aes = c("x", "y"),
                     params = list(method = .ctl_select("", c("auto" = "", "lm", "loess", "glm")),
                                   se = .ctl_check(TRUE),
                                   linewidth = .ctl_num(1, 0.1, 5, 0.1))),
    tile      = list(label = "Tiles",      aes = c("x", "y"),
                     params = list(alpha = alpha)),
    text      = list(label = "Text labels",      aes = c("x", "y", "label"),
                     params = list(size = .ctl_num(3.87, 1, 15, 0.5), alpha = alpha,
                                   check_overlap = .ctl_check(FALSE)))
  )
}

#' @noRd
.ext_geoms <- function() {
  # Chart types from other packages (Suggests). fn is the call in the code,
  # written with pkg:: so it runs without library() and the app never attaches
  # a package to the user's session. Not installed: still listed, the plot
  # area says how to install it.
  width <- .ctl_select("", c("66% and 95%" = "", "50%" = 0.5, "80%" = 0.8, "90%" = 0.9, "95%" = 0.95),
                       numeric = TRUE)
  side  <- .ctl_select("topright", c("Right / top" = "topright", "Left / bottom" = "bottomleft", "Both" = "both"))
  just  <- .ctl_numeric(NA)
  scale <- .ctl_num(0.9, 0.1, 1, 0.05)
  alpha <- .ctl_num(1, 0, 1, 0.05)
  smooth <- .ctl_num(1, 0.1, 5, 0.1)
  list(
    halfeye       = list(label = "Half-eye (ggdist)", pkg = "ggdist", fn = "stat_halfeye", aes = "y",
                         params = list(adjust = smooth, .width = width, side = side, scale = scale,
                                       justification = just, alpha = alpha)),
    slab          = list(label = "Density slab (ggdist)", pkg = "ggdist", fn = "stat_slab", aes = "y",
                         params = list(adjust = smooth, side = side, scale = scale,
                                       justification = just, alpha = alpha)),
    dots          = list(label = "Dots (ggdist)", pkg = "ggdist", fn = "stat_dots", aes = "y",
                         params = list(side = side, scale = scale, justification = just, alpha = alpha)),
    pointinterval = list(label = "Point and interval (ggdist)", pkg = "ggdist", fn = "stat_pointinterval",
                         aes = "y", params = list(.width = width))
  )
}

#' @noRd
.geom_fn <- function(geom) {
  # name: the call as written in the code; fun: the function, NULL when its
  # package is not installed (or the geom unknown).
  ext <- .ext_geoms()[[geom]]
  if (!is.null(ext)) {
    fun <- if (requireNamespace(ext$pkg, quietly = TRUE)) get(ext$fn, envir = asNamespace(ext$pkg))
    return(list(name = paste0(ext$pkg, "::", ext$fn), fun = fun))
  }
  list(name = paste0("geom_", geom),
       fun  = get0(paste0("geom_", geom), envir = asNamespace("ggplot2"), mode = "function"))
}

#' @noRd
.geom_purpose <- function() {
  # What a chart type is for, as people look for it. Order within a group:
  # common ones first. A geom of a newer ggplot2 not listed here lands in Other.
  list(
    "Distribution"      = c("histogram", "density", "boxplot", "violin", "freqpoly", "dotplot",
                            "qq", "qq_line", "rug", "halfeye", "slab", "dots", "pointinterval"),
    "Relationship"      = c("point", "jitter", "smooth", "count", "quantile", "bin_2d", "hex",
                            "density_2d", "density_2d_filled"),
    "Comparison"        = c("col", "bar", "pointrange", "errorbar", "crossbar", "linerange"),
    "Over time"         = c("line", "area", "step", "ribbon", "path"),
    "Heatmaps and grids" = c("tile", "raster", "contour", "contour_filled"),
    "Reference lines"   = c("hline", "vline", "abline"),
    "Shapes and text"   = c("text", "label", "segment", "curve", "rect", "polygon", "spoke")
  )
}

#' @noRd
.geom_choices <- function() {
  info   <- c(.geom_catalog(), .generic_geoms(), .ext_geoms())
  groups <- .geom_purpose()
  groups$Other <- setdiff(names(info), unlist(groups))
  groups <- lapply(groups, function(g) {
    g <- intersect(g, names(info))
    structure(g, names = vapply(info[g], `[[`, character(1), "label"))
  })
  Filter(length, groups)
}

#' @noRd
.geom_info <- function(geom) {
  cat <- .geom_catalog()
  if (!is.null(cat[[geom]])) cat[[geom]] else if (!is.null(.ext_geoms()[[geom]])) .ext_geoms()[[geom]]
  else .generic_geoms()[[geom]]
}

# ============================================================================ #
# Generic Geoms                                                                #
# ---------------------------------------------------------------------------- #
# every other geom_*() of ggplot2, with controls read from its own defaults    #
# ============================================================================ #

.gd_cache <- new.env(parent = emptyenv())

#' @noRd
.generic_geoms <- function() {
  # Built once per session from the installed ggplot2, so new geoms of a
  # later version show up without a catalog change. Required aesthetics stay
  # empty: a geom's own list ignores what its stat computes (freqpoly needs
  # no y), so ggplot2's error message is the better hint.
  if (!is.null(.gd_cache$generic)) return(.gd_cache$generic)
  # Not drawable from a data frame alone (map, sf, function), deprecated
  # (errorbarh) or aliases of another name (bin2d, density2d).
  skip <- c(names(.geom_catalog()), "blank", "map", "sf", "sf_label", "sf_text", "function",
            "errorbarh", "bin2d", "density2d", "density2d_filled")
  # Reference lines take their position as a number; ggplot2 gives these
  # arguments no default, so they would get no control. NA = empty field.
  # A column (More options) can give the position instead, so not required.
  refs  <- list(hline = list(yintercept = .ctl_numeric(NA)),
                vline = list(xintercept = .ctl_numeric(NA)),
                abline = list(intercept = .ctl_numeric(NA), slope = .ctl_numeric(NA)),
                # Binning lives in the stat with a NULL default (30 bins).
                bin_2d = list(bins = .ctl_numeric(NA), binwidth = .ctl_numeric(NA)),
                hex    = list(bins = .ctl_numeric(NA), binwidth = .ctl_numeric(NA)))
  enums <- list(direction = c("hv", "vh", "mid"), binaxis = c("x", "y"),
                stackdir = c("up", "down", "center", "centerwhole"),
                method = c("dotdensity", "histodot"), contour_var = c("density", "ndensity", "count"),
                outline.type = c("both", "upper", "lower", "full"), rule = c("evenodd", "winding"),
                size.unit = c("mm", "pt", "cm", "in", "pc"))
  ns    <- asNamespace("ggplot2")
  geoms <- setdiff(sub("^geom_", "", grep("^geom_", getNamespaceExports("ggplot2"), value = TRUE)), skip)
  out   <- list()
  for (g in sort(geoms)) {
    fn <- get(paste0("geom_", g), envir = ns)
    l  <- tryCatch(suppressWarnings(fn()), error = function(e) NULL)
    if (is.null(l)) next
    # Only arguments with a plain one-value default get a control; the rest
    # (mapping, arrow, key_glyph, ...) need code the app cannot build.
    f <- formals(fn)
    f <- f[setdiff(names(f), c("mapping", "data", "stat", "position", "...", "na.rm",
                                "show.legend", "inherit.aes", "key_glyph", "orientation",
                                "lineend", "linejoin", "linemitre", "arrow", "arrow.fill"))]
    # Arguments without a default hold the empty symbol, which errors as soon
    # as it is touched; as.character() shows them as "".
    f <- f[nzchar(as.character(f))]
    params <- list()
    for (p in names(f)) {
      v <- f[[p]]
      if (!is.atomic(v) || length(v) != 1 || is.na(v)) next
      # A text default among known choices gets a select, so a typo cannot
      # reach ggplot2 (quantile's method "rq" is not a smoothing method and
      # stays free text).
      params[[p]] <- if (is.logical(v)) .ctl_check(v) else if (is.numeric(v)) .ctl_numeric(v)
                     else if (v %in% enums[[p]]) .ctl_select(v, enums[[p]]) else .ctl_text(v)
    }
    params <- c(refs[[g]], params)
    if ("alpha" %in% names(l$geom$default_aes)) params$alpha <- .ctl_num(1, 0, 1, 0.05)
    # Aesthetics beyond x and y the geom or its stat cannot draw without
    # (ymin|xmin means either); the Aesthetics tab shows a select for each.
    req   <- unlist(strsplit(c(l$geom$required_aes, l$stat$required_aes), "|", fixed = TRUE))
    extra <- intersect(.aes_extra(), req)
    # Marked required in the Aesthetics tab: what a computing stat needs (its output
    # feeds the geom, so qq_line needs sample, not x and y), else the geom's.
    # Alternatives stay as "ymin|xmin": either one fills the requirement.
    need  <- if (inherits(l$stat, "StatIdentity")) l$geom$required_aes else l$stat$required_aes
    need  <- Filter(function(g) any(strsplit(g, "|", fixed = TRUE)[[1]] %in% .aes_names()), need)
    # A reference line's position may come from its number field instead.
    need  <- setdiff(need, c("xintercept", "yintercept"))
    label <- gsub("_", " ", g)
    out[[g]] <- list(label = paste0(toupper(substr(label, 1, 1)), substring(label, 2)),
                     aes = need, extra = extra, params = params, generic = TRUE,
                     # A sample replaces x and y (qq), as counts replace y in a bar.
                     drop = if ("sample" %in% extra) c("x", "y"))
  }
  .gd_cache$generic <- out
  out
}

#' @noRd
.geom_table <- function() {
  # geom class + stat class (+ position) of every offered geom_*() call, so
  # an imported layer is matched back to the function that made it.
  if (!is.null(.gd_cache$table)) return(.gd_cache$table)
  all  <- c(names(.geom_catalog()), names(.generic_geoms()), names(.ext_geoms()))
  # ponytail: rows of a package installed later appear after a restart (cache)
  all  <- Filter(function(g) !is.null(.geom_fn(g)$fun), all)
  rows <- lapply(all, function(g) {
    l <- suppressWarnings(.geom_fn(g)$fun())
    c(name = g, geom = class(l$geom)[1], stat = class(l$stat)[1], pos = class(l$position)[1])
  })
  .gd_cache$table <- as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)
  .gd_cache$table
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
.ctl_select <- function(default, choices, numeric = is.numeric(choices)) {
  # selectInput always returns strings; numeric choices are cast back so the
  # generated code says shape = 17, not shape = "17". numeric = TRUE with an
  # empty choice: "" means the package's own default (.width = c(0.66, 0.95)).
  list(type = "select", default = default, choices = choices, numeric = numeric)
}

#' @noRd
.ctl_check <- function(default) {
  list(type = "check", default = default)
}

#' @noRd
.ctl_numeric <- function(default, required = FALSE) {
  # Generic numbers have no known range, so a plain number field instead of
  # a slider.
  list(type = "numeric", default = as.numeric(default), required = required)
}

#' @noRd
.ctl_text <- function(default) {
  list(type = "text", default = default)
}

#' @noRd
.build_ctl_input <- function(id, label, ctl, value = ctl$default, title = label) {
  # label = the ggplot2 argument (tooltip key), title = what the screen says.
  tipped <- .with_tip(title, paste0("param.", label), gg = if (!identical(title, label)) label)
  switch(ctl$type,
    num    = .slider_steps(id, tipped, min = ctl$min, max = ctl$max,
                           step = ctl$step, value = value),
    select  = shiny::selectInput(id, tipped, choices = ctl$choices, selected = value),
    check   = shiny::checkboxInput(id, tipped, value = value),
    # A required field gets the badge and the native required attribute; the
    # browser then flags it :invalid while empty, which the CSS turns red.
    numeric = if (isTRUE(ctl$required)) {
      shiny::div(class = "gd-need", shiny::tagAppendAttributes(
        shiny::numericInput(id, shiny::tagList(tipped, shiny::span(class = "gd-req-badge", "required")),
                            value = value),
        required = NA, .cssSelector = "input"))
    } else shiny::numericInput(id, tipped, value = value),
    text    = shiny::textInput(id, tipped, value = value)
  )
}

#' @noRd
.ctl_value <- function(ctl, raw) {
  # A value equal to the default is stored as NULL, see architecture.md.
  # Sliders arrive as integer when the value is whole (JSON), so numbers are
  # cast to double before comparing - identical(1L, 1) is FALSE.
  numeric <- ctl$type %in% c("num", "numeric") || (identical(ctl$type, "select") && ctl$numeric)
  value   <- if (numeric) as.numeric(raw) else raw
  # An emptied number or text field means "back to the default", not NA/"".
  if (length(value) != 1 || is.na(value) || identical(value, "")) return(NULL)
  if (identical(value, ctl$default)) NULL else value
}

# nolint end
