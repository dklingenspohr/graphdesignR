# graphdesignR colours module - colour by column, palette and the legend
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Colours Module                                                               #
# ---------------------------------------------------------------------------- #
# everything that tells groups apart sits with the legend that explains it     #
# ============================================================================ #

#' @noRd
.mod_colours_ui <- function(id, data, spec = .init_spec("data", data)) {
  ns  <- shiny::NS(id)
  col <- .colour_by(spec)
  pos <- .or_default(spec$theme$args$legend.position, "right")
  shiny::tagList(
    shiny::div(class = "gd-strong",
               shiny::selectInput(ns("by"), .with_tip("Colour by", "colour.by", gg = "colour / fill"),
                                  choices = c("(none)" = "", names(data)), selected = col)),
    shiny::div(class = "gd-hint gd-under",
               "Each value of the column gets its own colour. Choose \"(none)\" to colour everything the same."),
    shiny::conditionalPanel(
      "input.by == ''", ns = ns,
      shiny::tags$label(class = "control-label d-block", .with_tip("Colour", "colour.one")),
      shiny::tags$input(type = "color", id = ns("one"), class = "gd-swatch-in mb-3",
                        value = .one_colour(spec), `aria-label` = "Colour",
                        onchange = "Shiny.setInputValue(this.id, this.value)")
    ),
    shiny::conditionalPanel(
      "input.by != ''", ns = ns,
      shiny::uiOutput(ns("palette_ui")),
      shiny::uiOutput(ns("applies_ui"))
    ),
    shiny::div(class = "gd-tab-sub mb-1", "Also tell groups apart by"),
    lapply(c("size", "shape"), function(a) {
      shiny::selectInput(ns(a), .with_tip(.aes_title(a), paste0("aes.", a), gg = a),
                         choices = .column_choices(data), selected = .or_empty(spec$mapping[[a]]))
    }),

    shiny::div(class = "gd-group", "Legend"),
    shiny::div(id = ns("none"), class = paste("gd-tab-sub", if (length(.legend_aes_used(spec))) "d-none"),
               "No legend yet: choose a column under Colour by first."),
    shiny::div(
      id = ns("legend"), class = if (!length(.legend_aes_used(spec))) "gd-disabled",
      shiny::checkboxInput(ns("show"), .with_tip("Show legend", "legend.show", gg = "legend.position = \"none\""),
                           value = !identical(pos, "none")),
      # Everything below only matters while the legend is shown.
      shiny::div(
        id = ns("legend_body"), class = if (identical(pos, "none")) "gd-disabled",
        .segmented(ns("position"), .with_tip("Position", "theme.legend", gg = "legend.position"),
                   c(Right = "right", Bottom = "bottom", Top = "top", Left = "left", Inside = "inside"),
                   selected = if (identical(pos, "none")) "right" else pos),
        shiny::selectInput(ns("direction"), .with_tip("Direction", "theme.legend_dir", gg = "legend.direction"),
                           selected = .or_empty(spec$theme$args$legend.direction),
                           choices = c("Automatic" = "", "Vertical" = "vertical", "Horizontal" = "horizontal")),
        # Text style sits right above the text it styles.
        shiny::tags$label(class = "control-label", `for` = ns("title"),
                          .with_tip("Title", "label.legend", gg = "labs(colour = )")),
        .label_toolbar(ns, "legend", spec$label_style),
        shiny::textInput(ns("title"), NULL, value = .or_empty(.colour_title(spec)),
                         placeholder = .or_default(col, "Column name"), width = "100%"),
        .legend_title_fields(ns, spec$labs),
        shiny::tags$label(class = "control-label", .with_tip("Entry names", "legend.entries", gg = "labels")),
        .label_toolbar(ns, "legend_text", spec$label_style),
        shiny::uiOutput(ns("entries_ui"))
      )
    )
  )
}

#' @noRd
.mod_colours_server <- function(id, spec, datasets, resync = function() 0L) {
  .mod_labels_server(id, spec, resync, which = .label_rows("legend"))
  shiny::moduleServer(id, function(input, output, session) {
    data <- shiny::reactive(datasets[[spec()$data_name]])
    edit <- function(fn) {
      s <- fn(spec())
      if (!is.null(s) && !identical(s, spec())) spec(s)
    }
    # The dynamic parts (palette tiles, layer checkboxes, entry fields) are
    # redrawn only when what they show changes; redrawing on every spec
    # change would reset a field mid-typing. resync = page rebuilt (undo).
    keyed <- function(fn) {
      key <- shiny::reactiveVal(NULL)
      shiny::observe({
        k <- c(fn(spec(), data()), list(resync = resync()))
        if (!identical(k, shiny::isolate(key()))) key(k)
      })
      key
    }
    pal_key <- keyed(function(s, d) {
      col <- .colour_by(s)
      list(col = col, disc = .is_discrete(d, col), pal = .colour_palette(s))
    })
    lay_key <- keyed(function(s, d) {
      list(names = vapply(seq_along(s$layers), function(i) {
        paste0("Layer ", i, ": ", .geom_info(s$layers[[i]]$geom)$label)
      }, character(1)), off = .colour_off(s))
    })
    ent_key <- keyed(function(s, d) {
      col <- .colour_by(s)
      list(col = col, data = s$data_name, pal = .colour_palette(s))
    })

    # A new dataset brings new columns; the dataset handler has already
    # reset the mapping, the selects follow. observeEvent fires on every
    # spec change, so the last data name tells real switches.
    last_data <- shiny::isolate(spec()$data_name)
    shiny::observeEvent(spec()$data_name, ignoreInit = TRUE, {
      if (identical(spec()$data_name, last_data)) return()
      last_data <<- spec()$data_name
      s <- spec()
      shiny::updateSelectInput(session, "by", choices = c("(none)" = "", names(data())),
                               selected = .colour_by(s))
      for (a in c("size", "shape")) {
        shiny::updateSelectInput(session, a, choices = .column_choices(data()),
                                 selected = .or_empty(s$mapping[[a]]))
      }
    })

    shiny::observeEvent(input$by, ignoreInit = TRUE, {
      edit(function(s) {
        if (identical(input$by, .colour_by(s)) || .foreign_column(input$by, data())) return(NULL)
        s <- .apply_colour(s, input$by, .colour_off(s), data())
        # Back to "(none)": the picker shows again, so its colour applies again.
        if (!nzchar(input$by)) s <- one_colour(s, input$one)
        s
      })
    })

    # A new chart type may draw with fill instead of colour (points -> bars):
    # the column moves along. Only real geom changes count, so an imported
    # plot keeps its own mapping until the user changes something.
    last_geoms <- shiny::isolate(vapply(spec()$layers, `[[`, character(1), "geom"))
    shiny::observe({
      s     <- spec()
      geoms <- vapply(s$layers, `[[`, character(1), "geom")
      if (identical(geoms, last_geoms)) return()
      last_geoms <<- geoms
      col <- .colour_by(s)
      if (nzchar(col)) shiny::isolate(edit(function(s) .apply_colour(s, col, .colour_off(s), data())))
    })

    # One colour for everything: the colour (or fill) parameter of every layer.
    one_colour <- function(s, v) {
      if (!is.character(v) || !grepl("^#[0-9A-Fa-f]{6}$", v)) return(s)
      for (i in seq_along(s$layers)) s$layers[[i]]$params[[.colour_aes(s$layers[[i]]$geom)]] <- v
      s
    }
    shiny::observeEvent(input$one, ignoreInit = TRUE, edit(function(s) one_colour(s, input$one)))

    output$palette_ui <- shiny::renderUI({
      k <- pal_key()
      shiny::req(nzchar(k$col))
      .tile_picker(session$ns("palette"), .with_tip("Palette", "scale.colour"),
                   .palette_tiles(k$disc, k$pal), .or_empty(k$pal))
    })
    shiny::observeEvent(input$palette, ignoreInit = TRUE, {
      edit(function(s) {
        if (identical(input$palette, .or_empty(.colour_palette(s)))) return(NULL)
        .set_colour_scale(s, data(), palette = if (nzchar(input$palette)) input$palette)
      })
    })

    # From two layers on, each layer can opt out of the colours.
    output$applies_ui <- shiny::renderUI({
      k <- lay_key()
      n <- length(k$names)
      shiny::req(n > 1)
      shiny::checkboxGroupInput(session$ns("applies"), .with_tip("Applies to", "colour.applies"),
                                choiceNames = k$names, choiceValues = as.character(seq_len(n)),
                                selected = as.character(setdiff(seq_len(n), k$off)))
    })
    shiny::observeEvent(input$applies, ignoreInit = TRUE, ignoreNULL = FALSE, {
      edit(function(s) {
        if (length(s$layers) < 2) return(NULL)
        off <- setdiff(seq_along(s$layers), as.integer(input$applies))
        if (identical(off, .colour_off(s))) return(NULL)
        .apply_colour(s, .colour_by(s), off, data())
      })
    })

    for (a in c("size", "shape")) local({
      a <- a
      shiny::observeEvent(input[[a]], ignoreInit = TRUE, {
        edit(function(s) {
          if (.foreign_column(input[[a]], data())) return(NULL)
          s$mapping[[a]] <- if (!identical(input[[a]], "")) input[[a]]
          s
        })
      })
    })

    # Legend placement: unticking "Show legend" keeps the chosen side, so
    # ticking it again brings the legend back where it was.
    place <- function() {
      pos <- if (!isFALSE(input$show)) .or_default(input$position, "right") else "none"
      edit(function(s) {
        a <- s$theme$args
        a$legend.position <- if (pos != "right") pos
        a$legend.justification.inside <- if (pos == "inside") c(1, 1)
        s$theme$args <- a
        s
      })
    }
    shiny::observeEvent(input$show, ignoreInit = TRUE, place())
    shiny::observeEvent(input$position, ignoreInit = TRUE, place())
    shiny::observeEvent(input$direction, ignoreInit = TRUE, {
      .set_theme_arg(spec, "legend.direction", if (nzchar(input$direction)) input$direction)
    })

    shiny::observeEvent(input$title, ignoreInit = TRUE, {
      edit(function(s) {
        v <- if (nzchar(input$title)) input$title
        if (identical(v, .colour_title(s))) return(NULL)
        for (a in .colour_targets(s)) s$labs[a] <- list(v)
        s
      })
    })

    # Entry names: one field per value of a category column; a field left
    # empty or equal to the value keeps the value.
    output$entries_ui <- shiny::renderUI({
      k <- ent_key()
      # data() follows spec(): read unisolated it would redraw the fields on
      # every keystroke. The key already covers dataset switches.
      d <- shiny::isolate(data())
      shiny::req(.is_discrete(d, k$col))
      s    <- shiny::isolate(spec())
      vals <- .colour_values(d[[k$col]])
      labs <- .or_default(s$scales[[.colour_targets(s)[1]]]$labels, character(0))
      # NA takes ggplot2's na.value, grey50, whatever the palette.
      cols <- c(.palette_colours(k$pal, TRUE, sum(!is.na(vals))), if (anyNA(vals)) "#7f7f7f")
      lapply(seq_along(vals), function(k) {
        shiny::div(class = "gd-entry",
                   shiny::span(class = "gd-entry-dot", style = paste0("background:", cols[k])),
                   shiny::span(class = "gd-entry-val", if (is.na(vals[k])) "missing" else vals[k]),
                   shiny::textInput(session$ns(paste0("entry_", k)), NULL,
                                    value = .or_empty(unname(labs[match(vals[k], names(labs))])), width = "100%"))
      })
    })
    shiny::observe({
      s   <- spec()
      col <- .colour_by(s)
      if (!.is_discrete(data(), col)) return()
      vals <- .colour_values(data()[[col]])
      got  <- lapply(seq_along(vals), function(k) input[[paste0("entry_", k)]])
      if (any(vapply(got, is.null, logical(1)))) return()
      got  <- stats::setNames(trimws(unlist(got)), vals)
      got  <- got[nzchar(got) & (is.na(vals) | got != vals)]
      new  <- if (length(got)) got
      shiny::isolate(edit(function(s) {
        if (identical(new, s$scales[[.colour_targets(s)[1]]]$labels)) return(NULL)
        .set_colour_scale(s, data(), labels = new)
      }))
    })

    shiny::observe({
      resync()  # a rebuilt page starts from its own classes
      none <- length(.legend_aes_used(spec())) == 0
      session$sendCustomMessage("gd-ui", list(classes = list(
        list(id = session$ns("legend"), cls = "gd-disabled", on = none),
        list(id = session$ns("none"),   cls = "d-none",      on = !none),
        list(id = session$ns("legend_body"), cls = "gd-disabled", on = isFALSE(input$show))
      )))
    })
  })
}

# ============================================================================ #
# Colour Helpers                                                               #
# ---------------------------------------------------------------------------- #
# colour vs fill per chart type, the spec edits and the palette tiles          #
# ============================================================================ #

#' @noRd
.colour_aes <- function(geom) {
  # Shapes with an inside are told apart by their fill; points and lines by
  # their colour. People only ever see "Colour".
  fill <- c("bar", "col", "histogram", "boxplot", "violin", "density", "area", "tile", "ribbon",
            "rect", "polygon", "raster", "hex", "bin_2d", "crossbar", "contour_filled",
            "density_2d_filled", "dotplot")
  if (geom %in% fill) "fill" else "colour"
}

#' @noRd
.colour_by <- function(s) {
  m <- .drop_na(.drop_empty(s$mapping))
  .or_empty(.or_default(m$colour, m$fill))
}

#' @noRd
.colour_off <- function(s) {
  # NA in a layer's mapping is the "Applies to" opt-out: aes(colour = NULL).
  which(vapply(s$layers, function(l) {
    any(vapply(l$mapping[c("colour", "fill")], function(v) length(v) == 1 && is.na(v), logical(1)))
  }, logical(1)))
}

#' @noRd
.colour_targets <- function(s) {
  intersect(c("colour", "fill"), names(.drop_na(.drop_empty(s$mapping))))
}

#' @noRd
.colour_palette <- function(s) {
  .or_default(s$scales$colour$palette, s$scales$fill$palette)
}

#' @noRd
.colour_title <- function(s) {
  .or_default(s$labs$colour, s$labs$fill)
}

#' @noRd
.apply_colour <- function(s, col, off, data) {
  # Recomputes the whole colour setup from three facts: the column, the
  # layers that opt out, and which of colour/fill the coloured layers draw
  # with. Palette, entry names and title move along to the aesthetics now
  # in use, so switching points to bars keeps the design.
  pal    <- .colour_palette(s)
  labs   <- .or_default(s$scales$colour$labels, s$scales$fill$labels)
  title  <- .colour_title(s)
  on     <- setdiff(seq_along(s$layers), off)
  target <- if (nzchar(col)) unique(vapply(s$layers[on], function(l) .colour_aes(l$geom), character(1)))
            else character(0)
  disc   <- .is_discrete(data, col)
  for (a in c("colour", "fill")) {
    use <- a %in% target
    s$mapping[[a]] <- if (use) col
    s$labs[a]      <- list(if (use) title)
    sc <- Filter(Negate(is.null), list(palette = pal, discrete = if (!is.null(pal)) disc,
                                       labels = if (disc) labs))
    s$scales[[a]]  <- if (use && length(sc)) sc
    for (i in seq_along(s$layers)) {
      cur <- s$layers[[i]]$mapping[[a]]
      # Layers mapping a column of their own (imported) are left alone.
      if (is.null(cur) || is.na(cur)) s$layers[[i]]$mapping[[a]] <- if (use && i %in% off) NA_character_
      # A fixed colour from the picker would override the column: drop it.
      if (use && !i %in% off) s$layers[[i]]$params[[a]] <- NULL
    }
  }
  s
}

#' @noRd
.set_colour_scale <- function(s, data, ...) {
  # palette and labels go to every aesthetic the colour column is mapped to,
  # so colour and fill keep one shared legend. discrete picks brewer vs.
  # distiller (viridis_d vs. _c) and follows the column type.
  for (a in .colour_targets(s)) {
    sc <- .or_default(s$scales[[a]], list())
    sc[names(list(...))] <- list(...)
    sc$discrete <- if (!is.null(sc$palette)) .is_discrete(data, .colour_by(s))
    sc <- Filter(Negate(is.null), sc)
    s$scales[[a]] <- if (length(sc)) sc
  }
  s
}

#' @noRd
.is_discrete <- function(data, col) {
  nzchar(.or_empty(col)) && col %in% names(data) && !is.numeric(data[[col]])
}

#' @noRd
.one_colour <- function(s) {
  l <- s$layers[[1]]
  v <- l$params[[.colour_aes(l$geom)]]
  if (is.character(v) && grepl("^#[0-9A-Fa-f]{6}$", v)) v else "#333333"
}

#' @noRd
.colour_values <- function(x) {
  # The order ggplot2 uses for the legend: factor levels, else sorted, and
  # missing values last (named NA in the labels vector).
  v <- if (is.factor(x)) levels(droplevels(x)) else as.character(sort(unique(x)))
  c(v, if (anyNA(x)) NA_character_)
}

#' @noRd
.drop_na <- function(x) {
  Filter(function(v) !(length(v) == 1 && is.na(v)), x)
}

#' @noRd
.palette_tiles <- function(discrete, current = NULL) {
  # A short start set; an imported palette outside it gets a tile of its own.
  keys <- if (discrete) {
    c("Default" = "", "Soft (Set2)" = "brewer:Set2", "Strong (Dark2)" = "brewer:Dark2",
      "Colour-blind safe" = "viridis:viridis")
  } else {
    c("Default" = "", "Blues" = "brewer:Blues", "Warm" = "brewer:YlOrRd",
      "Colour-blind safe" = "viridis:viridis")
  }
  if (!is.null(current) && !current %in% keys) keys <- c(keys, stats::setNames(current, sub(".*:", "", current)))
  # Named by palette key: the key is what the tile sends.
  lapply(stats::setNames(keys, keys), function(k) {
    shiny::tagList(shiny::span(class = "gd-strip",
                               lapply(.palette_colours(k, discrete, 5), function(c) {
                                 shiny::tags$i(style = paste0("background:", c))
                               })),
                   shiny::span(class = "gd-tile-name", names(keys)[keys == k]))
  })
}

#' @noRd
.palette_colours <- function(key, discrete, n) {
  # Read from ggplot2's own scales, so the strip shows what the plot draws.
  key  <- .or_empty(key)
  kind <- sub(":.*", "", key)
  name <- sub(".*:", "", key)
  cols <- if (!nzchar(key)) {
    if (discrete) ggplot2::scale_colour_hue()$palette(n)
    else grDevices::colorRampPalette(c("#132B43", "#56B1F7"))(n)
  } else if (kind == "brewer") {
    if (discrete) suppressWarnings(ggplot2::scale_colour_brewer(palette = name)$palette(n))
    else ggplot2::scale_colour_distiller(palette = name)$palette(seq(0, 1, length.out = n))
  } else {
    if (discrete) ggplot2::scale_colour_viridis_d(option = name)$palette(n)
    else ggplot2::scale_colour_viridis_c(option = name)$palette(seq(0, 1, length.out = n))
  }
  # Brewer palettes stop at 8 or 9 colours; more values reuse grey.
  cols[is.na(cols)] <- "#cccccc"
  substr(cols, 1, 7)
}

# nolint end
