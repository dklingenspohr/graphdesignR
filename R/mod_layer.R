# graphdesignR chart module - one card per layer with chart type, columns and look
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Layer Module                                                                 #
# ---------------------------------------------------------------------------- #
# writes spec$layers and the plot's x/y mapping: add, remove, reorder, edit    #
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
    # The stack is the accordion parent: opening one card closes the others.
    shiny::div(id = ns("stack"), shiny::uiOutput(ns("layers"))),
    .with_tip(shiny::actionButton(ns("add"), class = "gd-add w-100",
                                  shiny::tagList(shiny::div(shiny::icon("plus"), "Add layer"),
                                                 shiny::div(class = "gd-hint", "e.g. a trend line over points"))),
              "layer.add")
  )
}

#' @noRd
.mod_layer_server <- function(id, spec, datasets, resync = function() 0L) {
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
    shiny::observe({
      s   <- spec()
      key <- list(geoms = vapply(s$layers, `[[`, character(1), "geom"), data = s$data_name,
                  stack = stack(), resync = resync())
      if (!identical(key, shiny::isolate(shape()))) shape(key)
    })

    # What the latest cards were built from; see the first-report check.
    built <- NULL
    output$layers <- shiny::renderUI({
      shiny::req(shape())
      s    <- shiny::isolate(spec())
      data <- datasets[[s$data_name]]
      built <<- s[c("mapping", "layers")]
      lapply(seq_along(s$layers), function(i) {
        .layer_card(session$ns, i, s, data, identical(shiny::isolate(open()), i))
      })
    })

    # Inputs carry the layer index in their id. Observers are made once per
    # id the first time a card shows it and stay; each checks that its layer
    # still has the geom it was made for.
    made  <- new.env(parent = emptyenv())
    watch <- function(id, handler) {
      if (!is.null(made[[id]])) return()
      made[[id]] <- TRUE
      shiny::observeEvent(input[[id]], ignoreInit = TRUE, {
        # A select's first report from a newly built card is the value the
        # card was built with, never a user's choice (.app_js marks it). With
        # several builds in flight it is outdated and would switch back.
        # A choice made on the old card meanwhile is in the spec but not on
        # the new card: build once more, from the current spec.
        v <- input[[id]]
        if (is.character(v) && length(v) == 1 && endsWith(v, "@init")) {
          if (!identical(spec()[c("mapping", "layers")], built)) restack(open())
          return()
        }
        handler(v)
      })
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
      for (i in seq_along(s$layers)) local({
        i <- i
        watch(paste0("g", i), function(v) edit(i, function(s) {
          if (identical(s$layers[[i]]$geom, v)) return(NULL)
          open(i)
          .switch_geom(s, i, v)
        }))
        watch(paste0("up", i),   function(v) edit(i, function(s) .move_layer(s, i, i - 1L, restack)))
        watch(paste0("down", i), function(v) edit(i, function(s) .move_layer(s, i, i + 1L, restack)))
        watch(paste0("del", i),  function(v) edit(i, function(s) {
          if (length(s$layers) == 1) return(NULL)
          restack(max(1L, i - 1L))
          .delete_layer(s, i)
        }))
        for (a in .card_aes()) local({
          a <- a
          watch(paste0("a", i, "_", a), function(v) edit(i, function(s) {
            if (.foreign_column(v, datasets[[s$data_name]])) return(NULL)
            .set_layer_aes(s, i, a, v)
          }))
        })
        geom <- s$layers[[i]]$geom
        ctls <- .geom_info(geom)$params
        for (p in names(ctls)) local({
          p   <- p
          ctl <- ctls[[p]]
          watch(.param_id(i, geom, p), function(v) edit(i, function(s) {
            # Inputs of a geom no longer in this slot may still fire once.
            if (!identical(s$layers[[i]]$geom, geom)) return(NULL)
            old <- s$layers[[i]]$params[[p]]
            if (identical(p, "alpha")) {
              # Shown as transparency in whole percent: a slider reporting
              # the rounded value of an imported alpha is no change.
              if (identical(as.numeric(v), .alpha_to_pct(old))) return(NULL)
              s$layers[[i]]$params$alpha <- .pct_to_alpha(v)
            } else {
              s$layers[[i]]$params[[p]] <- .ctl_value(ctl, v)
            }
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

    # Live state the cards cannot rebuild for: red outline and "or ..."
    # hint while a needed column is empty, each card's one-line summary,
    # and the "(same as layer 1: displ)" entry when layer 1 changes column.
    # A rebuilt stack starts with fresh choices, so the cache is cleared.
    sent <- new.env(parent = emptyenv())
    last <- NULL
    shiny::observe({
      shiny::req(shape())
      if (!identical(shape(), last)) {
        last <<- shape()
        rm(list = ls(sent), envir = sent)
      }
      s       <- spec()
      data    <- datasets[[s$data_name]]
      badges  <- list()
      classes <- list()
      texts   <- list()
      for (i in seq_along(s$layers)) {
        st <- .layer_state(s, i)
        for (a in .card_aes()) {
          sid <- session$ns(paste0("a", i, "_", a))
          badges[[length(badges) + 1]]   <- list(id = paste0(sid, "_req"), text = st$badge[[a]],
                                                 missing = a %in% st$missing)
          classes[[length(classes) + 1]] <- list(id = paste0(sid, "_wrap"), cls = "gd-missing",
                                                 on = a %in% st$missing)
          if (i == 1) next
          ch <- .layer_column_choices(data, s$mapping[[a]])
          if (is.null(sent[[sid]])) {
            sent[[sid]] <- ch
          } else if (!identical(sent[[sid]], ch)) {
            shiny::updateSelectInput(session, paste0("a", i, "_", a), choices = ch,
                                     selected = .column_value(s$layers[[i]]$mapping[[a]]))
            sent[[sid]] <- ch
          }
        }
        texts[[i]] <- list(id = session$ns(paste0("sum", i)), text = .layer_summary(s, i))
      }
      session$sendCustomMessage("gd-required", badges)
      session$sendCustomMessage("gd-ui", list(classes = classes, text = texts))
    })
  })
}

# ============================================================================ #
# Layer Card Builder                                                           #
# ---------------------------------------------------------------------------- #
# collapsible card: chart type, columns, look and the rarely needed rest       #
# ============================================================================ #

#' @noRd
.layer_card <- function(ns, i, s, data, open) {
  n     <- length(s$layers)
  layer <- s$layers[[i]]
  info  <- .geom_info(layer$geom)
  id    <- function(x) ns(paste0(x, i))
  body  <- id("body")
  st    <- .layer_state(s, i)
  aes   <- .layer_aes(layer$geom, names(st$map))
  thumb <- function(cls) {
    shiny::tags$img(class = cls, alt = "", src = paste0("gd-www/geoms/", layer$geom, ".png"),
                    onerror = "this.style.visibility = 'hidden';")
  }
  toggle <- list(`data-bs-toggle` = "collapse", `data-bs-target` = paste0("#", body))

  # Label left, select right; layer 1 edits the plot's mapping, which every
  # other layer inherits until it picks its own column.
  column <- function(a) {
    sid     <- ns(paste0("a", i, "_", a))
    choices <- if (i == 1) .column_choices(data) else .layer_column_choices(data, s$mapping[[a]])
    shiny::div(
      id = paste0(sid, "_wrap"), class = paste("gd-col-row", if (a %in% st$missing) "gd-missing"),
      shiny::tags$label(
        `for` = sid, class = if (a %in% c("x", "y")) "fw-semibold",
        .with_tip(.aes_title(a), paste0("aes.", a), gg = a),
        shiny::span(id = paste0(sid, "_req"), class = paste("gd-req-badge", if (a %in% st$missing) "gd-req-missing"),
                    st$badge[[a]])
      ),
      shiny::selectInput(sid, NULL, choices = choices, width = "100%",
                         selected = .column_value(if (i == 1) st$map[[a]] else layer$mapping[[a]]))
    )
  }

  shiny::div(
    class = "gd-card",
    # Closed: thumbnail, "Layer 2: Trend line" and a summary. Open: only
    # "Layer 2", the body says the rest (CSS hides the closed-only parts).
    shiny::div(
      class = "gd-card-head",
      do.call(shiny::div, c(list(class = "gd-card-toggle"), toggle, list(
        thumb("gd-thumb-sm"),
        shiny::div(class = "gd-min0",
                   shiny::div(class = "gd-card-title", paste("Layer", i),
                              shiny::span(class = "gd-card-closed", paste0(": ", info$label), .noWS = "before")),
                   shiny::div(id = id("sum"), class = "gd-card-sum gd-card-closed", .layer_summary(s, i)))
      ))),
      if (i > 1) .icon_button(id("up"), shiny::icon("arrow-up"), "layer.up"),
      if (i < n) .icon_button(id("down"), shiny::icon("arrow-down"), "layer.down"),
      if (n > 1) .icon_button(id("del"), shiny::icon("trash"), "layer.delete"),
      do.call(shiny::tags$button, c(list(type = "button", class = "btn gd-icon-btn gd-chevron",
                                         `aria-expanded` = if (open) "true" else "false",
                                         `aria-controls` = body, `aria-label` = "Edit layer"),
                                    toggle, list(shiny::icon("chevron-down"))))
    ),
    shiny::div(
      id = body, class = paste("collapse", if (open) "show"), `data-bs-parent` = paste0("#", ns("stack")),
      shiny::div(
        class = "gd-card-body",
        # Hovering an entry of the list shows an example plot beside it.
        shiny::div(class = "gd-geom",
                   shiny::selectInput(id("g"), .with_tip("Chart type", "geom", gg = paste0("geom_", layer$geom)),
                                      choices = .geom_choices(), selected = layer$geom, width = "100%")),
        shiny::div(class = "gd-cols", lapply(aes$main, column)),
        lapply(names(info$params), function(p) {
          .layer_param_input(ns(.param_id(i, layer$geom, p)), p, info$params[[p]], layer$params[[p]])
        }),
        if (length(aes$more)) {
          .more_options(id("more"), tolower(paste(.aes_title(aes$more), collapse = ", ")),
                        shiny::div(class = "gd-cols", lapply(aes$more, column)))
        }
      )
    )
  )
}

#' @noRd
.layer_param_input <- function(id, p, ctl, value) {
  # Transparency in percent reads better than alpha's 0-1 opacity; the spec
  # and the code keep alpha.
  if (identical(p, "alpha")) {
    return(.slider_steps(id, .with_tip("Transparency (%)", "param.alpha", gg = "alpha"),
                         min = 0, max = 100, step = 1, value = .alpha_to_pct(value)))
  }
  .build_ctl_input(id, p, ctl, value = if (is.null(value)) ctl$default else value,
                   title = .param_title(p))
}

# ============================================================================ #
# Layer Helpers                                                                #
# ---------------------------------------------------------------------------- #
# spec edits, which columns a card shows, names people read                    #
# ============================================================================ #

#' @noRd
.card_aes <- function() {
  # Colour, fill, size and shape tell groups apart and live under Colours.
  setdiff(.aes_names(), c("colour", "fill", "size", "shape"))
}

#' @noRd
.layer_aes <- function(geom, mapped) {
  # main: x and y (unless the chart type computes them) plus what it needs;
  # more: group, label, extra columns and leftovers still mapped, so they
  # can be cleared.
  info <- .geom_info(geom)
  need <- unlist(strsplit(info$aes, "|", fixed = TRUE))
  main <- union(setdiff(c("x", "y"), info$drop), need)
  more <- c("group", "label", info$extra, mapped)
  list(main = intersect(.card_aes(), main), more = setdiff(intersect(.card_aes(), more), main))
}

#' @noRd
.layer_state <- function(s, i) {
  # map: what the layer's selects show (layer 1 = plot mapping with its own
  # overrides); badge: "or X from" for alternatives; missing: needed but
  # unmapped, counting what the layer inherits from the plot.
  layer <- s$layers[[i]]
  plot  <- .drop_empty(s$mapping)
  own   <- .drop_empty(layer$mapping)
  eff   <- plot
  eff[names(own)] <- own
  eff   <- .drop_na(eff)  # "(none)" in a layer: unmapped, whatever the plot maps
  need  <- .aes_need(.geom_info(layer$geom)$aes, names(eff))
  badge <- lapply(stats::setNames(nm = .card_aes()), function(a) {
    o <- need[[a]]$others
    if (length(o)) paste("or", paste(.aes_title(o), collapse = " / ")) else ""
  })
  list(map = if (i == 1) eff else own, badge = badge,
       missing = names(Filter(function(x) x$missing, need)))
}

#' @noRd
.layer_summary <- function(s, i) {
  # One line for a closed card: its columns, or that it reuses layer 1's.
  layer <- s$layers[[i]]
  main  <- .layer_aes(layer$geom, character(0))$main
  own   <- .drop_empty(layer$mapping)[intersect(main, names(.drop_empty(layer$mapping)))]
  if (i > 1 && !length(own)) {
    return(if (all(c("x", "y") %in% main)) "same X and Y as layer 1" else "same columns as layer 1")
  }
  m <- .drop_na(.layer_state(s, i)$map)
  m <- m[intersect(main, names(m))]
  if (!length(m)) return("no columns chosen yet")
  paste(.aes_title(names(m)), unlist(m), collapse = ", ")
}

#' @noRd
.set_layer_aes <- function(s, i, a, v) {
  # Layer 1 writes the plot's mapping (and drops its own override), so the
  # other layers follow it; layer 2+ write their own, "" = inherit,
  # "(none)" = NA, which drops the plot's column in this layer.
  v <- if (identical(v, .no_column())) NA_character_ else if (!identical(v, "")) v
  if (i == 1) {
    if (identical(v, .or_default(s$layers[[1]]$mapping[[a]], s$mapping[[a]]))) return(NULL)
    s$mapping[[a]] <- v
    s$layers[[1]]$mapping[[a]] <- NULL
  } else {
    if (identical(v, s$layers[[i]]$mapping[[a]])) return(NULL)
    s$layers[[i]]$mapping[[a]] <- v
  }
  s
}

#' @noRd
.switch_geom <- function(s, i, geom) {
  # A new geom starts with clean parameters: most do not carry over (bins
  # means nothing to a point layer) and stale ones break code.
  new <- .new_layer(geom)
  new$mapping <- s$layers[[i]]$mapping
  # Extra aesthetics (ymin, xend, ...) the new geom does not need leave with
  # the old one instead of lingering in the code.
  gone <- setdiff(.geom_info(s$layers[[i]]$geom)$extra, .geom_info(geom)$extra)
  for (a in gone) new$mapping[[a]] <- NULL
  s$layers[[i]] <- new
  # Dropping a global aesthetic is only safe when no other layer uses it.
  if (length(s$layers) == 1) for (a in c(gone, .geom_info(geom)$drop)) s$mapping[[a]] <- NULL
  s
}

#' @noRd
.delete_layer <- function(s, i) {
  s$layers <- s$layers[-i]
  # A single layer is edited through the plot's mapping, so the last one's
  # own columns move there instead of silently overriding it.
  if (length(s$layers) == 1) {
    # An "Applies to" opt-out (NA) means nothing once the layer is alone.
    m <- .drop_na(.drop_empty(s$layers[[1]]$mapping))
    s$mapping[names(m)] <- m
    s$layers[[1]]$mapping <- list()
  }
  s
}

#' @noRd
.alpha_to_pct <- function(alpha) {
  if (is.null(alpha) || is.na(alpha)) 0 else round((1 - alpha) * 100)
}

#' @noRd
.pct_to_alpha <- function(pct) {
  # 0 % = ggplot2's own opaque default, which writes no code.
  pct <- suppressWarnings(as.numeric(pct))
  if (length(pct) != 1 || is.na(pct) || pct <= 0) NULL else round(1 - pct / 100, 4)
}

#' @noRd
.aes_title <- function(a) {
  titles <- c(x = "X-Axis", y = "Y-Axis", group = "Group by", label = "Text from column",
              ymin = "Y from", ymax = "Y to", xmin = "X from", xmax = "X to",
              xend = "X end", yend = "Y end", z = "Height", sample = "Values",
              angle = "Angle", radius = "Length", colour = "Colour by", fill = "Fill by",
              size = "Size by", shape = "Shape by")
  unname(ifelse(is.na(titles[a]), a, titles[a]))
}

#' @noRd
.param_title <- function(p) {
  titles <- c(size = "Size", shape = "Shape", linewidth = "Line width", linetype = "Line type",
              width = "Width", height = "Height", bins = "Bins", notch = "Notch",
              varwidth = "Width by group size", trim = "Trim tails", adjust = "Smoothness",
              method = "Method", se = "Confidence band", check_overlap = "Hide overlapping text")
  if (!is.na(titles[p])) return(unname(titles[p]))
  x <- gsub("[._]", " ", p)
  paste0(toupper(substr(x, 1, 1)), substring(x, 2))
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
