# graphdesignR layers module - the layer list: order, show, copy, rename
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Layers Module                                                                #
# ---------------------------------------------------------------------------- #
# one row per layer; picking a row chooses the layer Geom and Colours edit     #
# ============================================================================ #

#' @noRd
.mod_layers_ui <- function(id) {
  ns <- shiny::NS(id)
  # Every row action reports through one input (act), sent by the app
  # script; the list names it in data-input.
  shiny::tagList(
    shiny::div(id = ns("list"), class = "gd-llist", `data-input` = ns("act"), shiny::uiOutput(ns("rows"))),
    shiny::actionButton(ns("add"), class = "gd-add w-100",
                        shiny::tagList(shiny::div(shiny::icon("plus"), "Add layer"),
                                       shiny::div(class = "gd-hint", "e.g. a trend line over points")))
  )
}

#' @noRd
.mod_layers_server <- function(id, spec, sel) {
  shiny::moduleServer(id, function(input, output, session) {
    # Rows are redrawn only when what they show changes, not on every edit.
    rows <- shiny::reactiveVal(NULL)
    shiny::observe({
      s <- spec()
      k <- list(sel = sel(), rows = lapply(seq_along(s$layers), function(i) {
        l <- s$layers[[i]]
        list(geom = l$geom, name = l$name, hidden = isTRUE(l$hidden), sum = .layer_summary(s, i))
      }))
      if (!identical(k, shiny::isolate(rows()))) rows(k)
    })
    output$rows <- shiny::renderUI({
      k <- rows()
      s <- shiny::isolate(spec())
      lapply(seq_along(k$rows), function(i) .layer_row(i, s, k$rows[[i]], identical(k$sel, i)))
    })

    shiny::observeEvent(input$add, {
      s <- spec()
      s$layers <- c(s$layers, list(.new_layer("point")))
      spec(s)
      sel(length(s$layers))
    })

    shiny::observeEvent(input$act, {
      a <- input$act
      s <- spec()
      n <- length(s$layers)
      i <- suppressWarnings(as.integer(a$i))
      if (length(i) != 1 || is.na(i) || i < 1 || i > n) return()
      switch(a$do,
        sel  = sel(i),
        hide = {
          s$layers[[i]]$hidden <- !isTRUE(s$layers[[i]]$hidden)
          spec(s)
        },
        name = {
          v <- trimws(.or_empty(a$v))
          if (identical(v, s$layers[[i]]$name)) return()
          s$layers[[i]]$name <- v
          spec(s)
        },
        dup  = {
          copy <- s$layers[[i]]
          if (nzchar(.or_empty(copy$name))) copy$name <- paste(copy$name, "copy")
          s$layers <- append(s$layers, list(copy), after = i)
          spec(s)
          sel(i + 1L)
        },
        del  = {
          if (n == 1) return()
          spec(.delete_layer(s, i))
          cur <- sel()
          sel(if (cur > i) cur - 1L else if (cur == i) max(1L, i - 1L) else cur)
        },
        move = {
          to <- suppressWarnings(as.integer(a$to))
          if (length(to) != 1 || is.na(to) || to < 1 || to > n || to == i) return()
          ord <- append(setdiff(seq_len(n), i), i, after = to - 1L)
          s$layers <- s$layers[ord]
          spec(s)
          # The chosen layer stays chosen wherever it moved to.
          sel(match(sel(), ord))
        }
      )
    })
  })
}

# ============================================================================ #
# Layer Row Builder                                                            #
# ---------------------------------------------------------------------------- #
# grip, picture, name field, show, copy and delete in one line                 #
# ============================================================================ #

#' @noRd
.layer_row <- function(i, s, row, chosen) {
  n   <- length(s$layers)
  btn <- function(do, icon, key) {
    shiny::tags$button(type = "button", class = "gd-icon-btn", `data-do` = do,
                       `aria-label` = unname(.help_texts()[key]), shiny::icon(icon))
  }
  shiny::div(
    class = paste("gd-lrow", if (chosen) "gd-chosen", if (row$hidden) "gd-off"),
    draggable = "true", `data-i` = i,
    shiny::span(class = "gd-grip", shiny::icon("grip-vertical")),
    .geom_thumb(row$geom),
    shiny::div(
      class = "gd-min0 flex-grow-1",
      # Empty name: the placeholder shows the automatic one, so the field
      # reads as the layer's name either way.
      shiny::tags$input(type = "text", class = "gd-lname", value = row$name,
                        placeholder = .layer_label(s, i, auto = TRUE), `aria-label` = "Layer name"),
      shiny::div(class = "gd-card-sum", row$sum)
    ),
    btn("hide", if (row$hidden) "eye-slash" else "eye", "layer.hide"),
    btn("dup", "copy", "layer.copy"),
    if (n > 1) btn("del", "trash", "layer.delete")
  )
}

#' @noRd
.layer_label <- function(s, i, auto = FALSE) {
  # What people call the layer: their own name, else number and chart type.
  name <- .or_empty(s$layers[[i]]$name)
  if (!auto && nzchar(name)) return(name)
  paste0("Layer ", i, ": ", .geom_info(s$layers[[i]]$geom)$label)
}

#' @noRd
.geom_thumb <- function(geom, cls = "gd-thumb-sm") {
  # Example plot of the chart type; a geom of a newer ggplot2 may lack one.
  shiny::tags$img(class = cls, alt = "", src = paste0("gd-www/geoms/", geom, ".png"),
                  onerror = "this.style.visibility = 'hidden';")
}

# nolint end
