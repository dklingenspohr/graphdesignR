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
  # One question first: split by which column? Layout, a second column and
  # free axes only matter once there is a split, so they appear after it.
  ns   <- shiny::NS(id)
  cols <- names(data)
  v    <- .facet_inputs(facet)
  shiny::tagList(
    shiny::div(class = "gd-group", "Split into panels"),
    shiny::selectInput(ns("split"), .with_tip("Split by", "facet.var", gg = "facet_wrap / facet_grid"),
                       choices = c("(none)" = "", cols), selected = v$split),
    shiny::div(class = "gd-hint gd-under", "One small plot per value of a column."),
    shiny::conditionalPanel(
      "input.split != ''", ns = ns,
      shiny::selectInput(ns("layout"), .with_tip("Layout", "facet.type"), selected = v$layout,
                         choices = c("Wrap into rows" = "wrap", "Side by side" = "cols",
                                     "Stacked" = "rows")),
      shiny::conditionalPanel(
        "input.layout != 'wrap'", ns = ns,
        shiny::selectInput(ns("by2"), .with_tip("Also split by", "facet.by2"),
                           choices = c("(none)" = "", cols), selected = v$by2)
      ),
      shiny::selectInput(ns("scales"), .with_tip("Axes per panel", "facet.scales", gg = "scales"),
                         selected = v$scales,
                         choices = c("Shared" = "fixed", "Free" = "free",
                                     "Free x" = "free_x", "Free y" = "free_y"))
    )
  )
}

#' @noRd
.mod_facet_server <- function(id, spec, datasets) {
  shiny::moduleServer(id, function(input, output, session) {
    # The four inputs together describe one facet; the spec keeps ggplot2's
    # shape (wrap var / grid rows + cols), so codegen and import stay as is.
    shiny::observeEvent(list(input$split, input$layout, input$by2, input$scales), ignoreInit = TRUE, {
      s <- spec()
      data <- datasets[[s$data_name]]
      if (.foreign_column(input$split, data) || .foreign_column(input$by2, data)) return()
      f <- .facet_from_inputs(.or_empty(input$split), .or_default(input$layout, "wrap"),
                              .or_empty(input$by2), .or_default(input$scales, "fixed"))
      if (identical(.facet_inputs(f), .facet_inputs(s$facet))) return()
      s$facet <- f
      spec(s)
    })

    # The dataset handler resets spec$facet; the inputs follow with the new
    # columns so no panel refers to a column of the old data. observeEvent
    # fires on every spec change, so the last data name tells real switches.
    last <- shiny::isolate(spec()$data_name)
    shiny::observeEvent(spec()$data_name, ignoreInit = TRUE, {
      if (identical(spec()$data_name, last)) return()
      last <<- spec()$data_name
      cols <- names(datasets[[spec()$data_name]])
      v    <- .facet_inputs(spec()$facet)
      shiny::updateSelectInput(session, "split", choices = c("(none)" = "", cols), selected = v$split)
      shiny::updateSelectInput(session, "by2", choices = c("(none)" = "", cols), selected = v$by2)
    })
  })
}

# ============================================================================ #
# Facet Helpers                                                                #
# ---------------------------------------------------------------------------- #
# translate between the four menu inputs and ggplot2's facet spec              #
# ============================================================================ #

#' @noRd
.facet_inputs <- function(facet) {
  # Grid with columns reads as "side by side", grid with rows as "stacked";
  # the other grid side becomes "also split by".
  out <- list(split = "", layout = "wrap", by2 = "", scales = .or_default(facet$scales, "fixed"))
  if (identical(facet$type, "wrap")) {
    out$split <- .or_empty(facet$var)
  } else if (identical(facet$type, "grid")) {
    side <- if (!is.null(facet$cols)) "cols" else "rows"
    out$split  <- .or_empty(facet[[side]])
    out$layout <- side
    out$by2    <- .or_empty(facet[[setdiff(c("rows", "cols"), side)]])
  }
  out
}

#' @noRd
.facet_from_inputs <- function(split, layout, by2, scales) {
  # "" (no column) and "fixed" (ggplot2's default) write no code.
  if (identical(split, "")) return(list(type = "none"))
  nz <- function(x) if (!identical(x, "")) x
  f  <- switch(layout,
    cols = list(type = "grid", rows = nz(by2), cols = split),
    rows = list(type = "grid", rows = split, cols = nz(by2)),
    list(type = "wrap", var = split)
  )
  f$scales <- if (!identical(scales, "fixed")) scales
  Filter(Negate(is.null), f)
}

# nolint end
