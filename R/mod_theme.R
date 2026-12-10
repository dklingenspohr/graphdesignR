# graphdesignR theme module - complete theme, base size and common tweaks
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Theme Module                                                                 #
# ---------------------------------------------------------------------------- #
# writes spec$theme; tweaks become theme() arguments                           #
# ============================================================================ #

#' @noRd
.mod_theme_ui <- function(id) {
  ns <- shiny::NS(id)
  shiny::tagList(
    shiny::selectInput(ns("base"), .with_tip("Theme", "theme.base"), selected = "theme_grey",
                       choices = c("Grey" = "theme_grey", "Minimal" = "theme_minimal",
                                   "Classic" = "theme_classic", "Black & white" = "theme_bw",
                                   "Light" = "theme_light", "Dark" = "theme_dark",
                                   "Line draw" = "theme_linedraw", "Void" = "theme_void")),
    shiny::numericInput(ns("base_size"), .with_tip("Base font size", "theme.base_size"),
                        value = 11, min = 6, max = 30),
    shiny::selectInput(ns("legend"), .with_tip("Legend position", "theme.legend"),
                       selected = "right", choices = c("right", "bottom", "top", "left", "none")),
    shiny::checkboxInput(ns("grid"), .with_tip("Grid lines", "theme.grid"), value = TRUE),
    .slider_steps(ns("angle"), .with_tip("x-axis label angle", "theme.angle"),
                  min = 0, max = 90, step = 15, value = 0)
  )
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
    shiny::observeEvent(input$legend, ignoreInit = TRUE, {
      .set_theme_arg(spec, "legend.position",
                     if (input$legend == "right") NULL else input$legend)
    })
    shiny::observeEvent(input$grid, ignoreInit = TRUE, {
      .set_theme_arg(spec, "panel.grid", if (input$grid) NULL else quote(element_blank()))
    })
    shiny::observeEvent(input$angle, ignoreInit = TRUE, {
      # hjust = 1 right-aligns rotated labels to their tick, which is what
      # people mean by "rotate the labels".
      .set_theme_arg(spec, "axis.text.x",
                     if (input$angle == 0) NULL
                     else bquote(element_text(angle = .(input$angle), hjust = 1)))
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
  .set_theme(spec, function(t) { t$args[name] <- list(value); t })
}

# nolint end
