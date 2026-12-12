# graphdesignR style module - preset themes and custom theme elements
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Style Module                                                                 #
# ---------------------------------------------------------------------------- #
# Presets pick theme$base; Custom writes theme() elements into theme$args      #
# ============================================================================ #

#' @noRd
.style_presets <- function() {
  c("Minimal" = "theme_minimal", "Classic" = "theme_classic", "Grey (ggplot)" = "theme_grey",
    "Black & white" = "theme_bw", "Light" = "theme_light", "Dark" = "theme_dark")
}

#' @noRd
.mod_style_ui <- function(id, secs) {
  # Sub-tab switch and Custom table live outside the restore() slot, so the
  # chosen sub-tab survives undo; the slot holds what depends on the spec.
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::div(class = "gd-subtabs mb-3",
               shiny::radioButtons(ns("sub"), NULL, c("Presets" = "presets", "Custom" = "custom"),
                                   inline = TRUE, width = "100%")),
    shiny::conditionalPanel("input.sub == 'presets'", ns = ns,
                            .slot("Style", secs)),
    shiny::conditionalPanel("input.sub == 'custom'", ns = ns, shiny::uiOutput(ns("custom")))
  )
}

#' @noRd
.mod_style_presets_ui <- function(id, theme = .new_spec()$theme) {
  ns <- shiny::NS(id)
  presets <- .style_presets()
  tiles <- structure(lapply(names(presets), function(n) .preset_tile(presets[[n]], n)), names = unname(presets))
  shiny::tagList(
    # The one font for all text (decisions.md): no text sets its own.
    shiny::div(class = "gd-col-row",
               shiny::tags$label(`for` = ns("family"), .with_tip("Font", "theme.family", gg = "base_family")),
               .family_input(ns("family"), NULL, theme$base_family)),
    .tile_picker(ns("preset"), NULL, tiles, selected = theme$base)
  )
}

#' @noRd
.preset_tile <- function(fn, label) {
  # A 64 px sketch drawn from the theme's own elements: background, panel,
  # grid, frame or axis lines, and three points in the default colours.
  th  <- get(fn, envir = asNamespace("ggplot2"))()
  col <- function(n, f) .el_colour(ggplot2::calc_element(n, th), f)
  plot  <- .or_default(col("plot.background", "fill"), "#ffffff")
  panel <- .or_default(col("panel.background", "fill"), plot)
  grid  <- col("panel.grid.major", "colour")
  frame <- col("panel.border", "colour")
  axis  <- col("axis.line", "colour")
  css <- paste0(
    "background-color:", panel, ";",
    if (!is.null(grid)) sprintf("background-image:linear-gradient(%1$s 1px,transparent 1px),linear-gradient(90deg,%1$s 1px,transparent 1px);background-size:33.3%% 33.3%%;", grid),
    if (!is.null(frame)) sprintf("border:1px solid %s;", frame),
    if (is.null(frame) && !is.null(axis)) sprintf("border-left:1px solid %1$s;border-bottom:1px solid %1$s;", axis))
  dot <- function(colour, left, bottom) {
    shiny::tags$i(style = sprintf("background:%s;left:%s%%;bottom:%s%%;", colour, left, bottom))
  }
  shiny::tagList(
    shiny::div(class = "gd-mini", style = paste0("background:", plot, ";"),
               shiny::div(class = "gd-mini-panel", style = css,
                          dot("#F8766D", 20, 25), dot("#00BA38", 48, 50), dot("#619CFF", 76, 70))),
    shiny::span(class = "gd-tile-name", label)
  )
}

#' @noRd
.mod_style_server <- function(id, spec, resync = function() 0L) {
  shiny::moduleServer(id, function(input, output, session) {
    shiny::observeEvent(input$family, ignoreInit = TRUE, {
      if (identical(input$family, spec()$theme$base_family)) return()
      .set_theme(spec, function(t) { t$base_family <- input$family; t })
    })

    # Switching presets keeps or drops the Custom changes, as the user says.
    pending <- NULL
    shiny::observeEvent(input$preset, ignoreInit = TRUE, {
      if (identical(input$preset, spec()$theme$base)) return()
      if (!.has_custom(spec()$theme)) return(.set_theme(spec, function(t) { t$base <- input$preset; t }))
      # Quick clicks on several tiles: one dialog, for the last tile.
      asked   <- !is.null(pending)
      pending <<- input$preset
      if (asked) return()
      shiny::showModal(shiny::modalDialog(
        title = "Keep your custom changes?", easyClose = FALSE,
        "They were made for the previous design and stay on top of the new one if kept.",
        footer = shiny::tagList(shiny::actionButton(session$ns("discard"), "Discard"),
                                shiny::actionButton(session$ns("keep"), "Keep", class = "btn-primary"))))
    })
    switch_to <- function(drop) {
      shiny::removeModal()
      if (is.null(pending)) return()  # second click on Keep or Discard
      to <- pending
      pending <<- NULL
      .set_theme(spec, function(t) {
        t$base <- to
        if (drop) t$args <- .drop_custom(t$args)
        t
      })
    }
    shiny::observeEvent(input$keep, switch_to(FALSE))
    shiny::observeEvent(input$discard, switch_to(TRUE))
    resets <- shiny::reactiveVal(0L)
    shiny::observeEvent(input$reset, {
      .set_theme(spec, function(t) { t$args <- .drop_custom(t$args); t })
      resets(resets() + 1L)
    })

    # The table is redrawn when its starting values change (preset, base size,
    # reset, undo), never on its own edits: that would reset a field mid-typing.
    # reactiveVal, not reactive(): a reactive() invalidates its readers on
    # every spec change even when its value stays the same, which redrew the
    # table on each click and let a stale table undo a fast second click.
    key <- shiny::reactiveVal(NULL)
    shiny::observe({
      t <- spec()$theme
      k <- list(t$base, t$base_size, resets(), resync())
      if (!identical(k, shiny::isolate(key()))) key(k)
    })
    # Each drawing carries a number in a hidden input. A table drawn for an
    # earlier preset reports its old values when it binds, which would be
    # taken as Custom edits (and ask "Keep your custom changes?" for nothing);
    # its number gives it away. NULL in tests, which set inputs directly.
    drawn <- 0L
    stale <- function() !is.null(input$ver) && !isTRUE(input$ver == drawn)
    output$custom <- shiny::renderUI({
      key()
      drawn <<- drawn + 1L
      .custom_table(session$ns, shiny::isolate(spec()$theme), drawn)
    })
    # Drawn while hidden behind Presets too: invalidated there, the output was
    # left marked "recalculating" and the whole table stayed greyed out.
    shiny::outputOptions(output, "custom", suspendWhenHidden = FALSE)

    # Each control writes its whole row; the other two values come from the
    # theme as it is now, so a stale input from an older table never leaks in.
    for (row in .custom_rows()) local({
      row <- row
      nid <- function(s) paste0(row$id, "_", s)
      # Colour and size while last switched on: a blank element holds none, so
      # switching back on would otherwise fall back to the default colour.
      # Forgotten when the table is redrawn, which shows the defaults again.
      last <- list()
      shiny::observeEvent(key(), last <<- list())
      change <- function(on = NULL, col = NULL, num = NULL) {
        if (stale()) return()
        cur <- .row_value(row, .built_theme(spec()$theme))
        if (cur$on) last <<- cur
        was <- if (!cur$on && length(last)) last else cur
        new <- list(on = .or_default(on, cur$on), col = .or_default(col, was$col), num = .or_default(num, was$num))
        # A freshly drawn table reports its values once: nothing changed.
        if (identical(new, cur)) return()
        # A new colour or size on a switched-off element switches it on.
        if (is.null(on) && !cur$on) {
          new$on <- TRUE
          shiny::updateCheckboxInput(session, nid("on"), value = TRUE)
        }
        a <- .row_args(row, new$on, new$col, new$num)
        .set_theme(spec, function(t) { t$args[names(a)] <- a; t })
      }
      shiny::observeEvent(input[[nid("on")]], ignoreInit = TRUE, change(on = input[[nid("on")]]))
      shiny::observeEvent(input[[nid("col")]], ignoreInit = TRUE, {
        v <- input[[nid("col")]]
        if (grepl("^#[0-9A-Fa-f]{6}$", v)) change(col = tolower(v))
      })
      shiny::observeEvent(input[[nid("num")]], ignoreInit = TRUE, {
        v <- input[[nid("num")]]
        if (is.numeric(v) && !is.na(v) && v >= 0) change(num = v)
      })
    })

    shiny::observeEvent(input$grid_dir, ignoreInit = TRUE, {
      if (stale() || identical(input$grid_dir, .grid_dir(.built_theme(spec()$theme)))) return()
      .set_theme(spec, function(t) {
        for (ax in c("x", "y")) {
          off <- (ax == "x" && input$grid_dir == "horizontal") || (ax == "y" && input$grid_dir == "vertical")
          for (k in paste0("panel.grid.", c("major.", "minor."), ax)) t$args[[k]] <- if (off) quote(element_blank())
        }
        t
      })
    })
  })
}

# ============================================================================ #
# Custom Table                                                                 #
# ---------------------------------------------------------------------------- #
# one row per theme element: show, colour, width or size                       #
# ============================================================================ #

#' @noRd
.custom_rows <- function() {
  # kind decides the columns and the theme() call; col/num are used while
  # the element is switched off, where the theme has no values to show.
  r <- function(id, label, el, kind, col = NULL, num = NULL, group = NULL) {
    list(id = id, label = label, el = el, kind = kind, col = col, num = num, group = group)
  }
  list(
    r("plot_bg",   "Whole plot",        "plot.background",   "fill",   "#ffffff", group = "Backgrounds"),
    r("panel_bg",  "Behind the data",   "panel.background",  "fill",   "#ffffff"),
    r("border",    "Frame around data", "panel.border",      "frame",  "#333333", 0.5),
    r("major",     "Main lines",        "panel.grid.major",  "line",   "#ebebeb", 0.5, group = "Grid lines"),
    r("minor",     "Fine lines",        "panel.grid.minor",  "line",   "#f5f5f5", 0.25),
    r("axis_line", "Axis lines",        "axis.line",         "line",   "#333333", 0.5, group = "Axes"),
    r("ticks",     "Tick marks",        "axis.ticks",        "ticks",  "#333333", 2.75),
    r("text",      "All text",          "text",              "text",   "#000000", group = "Text"),
    r("tick_text", "Tick labels",       "axis.text",         "text",   "#4d4d4d"),
    r("legend_bg", "Legend box",        "legend.background", "fill",   "#ffffff", group = "Legend & spacing"),
    r("margin",    "Space around plot", "plot.margin",       "margin", num = 5.5)
  )
}

#' @noRd
.custom_keys <- function() {
  # Every theme() argument Custom may write; Reset removes exactly these, so
  # legend settings from Colours stay.
  c(vapply(.custom_rows(), `[[`, character(1), "el"), "axis.ticks.length", "panel.grid",
    paste0("panel.grid.", c("major.x", "major.y", "minor.x", "minor.y")))
}

#' @noRd
.has_custom <- function(theme) any(names(theme$args) %in% .custom_keys())

#' @noRd
.drop_custom <- function(args) args[setdiff(names(args), .custom_keys())]

#' @noRd
.built_theme <- function(theme) {
  # The complete theme the plot is drawn with, so the table shows what the
  # preset plus the Custom changes really produce.
  fn   <- get(theme$base, envir = asNamespace("ggplot2"))
  base <- fn(base_size = theme$base_size, base_family = .or_empty(theme$base_family))
  args <- lapply(theme$args, eval, envir = asNamespace("ggplot2"))
  tryCatch(base + do.call(ggplot2::theme, args), error = function(e) base)
}

#' @noRd
.el_colour <- function(el, field) {
  # Hex colour of an element field; NULL for blank elements and NA colours.
  if (.is_blank(el)) return(NULL)
  v <- tryCatch(el[[field]], error = function(e) NULL)
  if (is.null(v) || is.na(v)) NULL else tolower(.hex_colour(v))
}

#' @noRd
.row_value <- function(row, th) {
  el <- ggplot2::calc_element(row$el, th)
  if (row$kind == "margin") return(list(on = TRUE, col = NULL, num = as.numeric(el)[1]))
  on  <- !.is_blank(el)
  col <- if (on) .el_colour(el, if (row$kind == "fill") "fill" else "colour")
  num <- switch(row$kind,
                ticks = as.numeric(ggplot2::calc_element("axis.ticks.length", th))[1],
                line = , frame = if (on) el$linewidth)
  list(on = on, col = .or_default(col, row$col), num = .or_default(num, row$num))
}

#' @noRd
.row_args <- function(row, on, col, num) {
  # The theme() arguments of one row, as calls so the code shows them as written.
  if (!on && row$kind %in% c("fill", "frame", "line", "ticks")) {
    return(structure(list(quote(element_blank())), names = row$el))
  }
  call <- switch(row$kind,
                 fill   = bquote(element_rect(fill = .(col), colour = NA)),
                 frame  = bquote(element_rect(colour = .(col), fill = NA, linewidth = .(num))),
                 line   = bquote(element_line(colour = .(col), linewidth = .(num))),
                 ticks  = bquote(element_line(colour = .(col))),
                 text   = bquote(element_text(colour = .(col))),
                 margin = bquote(margin(.(num), .(num), .(num), .(num))))
  out <- structure(list(call), names = row$el)
  if (row$kind == "ticks") out$axis.ticks.length <- bquote(unit(.(num), "pt"))
  out
}

#' @noRd
.grid_dir <- function(th) {
  blank <- function(n) .is_blank(ggplot2::calc_element(n, th))
  x <- blank("panel.grid.major.x")
  y <- blank("panel.grid.major.y")
  if (x && !y) "horizontal" else if (y && !x) "vertical" else "both"
}

#' @noRd
.custom_table <- function(ns, theme, ver = 0L) {
  th   <- .built_theme(theme)
  name <- names(.style_presets())[match(theme$base, .style_presets())]
  rows <- lapply(.custom_rows(), function(row) {
    v   <- .row_value(row, th)
    nid <- function(s) ns(paste0(row$id, "_", s))
    toggle <- row$kind %in% c("fill", "frame", "line", "ticks")
    shiny::tagList(
      if (!is.null(row$group)) shiny::div(class = "gd-group", row$group),
      shiny::div(class = "gd-custom-row",
                 shiny::span(row$label),
                 if (toggle) shiny::checkboxInput(nid("on"), NULL, value = v$on) else shiny::span(),
                 if (row$kind != "margin") {
                   shiny::tags$input(type = "color", id = nid("col"), value = v$col, class = "gd-swatch-in",
                                     `aria-label` = paste(row$label, "colour"),
                                     onchange = "Shiny.setInputValue(this.id, this.value)")
                 } else shiny::span(),
                 if (!is.null(v$num)) shiny::numericInput(nid("num"), NULL, value = v$num, min = 0, step = 0.25)
                 else shiny::span()),
      if (row$id == "legend_bg") shiny::div(class = "gd-hint mb-2", "Shows once the plot has a legend (Colours)."),
      # pt-2 (padding, not margin, which would merge with the row above):
      # invisible gap so the switch does not stick to Fine lines.
      if (row$id == "minor") shiny::div(class = "pt-2", .segmented(ns("grid_dir"), NULL, selected = .grid_dir(th),
                                        c("Both" = "both", "Horizontal" = "horizontal", "Vertical" = "vertical")))
    )
  })
  shiny::tagList(
    shiny::div(class = "gd-info d-flex align-items-start gap-2 mb-3",
               shiny::div(class = "flex-grow-1", "Starts from ", shiny::tags$b(.or_default(name, theme$base), .noWS = "after"),
                          ". Changes here override it."),
               shiny::actionLink(ns("reset"), "Reset")),
    rows,
    # Bound and sent together with the rows' own values (see stale()).
    shiny::div(class = "d-none", shiny::numericInput(ns("ver"), NULL, ver)),
    shiny::div(class = "gd-hint mt-2", "Columns: show, colour, width (lines) or size.")
  )
}

# ============================================================================ #
# Theme Helpers                                                                #
# ---------------------------------------------------------------------------- #
# small writers so every observer touches spec the same way                    #
# ============================================================================ #

#' @noRd
.set_theme <- function(spec, fn) {
  s <- spec()
  s$theme <- fn(s$theme)
  spec(s)
}

#' @noRd
.set_theme_arg <- function(spec, name, value) {
  # [[<- NULL removes the argument, so "back to default" leaves no trace.
  .set_theme(spec, function(t) { t$args[[name]] <- value; t })
}

# nolint end
