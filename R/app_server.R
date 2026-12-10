# graphdesignR app server - spec state, code output and plot rendering
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# App Runner                                                                   #
# ---------------------------------------------------------------------------- #
# single entry from graphdesignR() into shiny                                  #
# ============================================================================ #

#' @noRd
.run_app <- function(datasets, picker) {
  shiny::runApp(shiny::shinyApp(
    ui     = .build_app_ui(datasets, picker),
    server = .app_server(datasets, picker)
  ))
}

# ============================================================================ #
# Server Setup                                                                 #
# ---------------------------------------------------------------------------- #
# spec is the only state; plot and code both derive from its debounced copy    #
# ============================================================================ #

#' @noRd
.app_server <- function(datasets, picker) {
  # Wires spec state, data switching, aesthetic inputs and both outputs.
  function(input, output, session) {
    spec <- shiny::reactiveVal(.init_spec(names(datasets)[1], datasets[[1]]))

    if (picker) .setup_dataset_handler(input, session, spec, datasets)
    .setup_aes_inputs(input, spec, c("x", "y"))

    # Plot and code read the same debounced spec, so the preview never shows
    # a state the code panel does not, even mid-typing.
    spec_d <- shiny::debounce(spec, 300)
    code   <- shiny::reactive(.spec_to_code(spec_d()))

    output$code <- shiny::renderText(code())
    # The drawer starts collapsed; without this shiny would skip rendering the
    # hidden output and the copy button would copy an empty string.
    shiny::outputOptions(output, "code", suspendWhenHidden = FALSE)
    output$plot <- shiny::renderPlot(
      .render_or_explain(code(), datasets[[spec_d()$data_name]], spec_d()$data_name),
      width  = function() .clamp_px(input$plot_w, 700),
      height = function() .clamp_px(input$plot_h, 450)
    )
  }
}

#' @noRd
.init_spec <- function(data_name, data) {
  spec <- .new_spec(data_name)
  spec$mapping <- .default_mapping(data)
  spec
}

#' @noRd
.setup_dataset_handler <- function(input, session, spec, datasets) {
  # A new dataset invalidates every column reference, so the spec restarts
  # from scratch and the column inputs get the new choices.
  shiny::observeEvent(input$dataset, ignoreInit = TRUE, {
    data <- datasets[[input$dataset]]
    new  <- .init_spec(input$dataset, data)
    spec(new)
    for (aes in c("x", "y")) {
      sel <- if (is.null(new$mapping[[aes]])) "" else new$mapping[[aes]]
      shiny::updateSelectInput(session, aes, choices = .column_choices(data), selected = sel)
    }
  })
}

#' @noRd
.setup_aes_inputs <- function(input, spec, aes_names) {
  # ponytail: plain x/y inputs until stage 04 replaces them with mod_aes.
  lapply(aes_names, function(aes) {
    shiny::observeEvent(input[[aes]], ignoreInit = TRUE, {
      s <- spec()
      s$mapping[aes] <- list(if (identical(input[[aes]], "")) NULL else input[[aes]])
      spec(s)
    })
  })
}

# ============================================================================ #
# Output Helpers                                                               #
# ---------------------------------------------------------------------------- #
# keep a broken spec from turning into a red shiny error                       #
# ============================================================================ #

#' @noRd
.render_or_explain <- function(code, data, data_name) {
  # ggplot2 fails lazily at print time, so building and printing both sit in
  # the tryCatch; the message replaces the plot instead of a stack trace.
  tryCatch(
    print(.eval_code(code, data, data_name)),
    error = function(e) shiny::validate(shiny::need(FALSE, conditionMessage(e)))
  )
}

#' @noRd
.clamp_px <- function(value, fallback) {
  # numericInput yields NA while the field is being edited.
  if (is.null(value) || is.na(value)) return(fallback)
  min(max(value, 100), 3000)
}

# nolint end
