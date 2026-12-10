# graphdesignR layer module - geom choice and its parameter controls
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Layer Module                                                                 #
# ---------------------------------------------------------------------------- #
# writes spec$layers[[1]]; v0.1 has exactly one layer                          #
# ============================================================================ #

#' @noRd
.mod_layer_ui <- function(id, geom = "point") {
  ns <- shiny::NS(id)
  # Thumbnails live in inst/www/geoms (rendered by data-raw/geom_previews.R);
  # the app script shows one next to whichever option the mouse is over.
  shiny::addResourcePath("gd-www", system.file("www", package = "graphdesignR"))
  shiny::tagList(
    shiny::div(class = "gd-geom",
               shiny::selectInput(ns("geom"), .with_tip("Geom", "geom"),
                                  choices = .geom_choices(), selected = geom)),
    shiny::tags$img(id = "gd-geom-preview", alt = ""),
    shiny::uiOutput(ns("params"))
  )
}

#' @noRd
.mod_layer_server <- function(id, spec) {
  shiny::moduleServer(id, function(input, output, session) {
    catalog <- .geom_catalog()

    # A new geom starts with clean parameters: most do not carry over
    # (bins means nothing to a point layer) and stale ones would break code.
    shiny::observeEvent(input$geom, ignoreInit = TRUE, {
      s <- spec()
      if (identical(s$layers[[1]]$geom, input$geom)) return()
      s$layers[[1]] <- .new_layer(input$geom)
      for (a in catalog[[input$geom]]$drop) s$mapping[a] <- list(NULL)
      spec(s)
    })

    output$params <- shiny::renderUI({
      geom <- input$geom
      shiny::req(geom)
      ctls <- catalog[[geom]]$params
      # Controls start at the spec's value (an imported plot), else default.
      # isolate(): re-rendering on every param change would reset the slider
      # the user is dragging.
      current <- shiny::isolate(spec()$layers[[1]])
      lapply(names(ctls), function(p) {
        value <- if (identical(current$geom, geom)) current$params[[p]]
        .build_ctl_input(session$ns(.param_id(geom, p)), p, ctls[[p]],
                         value = if (is.null(value)) ctls[[p]]$default else value)
      })
    })

    # One observer per geom/parameter pair, created once: inputs come and go
    # with renderUI, but their ids stay unique per geom.
    for (geom in names(catalog)) {
      for (p in names(catalog[[geom]]$params)) {
        .setup_param_observer(input, spec, geom, p, catalog[[geom]]$params[[p]])
      }
    }
  })
}

#' @noRd
.setup_param_observer <- function(input, spec, geom, param, ctl) {
  # Called from a for loop: without force() the lazy ctl promise would be
  # evaluated later with the loop's final geom/param, wiring every observer
  # to the last control's default.
  force(ctl)
  id <- .param_id(geom, param)
  shiny::observeEvent(input[[id]], ignoreInit = TRUE, {
    s <- spec()
    # Inputs of a geom that is no longer selected may still fire once.
    if (!identical(s$layers[[1]]$geom, geom)) return()
    s$layers[[1]]$params[param] <- list(.ctl_value(ctl, input[[id]]))
    spec(s)
  })
}

#' @noRd
.param_id <- function(geom, param) {
  paste0("p_", geom, "_", gsub("[^A-Za-z0-9_]", "_", param))
}

# nolint end
