# graphdesignR theme module - complete theme, base size and common tweaks
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Theme Module                                                                 #
# ---------------------------------------------------------------------------- #
# writes spec$theme; tweaks become theme() arguments                           #
# ============================================================================ #

#' @noRd
.mod_theme_ui <- function(id, theme = .new_spec()$theme) {
  ns    <- shiny::NS(id)
  args  <- theme$args
  shiny::tagList(
    shiny::selectInput(ns("base"), .with_tip("Theme", "theme.base"), selected = theme$base,
                       choices = c("Grey" = "theme_grey", "Minimal" = "theme_minimal",
                                   "Classic" = "theme_classic", "Black & white" = "theme_bw",
                                   "Light" = "theme_light", "Dark" = "theme_dark",
                                   "Line draw" = "theme_linedraw", "Void" = "theme_void")),
    shiny::numericInput(ns("base_size"), .with_tip("Base font size", "theme.base_size"),
                        value = theme$base_size, min = 6, max = 30),
    .family_input(ns("family"), .with_tip("Font family", "theme.family"), theme$base_family),
    shiny::selectInput(ns("grid"), .with_tip("Grid lines", "theme.grid"),
                       selected = .grid_state(args),
                       choices = c("All" = "all", "Major only" = "major", "None" = "none")),
    shiny::checkboxInput(ns("panel_bg"), .with_tip("Panel background", "theme.panel_bg"),
                         value = is.null(args$panel.background)),
    shiny::checkboxInput(ns("plot_bg"), .with_tip("Plot background", "theme.plot_bg"),
                         value = is.null(args$plot.background))
  )
}

#' @noRd
.grid_state <- function(args) {
  if (!is.null(args$panel.grid)) "none" else if (!is.null(args$panel.grid.minor)) "major" else "all"
}

#' @noRd
.mod_theme_server <- function(id, spec) {
  shiny::moduleServer(id, function(input, output, session) {
    shiny::observeEvent(input$base, ignoreInit = TRUE, {
      .set_theme(spec, function(t) { t$base <- input$base; t })
    })
    shiny::observeEvent(input$base_size, ignoreInit = TRUE, {
      # numericInput is NA while the field is being edited.
      if (is.na(input$base_size)) return()
      .set_theme(spec, function(t) { t$base_size <- input$base_size; t })
    })
    shiny::observeEvent(input$family, ignoreInit = TRUE, {
      .set_theme(spec, function(t) { t$base_family <- input$family; t })
    })
    shiny::observeEvent(input$grid, ignoreInit = TRUE, {
      # "Major only" blanks the minor lines; "None" blanks the parent element,
      # which both line kinds inherit from.
      .set_theme_arg(spec, "panel.grid", if (input$grid == "none") quote(element_blank()))
      .set_theme_arg(spec, "panel.grid.minor", if (input$grid == "major") quote(element_blank()))
    })
    shiny::observeEvent(input$panel_bg, ignoreInit = TRUE, {
      .set_theme_arg(spec, "panel.background", if (!input$panel_bg) quote(element_blank()))
    })
    shiny::observeEvent(input$plot_bg, ignoreInit = TRUE, {
      .set_theme_arg(spec, "plot.background", if (!input$plot_bg) quote(element_blank()))
    })
  })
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
