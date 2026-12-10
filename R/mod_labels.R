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
  list(title    = list(caption = "Title",    element = "plot.title"),
       subtitle = list(caption = "Subtitle", element = "plot.subtitle"),
       caption  = list(caption = "Caption",  element = "plot.caption"),
       x        = list(caption = "x-axis",   element = "axis.title.x"),
       y        = list(caption = "y-axis",   element = "axis.title.y"))
}

#' @noRd
.align_positions <- function() {
  c(left = 0, center = 0.5, right = 1)
}

#' @noRd
.mod_labels_ui <- function(id, labs = .new_spec()$labs) {
  ns  <- shiny::NS(id)
  els <- .label_elements()
  key <- function(text) shiny::span(class = "gd-lab-key", text)
  rows <- lapply(names(els), function(l) {
    nid  <- function(suffix) ns(paste0(l, "_", suffix))
    body <- nid("body")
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
        shiny::div(class = "gd-lab-input",
                   shiny::textInput(ns(l), NULL, value = .or_empty(labs[[l]]), width = "100%",
                                    placeholder = paste(els[[l]]$caption, "text"))),
        # One named row per property: a bare icon toolbar was hard to map
        # to what each button changes.
        shiny::div(
          class = "gd-lab-grid",
          key("Size"),
          shiny::div(.icon_button(nid("minus"), "\u2212", "style.size"),
                     shiny::span(class = "gd-size", shiny::uiOutput(nid("size"), inline = TRUE)),
                     .icon_button(nid("plus"), "+", "style.size")),
          key("Face"),
          shiny::div(.icon_button(nid("bold"),   shiny::icon("bold"),   "style.bold"),
                     .icon_button(nid("italic"), shiny::icon("italic"), "style.italic")),
          key("Colour"),
          shiny::div(.colour_dot(nid("colour")),
                     shiny::uiOutput(nid("colour_text"), inline = TRUE, class = "small")),
          key("Alignment"),
          shiny::div(lapply(names(.align_positions()), function(pos) {
            .icon_button(nid(pos), shiny::icon(paste0("align-", pos)), paste0("style.", pos))
          }))
        )
      )
    )
  })
  shiny::tagList(shiny::uiOutput(ns("count"), class = "gd-tab-sub"), rows)
}

#' @noRd
.mod_labels_server <- function(id, spec) {
  shiny::moduleServer(id, function(input, output, session) {
    els <- .label_elements()
    lapply(names(els), function(l) {
      inp <- function(suffix) input[[paste0(l, "_", suffix)]]
      out <- paste0(l, "_")

      shiny::observeEvent(input[[l]], ignoreInit = TRUE, {
        s <- spec()
        s$labs[l] <- list(input[[l]])
        spec(s)
      })

      style    <- shiny::reactive(.or_default(spec()$label_style[[l]], list()))
      defaults <- shiny::reactive(.label_defaults(spec()$theme, els[[l]]$element))
      set <- function(field, value) {
        s  <- spec()
        st <- .or_default(s$label_style[[l]], list())
        st[field] <- list(value)
        s$label_style[[l]] <- Filter(Negate(is.null), st)
        spec(s)
      }

      shiny::observeEvent(inp("eye"), set("hidden", if (isTRUE(style()$hidden)) NULL else TRUE))

      # Sizes step in whole points from the rounded theme default; landing on
      # the default again stores NULL so no size appears in the code.
      step_size <- function(by) {
        d   <- defaults()$size
        new <- min(72, max(4, .or_default(style()$size, round(d)) + by))
        set("size", if (new == d) NULL else new)
      }
      shiny::observeEvent(inp("plus"),  step_size(1))
      shiny::observeEvent(inp("minus"), step_size(-1))

      toggle_face <- function(part) {
        f      <- .or_default(style()$face, defaults()$face)
        bold   <- grepl("bold", f)   != (part == "bold")
        italic <- grepl("italic", f) != (part == "italic")
        face   <- if (bold && italic) "bold.italic" else if (bold) "bold" else if (italic) "italic" else "plain"
        set("face", if (face == defaults()$face) NULL else face)
      }
      shiny::observeEvent(inp("bold"),   toggle_face("bold"))
      shiny::observeEvent(inp("italic"), toggle_face("italic"))

      lapply(names(.align_positions()), function(pos) {
        shiny::observeEvent(inp(pos), {
          h <- .align_positions()[[pos]]
          set("hjust", if (h == defaults()$hjust) NULL else h)
        })
      })

      # ignoreNULL = FALSE: a double-click on the dot sends "" to reset.
      shiny::observeEvent(inp("colour"), ignoreInit = TRUE, ignoreNULL = FALSE, {
        v <- inp("colour")
        set("colour", if (length(v) && grepl("^#[0-9A-Fa-f]{6}$", v)) v else NULL)
      })

      output[[paste0(out, "size")]] <- shiny::renderUI({
        v <- style()$size
        if (is.null(v)) shiny::span(class = "text-muted", paste(round(defaults()$size), "pt"))
        else paste(v, "pt")
      })
      output[[paste0(out, "colour_text")]] <- shiny::renderUI({
        v <- style()$colour
        if (is.null(v)) shiny::span(class = "text-muted", defaults()$colour) else toupper(v)
      })
      output[[paste0(out, "preview")]] <- shiny::renderUI({
        .label_preview(l, spec()$labs[[l]], spec()$mapping, isTRUE(style()$hidden))
      })

      # Buttons and the text field mirror the spec through one message, so
      # their look always matches the code, also after import or undo.
      shiny::observe({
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
          css     = list(list(id = session$ns(l), css = .label_css(f, h, st$colour)))
        ))
      })
    })

    output$count <- shiny::renderText({
      n <- sum(vapply(spec()$labs[names(els)], function(x) nzchar(.or_empty(x)), logical(1)))
      paste(n, "of", length(els), "set")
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
       colour = .or_default(e$colour, "black"))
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
.element_text_call <- function(size = NULL, colour = NULL, face = NULL, hjust = NULL) {
  # Colour comes from the browser via setInputValue, so only a strict hex
  # value is accepted; anything else counts as unset.
  if (!is.null(colour) && !grepl("^#[0-9A-Fa-f]{6}$", colour)) colour <- NULL
  # numericInput and JSON send whole numbers as integer; as.numeric keeps
  # "18L" out of the generated code.
  args <- list(size   = if (length(size) && !is.na(size)) as.numeric(size),
               colour = colour,
               face   = if (!identical(face, "")) face,
               hjust  = if (!is.null(hjust) && !identical(hjust, "")) as.numeric(hjust))
  args <- Filter(Negate(is.null), args)
  if (length(args) == 0) return(NULL)
  as.call(c(as.name("element_text"), args))
}

# nolint end
