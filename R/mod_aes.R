# graphdesignR aesthetics module - map data columns to aesthetics
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Aesthetics Module                                                            #
# ---------------------------------------------------------------------------- #
# writes spec$mapping and follows the spec when others change it               #
# ============================================================================ #

#' @noRd
.aes_names <- function() {
  c("x", "y", "colour", "fill", "size", "shape", "group", "label")
}

#' @noRd
.mod_aes_ui <- function(id, data, mapping, geom = "point") {
  ns <- shiny::NS(id)
  required <- .geom_info(geom)$aes
  lapply(.aes_names(), function(a) {
    shiny::selectInput(ns(a), .aes_label(ns, a, a %in% required),
                       choices = .column_choices(data), selected = .or_empty(mapping[[a]]))
  })
}

#' @noRd
.mod_aes_server <- function(id, spec, datasets) {
  shiny::moduleServer(id, function(input, output, session) {
    lapply(.aes_names(), function(a) {
      shiny::observeEvent(input[[a]], ignoreInit = TRUE, {
        s <- spec()
        s$mapping[[a]] <- if (!identical(input[[a]], "")) input[[a]]
        spec(s)
      })
    })

    # Columns differ per dataset, so the choices follow the spec's data_name.
    # observeEvent fires on every spec change; resending all choices each
    # time would rebuild every dropdown, so only real switches count.
    last <- shiny::isolate(spec()$data_name)
    shiny::observeEvent(spec()$data_name, ignoreInit = TRUE, {
      if (identical(spec()$data_name, last)) return()
      last <<- spec()$data_name
      data <- datasets[[spec()$data_name]]
      for (a in .aes_names()) {
        shiny::updateSelectInput(session, a, choices = .column_choices(data),
                                 selected = .or_empty(spec()$mapping[[a]]))
      }
    })

    # Other writers (geom switch dropping y, later import and undo) change the
    # mapping too; inputs follow so the sidebar never shows a stale column.
    # Only differing inputs are updated, which ends the input -> spec loop.
    shiny::observeEvent(spec()$mapping, ignoreNULL = FALSE, {
      for (a in .aes_names()) {
        want <- .or_empty(spec()$mapping[[a]])
        if (!identical(input[[a]], want)) shiny::updateSelectInput(session, a, selected = want)
      }
    })

    # Required aesthetics are starred so beginners see why a plot fails.
    # Only the star is toggled: updateSelectInput(label =) would replace the
    # label with plain text and drop its tooltip.
    shiny::observeEvent(spec()$layers, {
      required <- unique(unlist(lapply(spec()$layers, function(l) .geom_info(l$geom)$aes)))
      session$sendCustomMessage("gd-required", list(
        all = as.list(session$ns(paste0(.aes_names(), "_req"))),
        on  = as.list(session$ns(paste0(required, "_req")))
      ))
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
