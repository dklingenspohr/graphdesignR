# graphdesignR text module - title, subtitle, caption and the size of all text
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Text Module                                                                  #
# ---------------------------------------------------------------------------- #
# label rows around the plot plus theme base size                              #
# ============================================================================ #

#' @noRd
.mod_text_ui <- function(id, spec = .new_spec()) {
  # Axis and legend titles live with their axis and legend; this menu holds
  # only the texts around the plot and the size every text starts from; the
  # font is set once in Style.
  ns <- shiny::NS(id)
  # A link that opens another menu, for the info box.
  menu_link <- function(menu, text) {
    # .noWS: no stray space between the link and the comma after it.
    shiny::tags$a(href = "#", class = "fw-semibold", .noWS = "outside",
                  onclick = sprintf("document.querySelector('.nav-link[data-value=\"%s\"]').click(); return false;", menu),
                  text)
  }
  shiny::tagList(
    .mod_labels_ui(id, spec$labs, spec$label_style, which = .label_rows("text"), open = "title"),
    shiny::div(class = "gd-group", "Size of all text"),
    shiny::div(class = "gd-col-row",
               shiny::tags$label(`for` = ns("base_size"), .with_tip("Size", "theme.base_size", gg = "base_size")),
               shiny::div(class = "d-flex align-items-center gap-2",
                          shiny::div(class = "gd-num", shiny::numericInput(ns("base_size"), NULL, value = spec$theme$base_size,
                                                                           min = 6, max = 30)),
                          shiny::span(class = "gd-hint", "pt, all text grows with it"))),
    shiny::div(class = "gd-info",
               "Axis titles are under ", menu_link("Axes", "Axes"), ", the legend title under ",
               menu_link("Colours", "Colours"), ".")
  )
}

#' @noRd
.mod_text_server <- function(id, spec, resync = function() 0L) {
  .mod_labels_server(id, spec, resync, which = .label_rows("text"))
  shiny::moduleServer(id, function(input, output, session) {
    shiny::observeEvent(input$base_size, ignoreInit = TRUE, {
      # numericInput is NA while the field is being edited, sends integers
      # (spec holds doubles, so identical() would always differ and a UI
      # rebuild on undo would push a new step and wipe redo) and does not
      # enforce min/max for typed values.
      if (is.na(input$base_size)) return()
      size <- min(max(as.numeric(input$base_size), 6), 30)
      if (size != input$base_size) shiny::updateNumericInput(session, "base_size", value = size)
      if (identical(size, spec()$theme$base_size)) return()
      .set_theme(spec, function(t) { t$base_size <- size; t })
    })
  })
}

# nolint end
