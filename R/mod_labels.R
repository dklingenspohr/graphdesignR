# graphdesignR labels module - titles, axis labels and their font styling
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Labels Module                                                                #
# ---------------------------------------------------------------------------- #
# writes spec$labs and one theme() element_text per styled label               #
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
.mod_labels_ui <- function(id, labs = .new_spec()$labs) {
  ns <- shiny::NS(id)
  els <- .label_elements()
  lapply(names(els), function(l) {
    style_id <- ns(paste0(l, "_style"))
    # One bordered box per label, with its Style toggle in the same header
    # line: a toggle floating between two text fields could belong to either.
    shiny::div(
      class = "gd-label-group border rounded p-2 mb-2",
      shiny::div(
        class = "d-flex justify-content-between align-items-center mb-1",
        shiny::tags$label(class = "control-label mb-0", `for` = ns(l),
                          .with_tip(els[[l]]$caption, paste0("label.", l))),
        shiny::tags$button(type = "button",
                           class = "btn btn-sm btn-outline-secondary py-0 gd-style-toggle",
                           `data-bs-toggle` = "collapse", `data-bs-target` = paste0("#", style_id),
                           `aria-expanded` = "false", `aria-controls` = style_id,
                           paste("Style", "\u25BE"))
      ),
      shiny::textInput(ns(l), NULL, value = .or_empty(labs[[l]]), width = "100%",
                       placeholder = paste(els[[l]]$caption, "text")),
      shiny::div(
        id    = style_id,
        class = "collapse pt-2 border-top",
        shiny::numericInput(ns(paste0(l, "_size")), .with_tip("Size", "style.size"),
                            value = NA, min = 4, max = 48),
        .colour_input(ns(paste0(l, "_colour")), .with_tip("Colour", "style.colour")),
        shiny::selectInput(ns(paste0(l, "_face")), .with_tip("Face", "style.face"),
                           choices = c("default" = "", "plain", "bold", "italic",
                                       "bold italic" = "bold.italic")),
        shiny::selectInput(ns(paste0(l, "_align")), .with_tip("Alignment", "style.align"),
                           choices = c("default" = "", "left" = "0", "center" = "0.5",
                                       "right" = "1"))
      )
    )
  })
}

#' @noRd
.mod_labels_server <- function(id, spec) {
  shiny::moduleServer(id, function(input, output, session) {
    els <- .label_elements()
    lapply(names(els), function(l) {
      shiny::observeEvent(input[[l]], ignoreInit = TRUE, {
        s <- spec()
        s$labs[l] <- list(input[[l]])
        spec(s)
      })

      # The four style inputs form one element_text(); any of them changing
      # rebuilds the whole call. ignoreNULL = FALSE because the colour input
      # stays NULL until a colour is picked.
      style <- function(field) input[[paste0(l, "_", field)]]
      shiny::observeEvent(
        list(style("size"), style("colour"), style("face"), style("align")),
        ignoreInit = TRUE, ignoreNULL = FALSE, {
          el <- .element_text_call(size = style("size"), colour = style("colour"),
                                   face = style("face"), hjust = style("align"))
          .set_theme_arg(spec, els[[l]]$element, el)
        })
    })
  })
}

# ============================================================================ #
# Element Builder                                                              #
# ---------------------------------------------------------------------------- #
# turns style inputs into an element_text() call holding only set fields       #
# ============================================================================ #

#' @noRd
.element_text_call <- function(size = NULL, colour = NULL, face = NULL, hjust = NULL) {
  # Colour comes from the browser via setInputValue, so only a strict hex
  # value is accepted; anything else counts as unset.
  if (!is.null(colour) && !grepl("^#[0-9A-Fa-f]{6}$", colour)) colour <- NULL
  # numericInput sends whole numbers as integer; as.numeric keeps "18L" out
  # of the generated code.
  args <- list(size   = if (length(size) && !is.na(size)) as.numeric(size),
               colour = colour,
               face   = if (!identical(face, "")) face,
               hjust  = if (!is.null(hjust) && !identical(hjust, "")) as.numeric(hjust))
  args <- Filter(Negate(is.null), args)
  if (length(args) == 0) return(NULL)
  as.call(c(as.name("element_text"), args))
}

# nolint end
