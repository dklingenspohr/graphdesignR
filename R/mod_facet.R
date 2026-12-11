# graphdesignR facet module - split the plot into small multiples
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Facet Module                                                                 #
# ---------------------------------------------------------------------------- #
# writes spec$facet: type, the column(s) and whether panels share axes         #
# ============================================================================ #

#' @noRd
.mod_facet_ui <- function(id, data, facet = .new_spec()$facet) {
  ns   <- shiny::NS(id)
  cols <- .column_choices(data)
  pick <- function(field, label) {
    shiny::selectInput(ns(field), .with_tip(label, paste0("facet.", field)),
                       choices = cols, selected = .or_empty(facet[[field]]))
  }
  shiny::tagList(
    # Facets split the whole plot, whichever layer is chosen above.
    shiny::div(class = "gd-group", "Facets \u00b7 all layers"),
    shiny::selectInput(ns("type"), .with_tip("Panels", "facet.type"), selected = facet$type,
                       choices = c("None" = "none", "Wrap (one column)" = "wrap",
                                   "Grid (rows and columns)" = "grid")),
    shiny::conditionalPanel("input.type == 'wrap'", ns = ns, pick("var", "Split by")),
    shiny::conditionalPanel("input.type == 'grid'", ns = ns,
                            pick("rows", "Rows"), pick("cols", "Columns")),
    shiny::conditionalPanel("input.type != 'none'", ns = ns,
                            shiny::selectInput(ns("scales"), .with_tip("Axes", "facet.scales"),
                                               selected = .or_default(facet$scales, "fixed"),
                                               choices = c("Shared" = "fixed", "Free" = "free",
                                                           "Free x" = "free_x", "Free y" = "free_y")))
  )
}

#' @noRd
.mod_facet_server <- function(id, spec, datasets) {
  shiny::moduleServer(id, function(input, output, session) {
    for (field in c("type", "var", "rows", "cols", "scales")) local({
      field <- field
      shiny::observeEvent(input[[field]], ignoreInit = TRUE, {
        v <- input[[field]]
        # "" (no column) and "fixed" (ggplot2's default) write no code.
        s <- spec()
        s$facet[[field]] <- if (!v %in% c("", "fixed")) v
        spec(s)
      })
    })

    # The dataset handler resets spec$facet; the inputs follow with the new
    # columns so no panel refers to a column of the old data. observeEvent
    # fires on every spec change, so the last data name tells real switches.
    last <- shiny::isolate(spec()$data_name)
    shiny::observeEvent(spec()$data_name, ignoreInit = TRUE, {
      if (identical(spec()$data_name, last)) return()
      last <<- spec()$data_name
      cols <- .column_choices(datasets[[spec()$data_name]])
      # Selected values come from the spec: the dataset handler has reset it,
      # a restored variant brings its own facet.
      f <- spec()$facet
      for (field in c("var", "rows", "cols")) {
        shiny::updateSelectInput(session, field, choices = cols, selected = .or_empty(f[[field]]))
      }
      shiny::updateSelectInput(session, "type", selected = f$type)
    })
  })
}

# nolint end
