# graphdesignR import - turn an existing ggplot object into a spec
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Plot To Spec                                                                 #
# ---------------------------------------------------------------------------- #
# translate what the app can edit, warn about everything left behind           #
# ============================================================================ #

#' @noRd
.spec_from_ggplot <- function(p, data_name = "data") {
  # Nothing is dropped silently: every part the spec cannot hold is collected
  # and reported in one warning, so users know what the app will not show.
  spec    <- .new_spec(data_name)
  skipped <- character(0)

  m <- .import_mapping(p$mapping)
  spec$mapping <- m$mapping
  skipped <- c(skipped, m$skipped)

  if (length(p$layers) == 0) {
    skipped <- c(skipped, "the plot has no layer; a point layer was added")
  } else {
    l <- .import_layer(p$layers[[1]])
    spec$layers[[1]] <- l$layer
    skipped <- c(skipped, l$skipped)
    if (length(p$layers) > 1) {
      skipped <- c(skipped, sprintf("layers 2 to %d (only one layer is supported yet)",
                                    length(p$layers)))
    }
  }

  labs <- p$labels[intersect(names(p$labels), names(spec$labs))]
  spec$labs[names(labs)] <- lapply(labs, as.character)
  other_labs <- setdiff(names(p$labels), names(spec$labs))
  if (length(other_labs)) skipped <- c(skipped, paste("labels for", paste(other_labs, collapse = ", ")))

  th <- .import_theme(p$theme)
  spec$theme <- th$theme
  skipped <- c(skipped, th$skipped)

  if (!inherits(p$facet, "FacetNull"))            skipped <- c(skipped, "facets")
  # Exact class: CoordFlip and CoordFixed inherit from CoordCartesian.
  if (class(p$coordinates)[1] != "CoordCartesian") skipped <- c(skipped, "coordinate system")
  if (length(p$scales$scales))                    skipped <- c(skipped, "scales")

  if (length(skipped)) {
    # immediate.: graphdesignR() blocks while the app runs, so a deferred
    # warning would only appear after the app is closed. The attribute lets
    # the app show the same list as a notification.
    warning("not imported into graphdesignR: ", paste(skipped, collapse = "; "), ".",
            call. = FALSE, immediate. = TRUE)
    attr(spec, "not_imported") <- skipped
  }
  spec
}

# ============================================================================ #
# Part Importers                                                               #
# ---------------------------------------------------------------------------- #
# each returns the spec part plus a character vector of what was skipped       #
# ============================================================================ #

#' @noRd
.import_mapping <- function(mapping) {
  out <- list()
  skipped <- character(0)
  for (a in names(mapping)) {
    # unclass(): subsetting a quosure with [[ is deprecated in rlang, but a
    # plain formula keeps the expression at position 2.
    expr <- unclass(mapping[[a]])[[2]]
    if (a %in% .aes_names() && is.name(expr)) {
      out[[a]] <- as.character(expr)
    } else {
      skipped <- c(skipped, sprintf("aes(%s = %s)", a, deparse1(expr)))
    }
  }
  list(mapping = out, skipped = skipped)
}

#' @noRd
.import_layer <- function(layer) {
  geom <- .geom_name(class(layer$geom)[1], class(layer$stat)[1])
  if (is.null(geom)) {
    return(list(layer = .new_layer("point"),
                skipped = sprintf("%s layer (not supported yet, replaced by points)",
                                  class(layer$geom)[1])))
  }
  out  <- .new_layer(geom)
  ctls <- .geom_catalog()[[geom]]$params
  # geom_params and stat_params also hold ggplot2's own defaults (na.rm, ...),
  # so only aes_params are known to be user-set and worth reporting.
  given <- c(layer$aes_params, layer$geom_params, layer$stat_params)
  for (p in intersect(names(ctls), names(given))) {
    value <- given[[p]]
    if (identical(ctls[[p]]$type, "select") && !(as.character(value) %in% ctls[[p]]$choices)) next
    value <- .ctl_value(ctls[[p]], value)
    if (!is.null(value)) out$params[[p]] <- value
  }
  m <- .import_mapping(layer$mapping)
  out$mapping <- m$mapping
  unknown <- setdiff(names(layer$aes_params), names(ctls))
  list(layer = out,
       skipped = c(m$skipped, if (length(unknown)) paste0(unknown, " = ", vapply(
         layer$aes_params[unknown], deparse1, character(1)))))
}

#' @noRd
.geom_name <- function(geom_class, stat_class) {
  # GeomBar serves both geom_bar() and geom_histogram(); the stat decides.
  if (geom_class == "GeomBar") {
    return(switch(stat_class, StatBin = "histogram", StatCount = "bar", NULL))
  }
  known <- c(GeomPoint = "point", GeomLine = "line", GeomCol = "col", GeomBoxplot = "boxplot",
             GeomViolin = "violin", GeomDensity = "density", GeomArea = "area",
             GeomSmooth = "smooth", GeomTile = "tile", GeomText = "text")
  if (geom_class %in% names(known)) known[[geom_class]] else NULL
}

#' @noRd
.import_theme <- function(theme) {
  default <- .new_spec()$theme
  if (length(theme) == 0) return(list(theme = default, skipped = character(0)))

  # A complete theme carries no record of which function built it, so the
  # closest base theme (fewest differing elements) is taken as its origin.
  size  <- if (!is.null(theme$text$size)) theme$text$size else 11
  bases <- c("theme_grey", "theme_minimal", "theme_classic", "theme_bw",
             "theme_light", "theme_dark", "theme_linedraw", "theme_void")
  diffs <- lapply(bases, function(b) {
    ref <- get(b, envir = asNamespace("ggplot2"))(base_size = size)
    Filter(function(n) !isTRUE(all.equal(theme[[n]], ref[[n]])), names(theme))
  })
  best <- which.min(lengths(diffs))
  # Incomplete themes (only + theme(...)) are modifications of theme_grey.
  if (!isTRUE(attr(theme, "complete"))) best <- 1L
  out <- list(base = bases[best], base_size = size, args = list())

  skipped <- character(0)
  for (n in diffs[[best]]) {
    el <- theme[[n]]
    if (n == "legend.position" && is.character(el)) {
      out$args$legend.position <- if (el == "right") NULL else el
    } else if (n == "panel.grid" && inherits(el, c("element_blank", "ggplot2::element_blank"))) {
      out$args$panel.grid <- quote(element_blank())
    } else {
      skipped <- c(skipped, paste0("theme(", n, ")"))
    }
  }
  list(theme = out, skipped = skipped)
}

# ============================================================================ #
# Data Name Lookup                                                             #
# ---------------------------------------------------------------------------- #
# recover the name the user knows the plot's data by                           #
# ============================================================================ #

#' @noRd
.find_data_name <- function(data, env) {
  # A ggplot object keeps the data but not its name; the generated code is
  # only runnable if it names the user's object, so look for it by identity.
  for (n in ls(env)) {
    obj <- get(n, envir = env)
    if (is.data.frame(obj) && identical(obj, data)) return(n)
  }
  ex <- .example_datasets()
  for (n in names(ex)) if (identical(ex[[n]], data)) return(n)
  "data"
}

# nolint end
