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
    # 25% of the window by default (User 2026-12-11), following window
    # resizes; once the user drags the edge, bslib keeps that width.
    sidebar = bslib::sidebar(
      width = "25vw",
      # Always shown, no collapse button (User 2026-12-12).
      open = "always",
      if (picker) shiny::selectInput("dataset", .with_tip("Dataset", "dataset"),
                                     choices = .dataset_choices(names(datasets))),
      # Six menus in the order people work: which layers, what the chosen
      # layer shows, how groups differ, how values are read, what is written
      # around it, how it looks.
      # Each menu holds module slots (gd-sec-<module>) that restore() refills;
      # slots are named by module, so a module can move between menus freely.
      bslib::navset_underline(
        id = "sections",
        .section("Layer", "layer-group", .mod_layers_ui("layers")),
        .section("Geom", "shapes", .mod_layer_ui("layer")),
        .section("Colours", "palette", .slot("Colours", secs)),
        .section("Axes", "ruler-combined", .slot("Axes", secs), .slot("Facet", secs)),
        .section("Text", "font", .slot("Text", secs)),
        .section("Style", "brush", .mod_style_ui("style", secs))
      )
    ),
    # HTML() is required: tags$style() escapes ">" to "&gt;", which silently
    # breaks every child-combinator selector in the stylesheet.
    shiny::tags$head(shiny::tags$style(shiny::HTML(.app_css())),
                     shiny::tags$script(shiny::HTML(.app_js()))),
    .build_plot_card(),
    .build_code_drawer(),
    # Hover box for column descriptions: at page level, because a box inside
    # one menu would be hidden together with that menu.
    shiny::div(id = "gd-col-desc", role = "tooltip")
  )
}

#' @noRd
.section_contents <- function(spec, data) {
  # Built from a spec at start and again after undo or loading a variant;
  # the layer stack rebuilds itself and is not listed here.
  list(
    Facet  = .mod_facet_ui("facet", data, spec$facet),
    Axes   = .mod_axes_ui("axes", spec),
    Style  = .mod_style_presets_ui("style", spec$theme),
    Text   = .mod_text_ui("text", spec),
    Colours = .mod_colours_ui("colours", data, spec)
  )
}

#' @noRd
.section <- function(title, icon, ...) {
  # value keeps the plain title so the tab id stays "Geom" although the
  # visible title is an icon plus the name.
  bslib::nav_panel(
    shiny::span(class = "gd-tab", shiny::icon(icon), title),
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
      shiny::div(class = "gd-sep"),
      # The layer Geom and Colours edit; Axes, Text and Style act on the
      # whole plot, so there it is greyed out (app script).
      shiny::div(id = "gd-lpick", class = "gd-lpick", shiny::uiOutput("layer_pick_ui")),
      shiny::div(class = "flex-grow-1"),
      shiny::actionButton("save_variant", shiny::tagList(shiny::icon("bookmark"), "Save variant"),
                          class = "btn-sm btn-outline-secondary"),
      shiny::actionButton("compare", shiny::tagList(shiny::icon("table-cells-large"), "Compare",
                                                    shiny::textOutput("variant_count", inline = TRUE)),
                          class = "btn-sm btn-outline-secondary")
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
  shiny::div(
    class = "gd-code-bar position-sticky bottom-0 bg-body border-top shadow-sm",
    style = "z-index: 10;",
    shiny::div(
      class = "gd-code-bar-head d-flex w-100 justify-content-between align-items-center px-2",
      shiny::tags$button(type = "button", class = "btn btn-sm btn-link text-decoration-none",
                         `data-bs-toggle` = "collapse", `data-bs-target` = "#code_drawer",
                         `aria-expanded` = "false", `aria-controls` = "code_drawer",
                         "\u25B4 Code and console-errors",
                         # Count of ggplot2 warnings, so they are noticed while the drawer is shut.
                         shiny::uiOutput("warn_count", inline = TRUE)),
      # Closes the app; graphdesignR() returns the plot (p <- graphdesignR()),
      # as a ggplot or as a PNG image.
      shiny::div(
        class = "d-flex gap-1 align-items-center",
        shiny::span(class = "gd-hint me-1", "Save and Exit as"),
        shiny::actionButton("done", "ggplot", class = "btn-sm btn-primary"),
        shiny::actionButton("done_png", "PNG", class = "btn-sm btn-outline-primary"),
        shiny::actionButton("done_svg", "SVG", class = "btn-sm btn-outline-primary")
      )
    ),
    # Absolute above the bar: opening overlays the preview instead of
    # shrinking it, so the plot never jumps while code is being read.
    shiny::div(
      id    = "code_drawer",
      class = "collapse position-absolute start-0 end-0 bg-body border-top shadow",
      style = "bottom: 100%;",
      shiny::div(class = "p-2", style = "max-height: 40vh; overflow: auto;",
                 shiny::verbatimTextOutput("code"),
                 shiny::uiOutput("plot_warnings"))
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
  # Footer row height of the code bar along the bottom edge.
  "
  :root { --gd-footer-h: 2.75rem; }

  /* tabs: icon above the name, all six share the sidebar width */
  .sidebar .nav-underline { flex-wrap: nowrap; gap: 0; margin: 0 -0.5rem 0.75rem;
                            border-bottom: 1px solid var(--bs-border-color); }
  .sidebar .nav-underline .nav-item { flex: 1 1 0; min-width: 0; }
  .sidebar .nav-underline .nav-link { padding: 0.4rem 0.1rem; color: var(--bs-secondary-color); }
  .sidebar .nav-underline .nav-link.active { color: var(--bs-primary); }
  .gd-tab { display: flex; flex-direction: column; align-items: center; gap: 0.2rem;
            font-size: 0.75rem; white-space: nowrap; }
  .gd-tab i { font-size: 18px; }
  .gd-tab { font-size: 12px; }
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
  #gd-geom-preview, #gd-col-desc {
    display: none; position: fixed; z-index: 2000; width: 220px; pointer-events: none;
    background: var(--bs-body-bg); border: 1px solid var(--bs-border-color);
    border-radius: var(--bs-border-radius); box-shadow: var(--bs-box-shadow);
  }
  #gd-col-desc { padding: 0.4rem 0.6rem; font-size: 13px; }
  /* the empty choice ((none), Automatic) lines up with the other options */
  .selectize-dropdown .option[data-value=\"\"] { text-align: left; }
  /* notifications sit above the code bar instead of covering Save and Exit */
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
  /* collapsible cards (layers, later axes): no frame, a light dotted line
     between neighbours; head with summary */
  .gd-card + .gd-card { border-top: 1px dotted #ced4da; }
  .gd-card:last-child { margin-bottom: 0.75rem; }
  .gd-card-head { display: flex; align-items: center; gap: 0.15rem; padding: 0.6rem 0; }
  .gd-card-toggle { display: flex; align-items: center; gap: 0.6rem; flex: 1 1 auto; min-width: 0;
                    cursor: pointer; }
  .gd-card-title { font-weight: 600; font-size: 15px; }
  .gd-card-sum { font-size: 13px; color: var(--bs-secondary-color);
                 white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  /* geom list 30% taller than selectize's 200px, many types to scan */
  .gd-geom .selectize-dropdown-content { max-height: 260px; }
  .gd-thumb-xs { width: 36px; height: 25px; object-fit: cover; margin-right: 0.5rem;
                 border: 1px solid #dee2e6; border-radius: 3px; vertical-align: middle; }
  .gd-thumb-sm { width: 48px; height: 33px; object-fit: cover; border: 1px solid #dee2e6;
                 border-radius: 4px; flex: none; }
  .gd-card:has(> .collapse.show) .gd-card-closed,
  .gd-card:has(> .collapse.show) .gd-thumb-sm,
  .gd-card:has(> .collapsing) .gd-card-closed,
  .gd-card:has(> .collapsing) .gd-thumb-sm { display: none; }
  .gd-card-body { padding: 0 0 0.75rem; }
  .gd-hint { font-size: 13px; color: var(--bs-secondary-color); font-weight: 400; }
  .gd-under { margin: -0.6rem 0 0.75rem; }
  /* columns: label left, select right */
  .gd-col-row { display: grid; grid-template-columns: 5.5rem minmax(0, 1fr); align-items: center;
                column-gap: 0.5rem; margin-bottom: 0.5rem; }
  .gd-col-row > label { margin: 0; line-height: 1.2; }
  .gd-col-row .form-group { margin-bottom: 0; min-width: 0; }
  /* long entries such as (same as layer 1: displ) end in an ellipsis */
  .gd-col-row .selectize-input { display: flex; flex-wrap: nowrap; align-items: center; overflow: hidden;
                                 padding-right: 2rem; }
  .gd-col-row .selectize-input > .item { flex: 0 1 auto; min-width: 0; overflow: hidden;
                                         text-overflow: ellipsis; white-space: nowrap; }
  .gd-col-row .gd-req-badge { display: block; margin-left: 0; }
  .gd-cols { margin-bottom: 0.75rem; }
  /* More options: quiet link that folds rare settings away */
  .gd-strong .control-label { font-weight: 600; }
  .gd-swatch-in { width: 3rem; height: 2rem; padding: 0.1rem; border: 1px solid #b8bec4;
                  border-radius: 6px; background: none; cursor: pointer; }
  /* segmented switch: radio buttons drawn as equal buttons in one frame */
  .gd-seg .shiny-options-group { display: flex; flex-wrap: nowrap; gap: 0; border: 1px solid #b8bec4;
                                 border-radius: 6px; overflow: hidden; }
  .gd-seg .shiny-options-group > label { flex: 1 1 0; min-width: 0; margin: 0; padding: 0 !important;
                                         text-align: center; cursor: pointer; }
  .gd-seg .shiny-options-group > label + label { border-left: 1px solid #b8bec4; }
  .gd-seg .shiny-options-group > label > span { display: block; padding: 0.35rem 0.1rem; font-size: 13px;
                                                overflow: hidden; text-overflow: ellipsis; }
  .gd-seg .shiny-options-group > label:has(input:checked) { background: var(--bs-primary); color: #fff; }
  .gd-seg input, .gd-tiles input { position: absolute !important; opacity: 0; pointer-events: none;
                                   margin: 0 !important; width: 1px; height: 1px; }
  /* tile picker: two columns, chosen tile framed in the primary colour */
  .gd-tiles .shiny-options-group { display: grid; grid-template-columns: 1fr 1fr; gap: 0.5rem; }
  .gd-tiles .shiny-options-group > .radio { margin: 0; }
  .gd-tiles .shiny-options-group > .radio > label { display: block; border: 1px solid #dee2e6;
                                                    border-radius: 8px; padding: 0.4rem; margin: 0;
                                                    cursor: pointer; }
  .gd-tiles .shiny-options-group > .radio > label:has(input:checked) {
    border: 2px solid var(--bs-primary); padding: calc(0.4rem - 1px); }
  .gd-tiles .shiny-options-group > .radio > label > span { display: block; }
  .gd-strip { display: flex; height: 14px; border-radius: 3px; overflow: hidden; margin-bottom: 0.25rem; }
  .gd-strip i { flex: 1 1 0; }
  .gd-tile-name { font-size: 13px; }
  /* Style: sub-tab switch (grey track, white active tab) */
  .gd-subtabs .shiny-options-group { display: flex; gap: 0; background: #f1f3f5; border-radius: 8px; padding: 3px; }
  .gd-subtabs .shiny-options-group > label { flex: 1 1 0; margin: 0; padding: 0 !important; text-align: center;
                                             cursor: pointer; }
  .gd-subtabs .shiny-options-group > label > span { display: block; padding: 0.3rem; border-radius: 6px;
                                                    font-size: 13px; color: var(--bs-secondary-color); }
  .gd-subtabs .shiny-options-group > label:has(input:checked) > span {
    background: #fff; color: var(--bs-body-color); font-weight: 600; box-shadow: 0 1px 2px rgba(0,0,0,0.15); }
  .gd-subtabs input { position: absolute !important; opacity: 0; pointer-events: none; width: 1px; height: 1px; }
  /* preset tiles: sketch of the theme */
  .gd-mini { height: 64px; padding: 6px; border-radius: 4px; margin-bottom: 0.25rem; }
  .gd-mini-panel { position: relative; height: 100%; }
  .gd-mini-panel i { position: absolute; width: 6px; height: 6px; border-radius: 50%; }
  /* custom rows: name | show | colour | width or size */
  .gd-custom-row { display: grid; grid-template-columns: minmax(0, 1fr) 1.5rem 3rem 4.5rem; align-items: center;
                   column-gap: 0.5rem; margin-bottom: 0.35rem; font-size: 14px;
                   min-height: 2.375rem; }  /* every row as tall as one with a number field */
  .gd-custom-row .form-group, .gd-custom-row .checkbox { margin: 0; }
  .gd-custom-row .gd-swatch-in { width: 2.5rem; height: 1.6rem; }
  /* no grey fade while a sidebar part redraws: controls stay as they are (User 2026-12-11) */
  .sidebar .recalculating { opacity: 1 !important; transition: none !important; }
  /* colour fields: only the colour itself, no frame around it (User 2026-12-11) */
  /* faint shadow: invisible on dark colours, keeps white visible on white */
  .gd-swatch-in { border: none; padding: 0; border-radius: 4px;
                  box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.08), 0 1px 3px rgba(0, 0, 0, 0.25); }
  .gd-swatch-in::-webkit-color-swatch-wrapper { padding: 0; }
  .gd-swatch-in::-webkit-color-swatch { border: none; border-radius: 4px; }
  .gd-swatch-in::-moz-color-swatch { border: none; border-radius: 4px; }
  /* legend entry names: colour dot, original value, new name */
  .gd-entry { display: grid; grid-template-columns: 0.75rem 3.5rem minmax(0, 1fr); align-items: center;
              column-gap: 0.4rem; margin-bottom: 0.35rem; }
  .gd-entry .form-group { margin-bottom: 0; }
  .gd-entry-dot { width: 0.7rem; height: 0.7rem; border-radius: 50%; }
  .gd-entry-val { font-size: 13px; color: var(--bs-secondary-color); overflow: hidden; text-overflow: ellipsis; }
  /* axis range: two number fields with the word to between, on one line */
  .gd-range { display: flex; align-items: center; gap: 0.5rem; margin-bottom: 0.75rem; }
  .gd-range .form-group { margin-bottom: 0; flex: 1 1 0; }
  .gd-more { margin-bottom: 0.75rem; }
  /* info box: light blue note at the end of a menu */
  .gd-warn { background: #fff8e1; }
  .gd-info { background: #eef6fb; border-radius: 8px; padding: 0.6rem 0.75rem; font-size: 13px;
             color: var(--bs-secondary-color); margin: 1rem 0; }
  .gd-num { width: 5rem; }
  .gd-num .form-group { margin-bottom: 0; }
  .gd-more-link { border: 0; background: none; padding: 0; color: var(--bs-primary);
                  text-align: left; font-size: 15px; }
  .gd-more-arrow { display: inline-block; margin-right: 0.35rem; transition: transform 0.2s; }
  .gd-more-link[aria-expanded='true'] .gd-more-arrow { transform: rotate(90deg); }
  .gd-add { border: 1px dashed #b8bec4; background: transparent; border-radius: 8px;
            color: var(--bs-primary); padding: 0.5rem; }
  .gd-add:hover { background: var(--bs-tertiary-bg); }
  .gd-disabled .collapse { display: none; }
  /* label style toolbar: groups of icon buttons split by thin lines */
  .gd-toolbar { display: flex; align-items: center; gap: 0.15rem; margin-top: 0.5rem; }
  .gd-toolbar .form-group { margin-bottom: 0; width: 100%; }
  /* style toolbar block: invisible gap to the field it styles */
  .gd-style { margin-bottom: 0.5rem; }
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
  /* layer list: one row per layer, chosen row framed, hidden row faded */
  .gd-lrow { display: flex; align-items: center; gap: 0.4rem; padding: 0.4rem 0.35rem; margin-bottom: 0.35rem;
             border: 1px solid var(--bs-border-color); border-radius: 8px; cursor: pointer; background: var(--bs-body-bg); }
  .gd-lrow.gd-chosen { border: 2px solid var(--bs-primary); padding: calc(0.4rem - 1px) calc(0.35rem - 1px); }
  .gd-lrow.gd-off .gd-thumb-sm, .gd-lrow.gd-off .gd-lname, .gd-lrow.gd-off .gd-card-sum { opacity: 0.45; }
  .gd-lrow.gd-drop-up { box-shadow: 0 -3px 0 var(--bs-primary); }
  .gd-lrow.gd-drop-down { box-shadow: 0 3px 0 var(--bs-primary); }
  .gd-lrow.gd-dragging { opacity: 0.4; }
  .gd-grip { color: var(--bs-secondary-color); cursor: grab; padding: 0 0.1rem; }
  .gd-lname { width: 100%; border: 0; border-bottom: 1px solid transparent; background: transparent;
              font-weight: 600; font-size: 15px; padding: 0; }
  .gd-lname:hover, .gd-lname:focus { border-bottom-color: var(--bs-primary); outline: none; }
  .gd-lname::placeholder { color: var(--bs-body-color); opacity: 1; }
  /* chosen layer in the plot toolbar */
  .gd-lpick .dropdown-toggle { display: flex; align-items: center; gap: 0.4rem; min-width: 14rem; max-width: 22rem;
                               height: 30px; padding: 0 0.5rem; font-size: 0.85rem; }
  .gd-lpick .dropdown-toggle > span { flex: 1 1 auto; min-width: 0; text-align: left; overflow: hidden;
                                      text-overflow: ellipsis; white-space: nowrap; }
  .gd-lpick .dropdown-item { display: flex; align-items: center; gap: 0.5rem; font-size: 0.85rem; }
  .gd-lpick .gd-thumb-sm { width: 32px; height: 22px; }
  .gd-lpick.gd-disabled { opacity: 0.4; }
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
    /* scrollbar always shown: menus differ in height, and an auto scrollbar
       that comes and goes shifts the whole sidebar sideways on every switch */
    .bslib-sidebar-layout > .sidebar { overflow-y: scroll; }  }
  "
}

#' @noRd
.dataset_choices <- function(nms) {
  # The user's own data first, as its own group, when there is any.
  ex  <- intersect(nms, names(.example_datasets()))
  own <- setdiff(nms, ex)
  if (!length(own)) return(nms)
  list("Your Workspace" = as.list(own), "Examples" = as.list(ex))
}

# nolint end
