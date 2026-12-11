# graphdesignR app shell - sidebar controls, plot preview and code panel
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# App Shell Builder                                                            #
# ---------------------------------------------------------------------------- #
# bslib page with tabbed sidebar, plot card and collapsible code drawer        #
# ============================================================================ #

#' @noRd
.build_app_ui <- function(datasets, picker, spec = .init_spec(names(datasets)[1], datasets[[1]])) {
  # Every control starts from the spec, so an imported plot shows its own
  # settings instead of the defaults.
  secs <- .section_contents(spec, datasets[[spec$data_name]])
  bslib::page_sidebar(
    title   = "graphdesignR",
    # 25% of the window at start; .app_js() raises it once to the 300px the
    # five tabs need (validateCssUnit rejects max() here). After that the
    # user drags it, so nothing may pin the width.
    sidebar = bslib::sidebar(
      width = "25vw",
      if (picker) shiny::selectInput("dataset", .with_tip("Dataset", "dataset"),
                                     choices = names(datasets)),
      # Five menus in the order people work: what the plot shows, how groups
      # differ, how values are read, what is written around it, how it looks.
      # Each menu holds module slots (gd-sec-<module>) that restore() refills;
      # slots are named by module, so a module can move between menus freely.
      bslib::navset_underline(
        id = "sections",
        .section("Chart", "chart-simple", "What should the plot show?",
                 # Shown from two layers on; the server keeps choices and
                 # visibility in step with the layer stack.
                 shiny::div(
                   id = "gd-active-layer", class = if (length(spec$layers) < 2) "d-none",
                   shiny::selectInput("active_layer", .with_tip("Active layer", "layer.active"),
                                      choices = .layer_choices(spec))
                 ),
                 .mod_layer_ui("layer"), .slot("Aes", secs), .slot("Facet", secs)),
        .section("Colours", "palette", "How are groups told apart?", .slot("Legend", secs)),
        .section("Axes", "ruler-combined", "How are the values read?", .slot("Scales", secs)),
        .section("Text", "font", "What is written above and below?", .slot("Labels", secs)),
        .section("Style", "brush", "How does the plot look?", .slot("Theme", secs))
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
.section_contents <- function(spec, data) {
  # Built from a spec at start and again after undo or loading a variant;
  # the layer stack rebuilds itself and is not listed here.
  list(
    Aes    = .mod_aes_ui("aes", data, spec),
    Facet  = .mod_facet_ui("facet", data, spec$facet),
    Scales = .mod_scales_ui("scales", spec$scales, spec$coord),
    Theme  = .mod_theme_ui("theme", spec$theme),
    Labels = .mod_labels_ui("labels", spec$labs, spec$label_style),
    Legend = .mod_legend_ui("legend", spec)
  )
}

#' @noRd
.section <- function(title, icon, question, ...) {
  # value keeps the plain title so the tab id stays "Chart" although the
  # visible title is an icon plus a tooltip-wrapped tag. The question under
  # the title says what the menu answers, for people who do not know ggplot2.
  bslib::nav_panel(
    shiny::span(class = "gd-tab", shiny::icon(icon),
                .with_tip(title, paste0("section.", title), placement = "bottom")),
    shiny::div(class = "gd-tab-head", if (title == "Colours") "Colours & legend" else title),
    shiny::div(class = "gd-tab-sub", question),
    ...,
    value = title
  )
}

#' @noRd
.slot <- function(name, secs) {
  # The div restore() empties and refills with a rebuilt module UI.
  shiny::div(id = paste0("gd-sec-", name), secs[[name]])
}

#' @noRd
.build_plot_card <- function() {
  # Fixed pixel size instead of responsive: font sizes only look realistic
  # when the preview matches the size the plot will be exported at.
  # Borderless: the plot itself is the content, a frame only adds noise.
  bslib::card(
    full_screen = TRUE,
    class       = "border-0 shadow-none bg-transparent",
    bslib::card_header(
      class = "d-flex align-items-center gap-1 border-0 bg-transparent",
      .icon_button("undo", shiny::icon("rotate-left"), "history.undo"),
      .icon_button("redo", shiny::icon("rotate-right"), "history.redo"),
      shiny::div(class = "gd-sep"),
      # Plot size sits with the plot it sizes; it changes how every other
      # setting looks, so it stays visible whatever menu is open.
      shiny::div(
        class = "gd-size-bar d-flex align-items-center gap-1",
        .with_tip("Size", "plot.size", placement = "bottom"),
        shiny::numericInput("plot_w", NULL, value = 700, min = 100, max = 3000, step = 50),
        "\u00d7",
        shiny::numericInput("plot_h", NULL, value = 450, min = 100, max = 3000, step = 50),
        "px"
      ),
      shiny::div(class = "flex-grow-1"),
      .with_tip(shiny::actionButton("save_variant", shiny::tagList(shiny::icon("bookmark"), "Save variant"),
                                    class = "btn-sm btn-outline-secondary"), "variant.save"),
      .with_tip(shiny::actionButton("compare", shiny::tagList(shiny::icon("table-cells-large"), "Compare",
                                                              shiny::textOutput("variant_count", inline = TRUE)),
                                    class = "btn-sm btn-outline-secondary"), "variant.compare")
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

  /* tabs: icon above the name, all five share the sidebar width */
  .sidebar .nav-underline { flex-wrap: nowrap; gap: 0; margin: 0 -0.5rem 0.75rem;
                            border-bottom: 1px solid var(--bs-border-color); }
  .sidebar .nav-underline .nav-item { flex: 1 1 0; min-width: 0; }
  .sidebar .nav-underline .nav-link { padding: 0.4rem 0.1rem; color: var(--bs-secondary-color); }
  .sidebar .nav-underline .nav-link.active { color: var(--bs-primary); }
  .gd-tab { display: flex; flex-direction: column; align-items: center; gap: 0.2rem;
            font-size: 0.75rem; white-space: nowrap; }
  .gd-tab i { font-size: 18px; }
  .gd-tab { font-size: 12px; }
  .gd-tab-head { font-size: 18px; font-weight: 600; line-height: 1.3; }
  .gd-tab-sub { font-size: 13px; color: var(--bs-secondary-color); margin-bottom: 0.75rem; }
  /* plot size in the toolbar: compact number fields */
  .gd-size-bar { font-size: 0.85rem; color: var(--bs-secondary-color); }
  .gd-size-bar .form-group { margin-bottom: 0; width: auto; }
  .gd-size-bar input { width: 5rem; height: 30px; padding: 0.15rem 0.4rem; font-size: 0.85rem; }
  /* small caps headings that split a tab into groups (Colours, x axis, ...) */
  .gd-group { font-size: 0.75rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.04em;
              color: var(--bs-secondary-color); margin: 1rem 0 0.4rem;
              padding-bottom: 0.2rem; border-bottom: 1px solid var(--bs-border-color); }
  .gd-swatch { display: inline-flex; vertical-align: middle; margin-right: 0.45rem; }
  .gd-swatch i { display: inline-block; width: 0.7rem; height: 0.85rem; }

  .gd-code-bar-head { min-height: var(--gd-footer-h); }

  .gd-step { width: 1.9rem; padding-left: 0; padding-right: 0; line-height: 1.2; }
  .gd-slider .form-group { margin-bottom: 0; }
  .gd-slider { margin-bottom: 1rem; }
  .gd-tip { cursor: help; }
  /* required badge next to a label: stays when filled (grey), red while empty */
  .gd-req-badge { margin-left: 0.4rem; font-size: 0.7rem; font-weight: 500;
                  color: var(--bs-secondary-color); }
  .gd-req-badge:empty { display: none; }
  .gd-req-missing, .gd-need:has(input:invalid) .gd-req-badge { color: var(--bs-danger); }
  .gd-missing .selectize-input, .gd-need input:invalid { border-color: var(--bs-danger); }
  #gd-geom-preview {
    display: none; position: fixed; z-index: 2000; width: 220px; pointer-events: none;
    background: var(--bs-body-bg); border: 1px solid var(--bs-border-color);
    border-radius: var(--bs-border-radius); box-shadow: var(--bs-box-shadow);
  }
  /* notifications sit above the code bar instead of covering Copy */
  #shiny-notification-panel { bottom: calc(var(--gd-footer-h) + 1rem); }
  /* labels: one row per label, separated by thin lines */
  .gd-lab { border-bottom: 1px solid var(--bs-border-color); padding: 0.75rem 0; }
  .gd-lab:last-child { border-bottom: 0; }
  .gd-lab-cap { font-weight: 600; }
  .gd-lab-preview { font-size: 0.8rem; color: var(--bs-secondary-color);
                    white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  .gd-lab-grid { display: grid; grid-template-columns: 6.5rem 1fr; align-items: center;
                 row-gap: 0.5rem; margin-top: 0.4rem; }
  .gd-lab-grid > .gd-lab-key { font-size: 0.85rem; color: var(--bs-secondary-color); }
  .gd-lab-grid > div { display: flex; align-items: center; gap: 0.25rem; }
  .gd-lab-grid .form-group { margin-bottom: 0; width: 100%; }
  /* legend cards while nothing creates a legend: visible but inert */
  .gd-disabled { opacity: 0.45; pointer-events: none; }
  /* the active layer's card, marked by a bar on its left edge */
  .gd-lab.gd-active { border-left: 3px solid var(--bs-primary); padding-left: 0.6rem; }
  .gd-disabled .collapse { display: none; }
  /* label style toolbar: groups of icon buttons split by thin lines */
  .gd-toolbar { display: flex; align-items: center; gap: 0.15rem; margin-top: 0.5rem; }
  .gd-toolbar .form-group { margin-bottom: 0; width: 100%; }
  .gd-sep { width: 1px; align-self: stretch; margin: 0.2rem 0.35rem; background: var(--bs-border-color); }
  .gd-lab:has(.collapse.show) .gd-lab-preview,
  .gd-lab:has(.collapsing) .gd-lab-preview { display: none; }
  .gd-min0 { min-width: 0; }
  .gd-icon-btn {
    border: 0; background: transparent; padding: 0.2rem 0.32rem; line-height: 1.2;
    color: var(--bs-secondary-color); border-radius: var(--bs-border-radius-sm);
  }
  .gd-icon-btn:hover { color: var(--bs-body-color); background: var(--bs-tertiary-bg); }
  .gd-icon-btn.active { color: var(--bs-primary); background: var(--bs-primary-bg-subtle); }
  .gd-icon-btn.disabled { opacity: 0.35; pointer-events: none; }
  .gd-variant { border: 1px solid var(--bs-border-color); border-radius: var(--bs-border-radius);
                padding: 0.5rem; }
  .gd-chevron i { transition: transform 0.2s; }
  .gd-chevron[aria-expanded='true'] i { transform: rotate(180deg); }
  .gd-eye-off { display: none; }
  .gd-lab.gd-hidden .gd-eye-on { display: none; }
  .gd-lab.gd-hidden .gd-eye-off { display: inline-block; }
  .gd-lab.gd-hidden .gd-lab-preview { color: var(--bs-secondary-color); }
  .gd-lab-input .form-group { margin-bottom: 0.3rem; }
  .gd-lab-input input {
    border: 0; border-bottom: 2px solid var(--bs-primary); border-radius: 0;
    padding-left: 0; font-size: 1.05rem; box-shadow: none !important;
  }
  .gd-size { min-width: 3rem; text-align: center; font-size: 0.9rem; }
  .gd-dot {
    width: 1.15rem; height: 1.15rem; padding: 0; border: 1px solid var(--bs-border-color);
    border-radius: 50%; cursor: pointer; background: none; margin-right: 0.35rem;
  }
  .gd-dot::-webkit-color-swatch-wrapper { padding: 0; }
  .gd-dot::-webkit-color-swatch { border: 0; border-radius: 50%; }
  .gd-dot::-moz-color-swatch { border: 0; border-radius: 50%; }

  @media (min-width: 576px) {
    /* drag handle just right of the sidebar border, not on its scrollbar */
    .bslib-sidebar-layout > .bslib-sidebar-resize-handle { left: 0 !important; }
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
