# graphdesignR labels module - titles, axis labels and their font styling
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Labels Module                                                                #
# ---------------------------------------------------------------------------- #
# writes spec$labs (text) and spec$label_style (size, face, colour, ...)        #
# ============================================================================ #

#' @noRd
.label_elements <- function() {
  # Label name -> visible caption and the theme element that styles it.
  # text: absent = one text field (labs), FALSE = style only (tick labels,
  # legend entries), "legend" = one title field per legend aesthetic, all
  # styled by the single legend.title element.
  list(title       = list(caption = "Title",    element = "plot.title"),
       subtitle    = list(caption = "Subtitle", element = "plot.subtitle"),
       caption     = list(caption = "Caption",  element = "plot.caption"),
       x           = list(caption = "x-axis",   element = "axis.title.x"),
       y           = list(caption = "y-axis",   element = "axis.title.y"),
       x_ticks     = list(caption = "x-axis ticks", element = "axis.text.x", text = FALSE,
                          angle = TRUE, preview = "Tick labels"),
       y_ticks     = list(caption = "y-axis ticks", element = "axis.text.y", text = FALSE,
                          angle = TRUE, preview = "Tick labels"),
       legend      = list(caption = "Titles", element = "legend.title", text = "legend"),
       legend_text = list(caption = "Entries", element = "legend.text", text = FALSE,
                          preview = "Labels next to the keys"))
}

#' @noRd
.label_rows <- function(legend = FALSE) {
  # Labels tab rows, or (legend = TRUE) the legend rows of the Layers tab.
  rows <- c("legend", "legend_text")
  if (legend) rows else setdiff(names(.label_elements()), rows)
}

#' @noRd
.label_kind <- function(el) {
  if (is.null(el$text)) "text" else if (isFALSE(el$text)) "none" else "legend"
}

#' @noRd
.text_labels <- function() {
  els <- .label_elements()
  names(els)[vapply(els, .label_kind, character(1)) == "text"]
}

#' @noRd
.legend_aes <- function() {
  c("colour", "fill", "size", "shape")
}

#' @noRd
.family_choices <- function(current = "") {
  # The three families every graphics device knows; any other installed font
  # can be typed in (selectize create), and an imported one is kept listed.
  fams <- c("Default font" = "", "sans" = "sans", "serif" = "serif", "mono" = "mono")
  current <- .or_empty(current)
  if (!current %in% fams) fams <- c(fams, structure(current, names = current))
  fams
}

#' @noRd
.family_input <- function(id, label, current) {
  shiny::selectizeInput(id, label, choices = .family_choices(current), selected = .or_empty(current),
                        width = "100%", options = list(create = TRUE))
}

#' @noRd
.align_positions <- function() {
  c(left = 0, center = 0.5, right = 1)
}

#' @noRd
.mod_labels_ui <- function(id, labs = .new_spec()$labs, label_style = list(),
                           which = .label_rows()) {
  # which: the rows this instance shows; the legend rows live in the Layers
  # tab as a second instance of the same module.
  ns  <- shiny::NS(id)
  els <- .label_elements()[which]
  key <- function(text) shiny::span(class = "gd-lab-key", text)
  rows <- lapply(names(els), function(l) {
    nid  <- function(suffix) ns(paste0(l, "_", suffix))
    body <- nid("body")
    kind  <- .label_kind(els[[l]])
    angle <- isTRUE(els[[l]]$angle)
    shiny::div(
      id    = nid("row"),
      class = "gd-lab",
      # Header: name, one-line summary, visibility and expand toggles, so a
      # closed label still tells what it will show.
      shiny::div(
        class = "d-flex align-items-start gap-1",
        shiny::div(
          class = "flex-grow-1 gd-min0",
          shiny::div(class = "gd-lab-cap", .with_tip(els[[l]]$caption, paste0("label.", l))),
          shiny::uiOutput(nid("preview"), class = "gd-lab-preview")
        ),
        .icon_button(nid("eye"), shiny::tagList(shiny::icon("eye", class = "gd-eye-on"),
                                                shiny::icon("eye-slash", class = "gd-eye-off")),
                     "style.hidden"),
        shiny::tags$button(type = "button", class = "btn gd-icon-btn gd-chevron",
                           `data-bs-toggle` = "collapse", `data-bs-target` = paste0("#", body),
                           `aria-expanded` = "false", `aria-controls` = body,
                           `aria-label` = "Edit label", shiny::icon("chevron-down"))
      ),
      shiny::div(
        id    = body,
        class = "collapse",
        if (kind == "text") shiny::div(class = "gd-lab-input",
                                       shiny::textInput(ns(l), NULL, value = .or_empty(labs[[l]]), width = "100%",
                                                        placeholder = paste(els[[l]]$caption, "text"))),
        # One title per legend; empty keeps the column name ggplot2 shows.
        if (kind == "legend") shiny::div(class = "gd-lab-grid mb-2", lapply(.legend_aes(), function(a) {
          # display: contents keeps key and field as two grid cells while one
          # wrapper can hide both (d-none) when nothing is mapped to `a`.
          shiny::div(id = ns(paste0("legend_", a, "_pair")), style = "display: contents;",
                     key(a),
                     shiny::div(shiny::textInput(ns(paste0("legend_", a)), NULL, value = .or_empty(labs[[a]]),
                                                 width = "100%", placeholder = "Column name")))
        })),
        # One toolbar row: size | face | colour | alignment, each group split
        # by a thin line; every button explains itself in its tooltip.
        shiny::div(
          class = "gd-toolbar",
          .icon_button(nid("minus"), "\u2212", "style.size"),
          shiny::span(class = "gd-size", shiny::uiOutput(nid("size"), inline = TRUE)),
          .icon_button(nid("plus"), "+", "style.size"),
          shiny::span(class = "gd-sep"),
          .icon_button(nid("bold"),   shiny::icon("bold"),   "style.bold"),
          .icon_button(nid("italic"), shiny::icon("italic"), "style.italic"),
          shiny::span(class = "gd-sep"),
          .colour_dot(nid("colour")),
          shiny::span(class = "gd-sep"),
          lapply(names(.align_positions()), function(pos) {
            .icon_button(nid(pos), shiny::icon(paste0("align-", pos)), paste0("style.", pos))
          })
        ),
        # Font select and angle do not fit the toolbar: second row.
        shiny::div(
          class = "gd-toolbar",
          shiny::div(class = "flex-grow-1 gd-min0", .family_input(nid("family"), NULL, label_style[[l]]$family)),
          if (angle) shiny::span(class = "gd-sep"),
          if (angle) .icon_button(nid("ccw"), "\u2212", "style.angle"),
          if (angle) shiny::span(class = "gd-size", shiny::uiOutput(nid("angle"), inline = TRUE)),
          if (angle) .icon_button(nid("cw"), "+", "style.angle")
        )
      )
    )
  })
  shiny::tagList(if (any(which %in% .text_labels())) shiny::uiOutput(ns("count"), class = "gd-tab-sub"),
                 rows)
}

#' @noRd
.mod_labels_server <- function(id, spec, resync = function() 0L, which = .label_rows()) {
  shiny::moduleServer(id, function(input, output, session) {
    els <- .label_elements()[which]
    lapply(names(els), function(l) {
      inp  <- function(suffix) input[[paste0(l, "_", suffix)]]
      out  <- paste0(l, "_")
      kind <- .label_kind(els[[l]])
      text <- kind == "text"
      # "" is stored as NULL, the spec's one way of saying "not set".
      set_lab <- function(name, v) {
        s <- spec()
        s$labs[name] <- list(if (nzchar(v)) v)
        spec(s)
      }
      if (text) shiny::observeEvent(input[[l]], ignoreInit = TRUE, set_lab(l, input[[l]]))
      if (kind == "legend") {
        for (a in .legend_aes()) local({
          a <- a
          shiny::observeEvent(input[[paste0("legend_", a)]], ignoreInit = TRUE,
                              set_lab(a, input[[paste0("legend_", a)]]))
        })
        # Only legends that exist get a title field: an aesthetic mapped in
        # the plot or in any layer.
        shiny::observe({
          resync()
          used <- .legend_aes_used(spec())
          session$sendCustomMessage("gd-ui", list(classes = lapply(.legend_aes(), function(a) {
            list(id = session$ns(paste0("legend_", a, "_pair")), cls = "d-none", on = !a %in% used)
          })))
        })
      }

      style    <- shiny::reactive(.or_default(spec()$label_style[[l]], list()))
      defaults <- shiny::reactive(.label_defaults(spec()$theme, els[[l]]$element))
      # set(size = 12, hjust = NULL): several fields in one spec write, so a
      # combined change (angle plus alignment) renders once.
      set <- function(...) {
        s  <- spec()
        st <- .or_default(s$label_style[[l]], list())
        st[names(list(...))] <- list(...)
        st <- Filter(Negate(is.null), st)
        s$label_style[[l]] <- if (length(st)) st
        spec(s)
      }

      shiny::observeEvent(inp("eye"), set(hidden = if (isTRUE(style()$hidden)) NULL else TRUE))

      shiny::observeEvent(inp("family"), ignoreInit = TRUE, {
        set(family = if (!identical(inp("family"), "")) inp("family"))
      })

      # Rotated x ticks only line up with their tick when right-aligned, so
      # the first rotation also sets hjust = 1 unless an alignment was chosen;
      # back at 0 degrees that automatic alignment is dropped again.
      step_angle <- function(by) {
        new   <- min(90, max(-90, .or_default(style()$angle, 0) + by))
        hjust <- style()$hjust
        if (l == "x_ticks") {
          if (new != 0 && is.null(hjust)) hjust <- 1
          if (new == 0 && identical(hjust, 1)) hjust <- NULL
        }
        set(angle = if (new != 0) new, hjust = hjust)
      }
      shiny::observeEvent(inp("cw"),  step_angle(15))
      shiny::observeEvent(inp("ccw"), step_angle(-15))

      # Sizes step in whole points from the rounded theme default; landing on
      # the default again stores NULL so no size appears in the code.
      step_size <- function(by) {
        d   <- defaults()$size
        new <- min(72, max(4, .or_default(style()$size, round(d)) + by))
        set(size = if (new == d) NULL else new)
      }
      shiny::observeEvent(inp("plus"),  step_size(1))
      shiny::observeEvent(inp("minus"), step_size(-1))

      toggle_face <- function(part) {
        f      <- .or_default(style()$face, defaults()$face)
        bold   <- grepl("bold", f)   != (part == "bold")
        italic <- grepl("italic", f) != (part == "italic")
        face   <- if (bold && italic) "bold.italic" else if (bold) "bold" else if (italic) "italic" else "plain"
        set(face = if (face == defaults()$face) NULL else face)
      }
      shiny::observeEvent(inp("bold"),   toggle_face("bold"))
      shiny::observeEvent(inp("italic"), toggle_face("italic"))

      lapply(names(.align_positions()), function(pos) {
        shiny::observeEvent(inp(pos), {
          h <- .align_positions()[[pos]]
          set(hjust = if (h == defaults()$hjust) NULL else h)
        })
      })

      # ignoreNULL = FALSE: a double-click on the dot sends "" to reset.
      shiny::observeEvent(inp("colour"), ignoreInit = TRUE, ignoreNULL = FALSE, {
        v <- inp("colour")
        set(colour = if (length(v) && grepl("^#[0-9A-Fa-f]{6}$", v)) v else NULL)
      })

      output[[paste0(out, "angle")]] <- shiny::renderUI({
        v <- style()$angle
        if (is.null(v)) shiny::span(class = "text-muted", "0\u00b0") else paste0(v, "\u00b0")
      })

      output[[paste0(out, "size")]] <- shiny::renderUI({
        v <- style()$size
        if (is.null(v)) shiny::span(class = "text-muted", paste(round(defaults()$size), "pt"))
        else paste(v, "pt")
      })
      output[[paste0(out, "preview")]] <- shiny::renderUI({
        hidden  <- isTRUE(style()$hidden)
        content <- switch(kind,
          none   = els[[l]]$preview,
          legend = .legend_preview(spec()$labs, spec()$mapping, .legend_aes_used(spec())),
          text   = return(.label_preview(l, spec()$labs[[l]], spec()$mapping, hidden)))
        if (hidden) shiny::tags$s(content) else content
      })

      # Buttons and the text field mirror the spec through one message, so
      # their look always matches the code, also after import or undo.
      shiny::observe({
        resync()  # restored controls start unstyled
        st  <- style()
        d   <- defaults()
        f   <- .or_default(st$face, d$face)
        h   <- .or_default(st$hjust, d$hjust)
        cls <- list(
          list(id = session$ns(paste0(out, "row")),    cls = "gd-hidden", on = isTRUE(st$hidden)),
          list(id = session$ns(paste0(out, "bold")),   cls = "active", on = grepl("bold", f)),
          list(id = session$ns(paste0(out, "italic")), cls = "active", on = grepl("italic", f))
        )
        for (pos in names(.align_positions())) {
          cls[[length(cls) + 1]] <- list(id = session$ns(paste0(out, pos)), cls = "active",
                                         on = .align_positions()[[pos]] == h)
        }
        session$sendCustomMessage("gd-ui", list(
          classes = cls,
          css     = if (text) list(list(id = session$ns(l), css = .label_css(f, h, st$colour)))
        ))
      })
    })

    output$count <- shiny::renderText({
      labs <- .text_labels()
      n <- sum(vapply(spec()$labs[labs], function(x) nzchar(.or_empty(x)), logical(1)))
      paste(n, "of", length(labs), "labels set")
    })
  })
}

# ============================================================================ #
# Label Helpers                                                                #
# ---------------------------------------------------------------------------- #
# theme defaults, preview and css shared by the server parts                   #
# ============================================================================ #

#' @noRd
.label_defaults <- function(theme, element) {
  # Defaults come from the active theme, so "13 pt" in the toolbar is what
  # ggplot2 would really draw. theme_void blanks axis titles: fall back.
  th <- get(theme$base, envir = asNamespace("ggplot2"))(base_size = theme$base_size)
  e  <- ggplot2::calc_element(element, th)
  if (inherits(e, c("element_blank", "ggplot2::element_blank"))) e <- list()
  list(size   = .or_default(e$size, theme$base_size),
       hjust  = .or_default(e$hjust, 0.5),
       face   = .or_default(e$face, "plain"),
       # ggplot2 >= 4.0 themes give colours as #RRGGBBAA; opaque ones are shown
       # the way people type them.
       colour = sub("^(#[0-9A-Fa-f]{6})FF$", "\\1", .or_default(e$colour, "black")))
}

#' @noRd
.legend_aes_used <- function(spec) {
  # Mapped by the user, or computed by a layer's stat (bin_2d and hex fill
  # by count, count sizes by n): both draw a legend.
  maps <- c(list(spec$mapping), lapply(spec$layers, `[[`, "mapping"))
  intersect(.legend_aes(), c(unlist(lapply(maps, function(m) names(.drop_empty(m)))),
                             unlist(lapply(spec$layers, function(l) .stat_legend_aes(l$geom)))))
}

#' @noRd
.stat_legend_aes <- function(geom) {
  # Legend aesthetics the geom's default stat fills via after_stat(), read
  # from the installed ggplot2 once per geom.
  key <- paste0("stat_aes_", geom)
  if (!is.null(.gd_cache[[key]])) return(.gd_cache[[key]])
  fn  <- get0(paste0("geom_", geom), envir = asNamespace("ggplot2"), mode = "function")
  l   <- if (!is.null(fn)) tryCatch(suppressWarnings(fn()), error = function(e) NULL)
  d   <- if (!is.null(l)) l$stat$default_aes[intersect(names(l$stat$default_aes), .legend_aes())]
  out <- names(Filter(function(e) grepl("after_stat|stage", paste(deparse(e), collapse = "")), d))
  .gd_cache[[key]] <- as.character(out)
}

#' @noRd
.legend_preview <- function(labs, mapping, used = intersect(.legend_aes(), names(.drop_empty(mapping)))) {
  # One entry per mapped legend aesthetic: its title, or the column ggplot2
  # uses when none is set.
  if (length(used) == 0) return("No legend: map colour, fill, size or shape")
  paste(vapply(used, function(a) {
    if (nzchar(.or_empty(labs[[a]]))) labs[[a]] else paste("Auto:", .or_default(mapping[[a]], "layer column"))
  }, character(1)), collapse = " \u00b7 ")
}

#' @noRd
.label_css <- function(face, hjust, colour = NULL) {
  list(`font-weight` = if (grepl("bold", face)) "700" else "400",
       `font-style`  = if (grepl("italic", face)) "italic" else "normal",
       `text-align`  = c("left", "center", "right")[match(hjust, .align_positions(), nomatch = 1)],
       color         = .or_default(colour, ""))
}

#' @noRd
.label_preview <- function(label, text, mapping, hidden = FALSE) {
  # Empty axis labels show the column ggplot2 will use, marked as automatic.
  content <- if (nzchar(.or_empty(text))) {
    text
  } else if (label %in% c("x", "y") && !is.null(mapping[[label]])) {
    paste("Auto:", mapping[[label]])
  } else {
    "Empty"
  }
  if (hidden) shiny::tags$s(content) else content
}

# ============================================================================ #
# Element Builder                                                              #
# ---------------------------------------------------------------------------- #
# turns a label style into an element_text() call holding only set fields      #
# ============================================================================ #

#' @noRd
.element_text_call <- function(size = NULL, colour = NULL, face = NULL, hjust = NULL,
                               angle = NULL, family = NULL) {
  # Colour comes from the browser via setInputValue, so only a strict hex
  # value is accepted; anything else counts as unset.
  if (!is.null(colour) && !grepl("^#[0-9A-Fa-f]{6}$", colour)) colour <- NULL
  # numericInput and JSON send whole numbers as integer; as.numeric keeps
  # "18L" out of the generated code.
  args <- list(family = if (!identical(family, "")) family,
               size   = if (length(size) && !is.na(size)) as.numeric(size),
               colour = colour,
               face   = if (!identical(face, "")) face,
               hjust  = if (!is.null(hjust) && !identical(hjust, "")) as.numeric(hjust),
               angle  = if (!is.null(angle)) as.numeric(angle))
  args <- Filter(Negate(is.null), args)
  if (length(args) == 0) return(NULL)
  as.call(c(as.name("element_text"), args))
}

# nolint end
