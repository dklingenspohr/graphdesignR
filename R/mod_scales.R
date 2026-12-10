# graphdesignR scales module - colour palettes, axis scales and coordinates
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Scales Module                                                                #
# ---------------------------------------------------------------------------- #
# writes spec$scales and spec$coord                                            #
# ============================================================================ #

#' @noRd
.mod_scales_ui <- function(id, scales = list(), coord = .new_spec()$coord) {
  ns <- shiny::NS(id)
  palette <- function(a) {
    # The render hook draws a colour strip before each name; the hex codes
    # come from window.gdPal, written once below.
    shiny::selectizeInput(ns(paste0(a, "_palette")),
                          .with_tip(c(colour = "Colour palette", fill = "Fill palette")[[a]],
                                    paste0("scale.", a)),
                          choices = .palette_choices(), selected = .or_empty(scales[[a]]$palette),
                          options = list(render = I("{option: gdSwatch, item: gdSwatch}")))
  }
  axis <- function(a) {
    s   <- scales[[a]]
    lim <- .or_default(s$limits, c(NA, NA))
    shiny::tagList(
      shiny::div(class = "gd-group", paste(a, "axis")),
      shiny::div(class = "d-flex gap-2",
                 shiny::numericInput(ns(paste0(a, "_min")), .with_tip("Min", "scale.limits"), value = lim[1]),
                 shiny::numericInput(ns(paste0(a, "_max")), .with_tip("Max", "scale.limits"), value = lim[2])),
      shiny::checkboxInput(ns(paste0(a, "_log")), .with_tip("Log scale", "scale.log"), value = isTRUE(s$log)),
      shiny::textAreaInput(ns(paste0(a, "_breaks")), .with_tip("Breaks", "scale.breaks"),
                           value = .format_breaks(s$breaks, s$labels), rows = 3, width = "100%",
                           placeholder = "1 = Low\n2 = Medium\n3 = High")
    )
  }
  shiny::tagList(
    shiny::tags$script(shiny::HTML(paste0("window.gdPal = ", .palette_json(), ";"))),
    shiny::div(class = "gd-group", "Colours"),
    palette("colour"),
    palette("fill"),
    axis("x"),
    axis("y"),
    shiny::div(class = "gd-group", "Coordinates"),
    shiny::selectInput(ns("coord"), .with_tip("Coordinate system", "coord"), selected = coord$type,
                       choices = c("Cartesian" = "cartesian", "Flip x and y" = "flip", "Polar" = "polar"))
  )
}

#' @noRd
.mod_scales_server <- function(id, spec, datasets) {
  shiny::moduleServer(id, function(input, output, session) {
    set <- function(a, ...) {
      s  <- spec()
      sc <- .or_default(s$scales[[a]], list())
      sc[names(list(...))] <- list(...)
      sc <- Filter(Negate(is.null), sc)
      s$scales[[a]] <- if (length(sc)) sc
      spec(s)
    }

    for (a in c("colour", "fill")) local({
      a <- a
      shiny::observeEvent(input[[paste0(a, "_palette")]], ignoreInit = TRUE, {
        v <- input[[paste0(a, "_palette")]]
        set(a, palette = if (!identical(v, "")) v)
      })
    })

    # Category or number decides brewer vs. distiller (viridis_d vs. _c);
    # the flag follows the mapped column whenever mapping or data change.
    shiny::observe({
      s    <- spec()
      data <- datasets[[s$data_name]]
      for (a in c("colour", "fill")) {
        col <- s$mapping[[a]]
        if (is.null(s$scales[[a]]$palette) || is.null(col) || !col %in% names(data)) next
        want <- !is.numeric(data[[col]])
        if (!identical(s$scales[[a]]$discrete, want)) set(a, discrete = want)
      }
    })

    for (a in c("x", "y")) local({
      a  <- a
      id <- function(suffix) paste0(a, "_", suffix)
      shiny::observeEvent(list(input[[id("min")]], input[[id("max")]]), ignoreInit = TRUE, {
        lim <- c(.na_if_null(input[[id("min")]]), .na_if_null(input[[id("max")]]))
        set(a, limits = if (!all(is.na(lim))) as.numeric(lim))
      })
      shiny::observeEvent(input[[id("log")]], ignoreInit = TRUE, {
        set(a, log = if (isTRUE(input[[id("log")]])) TRUE)
      })
      shiny::observeEvent(input[[id("breaks")]], ignoreInit = TRUE, {
        b <- .parse_breaks(input[[id("breaks")]])
        set(a, breaks = b$breaks, labels = b$labels)
      })
    })

    shiny::observeEvent(input$coord, ignoreInit = TRUE, {
      s <- spec()
      s$coord$type <- input$coord
      spec(s)
    })
  })
}

# ============================================================================ #
# Palettes                                                                     #
# ---------------------------------------------------------------------------- #
# palette names, select choices and colour strips taken from ggplot2 itself    #
# ============================================================================ #

#' @noRd
.palettes <- function() {
  list(brewer  = c("Set1", "Set2", "Set3", "Dark2", "Paired", "Pastel1", "Accent",
                   "Blues", "Greens", "Reds", "Purples", "Oranges", "Greys",
                   "YlOrRd", "RdBu", "Spectral"),
       viridis = c("viridis", "magma", "plasma", "inferno", "cividis"))
}

#' @noRd
.palette_choices <- function() {
  p <- .palettes()
  list("Default"     = "",
       "ColorBrewer" = structure(paste0("brewer:", p$brewer), names = p$brewer),
       "Viridis"     = structure(paste0("viridis:", p$viridis), names = p$viridis))
}

#' @noRd
.palette_json <- function() {
  # The strips are read from ggplot2's own scales, so no palette package is
  # needed and the colours match what the plot will draw.
  p    <- .palettes()
  cols <- c(lapply(p$brewer,  function(n) ggplot2::scale_colour_brewer(palette = n)$palette(5)),
            lapply(p$viridis, function(n) substr(ggplot2::scale_colour_viridis_d(option = n)$palette(5), 1, 7)))
  keys <- c(paste0("brewer:", p$brewer), paste0("viridis:", p$viridis))
  paste0("{", paste0('"', keys, '":["', vapply(cols, paste, character(1), collapse = '","'), '"]',
                     collapse = ","), "}")
}

# ============================================================================ #
# Breaks Text                                                                  #
# ---------------------------------------------------------------------------- #
# one break per line, "value = label" or just "value"                          #
# ============================================================================ #

#' @noRd
.parse_breaks <- function(text) {
  # Lines without a number are ignored, so half-typed input never breaks the
  # plot. Labels are all-or-nothing in ggplot2: a line without one shows its
  # value.
  lines <- trimws(strsplit(.or_empty(text), "\n", fixed = TRUE)[[1]])
  lines <- lines[nzchar(lines)]
  value <- suppressWarnings(as.numeric(trimws(sub("=.*", "", lines))))
  label <- ifelse(grepl("=", lines), trimws(sub("^[^=]*=", "", lines)), NA)
  ok    <- !is.na(value)
  if (!any(ok)) return(list(breaks = NULL, labels = NULL))
  value <- value[ok]
  label <- label[ok]
  list(breaks = value,
       labels = if (any(!is.na(label))) ifelse(is.na(label), as.character(value), label))
}

#' @noRd
.format_breaks <- function(breaks, labels = NULL) {
  if (is.null(breaks)) return("")
  paste(if (is.null(labels)) breaks else paste(breaks, "=", labels), collapse = "\n")
}

#' @noRd
.na_if_null <- function(x) {
  if (is.null(x) || length(x) == 0) NA else x
}

# nolint end
