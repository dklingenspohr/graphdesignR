# graphdesignR app server - spec state, code output and plot rendering
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# App Runner                                                                   #
# ---------------------------------------------------------------------------- #
# single entry from graphdesignR() into shiny                                  #
# ============================================================================ #

#' @noRd
.run_app <- function(datasets, picker, spec = .init_spec(names(datasets)[1], datasets[[1]])) {
  shiny::runApp(shiny::shinyApp(
    ui     = .build_app_ui(datasets, picker, spec),
    server = .app_server(datasets, picker, spec)
  ))
}

# ============================================================================ #
# Server Setup                                                                 #
# ---------------------------------------------------------------------------- #
# spec is the only state; plot and code both derive from its debounced copy    #
# ============================================================================ #

#' @noRd
.app_server <- function(datasets, picker, spec = .init_spec(names(datasets)[1], datasets[[1]])) {
  # The start spec is fixed per app run; a local name keeps it apart from the
  # reactive spec created per session below.
  start <- spec
  # Wires spec state, data switching, the sidebar modules and both outputs.
  function(input, output, session) {
    spec <- shiny::reactiveVal(start)

    skipped <- attr(start, "not_imported")
    if (length(skipped)) {
      shiny::showNotification(
        shiny::tagList(shiny::strong("Not imported from your plot:"),
                       shiny::tags$ul(lapply(skipped, shiny::tags$li))),
        type = "warning", duration = NULL
      )
    }

    if (picker) .setup_dataset_handler(input, spec, datasets)
    .mod_layer_server("layer", spec)
    .mod_aes_server("aes", spec, datasets)
    .mod_theme_server("theme", spec)
    .mod_labels_server("labels", spec)

    # Plot and code read the same debounced spec, so the preview never shows
    # a state the code panel does not, even mid-typing.
    spec_d <- shiny::debounce(spec, 300)
    code   <- shiny::reactive(.spec_to_code(spec_d()))

    output$code <- shiny::renderText(code())
    # The drawer starts collapsed; without this shiny would skip rendering the
    # hidden output and the copy button would copy an empty string.
    shiny::outputOptions(output, "code", suspendWhenHidden = FALSE)
    output$plot <- shiny::renderPlot(
      .render_or_explain(spec_d(), code(), datasets[[spec_d()$data_name]]),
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
.setup_dataset_handler <- function(input, spec, datasets) {
  # A new dataset invalidates column references only; geom, theme and labels
  # are design choices the user wants to keep while comparing data.
  # The aesthetics module follows data_name and refreshes its own inputs.
  shiny::observeEvent(input$dataset, ignoreInit = TRUE, {
    s <- spec()
    s$data_name <- input$dataset
    s$mapping   <- .default_mapping(datasets[[input$dataset]])
    s$layers    <- lapply(s$layers, function(l) { l$mapping <- list(); l })
    spec(s)
  })
}

# ============================================================================ #
# Output Helpers                                                               #
# ---------------------------------------------------------------------------- #
# keep a broken spec from turning into a red shiny error                       #
# ============================================================================ #

#' @noRd
.render_or_explain <- function(spec, code, data) {
  # Known problems are explained before ggplot2 runs; anything else ggplot2
  # raises is translated. Either way the hint replaces the plot.
  problem <- .render_problem(spec, data)
  shiny::validate(shiny::need(is.null(problem), problem))
  # ggplot2 fails lazily at print time, so building and printing both sit in
  # the tryCatch.
  tryCatch(
    print(.eval_code(code, data, spec$data_name)),
    error = function(e) shiny::validate(shiny::need(FALSE, .explain_error(conditionMessage(e))))
  )
}

#' @noRd
.clamp_px <- function(value, fallback) {
  # numericInput yields NA while the field is being edited.
  if (is.null(value) || is.na(value)) return(fallback)
  min(max(value, 100), 3000)
}

# nolint end
