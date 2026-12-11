# graphdesignR aesthetics module - map data columns to aesthetics
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Aesthetics Module                                                            #
# ---------------------------------------------------------------------------- #
# writes the plot's or one layer's mapping, follows the spec when it changes   #
# ============================================================================ #

#' @noRd
.aes_names <- function() {
  c("x", "y", "colour", "fill", "size", "shape", "group", "label", .aes_extra())
}

#' @noRd
.aes_extra <- function() {
  # Shown only while a layer needs them (error bars, segments, contours,
  # qq), so the tab stays short for the common geoms.
  c("ymin", "ymax", "xmin", "xmax", "xend", "yend", "z", "sample", "angle", "radius")
}

#' @noRd
.mod_aes_ui <- function(id, data, spec = .init_spec("data", data)) {
  # Built for the plot's mapping; with several layers the server switches
  # every select to the active layer right after start.
  ns <- shiny::NS(id)
  required <- .aes_required(spec, 0L)
  shown    <- .aes_shown(spec, 0L)
  lapply(.aes_names(), function(a) {
    shiny::div(id = ns(paste0(a, "_wrap")), class = if (!a %in% shown) "d-none",
               shiny::selectInput(ns(a), .aes_label(ns, a, a %in% required),
                                  choices = .column_choices(data),
                                  selected = .or_empty(spec$mapping[[a]])))
  })
}

#' @noRd
.mod_aes_server <- function(id, spec, datasets, resync = function() 0L, active = function() 1L) {
  shiny::moduleServer(id, function(input, output, session) {
    # 0 = the plot's own mapping, used while there is a single layer; from
    # two layers on, only the active layer's mapping is edited.
    target <- shiny::reactive({
      n <- length(spec()$layers)
      if (n < 2) 0L else min(active(), n)
    })
    lapply(.aes_names(), function(a) {
      shiny::observeEvent(input[[a]], ignoreInit = TRUE, {
        s <- spec()
        v <- if (!identical(input[[a]], "")) input[[a]]
        t <- target()
        # [[<- NULL removes the entry: a NULL left in a layer mapping would
        # override the plot's own aesthetic with nothing.
        if (t == 0) s$mapping[[a]] <- v else s$layers[[t]]$mapping[[a]] <- v
        # Inputs re-report after a target switch; only real changes count.
        if (!identical(s, spec())) spec(s)
      })
    })

    # One observer keeps every select in step with spec and target: each
    # column list (dataset, or "(from plot: drv)" naming what a layer
    # inherits) and the selection.
    # Only what differs from the last message is sent, which also ends the
    # input -> spec -> input loop. A rebuilt page (undo, variant) starts
    # over with nothing sent.
    sent <- new.env(parent = emptyenv())
    last_resync <- shiny::isolate(resync())
    shiny::observe({
      if (!identical(resync(), last_resync)) {
        last_resync <<- resync()
        rm(list = ls(sent), envir = sent)
      }
      s    <- spec()
      t    <- target()
      data <- datasets[[s$data_name]]
      map <- if (t == 0) s$mapping else s$layers[[t]]$mapping
      for (a in .aes_names()) {
        ch  <- if (t == 0) .column_choices(data) else .layer_column_choices(data, s$mapping[[a]])
        sel <- .or_empty(map[[a]])
        if (!identical(sent[[a]], ch)) {
          shiny::updateSelectInput(session, a, choices = ch, selected = sel)
          sent[[a]] <- ch
        } else if (!identical(shiny::isolate(input[[a]]), sel)) {
          shiny::updateSelectInput(session, a, selected = sel)
        }
      }
      # Required aesthetics are starred so beginners see why a plot fails.
      # Only the star is toggled: updateSelectInput(label =) would replace
      # the label with plain text and drop its tooltip.
      session$sendCustomMessage("gd-required", list(
        all = as.list(session$ns(paste0(.aes_names(), "_req"))),
        on  = as.list(session$ns(paste0(.aes_required(s, t), "_req")))
      ))
      shown <- .aes_shown(s, t)
      session$sendCustomMessage("gd-ui", list(classes = lapply(.aes_extra(), function(a) {
        list(id = session$ns(paste0(a, "_wrap")), cls = "d-none", on = !a %in% shown)
      })))
    })
  })
}

# ============================================================================ #
# Aesthetics Helpers                                                           #
# ---------------------------------------------------------------------------- #
# labels and choices shared by ui and server                                   #
# ============================================================================ #

#' @noRd
.aes_label <- function(ns, aes, required) {
  shiny::tagList(
    .with_tip(aes, paste0("aes.", aes)),
    shiny::span(id = ns(paste0(aes, "_req")), class = "text-danger ms-1",
                style = if (!required) "display: none;", "*")
  )
}

#' @noRd
.layer_choices <- function(spec) {
  # One entry per layer, named like its card: "Layer 2 · Smooth".
  labels <- vapply(seq_along(spec$layers), function(i) {
    paste0("Layer ", i, " \u00b7 ", .geom_info(spec$layers[[i]]$geom)$label)
  }, character(1))
  structure(as.character(seq_along(spec$layers)), names = labels)
}

#' @noRd
.aes_required <- function(spec, target) {
  layers <- if (target == 0) spec$layers else spec$layers[target]
  unique(unlist(lapply(layers, function(l) .geom_info(l$geom)$aes)))
}

#' @noRd
.aes_shown <- function(spec, target) {
  # Base aesthetics always; an extra one while a layer needs it or while it
  # is still mapped, so a leftover column can be cleared.
  layers <- if (target == 0) spec$layers else spec$layers[target]
  map    <- if (target == 0) spec$mapping else spec$layers[[target]]$mapping
  extra  <- unlist(lapply(layers, function(l) .geom_info(l$geom)$extra))
  c(setdiff(.aes_names(), .aes_extra()), extra, names(.drop_empty(map)))
}

#' @noRd
.layer_column_choices <- function(data, inherited) {
  # A layer leaves an aesthetic empty to take the plot's; saying which column
  # that is shows what the layer really uses.
  from <- if (is.null(inherited)) "(from plot: none)" else paste0("(from plot: ", inherited, ")")
  c(structure("", names = from), names(data))
}

#' @noRd
.column_choices <- function(data) {
  # Empty string is the "not mapped" sentinel - no data frame column can be
  # named "" and the server turns it into NULL.
  c("(none)" = "", names(data))
}

#' @noRd
.or_empty <- function(x) {
  .or_default(x, "")
}

#' @noRd
.or_default <- function(x, default) {
  # Base R's %||% needs R >= 4.4; the package supports R >= 4.1.
  if (is.null(x)) default else x
}

# nolint end
