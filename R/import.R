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
    # unname: ggplot2 >= 4.0 names its layer list (geom_point, ...).
    layers <- lapply(unname(p$layers), .import_layer)
    spec$layers <- lapply(layers, `[[`, "layer")
    skipped <- c(skipped, unlist(lapply(layers, `[[`, "skipped")))
  }

  th <- .import_theme(p$theme)
  spec$theme       <- th$theme
  spec$label_style <- th$label_style
  skipped <- c(skipped, th$skipped)

  labs <- p$labels[intersect(names(p$labels), names(spec$labs))]
  for (l in names(labs)) {
    # labs(x = "") is the common way to remove an axis title; the app does
    # that by hiding the label, which also frees the space it took.
    if (identical(labs[[l]], "")) {
      if (l %in% c("x", "y")) spec$label_style[[l]]$hidden <- TRUE
    } else {
      spec$labs[[l]] <- as.character(labs[[l]])
    }
  }
  other_labs <- setdiff(names(p$labels), names(spec$labs))
  if (length(other_labs)) skipped <- c(skipped, paste("labels for", paste(other_labs, collapse = ", ")))

  for (part in list(.import_scales(p$scales$scales), .import_coord(p$coordinates),
                    .import_facet(p$facet))) {
    spec[names(part$spec)] <- part$spec
    skipped <- c(skipped, part$skipped)
  }
  # coord_cartesian(xlim = ...) is a zoom: the range plus Zoom only.
  if (spec$coord$type %in% c("cartesian", "flip")) {
    for (a in c("x", "y")) {
      lim <- p$coordinates$limits[[a]]
      if (is.numeric(lim)) spec$scales[[a]] <- utils::modifyList(.or_default(spec$scales[[a]], list()), list(limits = lim, zoom = TRUE))
    }
  }
  # scale_y_continuous(name = NULL) removes the axis title, as labs(y = "").
  for (s in p$scales$scales) {
    a <- s$aesthetics[1]
    if (a %in% c("x", "y") && is.null(s$name)) spec$label_style[[a]]$hidden <- TRUE
  }
  # Constant positions such as aes(y = 1) are dropped, so a continuous scale
  # can end up on a text column, which would stop the plot from drawing.
  for (a in intersect(c("x", "y"), names(spec$scales))) {
    col <- spec$mapping[[a]]
    sc  <- spec$scales[[a]]
    # New category names (scale_x_discrete) belong on a text column.
    if (is.null(sc$breaks) && !is.null(names(sc$labels))) next
    if (is.character(col) && !is.na(col) && !is.numeric(p$data[[col]])) {
      spec$scales[[a]] <- NULL
      skipped <- c(skipped, sprintf("%s scale (continuous, but %s is not numeric)", a, col))
    }
  }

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
    # ggplot2 >= 4.0 keeps constants such as aes(y = 1) as bare values.
    q    <- mapping[[a]]
    expr <- if (inherits(q, "formula")) unclass(q)[[2]] else q
    if (a %in% .aes_names() && is.name(expr)) {
      out[[a]] <- as.character(expr)
    } else if (a %in% .aes_names() && is.null(expr)) {
      # aes(colour = NULL) in a layer: drops a column the plot maps
      # ("Applies to", or "(none)" in a layer's column select).
      out[[a]] <- NA_character_
    } else {
      skipped <- c(skipped, sprintf("aes(%s = %s)", a, deparse1(expr)))
    }
  }
  list(mapping = out, skipped = skipped)
}

#' @noRd
.import_layer <- function(layer) {
  geom <- .geom_name(layer)
  if (is.null(geom)) {
    return(list(layer = .new_layer("point"),
                skipped = sprintf("%s layer (not supported yet, replaced by points)",
                                  class(layer$geom)[1])))
  }
  out  <- .new_layer(geom)
  ctls <- .geom_info(geom)$params
  # geom_params and stat_params also hold ggplot2's own defaults (na.rm, ...),
  # so only aes_params are known to be user-set and worth reporting. Jitter
  # keeps its width and height in the position object.
  given <- c(layer$aes_params, layer$geom_params, layer$stat_params,
             if (geom == "jitter") list(width = layer$position$width, height = layer$position$height))
  for (p in intersect(names(ctls), names(given))) {
    value <- given[[p]]
    # Package defaults such as waiver() or .width = c(0.66, 0.95) have no control value.
    if (!is.atomic(value) || length(value) != 1) next
    if (identical(ctls[[p]]$type, "select") && !(as.character(value) %in% ctls[[p]]$choices)) next
    value <- .ctl_value(ctls[[p]], value)
    if (!is.null(value)) out$params[[p]] <- value
  }
  # A fixed colour or fill (fill = "#21908C") is the layer's single colour;
  # stored as hex so the Colours picker can show it.
  for (a in intersect(c("colour", "fill"), names(layer$aes_params))) {
    v   <- layer$aes_params[[a]]
    hex <- if (is.character(v) && length(v) == 1 && !is.na(v)) tryCatch(tolower(.hex_colour(v)), error = function(e) NULL)
    if (!is.null(hex)) out$params[[a]] <- hex
  }
  m <- .import_mapping(layer$mapping)
  out$mapping <- m$mapping
  unknown <- setdiff(names(layer$aes_params), c(names(ctls), names(out$params)))
  # A position the geom does not use by default (dodge on a bar, ...) has no
  # control yet; it must at least not vanish silently.
  pos <- class(layer$position)[1]
  default_pos <- .geom_table()$pos[.geom_table()$name == geom]
  list(layer = out,
       skipped = c(m$skipped,
                   if (length(unknown)) paste0(unknown, " = ", vapply(layer$aes_params[unknown], deparse1, character(1))),
                   if (pos != default_pos) sprintf("%s position of the %s layer", tolower(sub("^Position", "", pos)), geom),
                   if (!inherits(layer$data, "waiver")) sprintf("own data of the %s layer", geom)))
}

#' @noRd
.geom_name <- function(layer) {
  # Geom and stat class together name the function (GeomBar + StatBin is
  # geom_histogram); the position tells geom_jitter from geom_point.
  t   <- .geom_table()
  # geom_bar(stat = "identity") is the old spelling of geom_col().
  if (class(layer$geom)[1] == "GeomBar" && class(layer$stat)[1] == "StatIdentity") return("col")
  hit <- t[t$geom == class(layer$geom)[1] & t$stat == class(layer$stat)[1], ]
  if (nrow(hit) == 0) return(NULL)
  exact <- hit$name[hit$pos == class(layer$position)[1]]
  if (length(exact)) exact[1] else hit$name[1]
}

#' @noRd
.import_theme <- function(theme) {
  default <- .new_spec()$theme
  if (length(theme) == 0) return(list(theme = default, label_style = list(), skipped = character(0)))

  # A complete theme carries no record of which function built it, so the
  # closest base theme (fewest differing elements) is taken as its origin.
  size   <- .or_default(theme$text$size, 11)
  family <- .or_default(theme$text$family, "")
  bases  <- c("theme_grey", "theme_minimal", "theme_classic", "theme_bw",
              "theme_light", "theme_dark", "theme_linedraw", "theme_void")
  refs   <- lapply(bases, function(b) get(b, envir = asNamespace("ggplot2"))(base_size = size, base_family = family))
  diffs  <- lapply(refs, function(ref) {
    # identical(), not all.equal(): ggplot2 >= 4.0 elements are S7 objects,
    # which all.equal() reports as equal whatever their properties hold.
    Filter(function(n) !identical(theme[[n]], ref[[n]]), names(theme))
  })
  best <- which.min(lengths(diffs))
  # Incomplete themes (only + theme(...)) are modifications of theme_grey.
  if (!isTRUE(attr(theme, "complete"))) best <- 1L
  out <- list(base = bases[best], base_size = size, base_family = family, args = list())
  ref <- refs[[best]]

  els     <- .label_elements()
  by_el   <- structure(names(els), names = vapply(els, `[[`, character(1), "element"))
  style   <- list()
  skipped <- character(0)
  todo    <- diffs[[best]]
  # Both grid kinds blank is what "None" writes: one blank parent element.
  if (all(c("panel.grid.major", "panel.grid.minor") %in% todo) &&
      .is_blank(theme$panel.grid.major) && .is_blank(theme$panel.grid.minor)) {
    out$args$panel.grid <- quote(element_blank())
    todo <- setdiff(todo, c("panel.grid.major", "panel.grid.minor"))
  }
  # Elements of the Style > Custom table come in through its own rows, read
  # from the complete theme so inherited values are filled in.
  full <- if (isTRUE(attr(theme, "complete"))) theme else ref + theme
  rows <- .custom_rows()
  row_of <- function(n) {
    hit <- Filter(function(r) r$el == n || (n == "axis.ticks.length" && r$id == "ticks"), rows)
    if (length(hit)) hit[[1]]
  }
  for (n in todo) {
    el <- theme[[n]]
    if (n == "legend.position" && is.character(el)) {
      out$args$legend.position <- if (el == "right") NULL else el
    } else if (n == "legend.direction" && is.character(el)) {
      out$args$legend.direction <- el
    } else if ((n %in% c("panel.grid", "panel.grid.minor", "panel.background", "plot.background") ||
                grepl("^panel\\.grid\\.(major|minor)\\.[xy]$", n)) && .is_blank(el)) {
      # panel.grid.*.x/y blank is what Style's grid switch writes.
      out$args[[n]] <- quote(element_blank())
    } else if (!is.null(row <- row_of(n)) && !n %in% names(by_el)) {
      v <- tryCatch(.row_value(row, full), error = function(e) NULL)
      if (is.null(v)) {
        skipped <- c(skipped, paste0("theme(", n, ")"))
      } else {
        a <- .row_args(row, v$on, v$col, v$num)
        out$args[names(a)] <- a
      }
    } else if (n %in% names(by_el)) {
      st <- .import_text_style(el, ref[[n]], n)
      style[[by_el[[n]]]] <- st$style
      skipped <- c(skipped, st$skipped)
    } else {
      skipped <- c(skipped, paste0("theme(", n, ")"))
    }
  }
  list(theme = out, label_style = style, skipped = skipped)
}

#' @noRd
.import_text_style <- function(el, ref, name) {
  # Elements arrive merged with the base theme's element, so only fields
  # that differ from that base were set by the user.
  if (.is_blank(el)) return(list(style = list(hidden = TRUE), skipped = character(0)))
  if (.is_blank(ref)) ref <- list()
  field <- function(x, f) tryCatch(x[[f]], error = function(e) NULL)
  set   <- function(f) {
    v <- field(el, f)
    !is.null(v) && !isTRUE(all.equal(v, field(ref, f)))
  }
  style <- list()
  for (f in c("size", "colour", "face", "hjust", "angle", "family")) {
    if (!set(f)) next
    v <- field(el, f)
    # rel() sizes and colour names are made concrete: the app edits points
    # and hex codes only.
    if (f == "size" && inherits(v, "rel")) next
    if (f == "colour") v <- .hex_colour(v)
    style[[f]] <- v
  }
  other <- Filter(set, c("vjust", "lineheight", "margin"))
  if (inherits(field(el, "size"), "rel") && set("size")) other <- c(other, "size")
  list(style = style,
       skipped = if (length(other)) sprintf("theme(%s: %s)", name, paste(other, collapse = ", ")))
}

#' @noRd
.import_scales <- function(scales) {
  # The call a scale was made with names its palette; the object itself only
  # holds a palette function. Position scales are read from their fields.
  out     <- list()
  skipped <- character(0)
  viridis <- c(A = "magma", B = "inferno", C = "plasma", D = "viridis", E = "cividis")
  for (s in scales) {
    a    <- s$aesthetics[1]
    call <- s$call
    # deparse + strip: ggplot2::scale_x_log10() has a `::` call as its head.
    fn   <- if (is.call(call)) sub("^.*::", "", deparse1(call[[1]])) else ""
    args <- if (is.call(call)) as.list(call)[-1] else list()
    used <- character(0)
    if (a %in% c("colour", "fill") && grepl("_(brewer|distiller|viridis_[dc]|discrete|hue)$", fn)) {
      sc <- list()
      if (grepl("_(brewer|distiller|viridis_[dc])$", fn)) {
        # brewer and viridis_d are the discrete forms, distiller and viridis_c
        # the continuous ones. A palette given as a variable cannot be read.
        kind <- if (grepl("viridis", fn)) "viridis" else "brewer"
        arg  <- if (kind == "brewer") "palette" else "option"
        name <- .or_default(args[[arg]], if (kind == "brewer") "Blues" else "D")
        if (is.character(name) && name %in% names(viridis)) name <- viridis[[name]]
        if (is.character(name) && name %in% .palettes()[[kind]]) {
          sc   <- list(palette = paste0(kind, ":", name), discrete = grepl("(brewer|_d)$", fn))
          used <- arg
        }
      }
      # Legend entry names written as c(`4` = "4wd"); unnamed or computed
      # labels cannot be matched to values and are reported instead.
      labs <- tryCatch(eval(args$labels, baseenv()), error = function(e) NULL)
      if (is.character(labs) && !is.null(names(labs))) {
        sc$labels <- labs
        used <- c(used, "labels")
      }
      if (length(sc)) out[[a]] <- sc
    } else if (a %in% c("x", "y") && inherits(s, "ScaleDiscretePosition")) {
      # New names for categories, c(GER = "Germany"); anything else stays out.
      labs <- tryCatch(eval(args$labels, baseenv()), error = function(e) NULL)
      if (is.character(labs) && !is.null(names(labs))) {
        out[[a]] <- list(labels = labs)
        used <- "labels"
      }
    } else if (a %in% c("x", "y") && inherits(s, "ScaleContinuousPosition")) {
      tr   <- s$get_transformation()$name
      sc   <- list(limits = if (is.numeric(s$limits)) as.numeric(s$limits),
                   log    = if (tr == "log-10") TRUE,
                   breaks = if (is.numeric(s$breaks)) as.numeric(s$breaks),
                   labels = if (is.character(s$labels)) s$labels)
      sc   <- Filter(Negate(is.null), sc)
      if (length(sc) || tr == "log-10") out[[a]] <- sc
      used <- c("breaks", "labels", "limits", if (is.null(s$name)) "name", if (tr %in% c("identity", "log-10")) c("transform", "trans"))
      if (!tr %in% c("identity", "log-10")) skipped <- c(skipped, sprintf("%s transformation %s", a, tr))
    }
    if (!length(used)) {
      skipped <- c(skipped, if (nzchar(fn)) paste0(fn, "()") else paste(a, "scale"))
    } else if (length(setdiff(names(args), used))) {
      skipped <- c(skipped, sprintf("%s(%s)", fn, paste(setdiff(names(args), used), collapse = ", ")))
    }
  }
  list(spec = list(scales = out), skipped = skipped)
}

#' @noRd
.import_coord <- function(coord) {
  # Exact class: CoordFlip and CoordFixed inherit from CoordCartesian.
  type <- switch(class(coord)[1], CoordCartesian = "cartesian", CoordFlip = "flip",
                 CoordPolar = "polar", NULL)
  # Limits of cartesian and flip are the Zoom only ranges (see .spec_from_ggplot).
  skipped <- if (is.null(type)) "coordinate system"
             else if (type == "polar" && length(.drop_empty(coord$limits))) "coordinate limits (zoom)"
  list(spec = list(coord = list(type = .or_default(type, "cartesian"))), skipped = skipped)
}

#' @noRd
.import_facet <- function(facet) {
  if (inherits(facet, "FacetNull")) return(list(spec = list(), skipped = character(0)))
  # Each side holds quosures; the app takes one plain column per side, like
  # the mapping import (unclass: position 2 of the formula is the expression).
  plain <- function(q) length(q) == 0 || (length(q) == 1 && is.name(unclass(q[[1]])[[2]]))
  one   <- function(q) if (length(q) == 1) names(q)
  p     <- facet$params
  free  <- p$free
  scales <- if (isTRUE(free$x) && isTRUE(free$y)) "free" else if (isTRUE(free$x)) "free_x"
            else if (isTRUE(free$y)) "free_y"
  out <- if (inherits(facet, "FacetWrap") && length(p$facets) == 1 && plain(p$facets)) {
    list(type = "wrap", var = one(p$facets), scales = scales)
  } else if (inherits(facet, "FacetGrid") && plain(p$rows) && plain(p$cols)) {
    list(type = "grid", rows = one(p$rows), cols = one(p$cols), scales = scales)
  }
  if (is.null(out)) return(list(spec = list(), skipped = "facets by several columns or expressions"))
  list(spec = list(facet = Filter(Negate(is.null), out)), skipped = character(0))
}

#' @noRd
.is_blank <- function(el) {
  inherits(el, c("element_blank", "ggplot2::element_blank"))
}

#' @noRd
.hex_colour <- function(x) {
  rgb <- grDevices::col2rgb(x)
  grDevices::rgb(rgb[1], rgb[2], rgb[3], maxColorValue = 255)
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
