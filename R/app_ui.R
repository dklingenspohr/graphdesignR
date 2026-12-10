# graphdesignR app shell - sidebar controls, plot preview and code panel
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# App Shell Builder                                                            #
# ---------------------------------------------------------------------------- #
# bslib page with accordion sidebar, plot card and collapsible code drawer     #
# ============================================================================ #

#' @noRd
.build_app_ui <- function(datasets, picker) {
  data    <- datasets[[1]]
  mapping <- .default_mapping(data)
  bslib::page_sidebar(
    title   = "graphdesignR",
    sidebar = bslib::sidebar(
      width = 320,
      if (picker) shiny::selectInput("dataset", "Dataset", choices = names(datasets)),
      bslib::accordion(
        id   = "sections",
        open = "Aesthetics",
        bslib::accordion_panel("Layers", shiny::helpText("Geom controls follow.")),
        bslib::accordion_panel(
          "Aesthetics",
          .column_select("x", "x", data, mapping$x),
          .column_select("y", "y", data, mapping$y)
        ),
        bslib::accordion_panel("Scales", shiny::helpText("Scale controls follow.")),
        bslib::accordion_panel("Theme",  shiny::helpText("Theme controls follow.")),
        bslib::accordion_panel("Labels", shiny::helpText("Label controls follow."))
      )
    ),
    # HTML() is required: tags$style() escapes ">" to "&gt;", which silently
    # breaks every child-combinator selector in the stylesheet.
    shiny::tags$head(shiny::tags$style(shiny::HTML(.app_css()))),
    .build_plot_card(),
    .build_code_drawer()
  )
}

#' @noRd
.build_plot_card <- function() {
  # Fixed pixel size instead of responsive: font sizes only look realistic
  # when the preview matches the size the plot will be exported at.
  bslib::card(
    full_screen = TRUE,
    bslib::card_header(
      shiny::div(
        class = "d-flex gap-3 align-items-center",
        "Preview",
        shiny::numericInput("plot_w", "Width (px)",  value = 700, min = 100, max = 3000,
                            step = 50, width = "130px"),
        shiny::numericInput("plot_h", "Height (px)", value = 450, min = 100, max = 3000,
                            step = 50, width = "130px")
      )
    ),
    # The body fills the card, the plot must not: bslib stretches fill items to
    # the card size, which scales the fixed-size png and blurs it.
    # margin: auto centres in both directions and, unlike justify-content,
    # keeps every edge reachable by scrolling when the plot outgrows the card.
    bslib::card_body(
      class = "d-flex overflow-auto",
      shiny::div(style = "margin: auto;",
                 shiny::plotOutput("plot", width = "auto", height = "auto", fill = FALSE))
    )
  )
}

#' @noRd
.build_code_drawer <- function() {
  # Sticky bar at the bottom of the main area; Bootstrap's own collapse opens
  # the code upwards, so no extra JS or dependency is needed.
  # ponytail: navigator.clipboard needs a secure context; localhost and the
  # RStudio viewer qualify. Add a textarea fallback if a host refuses it.
  copy_js <- "navigator.clipboard.writeText(document.getElementById('code').innerText)"
  shiny::div(
    class = "gd-code-bar position-sticky bottom-0 bg-body border-top shadow-sm",
    style = "z-index: 10;",
    shiny::div(
      class = "gd-code-bar-head d-flex w-100 justify-content-between align-items-center px-2",
      shiny::tags$button(type = "button", class = "btn btn-sm btn-link text-decoration-none",
                         `data-bs-toggle` = "collapse", `data-bs-target` = "#code_drawer",
                         `aria-expanded` = "false", `aria-controls` = "code_drawer",
                         "\u25B4 Code"),
      shiny::tags$button(id = "copy_code", type = "button",
                         class = "btn btn-sm btn-outline-secondary",
                         onclick = copy_js, "Copy")
    ),
    # Absolute above the bar: opening overlays the preview instead of
    # shrinking it, so the plot never jumps while code is being read.
    shiny::div(
      id    = "code_drawer",
      class = "collapse position-absolute start-0 end-0 bg-body border-top shadow",
      style = "bottom: 100%;",
      shiny::div(class = "p-2", style = "max-height: 40vh; overflow: auto;",
                 shiny::verbatimTextOutput("code"))
    )
  )
}

# ============================================================================ #
# App Styles                                                                   #
# ---------------------------------------------------------------------------- #
# css overrides for bslib defaults that do not fit the app layout              #
# ============================================================================ #

#' @noRd
.app_css <- function() {
  # Footer row height shared by the sidebar toggle and the code bar, so both
  # line up as one bar along the bottom edge.
  # Desktop only: below 576px bslib stacks the sidebar and positions the toggle
  # itself; overriding it there would hide the toggle.
  # ponytail: overrides bslib's internal .collapse-toggle rules; re-check after
  # bslib upgrades (written against bslib 0.12.0).
  "
  :root { --gd-footer-h: 2.75rem; }

  .sidebar .accordion, .sidebar .accordion-item {
    --bs-accordion-border-width: 0; border: 0 !important;
  }
  .sidebar .accordion {
    --bs-accordion-active-bg: transparent;
    --bs-accordion-active-color: inherit;
    --bs-accordion-btn-focus-box-shadow: none;
  }
  .sidebar .accordion-button:not(.collapsed) { box-shadow: none; }
  /* keyboard users still need to see where focus is */
  .sidebar .accordion-button:focus-visible {
    outline: 2px solid var(--bs-border-color); outline-offset: -2px;
  }

  .gd-code-bar-head { min-height: var(--gd-footer-h); }

  @media (min-width: 576px) {
    .bslib-sidebar-layout > .sidebar > .sidebar-content {
      padding-bottom: calc(var(--gd-footer-h) + 1rem);
    }
    .bslib-sidebar-layout > .collapse-toggle {
      top: auto !important; bottom: 0 !important;
      left: 0 !important; right: auto !important;
      width: var(--_sidebar-width) !important; height: var(--gd-footer-h) !important;
      justify-content: center;
      border-radius: 0 !important;
      border-top: 1px solid var(--bs-border-color) !important;
      background-color: var(--_sidebar-bg);
    }
    .bslib-sidebar-layout.sidebar-collapsed > .collapse-toggle {
      width: var(--gd-footer-h) !important;
      border-right: 1px solid var(--bs-border-color) !important;
    }
    .bslib-sidebar-layout.sidebar-collapsed .gd-code-bar-head {
      padding-left: calc(var(--gd-footer-h) + 0.5rem) !important;
    }
  }
  "
}

# ============================================================================ #
# Input Helpers                                                                #
# ---------------------------------------------------------------------------- #
# small builders reused across sidebar sections                                #
# ============================================================================ #

#' @noRd
.column_select <- function(id, label, data, selected = NULL) {
  # Empty string is the "not mapped" sentinel - it can never be a column name
  # that survives make.names(), and the server turns it into NULL.
  shiny::selectInput(id, label, choices = .column_choices(data),
                     selected = if (is.null(selected)) "" else selected)
}

#' @noRd
.column_choices <- function(data) {
  c("(none)" = "", names(data))
}

# nolint end
