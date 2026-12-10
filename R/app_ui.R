# graphdesignR app shell - sidebar controls, plot preview and code panel
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# App Shell Builder                                                            #
# ---------------------------------------------------------------------------- #
# bslib page with accordion sidebar, plot card and collapsible code drawer     #
# ============================================================================ #

#' @noRd
.build_app_ui <- function(datasets, picker, spec = .init_spec(names(datasets)[1], datasets[[1]])) {
  # Every control starts from the spec, so an imported plot shows its own
  # settings instead of the defaults.
  data <- datasets[[spec$data_name]]
  bslib::page_sidebar(
    title   = "graphdesignR",
    sidebar = bslib::sidebar(
      width = 320,
      if (picker) shiny::selectInput("dataset", .with_tip("Dataset", "dataset"),
                                     choices = names(datasets)),
      bslib::accordion(
        id   = "sections",
        open = "Layers",
        .section("Layers",     .mod_layer_ui("layer", spec$layers[[1]]$geom)),
        .section("Aesthetics", .mod_aes_ui("aes", data, spec$mapping, spec$layers[[1]]$geom)),
        .section("Scales",     shiny::helpText("Coming in a later version.")),
        .section("Theme",      .mod_theme_ui("theme", spec$theme)),
        .section("Labels",     .mod_labels_ui("labels", spec$labs))
      )
    ),
    # HTML() is required: tags$style() escapes ">" to "&gt;", which silently
    # breaks every child-combinator selector in the stylesheet.
    shiny::tags$head(shiny::tags$style(shiny::HTML(.app_css())),
                     shiny::tags$script(shiny::HTML(.app_js()))),
    .build_plot_card(),
    .build_code_drawer()
  )
}

#' @noRd
.section <- function(title, ...) {
  # value keeps the plain title so open = "Layers" still finds the panel
  # although the visible title is a tooltip-wrapped tag.
  bslib::accordion_panel(.with_tip(title, paste0("section.", title)), ..., value = title)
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

  .gd-step { width: 1.9rem; padding-left: 0; padding-right: 0; line-height: 1.2; }
  .gd-slider .form-group { margin-bottom: 0; }
  .gd-slider { margin-bottom: 1rem; }
  .gd-tip { cursor: help; }
  /* notifications sit above the code bar instead of covering Copy */
  #shiny-notification-panel { bottom: calc(var(--gd-footer-h) + 1rem); }
  .gd-label-group .form-group { margin-bottom: 0.5rem; }
  .gd-label-group .shiny-input-container:last-child { margin-bottom: 0; }
  .gd-style-toggle { font-size: 0.8rem; }
  .gd-style-toggle[aria-expanded='true'] { background-color: var(--bs-secondary-bg); }

  @media (min-width: 576px) {
    /* .sidebar is bslib's scroll container: ending it above the toggle keeps
       panels and scrollbar from running behind the button */
    .bslib-sidebar-layout > .sidebar {
      margin-bottom: var(--gd-footer-h);
    }
    .bslib-sidebar-layout > .collapse-toggle {
      top: auto !important; bottom: 0 !important;
      left: 0 !important; right: auto !important;
      width: var(--_sidebar-width) !important; height: var(--gd-footer-h) !important;
      justify-content: center;
      border-radius: 0 !important;
      border-top: 1px solid var(--bs-border-color) !important;
      background-color: var(--bs-tertiary-bg) !important;
      opacity: 1;
    }
    .bslib-sidebar-layout > .collapse-toggle:hover {
      background-color: var(--bs-secondary-bg) !important;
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

# nolint end
