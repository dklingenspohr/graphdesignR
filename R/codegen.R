# graphdesignR code generation - spec in, parseable ggplot2 code out
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Spec To Code                                                                 #
# ---------------------------------------------------------------------------- #
# assembles the ggplot2 call chain, emitting only non-default arguments        #
# ============================================================================ #

#' @noRd
.spec_to_code <- function(spec) {
  # The displayed code is exactly what gets evaluated, so every part here must
  # be valid R on its own — parts are joined with "+" and nothing else.
  # Hidden layers stay as geom_blank() (axes keep their range) unless they
  # could not render anyway: then they would break the visible plot.
  spec$layers <- Filter(function(l) !isTRUE(l$hidden) || .layer_complete(l, spec$mapping), spec$layers)
  # A line position from a column replaces the number field: both would warn.
  spec$layers <- lapply(spec$layers, function(l) {
    mapped <- names(.drop_na(.drop_empty(c(spec$mapping, l$mapping))))
    l$params[intersect(c("xintercept", "yintercept"), mapped)] <- NULL
    l
  })
  head  <- paste0("ggplot(", paste(c(.fmt_name(spec$data_name),
                                      .fmt_aes(spec$mapping)), collapse = ", "), ")")
  parts <- c(head,
             vapply(spec$layers, .fmt_layer, character(1)),
             .fmt_scales(spec$scales),
             .fmt_coord(spec$coord, spec$scales),
             .fmt_facet(spec$facet),
             .fmt_labs(spec$labs),
             .fmt_theme(spec$theme, spec$label_style))
  paste(parts, collapse = " +\n  ")
}

# ============================================================================ #
# Part Builders                                                                #
# ---------------------------------------------------------------------------- #
# one formatter per ggplot2 component, each returning character(0) if empty    #
# ============================================================================ #

#' @noRd
.fmt_aes <- function(mapping) {
  mapping <- .drop_empty(mapping)
  if (length(mapping) == 0) return(character(0))
  # Mappings hold column names as strings; they become bare symbols in aes().
  # NA is a layer opting out of a plot-wide mapping: aes(colour = NULL).
  paste0("aes(", .fmt_args(lapply(mapping, \(col) if (is.na(col)) NULL else as.name(col))), ")")
}

#' @noRd
.fmt_layer <- function(layer) {
  if (isTRUE(layer$hidden)) return(.fmt_hidden_layer(layer))
  params <- .drop_defaults(.drop_empty(layer$params), .geom_defaults(layer$geom))
  args   <- c(.fmt_aes(layer$mapping), if (length(params)) .fmt_args(params))
  paste0(.geom_fn(layer$geom)$name, "(", paste(args, collapse = ", "), ")")
}

#' @noRd
.fmt_hidden_layer <- function(layer) {
  # A hidden layer still trains the scales, so hiding it never moves the axes:
  # geom_blank() with the same stat and position draws nothing but keeps the
  # range. Only stat params pass, geom params (colour, size) would warn.
  # ponytail: a hidden layer of another package keeps only the data range
  # (its stat is not found by name without library()), slab overhang aside.
  if (!is.null(.ext_geoms()[[layer$geom]])) {
    return(paste0("geom_blank(", paste(c(.fmt_aes(layer$mapping), "show.legend = FALSE"), collapse = ", "), ")"))
  }
  l      <- get(paste0("geom_", layer$geom), envir = asNamespace("ggplot2"))()
  snake  <- function(o, pre) tolower(gsub("([a-z0-9])([A-Z])", "\\1_\\2", sub(pre, "", class(o)[1])))
  stat   <- snake(l$stat, "^Stat")
  pos    <- snake(l$position, "^Position")
  params <- .drop_defaults(.drop_empty(layer$params), .geom_defaults(layer$geom))
  params <- params[intersect(names(params), l$stat$parameters(TRUE))]
  args   <- c(.fmt_aes(layer$mapping),
              if (stat != "identity") paste0("stat = ", deparse1(stat)),
              # Jitter is random: without it the range stays put between renders.
              if (!pos %in% c("identity", "jitter")) paste0("position = ", deparse1(pos)),
              if (length(params)) .fmt_args(params),
              "show.legend = FALSE")
  paste0("geom_blank(", paste(args, collapse = ", "), ")")
}

#' @noRd
.layer_complete <- function(layer, mapping) {
  # TRUE if every aesthetic the chart type needs is mapped (layer or plot).
  layer_map <- .drop_empty(layer$mapping)
  mapping[names(layer_map)] <- layer_map
  need <- .geom_catalog()[[layer$geom]]$aes
  pos  <- c(hline = "yintercept", vline = "xintercept")[layer$geom]
  mapped <- names(.drop_na(.drop_empty(mapping)))
  all(need %in% mapped) && (is.na(pos) || !is.null(layer$params[[pos]]) || pos %in% mapped)
}

#' @noRd
.fmt_labs <- function(labs) {
  labs <- .drop_empty(labs)
  if (length(labs) == 0) return(character(0))
  paste0("labs(", .fmt_args(labs), ")")
}

#' @noRd
.fmt_theme <- function(theme, label_style = list()) {
  # theme_grey(base_size = 11) is what ggplot2 draws anyway, so it adds no code.
  family    <- .or_empty(theme$base_family)
  base_args <- c(if (theme$base_size != 11) paste0("base_size = ", theme$base_size),
                 if (nzchar(family)) paste0("base_family = ", deparse1(family)))
  base <- if (theme$base != "theme_grey" || length(base_args)) {
    paste0(theme$base, "(", paste(base_args, collapse = ", "), ")")
  }
  # Label styles join the theme() call; they target their own elements
  # (plot.title, axis.title.x, ...) so nothing in theme$args is overwritten.
  args <- theme$args
  styled <- .label_style_args(label_style)
  args[names(styled)] <- styled
  args <- .drop_empty(args)
  c(base, if (length(args)) paste0("theme(", .fmt_args(args), ")"))
}

#' @noRd
.label_style_args <- function(label_style) {
  els <- .label_elements()
  out <- list()
  for (l in intersect(names(els), names(label_style))) {
    st <- label_style[[l]]
    out[els[[l]]$element] <- list(
      if (isTRUE(st$hidden)) quote(element_blank())
      else .element_text_call(size = st$size, colour = st$colour, face = st$face,
                              hjust = st$hjust, angle = st$angle, family = st$family)
    )
  }
  out
}

#' @noRd
.fmt_scales <- function(scales) {
  # Palettes need the column type: brewer/viridis_d for categories,
  # distiller/viridis_c for numbers. The scales module keeps $discrete
  # in step with the mapped column.
  out <- character(0)
  for (a in intersect(c("colour", "fill"), names(scales))) {
    pal  <- scales[[a]]$palette
    kind <- sub(":.*", "", .or_empty(pal))
    name <- sub(".*:", "", .or_empty(pal))
    disc <- !isFALSE(scales[[a]]$discrete)
    # Legend entry names: a named vector, matched to the values by name.
    labs <- if (disc && length(scales[[a]]$labels)) paste0("labels = ", deparse1(scales[[a]]$labels))
    out  <- c(out, if (is.null(pal)) {
      if (!is.null(labs)) sprintf("scale_%s_discrete(%s)", a, labs)
    } else if (kind == "brewer") {
      sprintf("scale_%s_%s(%s)", a, if (disc) "brewer" else "distiller",
              paste(c(sprintf('palette = "%s"', name), labs), collapse = ", "))
    } else {
      sprintf("scale_%s_viridis_%s(%s)", a, if (disc) "d" else "c",
              paste(c(if (name != "viridis") sprintf('option = "%s"', name), labs), collapse = ", "))
    })
  }
  for (a in intersect(c("x", "y"), names(scales))) {
    s    <- scales[[a]]
    # Category axes: new names for some values, c(GER = "Germany").
    if (is.null(s$breaks) && !is.null(names(s$labels))) {
      out <- c(out, sprintf("scale_%s_discrete(labels = %s)", a, deparse1(s$labels)))
      next
    }
    # Zoomed limits belong to the coordinate system (see .fmt_coord).
    args <- .drop_empty(list(breaks = s$breaks, labels = s$labels,
                             limits = if (!isTRUE(s$zoom)) s$limits))
    log  <- isTRUE(s$log)
    # A bare log axis has its own short form people know: scale_x_log10().
    if (length(args)) {
      out <- c(out, sprintf("scale_%s_continuous(%s)", a,
                            .fmt_args(c(args, if (log) list(transform = "log10")))))
    } else if (log) {
      out <- c(out, sprintf("scale_%s_log10()", a))
    }
  }
  out
}

#' @noRd
.fmt_coord <- function(coord, scales = list()) {
  # Zoom: limits in coord_cartesian() only crop the view, every value still
  # counts (box plots, trend lines); scale limits would drop the rest.
  # coord_polar() has no such limits, there the range is ignored.
  zoom <- list()
  for (a in c("x", "y")) {
    s <- scales[[a]]
    if (isTRUE(s$zoom) && !is.null(s$limits)) zoom[[paste0(a, "lim")]] <- s$limits
  }
  args <- if (length(zoom)) .fmt_args(zoom) else ""
  switch(coord$type,
         flip  = paste0("coord_flip(", args, ")"),
         polar = "coord_polar()",
         if (length(zoom)) paste0("coord_cartesian(", args, ")") else character(0))
}

#' @noRd
.fmt_facet <- function(facet) {
  vars <- .facet_vars(facet)
  if (length(vars) == 0) return(character(0))
  free <- if (!is.null(facet$scales)) sprintf(', scales = "%s"', facet$scales) else ""
  if (facet$type == "wrap") return(paste0("facet_wrap(~", .fmt_name(vars), free, ")"))
  side <- function(v) if (is.null(v)) "." else .fmt_name(v)
  paste0("facet_grid(", side(facet$rows), " ~ ", side(facet$cols), free, ")")
}

#' @noRd
.facet_vars <- function(facet) {
  # Columns the facet really uses; stale fields of the other type are ignored.
  vars <- switch(facet$type, wrap = facet["var"], grid = facet[c("rows", "cols")], list())
  unlist(.drop_empty(vars), use.names = FALSE)
}

# ============================================================================ #
# Formatting Helpers                                                           #
# ---------------------------------------------------------------------------- #
# value and name formatting shared by all part builders                        #
# ============================================================================ #

#' @noRd
.fmt_args <- function(args) {
  # deparse1() covers strings, numbers, logicals and language objects alike,
  # so theme elements can be stored as quote(element_text(angle = 45)).
  vals <- vapply(args, \(v) if (is.name(v)) .fmt_name(as.character(v)) else deparse1(v),
                 character(1))
  paste(paste(names(args), "=", vals), collapse = ", ")
}

#' @noRd
.fmt_name <- function(x) {
  # Non-syntactic column names (spaces, reserved words) need backticks to parse.
  if (make.names(x) == x) x else paste0("`", gsub("`", "\\\\`", x), "`")
}

#' @noRd
.drop_empty <- function(x) {
  Filter(\(v) !is.null(v) && !identical(v, ""), x)
}

#' @noRd
.drop_defaults <- function(params, defaults) {
  keep <- vapply(names(params),
                 \(n) !(n %in% names(defaults) && identical(params[[n]], defaults[[n]])),
                 logical(1))
  params[keep]
}

#' @noRd
.geom_defaults <- function(geom) {
  # Only constant defaults can be compared: ggplot2 >= 4.0 derives most
  # aesthetics from the theme (from_theme()), those stay in the code if set.
  fn    <- .geom_fn(geom)$fun
  if (is.null(fn)) return(list())
  vals  <- c(as.list(formals(fn)), as.list(fn()$geom$default_aes))
  const <- vapply(vals, \(v) is.atomic(v) && length(v) == 1, logical(1))
  vals[const]
}

# ============================================================================ #
# Code Evaluation                                                              #
# ---------------------------------------------------------------------------- #
# evaluates generated code against the user's data without touching globalenv  #
# ============================================================================ #

#' @noRd
.eval_code <- function(code, data, data_name) {
  # Parent is the ggplot2 namespace so the code runs without library(ggplot2)
  # and never sees or modifies the user's global environment.
  env <- new.env(parent = asNamespace("ggplot2"))
  assign(data_name, data, envir = env)
  p <- eval(parse(text = code), envir = env)
  # The plot keeps its data in p$data; the binding would stay reachable as
  # p$plot_env and count a second time in size estimates and saveRDS().
  rm(list = data_name, envir = env)
  p
}

# nolint end
