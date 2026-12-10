# graphdesignR legend module - legend titles, styles and placement
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Legend Module                                                                #
# ---------------------------------------------------------------------------- #
# cards under the layer stack: titles, entries (label rows), placement         #
# ============================================================================ #

#' @noRd
.mod_legend_ui <- function(id, spec = .new_spec()) {
  # Titles and entries are the labels module's rows (same id, so one
  # namespace); placement is a card of its own built the same way.
  ns   <- shiny::NS(id)
  args <- spec$theme$args
  body <- ns("placement_body")
  shiny::tagList(
    shiny::div(class = "gd-group", "Legend"),
    .mod_labels_ui(id, spec$labs, spec$label_style, which = .label_rows(legend = TRUE)),
    shiny::div(
      class = "gd-lab",
      shiny::div(
        class = "d-flex align-items-start gap-1",
        shiny::div(class = "flex-grow-1 gd-min0",
                   shiny::div(class = "gd-lab-cap", .with_tip("Placement", "legend.placement")),
                   shiny::uiOutput(ns("placement_preview"), class = "gd-lab-preview")),
        shiny::tags$button(type = "button", class = "btn gd-icon-btn gd-chevron",
                           `data-bs-toggle` = "collapse", `data-bs-target` = paste0("#", body),
                           `aria-expanded` = "false", `aria-controls` = body,
                           `aria-label` = "Edit placement", shiny::icon("chevron-down"))
      ),
      shiny::div(
        id = body, class = "collapse",
        shiny::div(class = "mt-2",
          shiny::selectInput(ns("position"), .with_tip("Position", "theme.legend"),
                             selected = .or_default(args$legend.position, "right"),
                             choices = c("Right" = "right", "Bottom" = "bottom", "Top" = "top",
                                         "Left" = "left", "Hidden" = "none")),
          shiny::selectInput(ns("direction"), .with_tip("Direction", "theme.legend_dir"),
                             selected = .or_empty(args$legend.direction),
                             choices = c("Automatic" = "", "Vertical" = "vertical",
                                         "Horizontal" = "horizontal")))
      )
    )
  )
}

#' @noRd
.mod_legend_server <- function(id, spec, resync = function() 0L) {
  .mod_labels_server(id, spec, resync, which = .label_rows(legend = TRUE))
  shiny::moduleServer(id, function(input, output, session) {
    shiny::observeEvent(input$position, ignoreInit = TRUE, {
      .set_theme_arg(spec, "legend.position", if (input$position != "right") input$position)
    })
    shiny::observeEvent(input$direction, ignoreInit = TRUE, {
      .set_theme_arg(spec, "legend.direction", if (nzchar(input$direction)) input$direction)
    })
    output$placement_preview <- shiny::renderText({
      a <- spec()$theme$args
      paste(.or_default(a$legend.position, "right"), .or_default(a$legend.direction, "automatic"),
            sep = " \u00b7 ")
    })
  })
}

# nolint end
