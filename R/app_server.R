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

    # Undo and loading a variant set the whole spec from outside the modules;
    # restore() rebuilds their controls and resync tells the modules that
    # keep their own UI state (layer cards, label buttons) to redraw.
    resync  <- shiny::reactiveVal(0L)
    restore <- function(s) {
      spec(s)
      if (picker) shiny::updateSelectInput(session, "dataset", selected = s$data_name)
      secs <- .section_contents(s, datasets[[s$data_name]])
      for (n in names(secs)) {
        slot <- paste0("#gd-sec-", n)
        shiny::removeUI(paste(slot, "> *"), multiple = TRUE, immediate = TRUE)
        shiny::insertUI(slot, "afterBegin", secs[[n]], immediate = TRUE)
      }
      resync(shiny::isolate(resync()) + 1L)
    }

    if (picker) .setup_dataset_handler(input, spec, datasets)
    .mod_layer_server("layer", spec, datasets, resync)
    .mod_colours_server("colours", spec, datasets, resync)
    .mod_facet_server("facet", spec, datasets)
    .mod_axes_server("axes", spec, resync)
    .mod_style_server("style", spec, resync)
    .mod_text_server("text", spec, resync)

    # Column descriptions for the hover box, sent again only when the
    # dataset really changes (spec() changes on every edit).
    last_desc <- NULL
    shiny::observe({
      n <- spec()$data_name
      if (identical(n, last_desc)) return()
      last_desc <<- n
      session$sendCustomMessage("gd-coldesc", list(names = names(datasets[[n]]),
                                                    desc  = .column_descriptions(datasets[[n]], n)))
    })

    # Plot and code read the same debounced spec, so the preview never shows
    # a state the code panel does not, even mid-typing.
    spec_d <- shiny::debounce(spec, 300)
    code   <- shiny::reactive(.spec_to_code(spec_d()))

    output$code <- shiny::renderText(code())
    # The drawer starts collapsed; without this shiny would skip rendering the
    # hidden output and the drawer would open on an empty panel.
    shiny::outputOptions(output, "code", suspendWhenHidden = FALSE)
    output$plot <- shiny::renderPlot(
      .render_or_explain(spec_d(), code(), datasets[[spec_d()$data_name]]),
      width  = function() .clamp_px(input$plot_w, 700),
      height = function() .clamp_px(input$plot_h, 450)
    )

    # Save and Exit (as ggplot or PNG), or closing the window, ends runApp()
    # with the current plot as its value, so p <- graphdesignR() keeps it.
    # CRAN policy: a package must not write into the user's workspace itself.
    finish <- function(as_png) {
      p <- .plot_from_spec(spec(), datasets)
      if (is.null(p)) {
        shiny::showNotification("The plot has an error; fix it first or close the window.", type = "error")
        return()
      }
      if (as_png) p <- .plot_to_png(p, .clamp_px(input$plot_w, 700), .clamp_px(input$plot_h, 450))
      shiny::stopApp(p)
    }
    shiny::observeEvent(input$done,     finish(FALSE))
    shiny::observeEvent(input$done_png, finish(TRUE))
    session$onSessionEnded(function() {
      if (shiny::isRunning()) shiny::stopApp(.plot_from_spec(shiny::isolate(spec()), datasets))
    })

    .setup_history(input, session, spec_d, restore, start)
    .setup_variants(input, output, spec, restore, datasets)
  }
}

# ============================================================================ #
# History And Variants                                                         #
# ---------------------------------------------------------------------------- #
# undo/redo over settled specs; up to four saved variants side by side        #
# ============================================================================ #

#' @noRd
.setup_history <- function(input, session, spec_d, restore, start) {
  # One step per settled (debounced) spec, so dragging a slider is one undo
  # step, not fifty. A restored spec equals its stack entry and is skipped.
  # ponytail: 50 steps kept in memory; raise if people undo further.
  h <- shiny::reactiveValues(stack = list(start), pos = 1L)
  shiny::observeEvent(spec_d(), {
    s <- spec_d()
    if (identical(s, h$stack[[h$pos]])) return()
    stack   <- c(h$stack[seq_len(h$pos)], list(s))
    h$stack <- stack[max(1L, length(stack) - 49L):length(stack)]
    h$pos   <- length(h$stack)
  })
  step <- function(by) {
    pos <- h$pos + by
    if (pos < 1L || pos > length(h$stack)) return()
    h$pos <- pos
    restore(h$stack[[pos]])
  }
  shiny::observeEvent(input$undo, step(-1L))
  shiny::observeEvent(input$redo, step(1L))
  shiny::observe({
    session$sendCustomMessage("gd-ui", list(classes = list(
      list(id = "undo", cls = "disabled", on = h$pos <= 1L),
      list(id = "redo", cls = "disabled", on = h$pos >= length(h$stack))
    )))
  })
}

#' @noRd
.setup_variants <- function(input, output, spec, restore, datasets) {
  # ponytail: four variants, named by number and kept for the session only;
  # names and saving to disk come when someone needs them (later.md).
  variants <- shiny::reactiveVal(list())
  made     <- shiny::reactiveVal(0L)

  shiny::observeEvent(input$save_variant, {
    made(made() + 1L)
    v <- c(variants(), list(list(name = paste("Variant", made()), spec = spec())))
    if (length(v) > 4) v <- v[-1]
    variants(v)
    shiny::showNotification(sprintf("Saved %s (%d of 4).", v[[length(v)]]$name, length(v)), duration = 3)
  })
  output$variant_count <- shiny::renderText(if (length(variants())) sprintf("(%d)", length(variants())))

  # Popup over the app: the variants side by side, each with load and delete.
  shiny::observeEvent(input$compare, {
    if (length(variants()) == 0) {
      shiny::showNotification("Save a variant first: it keeps the current design for comparing.",
                              type = "message", duration = 4)
      return()
    }
    shiny::showModal(shiny::modalDialog(title = "Compare variants", size = "xl", easyClose = TRUE,
                                        shiny::uiOutput("variant_grid"),
                                        footer = shiny::modalButton("Close")))
  })
  output$variant_grid <- shiny::renderUI({
    v <- variants()
    shiny::div(class = "row g-3", lapply(seq_along(v), function(k) {
      # Name centred above, the one action centred below the picture; delete
      # sits in the corner, out of the way of "continue".
      shiny::div(class = "col-md-6", shiny::div(
        class = "gd-variant position-relative",
        shiny::div(class = "text-center fw-semibold mb-1", v[[k]]$name),
        shiny::div(class = "position-absolute top-0 end-0 m-1",
                   .icon_button(paste0("variant_del", k), shiny::icon("trash"), "variant.delete")),
        shiny::plotOutput(paste0("variant_plot", k), height = "300px"),
        shiny::div(class = "d-flex justify-content-center mt-2",
                   shiny::actionButton(paste0("variant_load", k), "Continue with this",
                                       class = "btn-sm btn-primary"))
      ))
    }))
  })
  for (k in 1:4) local({
    k <- k
    output[[paste0("variant_plot", k)]] <- shiny::renderPlot({
      v <- variants()
      shiny::req(k <= length(v))
      s <- v[[k]]$spec
      .render_or_explain(s, .spec_to_code(s), datasets[[s$data_name]])
    })
    shiny::observeEvent(input[[paste0("variant_load", k)]], {
      v <- variants()
      if (k > length(v)) return()
      restore(v[[k]]$spec)
      shiny::removeModal()
    })
    shiny::observeEvent(input[[paste0("variant_del", k)]], {
      v <- variants()
      if (k > length(v)) return()
      variants(v[-k])
      if (length(v) == 1) shiny::removeModal()
    })
  })
}

#' @noRd
.plot_from_spec <- function(spec, datasets) {
  # The ggplot object graphdesignR() returns; NULL when the code fails.
  # It keeps only the columns the plot uses: a ggplot carries its whole data,
  # which for a survey with thousands of columns means gigabytes (User
  # 2026-12-11: ESS 11.9 GB -> 13 MB). Smaller than the rendered gtable,
  # and still a ggplot to edit. Should the trimmed plot fail to build, the
  # full one is returned.
  data <- datasets[[spec$data_name]]
  p <- tryCatch(.eval_code(.spec_to_code(spec), data, spec$data_name), error = function(e) NULL)
  if (is.null(p)) return(NULL)
  trimmed <- p
  trimmed$data <- data[, intersect(names(data), .used_columns(spec)), drop = FALSE]
  # A test build only: its warnings (rows with NA dropped, ...) were already
  # visible in the preview and would read like an error on exit.
  ok <- tryCatch({ suppressWarnings(ggplot2::ggplot_build(trimmed)); TRUE }, error = function(e) FALSE)
  if (ok) trimmed else p
}

#' @noRd
.plot_to_png <- function(p, width, height) {
  # The PNG file itself as raw bytes: no extra package. The class keeps the
  # console from printing the bytes; writeBin() needs as.vector() to drop it. Preview size at double pixel density, so it looks like the
  # preview but stays sharp.
  f <- tempfile(fileext = ".png")
  on.exit(unlink(f))
  grDevices::png(f, width = width * 2, height = height * 2, res = 144)
  suppressWarnings(print(p))
  grDevices::dev.off()
  structure(readBin(f, "raw", file.size(f)), class = "graphdesignR_png",
            width = width * 2, height = height * 2)
}

#' Print a plot returned as PNG
#'
#' Shows what the PNG returned by \code{graphdesignR()} holds and how to save
#' it, instead of printing its bytes.
#'
#' @param x Object of class \code{graphdesignR_png}.
#' @param ... Ignored.
#' @return \code{x}, invisibly.
#' @export
print.graphdesignR_png <- function(x, ...) {
  cat(sprintf("PNG image, %d x %d px, %.0f KB.\nSave it with writeBin(as.vector(p), \"plot.png\"), p being this object.\n",
              attr(x, "width"), attr(x, "height"), length(x) / 1024))
  invisible(x)
}

#' @noRd
.used_columns <- function(spec) {
  # Spec mappings and facets hold plain column names (codegen backticks
  # them), so the names themselves are the columns.
  vals <- c(unlist(spec$mapping), unlist(lapply(spec$layers, `[[`, "mapping")),
            unlist(spec$facet[c("var", "rows", "cols")]))
  unique(vals[!is.na(vals) & nzchar(vals)])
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
    # Undo can switch the data back; the picker then only follows the spec.
    if (identical(input$dataset, s$data_name)) return()
    s$data_name <- input$dataset
    s$mapping   <- .default_mapping(datasets[[input$dataset]])
    s$layers    <- lapply(s$layers, function(l) { l$mapping <- list(); l })
    s$facet     <- .new_spec()$facet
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
    error = function(e) {
      mapped <- unlist(lapply(c(list(spec$mapping), lapply(spec$layers, `[[`, "mapping")),
                              function(m) names(.drop_empty(m))))
      shiny::validate(shiny::need(FALSE, .explain_error(conditionMessage(e), mapped)))
    }
  )
}

#' @noRd
.clamp_px <- function(value, fallback) {
  # numericInput yields NA while the field is being edited.
  if (is.null(value) || is.na(value)) return(fallback)
  min(max(value, 100), 3000)
}

# nolint end
