# graphdesignR axes module - one card per axis, swap and polar
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Axes Module                                                                  #
# ---------------------------------------------------------------------------- #
# writes spec$scales x/y, spec$coord, axis titles and tick label angles        #
# ============================================================================ #

#' @noRd
.mod_axes_ui <- function(id, spec = .new_spec()) {
  # Everything about one axis sits in its card: title, range, log, ticks,
  # each text with its style toolbar right above it. The style toolbars and the title field use the label
  # ids, so the labels server (run under this id) handles them.
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::div(id = ns("stack"), .axis_card(ns, "x", spec), .axis_card(ns, "y", spec)),
    shiny::div(class = "gd-group", "Both axes"),
    shiny::checkboxInput(ns("swap"), shiny::tagList(.with_tip("Swap X and Y", "axis.swap", gg = "coord_flip()"),
                                                    shiny::span(class = "gd-hint ms-1", "bars lie flat")),
                         value = identical(spec$coord$type, "flip")),
    shiny::checkboxInput(ns("polar"), shiny::tagList(.with_tip("Round (polar)", "axis.polar", gg = "coord_polar()"),
                                                     shiny::span(class = "gd-hint ms-1", "for pie-like charts")),
                         value = identical(spec$coord$type, "polar"))
  )
}

#' @noRd
.axis_card <- function(ns, a, spec, open = FALSE) {
  id    <- function(suffix) ns(paste0(a, "_", suffix))
  sc    <- .or_default(spec$scales[[a]], list())
  lim   <- .or_default(sc$limits, c(NA, NA))
  angle <- spec$label_style[[paste0(a, "_ticks")]]$angle
  rot   <- if (is.null(angle)) "0" else if (angle %in% c(45, 90)) as.character(angle) else "custom"
  body  <- id("body")
  toggle <- list(`data-bs-toggle` = "collapse", `data-bs-target` = paste0("#", body))
  auto  <- function(input) shiny::tagAppendAttributes(input, placeholder = "auto", .cssSelector = "input")
  # Label left, control right, as in the Geom columns.
  row <- function(label, input) shiny::div(class = "gd-col-row", label, input)

  shiny::div(
    class = "gd-card",
    shiny::div(
      class = "gd-card-head",
      do.call(shiny::div, c(list(class = "gd-card-toggle"), toggle, list(
        shiny::div(class = "gd-min0",
                   shiny::div(class = "gd-card-title", paste(toupper(a), "axis"),
                              shiny::span(id = id("dir"), class = "gd-hint ms-1", .axis_direction(a, spec))),
                   shiny::div(id = id("sum"), class = "gd-card-sum gd-card-closed", .axis_summary(a, spec)))
      ))),
      do.call(shiny::tags$button, c(list(type = "button", class = "btn gd-icon-btn gd-chevron",
                                         `aria-expanded` = if (open) "true" else "false",
                                         `aria-controls` = body, `aria-label` = "Edit axis"),
                                    toggle, list(shiny::icon("chevron-down"))))
    ),
    shiny::div(
      id = body, class = paste("collapse", if (open) "show"), `data-bs-parent` = paste0("#", ns("stack")),
      shiny::div(
        class = "gd-card-body",
        # The column itself is chosen in Geom; the link jumps there.
        shiny::div(class = "gd-hint gd-under",
                   shiny::span(id = id("shows"), .axis_shows(a, spec)), " ",
                   shiny::tags$a(href = "#", onclick = paste0("document.querySelector('.nav-link[data-value=\"Geom\"]')",
                                                              ".click(); return false;"),
                                 "change in Geom")),
        # Text style sits right above the text it styles (decisions.md).
        shiny::tags$label(class = "control-label", `for` = ns(a),
                          .with_tip("Title", paste0("label.", a), gg = paste0("labs(", a, " = )"))),
        .label_toolbar(ns, a, spec$label_style),
        shiny::textInput(ns(a), NULL, value = .or_empty(spec$labs[[a]]), placeholder = "Column name",
                         width = "100%"),
        shiny::tags$label(class = "control-label", .with_tip("Range", "scale.limits", gg = "limits")),
        shiny::div(
          id = id("range"), class = "gd-range",
          auto(shiny::numericInput(id("min"), NULL, value = lim[1])), "to",
          auto(shiny::numericInput(id("max"), NULL, value = lim[2]))
        ),
        shiny::div(id = id("free"), class = "gd-hint gd-under d-none mt-1", "Each panel uses its own range."),
        shiny::checkboxInput(id("zoom"), shiny::tagList(.with_tip("Zoom only", "scale.zoom", gg = "coord_cartesian()"),
                                                        shiny::span(class = "gd-hint ms-1", "keeps all data in boxes and trends")),
                             value = isTRUE(sc$zoom)),
        shiny::checkboxInput(id("log"), shiny::tagList(.with_tip("Logarithmic", "scale.log", gg = "transform = \"log10\""),
                                                       shiny::span(class = "gd-hint ms-1", "for values from 1 to 1,000,000")),
                             value = isTRUE(sc$log)),
        row(.with_tip("Tick marks", "scale.breaks", gg = "breaks"),
            shiny::selectInput(id("marks"), NULL, width = "100%",
                               choices = c("Automatic" = "auto", "Custom\u2026" = "custom"),
                               selected = if (is.null(sc$breaks) && is.null(sc$labels)) "auto" else "custom")),
        shiny::conditionalPanel(
          sprintf("input['%s'] == 'custom'", id("marks")),
          shiny::textAreaInput(id("breaks"), NULL, value = .format_breaks(sc$breaks, sc$labels), rows = 3,
                               width = "100%", placeholder = "1 = Low\n2 = Medium\nGER = Germany")
        ),
        .label_toolbar(ns, paste0(a, "_ticks"), spec$label_style),
        row(.with_tip("Tick labels", "axis.rot", gg = paste0("axis.text.", a, " angle")),
            shiny::selectInput(id("rot"), NULL, width = "100%", selected = rot,
                               choices = c("Straight (0\u00b0)" = "0", "Tilted (45\u00b0)" = "45",
                                           "Vertical (90\u00b0)" = "90", "Custom\u2026" = "custom"))),
        shiny::conditionalPanel(
          sprintf("input['%s'] == 'custom'", id("rot")),
          row(shiny::tags$label(`for` = id("deg"), "Angle (\u00b0)"),
              shiny::numericInput(id("deg"), NULL, value = .or_default(angle, 0), min = -360, max = 360, step = 5))
        )
      )
    )
  )
}

#' @noRd
.mod_axes_server <- function(id, spec, resync = function() 0L, datasets = list()) {
  .mod_labels_server(id, spec, resync, which = .label_rows("axes"))
  shiny::moduleServer(id, function(input, output, session) {
    edit <- function(fn) {
      s <- fn(spec())
      if (!is.null(s) && !identical(s, spec())) spec(s)
    }
    set <- function(a, ...) edit(function(s) {
      sc <- .or_default(s$scales[[a]], list())
      sc[names(list(...))] <- list(...)
      sc <- Filter(Negate(is.null), sc)
      s$scales[[a]] <- if (length(sc)) sc
      s
    })

    for (a in c("x", "y")) local({
      a  <- a
      id <- function(suffix) paste0(a, "_", suffix)
      shiny::observeEvent(list(input[[id("min")]], input[[id("max")]]), ignoreInit = TRUE, {
        lim <- c(.na_if_null(input[[id("min")]]), .na_if_null(input[[id("max")]]))
        set(a, limits = if (!all(is.na(lim))) as.numeric(lim))
      })
      shiny::observeEvent(input[[id("zoom")]], ignoreInit = TRUE, {
        set(a, zoom = if (isTRUE(input[[id("zoom")]])) TRUE)
      })
      shiny::observeEvent(input[[id("log")]], ignoreInit = TRUE, {
        set(a, log = if (isTRUE(input[[id("log")]])) TRUE)
      })
      # Automatic drops the breaks but keeps the typed lines, so switching
      # back to Custom brings them back.
      # On a category axis the lines rename values (GER = Germany); Custom
      # starts with every category listed, so only the names need typing.
      shiny::observeEvent(list(input[[id("marks")]], input[[id("breaks")]]), ignoreInit = TRUE, {
        lv     <- .axis_levels(spec(), a, datasets)
        custom <- identical(input[[id("marks")]], "custom")
        if (custom && !is.null(lv) && !nzchar(trimws(.or_empty(input[[id("breaks")]])))) {
          shiny::updateTextAreaInput(session, id("breaks"), value = paste(lv, "=", lv, collapse = "\n"))
          return()
        }
        b <- if (!custom) list() else if (is.null(lv)) .parse_breaks(input[[id("breaks")]])
             else list(labels = .parse_level_labels(input[[id("breaks")]], lv))
        set(a, breaks = b$breaks, labels = b$labels)
      })
      shiny::observeEvent(list(input[[id("rot")]], input[[id("deg")]]), ignoreInit = TRUE, {
        rot <- input[[id("rot")]]
        deg <- if (identical(rot, "custom")) input[[id("deg")]] else as.numeric(rot)
        if (is.null(deg) || is.na(deg)) return()
        # The hidden angle field follows the presets, so Custom starts there.
        if (!identical(rot, "custom") && !isTRUE(input[[id("deg")]] == deg)) {
          shiny::updateNumericInput(session, id("deg"), value = deg)
        }
        l <- paste0(a, "_ticks")
        edit(function(s) {
          st <- .tick_angle(.or_default(s$label_style[[l]], list()), a, deg)
          s$label_style[[l]] <- if (length(st)) st
          s
        })
      })
    })

    # Swap and polar are one coordinate system: ticking one unticks the other.
    coord <- function(type, on, other) {
      edit(function(s) {
        if (on) s$coord$type <- type else if (identical(s$coord$type, type)) s$coord$type <- "cartesian"
        s
      })
      if (on) shiny::updateCheckboxInput(session, other, value = FALSE)
    }
    shiny::observeEvent(input$swap,  ignoreInit = TRUE, coord("flip",  isTRUE(input$swap),  "polar"))
    shiny::observeEvent(input$polar, ignoreInit = TRUE, coord("polar", isTRUE(input$polar), "swap"))

    # Card texts and the free-range state follow the spec without a redraw,
    # so a field being typed in keeps its focus.
    shiny::observe({
      resync()
      s    <- spec()
      free <- .or_default(s$facet$scales, "fixed")
      nid  <- function(a, suffix) session$ns(paste0(a, "_", suffix))
      session$sendCustomMessage("gd-ui", list(
        text = unlist(lapply(c("x", "y"), function(a) list(
          list(id = nid(a, "sum"),   text = .axis_summary(a, s)),
          list(id = nid(a, "dir"),   text = .axis_direction(a, s)),
          list(id = nid(a, "shows"), text = .axis_shows(a, s))
        )), recursive = FALSE),
        classes = unlist(lapply(c("x", "y"), function(a) {
          on <- s$facet$type != "none" && free %in% c("free", paste0("free_", a))
          list(list(id = nid(a, "range"), cls = "gd-disabled", on = on),
               list(id = nid(a, "free"),  cls = "d-none",      on = !on))
        }), recursive = FALSE)
      ))
    })
  })
}

# ============================================================================ #
# Axis Helpers                                                                 #
# ---------------------------------------------------------------------------- #
# card texts and the tick label angle                                          #
# ============================================================================ #

#' @noRd
.axis_summary <- function(a, spec) {
  # Closed card: title (or the column it falls back to), range, log.
  sc    <- .or_default(spec$scales[[a]], list())
  title <- .or_default(spec$labs[[a]], .or_default(spec$mapping[[a]], "No column"))
  lim   <- sc$limits
  range <- if (is.null(lim)) "automatic range"
           else paste(ifelse(is.na(lim), "auto", format(lim)), collapse = " \u2013 ")
  paste(c(title, range, if (isTRUE(sc$zoom) && !is.null(lim)) "zoom", if (isTRUE(sc$log)) "log"), collapse = ", ")
}

#' @noRd
.axis_direction <- function(a, spec) {
  # Swapped axes keep their names; the direction tells where they now run.
  flip <- identical(spec$coord$type, "flip")
  if ((a == "x") != flip) "horizontal" else if (flip) "now vertical" else "vertical"
}

#' @noRd
.axis_shows <- function(a, spec) {
  col <- spec$mapping[[a]]
  if (is.null(col)) "Shows no column yet," else paste0("Shows ", col, ",")
}

#' @noRd
.tick_angle <- function(style, a, deg) {
  # Rotated x ticks only line up with their tick when right-aligned, so a
  # rotation also sets hjust = 1 unless an alignment was chosen; back at 0
  # degrees that automatic alignment is dropped again.
  new <- if (deg != 0) as.numeric(deg)
  if (a == "x") {
    if (!is.null(new) && is.null(style$hjust)) style$hjust <- 1
    if (is.null(new) && identical(style$hjust, 1)) style$hjust <- NULL
  }
  style$angle <- new
  style
}

# ============================================================================ #
# Palettes                                                                     #
# ---------------------------------------------------------------------------- #
# palette names the import recognises                                          #
# ============================================================================ #

#' @noRd
.palettes <- function() {
  list(brewer  = c("Set1", "Set2", "Set3", "Dark2", "Paired", "Pastel1", "Accent",
                   "Blues", "Greens", "Reds", "Purples", "Oranges", "Greys",
                   "YlOrRd", "RdBu", "Spectral"),
       viridis = c("viridis", "magma", "plasma", "inferno", "cividis"))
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
.axis_levels <- function(spec, a, datasets) {
  # The categories of the axis column, or NULL for a number or date axis.
  # ponytail: capped at 100, an axis with more names nobody renames by hand
  v <- datasets[[spec$data_name]][[.or_empty(spec$mapping[[a]])]]
  if (is.null(v) || is.numeric(v) || inherits(v, c("Date", "POSIXt"))) return(NULL)
  lv <- if (is.factor(v)) levels(v) else sort(unique(as.character(v)))
  utils::head(lv, 100)
}

#' @noRd
.parse_level_labels <- function(text, levels) {
  # "value = name" per line; only values of the axis that get a different
  # name are kept, so an untouched list writes no code.
  lines <- trimws(strsplit(.or_empty(text), "\n", fixed = TRUE)[[1]])
  lines <- lines[grepl("=", lines)]
  value <- trimws(sub("=.*", "", lines))
  label <- trimws(sub("^[^=]*=", "", lines))
  keep  <- value %in% levels & nzchar(label) & label != value
  if (!any(keep)) return(NULL)
  structure(label[keep], names = value[keep])
}

#' @noRd
.format_breaks <- function(breaks, labels = NULL) {
  if (is.null(breaks) && !is.null(names(labels))) return(paste(names(labels), "=", labels, collapse = "\n"))
  if (is.null(breaks)) return("")
  paste(if (is.null(labels)) breaks else paste(breaks, "=", labels), collapse = "\n")
}

#' @noRd
.na_if_null <- function(x) {
  if (is.null(x) || length(x) == 0) NA else x
}

# nolint end
