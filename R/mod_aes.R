# graphdesignR aesthetics module - map data columns to aesthetics
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Aesthetics Module                                                            #
# ---------------------------------------------------------------------------- #
# colour, fill, size and shape for the whole plot; helpers for all columns    #
# ============================================================================ #

#' @noRd
.aes_names <- function() {
  c("x", "y", "colour", "fill", "size", "shape", "group", "label", .aes_extra())
}

#' @noRd
.aes_extra <- function() {
  # Shown in a layer card only while its chart type needs them (error bars,
  # segments, contours, qq), so cards stay short for the common ones.
  c("ymin", "ymax", "xmin", "xmax", "xend", "yend", "z", "sample", "angle", "radius")
}

#' @noRd
.group_aes <- function() {
  # Aesthetics that tell groups apart and draw a legend; the Colours menu
  # maps them for the whole plot. Position columns live in the layer cards.
  c("colour", "fill", "size", "shape")
}

#' @noRd
.mod_aes_ui <- function(id, data, spec = .init_spec("data", data)) {
  ns <- shiny::NS(id)
  lapply(.group_aes(), function(a) {
    shiny::selectInput(ns(a), .with_tip(.aes_title(a), paste0("aes.", a), gg = a),
                       choices = .column_choices(data), selected = .or_empty(spec$mapping[[a]]))
  })
}

#' @noRd
.mod_aes_server <- function(id, spec, datasets, resync = function() 0L) {
  shiny::moduleServer(id, function(input, output, session) {
    lapply(.group_aes(), function(a) {
      shiny::observeEvent(input[[a]], ignoreInit = TRUE, {
        s <- spec()
        # [[<- NULL removes the entry instead of storing a NULL mapping.
        s$mapping[[a]] <- if (!identical(input[[a]], "")) input[[a]]
        if (!identical(s, spec())) spec(s)
      })
    })

    # Keeps every select in step with the spec: the column list after a
    # dataset switch and the selection after undo. Only what differs from
    # the last message is sent, which also ends the input -> spec -> input
    # loop; a rebuilt page (undo, variant) starts over with nothing sent.
    sent <- new.env(parent = emptyenv())
    last_resync <- shiny::isolate(resync())
    shiny::observe({
      if (!identical(resync(), last_resync)) {
        last_resync <<- resync()
        rm(list = ls(sent), envir = sent)
      }
      s  <- spec()
      ch <- .column_choices(datasets[[s$data_name]])
      for (a in .group_aes()) {
        sel <- .or_empty(s$mapping[[a]])
        if (!identical(sent[[a]], ch)) {
          shiny::updateSelectInput(session, a, choices = ch, selected = sel)
          sent[[a]] <- ch
        } else if (!identical(shiny::isolate(input[[a]]), sel)) {
          shiny::updateSelectInput(session, a, selected = sel)
        }
      }
    })
  })
}

# ============================================================================ #
# Aesthetics Helpers                                                           #
# ---------------------------------------------------------------------------- #
# labels and choices shared by ui and server                                   #
# ============================================================================ #

#' @noRd
.aes_need <- function(groups, mapped) {
  # groups as ggplot2 writes them: "x" or alternatives "ymin|xmin". Returns
  # per aesthetic its badge text and whether its group is still unmapped.
  out <- list()
  for (g in groups) {
    alts <- intersect(strsplit(g, "|", fixed = TRUE)[[1]], .aes_names())
    miss <- !any(alts %in% mapped)
    for (a in alts) {
      # A plain requirement beats an alternative naming the same aesthetic.
      if (identical(out[[a]]$text, "required")) next
      others <- setdiff(alts, a)
      out[[a]] <- list(text = if (length(others)) paste("required \u00b7 or", paste(others, collapse = " / "))
                              else "required",
                       others = others, missing = miss)
    }
  }
  out
}

#' @noRd
.layer_column_choices <- function(data, inherited) {
  # A layer leaves a column empty to take layer 1's; saying which column
  # that is shows what the layer really uses.
  from <- if (is.null(inherited)) "(same as layer 1: none)" else paste0("(same as layer 1: ", inherited, ")")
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
