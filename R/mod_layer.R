# graphdesignR layer module - stack of layers, each with geom and controls
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Layer Module                                                                 #
# ---------------------------------------------------------------------------- #
# writes spec$layers: add, remove, reorder, geom and params                   #
# ============================================================================ #

#' @noRd
.mod_layer_ui <- function(id) {
  ns <- shiny::NS(id)
  # Thumbnails live in inst/www/geoms (rendered by data-raw/geom_previews.R);
  # the app script shows one next to whichever option the mouse is over.
  # A geom of a newer ggplot2 may lack one: onerror hides the empty frame.
  shiny::addResourcePath("gd-www", system.file("www", package = "graphdesignR"))
  shiny::tagList(
    shiny::tags$img(id = "gd-geom-preview", alt = "", onerror = "this.style.display = 'none';"),
    shiny::uiOutput(ns("layers")),
    .with_tip(shiny::actionButton(ns("add"), shiny::tagList(shiny::icon("plus"), "Add layer"),
                                  class = "btn-sm btn-outline-primary w-100 mt-2"), "layer.add")
  )
}

#' @noRd
.mod_layer_server <- function(id, spec, datasets, resync = function() 0L, active = function() 1L) {
  shiny::moduleServer(id, function(input, output, session) {
    # Layer cards are rebuilt only when the stack's shape changes (count,
    # geoms, data); a rebuild on every param change would reset the slider
    # being dragged. open = the card shown expanded after a rebuild; moves
    # bump `stack` because swapping two point layers keeps the geom list.
    open  <- shiny::reactiveVal(1L)
    stack <- shiny::reactiveVal(0L)
    shape <- shiny::reactiveVal(NULL)
    restack <- function(i) {
      open(i)
      stack(shiny::isolate(stack()) + 1L)
    }
    # Switching the active layer marks and opens its card, so the stack
    # always shows which layer the other tabs are working on.
    shiny::observe({
      s   <- spec()
      key <- list(geoms = vapply(s$layers, `[[`, character(1), "geom"), data = s$data_name,
                  stack = stack(), resync = resync(), active = active())
      if (!identical(key$active, shiny::isolate(shape())$active)) open(key$active)
      if (!identical(key, shiny::isolate(shape()))) shape(key)
    })

    output$layers <- shiny::renderUI({
      shiny::req(shape())
      s <- shiny::isolate(spec())
      n <- length(s$layers)
      lapply(seq_len(n), function(i) {
        .layer_card(session$ns, i, n, s$layers[[i]], identical(shiny::isolate(open()), i),
                    active = n > 1 && identical(shape()$active, i))
      })
    })

    # Inputs carry the layer index in their id. Observers are made once per
    # id the first time a card shows it and stay; each checks that its layer
    # still has the geom it was made for.
    made  <- new.env(parent = emptyenv())
    watch <- function(id, handler) {
      if (!is.null(made[[id]])) return()
      made[[id]] <- TRUE
      shiny::observeEvent(input[[id]], ignoreInit = TRUE, handler(input[[id]]))
    }
    edit <- function(i, fn) {
      s <- spec()
      if (i > length(s$layers)) return()
      s <- fn(s)
      # Every input reports once when its card appears; only real changes
      # may reach the spec, or each rebuild would re-render the plot.
      if (!is.null(s) && !identical(s, spec())) spec(s)
    }

    shiny::observeEvent(shape(), {
      s <- spec()
      n <- length(s$layers)
      for (i in seq_len(n)) local({
        i <- i
        watch(paste0("g", i), function(v) edit(i, function(s) {
          if (identical(s$layers[[i]]$geom, v)) return(NULL)
          # A new geom starts with clean parameters: most do not carry over
          # (bins means nothing to a point layer) and stale ones break code.
          new <- .new_layer(v)
          new$mapping <- s$layers[[i]]$mapping
          # Extra aesthetics (ymin, xend, ...) the new geom does not need
          # leave with the old one instead of lingering in the code.
          gone <- setdiff(.geom_info(s$layers[[i]]$geom)$extra, .geom_info(v)$extra)
          for (a in gone) new$mapping[[a]] <- NULL
          s$layers[[i]] <- new
          if (length(s$layers) == 1) for (a in gone) s$mapping[[a]] <- NULL
          # Dropping a global aesthetic is only safe when no other layer uses it.
          if (length(s$layers) == 1) for (a in .geom_info(v)$drop) s$mapping[[a]] <- NULL
          open(i)
          s
        }))
        watch(paste0("up", i),   function(v) edit(i, function(s) .move_layer(s, i, i - 1L, restack)))
        watch(paste0("down", i), function(v) edit(i, function(s) .move_layer(s, i, i + 1L, restack)))
        watch(paste0("del", i),  function(v) edit(i, function(s) {
          if (length(s$layers) == 1) return(NULL)
          s$layers <- s$layers[-i]
          # A single layer is edited through the plot's mapping, so the last
          # one's own columns move there instead of silently overriding it.
          if (length(s$layers) == 1) {
            m <- .drop_empty(s$layers[[1]]$mapping)
            s$mapping[names(m)] <- m
            s$layers[[1]]$mapping <- list()
          }
          restack(max(1L, i - 1L))
          s
        }))
        geom <- s$layers[[i]]$geom
        ctls <- .geom_info(geom)$params
        for (p in names(ctls)) local({
          p <- p
          ctl <- ctls[[p]]
          watch(.param_id(i, geom, p), function(v) edit(i, function(s) {
            # Inputs of a geom no longer in this slot may still fire once.
            if (!identical(s$layers[[i]]$geom, geom)) return(NULL)
            s$layers[[i]]$params[[p]] <- .ctl_value(ctl, v)
            s
          }))
        })
      })
    })

    shiny::observeEvent(input$add, {
      s <- spec()
      s$layers <- c(s$layers, list(.new_layer("point")))
      restack(length(s$layers))
      spec(s)
    })
  })
}

# ============================================================================ #
# Layer Helpers                                                                #
# ---------------------------------------------------------------------------- #
# card markup, input ids and reordering                                        #
# ============================================================================ #

#' @noRd
.layer_card <- function(ns, i, n, layer, open, active = FALSE) {
  id   <- function(x) ns(paste0(x, i))
  body <- id("body")
  info <- .geom_info(layer$geom)
  ctls <- info$params
  shiny::div(
    class = paste("gd-lab", if (active) "gd-active"),
    # Icons on the name's line, summary below: the same header as a label row.
    shiny::div(
      class = "d-flex align-items-start gap-1",
      shiny::div(class = "flex-grow-1 gd-min0",
                 shiny::div(class = "gd-lab-cap", paste("Layer", i)),
                 shiny::div(class = "gd-lab-preview", info$label)),
      if (i > 1) .icon_button(id("up"), shiny::icon("arrow-up"), "layer.up"),
      if (i < n) .icon_button(id("down"), shiny::icon("arrow-down"), "layer.down"),
      if (n > 1) .icon_button(id("del"), shiny::icon("trash"), "layer.delete"),
      shiny::tags$button(type = "button", class = "btn gd-icon-btn gd-chevron",
                         `data-bs-toggle` = "collapse", `data-bs-target` = paste0("#", body),
                         `aria-expanded` = if (open) "true" else "false", `aria-controls` = body,
                         `aria-label` = "Edit layer", shiny::icon("chevron-down"))
    ),
    shiny::div(
      id    = body,
      class = paste("collapse", if (open) "show"),
      shiny::div(class = "gd-geom mt-2",
                 shiny::selectInput(id("g"), .with_tip("Geom", "geom"),
                                    choices = .geom_choices(), selected = layer$geom)),
      lapply(names(ctls), function(p) {
        value <- layer$params[[p]]
        .build_ctl_input(ns(.param_id(i, layer$geom, p)), p, ctls[[p]],
                         value = if (is.null(value)) ctls[[p]]$default else value)
      })
    )
  )
}

#' @noRd
.param_id <- function(i, geom, param) {
  paste0("p", i, "_", geom, "_", gsub("[^A-Za-z0-9_]", "_", param))
}

#' @noRd
.move_layer <- function(s, from, to, restack) {
  # Later layers are drawn on top, so order is a design choice (points over
  # boxes); swapping two neighbours covers every reordering.
  if (to < 1 || to > length(s$layers)) return(NULL)
  s$layers[c(from, to)] <- s$layers[c(to, from)]
  restack(to)
  s
}

# nolint end
