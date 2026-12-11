# graphdesignR ui helpers - tooltips, stepped sliders and colour inputs
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Tooltips                                                                     #
# ---------------------------------------------------------------------------- #
# one help text per section and control, shown on hover                        #
# ============================================================================ #

#' @noRd
.help_texts <- function() {
  c(
    "section.Chart"      = "Chart type, the columns it shows and splitting into panels (layers, aes and facets in ggplot2).",
    "section.Colours"    = "Colours by column, palettes and the legend (colour/fill scales and guides in ggplot2).",
    "section.Axes"       = "Titles, ranges, tick marks and their labels per axis (x/y scales and coord in ggplot2).",
    "section.Text"       = "Title, subtitle, caption and the font used for all text (labs and theme in ggplot2).",
    "section.Style"      = "Overall look: backgrounds, grid lines, ready-made designs (theme in ggplot2).",
    "plot.size"          = "Size of the preview in pixels. Text sizes only look realistic at the size you will export.",
    "dataset"            = "Example data to try the app with.",
    "geom"               = "How each observation is drawn: points, bars, lines and so on. Hover a type in the list for an example.",
    "layer.add"          = "Add another layer on top, e.g. points over boxplots or a smooth line over points.",
    "layer.up"           = "Draw this layer earlier, so later layers cover it.",
    "layer.down"         = "Draw this layer later, on top of the earlier ones.",
    "layer.delete"       = "Remove this layer.",
    "param.height"       = "Vertical jitter: how far points are moved up or down at random.",
    "param.size"         = "Size of points or text.",
    "param.alpha"        = "0 % is solid, 100 % invisible; overlapping marks show through.",
    "param.shape"        = "Symbol used for each point.",
    "param.linewidth"    = "Thickness of lines.",
    "param.linetype"     = "Pattern of lines: solid, dashed, dotted and so on.",
    "param.width"        = "Bar width relative to the space between bars; for jitter how far points move sideways.",
    "param.bins"         = "Number of intervals the x range is split into.",
    "param.notch"        = "Notches show a confidence interval around the median.",
    "param.varwidth"     = "Box width proportional to the square root of the group size.",
    "param.trim"         = "Cut the violins at the range of the data.",
    "param.adjust"       = "Multiplies the smoothing bandwidth; higher values give smoother curves.",
    "param.method"       = "Smoothing method; auto picks loess or gam depending on the data size.",
    "param.se"           = "Show the confidence band around the smoothed line.",
    "param.check_overlap" = "Hide text labels that would overlap others.",
    "aes.x"              = "Column shown on the horizontal axis.",
    "aes.y"              = "Column shown on the vertical axis.",
    "aes.colour"         = "Column that sets the colour of points, lines and outlines.",
    "aes.fill"           = "Column that sets the fill colour of bars, boxes and areas.",
    "aes.size"           = "Column that sets the size of points or text.",
    "aes.shape"          = "Column that sets the point symbol; works best with few categories.",
    "aes.group"          = "Column that splits the data into groups, e.g. one line per group.",
    "aes.label"          = "Column with the text to print; needed by text labels.",
    "aes.ymin"           = "Column with the lower end of each bar, range or ribbon.",
    "aes.ymax"           = "Column with the upper end of each bar, range or ribbon.",
    "aes.xmin"           = "Column with the left end of each rectangle or horizontal range.",
    "aes.xmax"           = "Column with the right end of each rectangle or horizontal range.",
    "aes.xend"           = "Column with the x position where each segment ends.",
    "aes.yend"           = "Column with the y position where each segment ends.",
    "aes.z"              = "Column with the height over an x/y grid, drawn as contour lines.",
    "aes.sample"         = "Column whose values are compared with a theoretical distribution.",
    "aes.angle"          = "Column with the direction of each spoke, in radians.",
    "aes.radius"         = "Column with the length of each spoke.",
    "param.yintercept"   = "Height of the horizontal line on the y axis.",
    "param.xintercept"   = "Position of the vertical line on the x axis.",
    "param.slope"        = "Slope of the line; empty means 1.",
    "param.intercept"    = "Where the line crosses the y axis; empty means 0.",
    "theme.base"         = "Complete theme that sets the overall look.",
    "theme.base_size"    = "Base font size in points; all text scales with it.",
    "theme.legend"       = "Where the legend is placed, or hide it.",
    "theme.legend_dir"   = "Stack legend keys vertically or side by side; automatic follows the position.",
    "label.legend"       = "Titles of the colour, fill, size and shape legends; empty keeps the column name.",
    "label.legend_text"  = "Labels next to the legend keys.",
    "legend.placement"   = "Where the legend sits and whether its keys stack or run side by side.",
    "theme.grid"         = "Background grid lines: all, only the major ones at the labelled ticks, or none.",
    "theme.family"       = "Font family for all text; type a name to use another installed font.",
    "theme.panel_bg"     = "Background behind the data area.",
    "theme.plot_bg"      = "Background of the whole plot, including titles and legend.",
    "facet.type"         = "Wrap fills rows of panels; side by side and stacked keep panels in one row or column.",
    "facet.by2"          = "A second column for the other direction: a grid of panels, one per combination.",
    "facet.var"          = "Column whose values each get their own panel.",
    "facet.rows"         = "Column whose values become rows of panels.",
    "facet.cols"         = "Column whose values become columns of panels.",
    "facet.scales"       = "Shared axes make panels comparable; free axes fit each panel's own range.",
    "scale.colour"       = "Colour palette for the column mapped to colour.",
    "scale.fill"         = "Colour palette for the column mapped to fill.",
    "scale.limits"       = "Lowest and highest value on the axis; empty keeps the data range. Data outside is dropped.",
    "scale.log"          = "Logarithmic axis (base 10) for values that span several orders of magnitude.",
    "scale.breaks"       = "One tick per line: a value, optionally followed by = and its label, e.g. 1 = Low.",
    "coord"              = "Flip swaps the x and y axes; polar wraps the plot into a circle.",
    "label.x_ticks"      = "The values printed along the horizontal axis.",
    "label.y_ticks"      = "The values printed along the vertical axis.",
    "label.title"        = "Main title above the plot.",
    "label.subtitle"     = "Smaller second line below the title.",
    "label.caption"      = "Note below the plot, e.g. the data source.",
    "label.x"            = "Title of the horizontal axis; empty keeps the column name.",
    "label.y"            = "Title of the vertical axis; empty keeps the column name.",
    "style.size"         = "Font size in points; grey means the theme default.",
    "style.colour"       = "Text colour; double-click the dot to return to the theme default.",
    "style.bold"         = "Bold text.",
    "style.italic"       = "Italic text.",
    "style.left"         = "Align left.",
    "style.center"       = "Align centre.",
    "style.right"        = "Align right.",
    "style.hidden"       = "Show or hide this label in the plot; the text is kept.",
    "style.angle"        = "Rotate the text in steps of 15 degrees.",
    "history.undo"       = "Undo the last change.",
    "history.redo"       = "Redo the change you just undid.",
    "variant.save"       = "Keep the current design as a variant to compare later (up to four).",
    "variant.compare"    = "Show the saved variants side by side and continue from one of them.",
    "variant.delete"     = "Remove this variant."
  )
}

#' @noRd
.with_tip <- function(label, key, placement = "right", gg = NULL) {
  # The screen says it in everyday words; gg names the ggplot2 term in the
  # tooltip, so people can find it in the code and in ggplot2's docs.
  tip <- .help_texts()[key]
  if (!is.null(gg)) tip <- paste0(if (!is.na(tip)) paste0(tip, " "), "In ggplot2: ", gg, ".")
  if (is.na(tip)) return(label)
  bslib::tooltip(shiny::span(label, class = "gd-tip"), unname(tip), placement = placement)
}

# ============================================================================ #
# Stepped Slider                                                               #
# ---------------------------------------------------------------------------- #
# slider framed by minus and plus buttons for precise single steps             #
# ============================================================================ #

#' @noRd
.slider_steps <- function(id, label, min, max, value, step) {
  # The label sits outside the slider so the buttons align with the track
  # instead of with label plus track.
  shiny::div(
    class = "gd-slider",
    shiny::tags$label(class = "control-label", `for` = id, label),
    shiny::div(
      class = "d-flex align-items-center gap-1",
      .step_button(id, -1L),
      shiny::div(class = "flex-grow-1",
                 shiny::sliderInput(id, NULL, min = min, max = max, value = value,
                                    step = step, width = "100%")),
      .step_button(id, 1L)
    )
  )
}

#' @noRd
.step_button <- function(id, direction) {
  shiny::tags$button(
    type         = "button",
    class        = "btn btn-sm btn-outline-secondary gd-step",
    `aria-label` = if (direction < 0) "Decrease" else "Increase",
    onclick      = sprintf("gdStep('%s', %d)", id, direction),
    if (direction < 0) "\u2212" else "+"
  )
}

# ============================================================================ #
# Toolbar Controls                                                             #
# ---------------------------------------------------------------------------- #
# borderless icon buttons and a round native colour picker                     #
# ============================================================================ #

#' @noRd
.icon_button <- function(id, content, tip_key) {
  # actionButton keeps Shiny's click counter; the tooltip wraps the button so
  # icon-only controls still explain themselves.
  btn <- shiny::actionButton(id, content, class = "gd-icon-btn")
  tip <- .help_texts()[tip_key]
  if (is.na(tip)) btn else bslib::tooltip(btn, unname(tip), placement = "top")
}

#' @noRd
.more_options <- function(id, hint, ...) {
  # Rare settings stay folded away; the grey hint says what is inside, so
  # nobody has to open it to find out.
  shiny::div(
    class = "gd-more",
    shiny::tags$button(type = "button", class = "gd-more-link", `data-bs-toggle` = "collapse",
                       `data-bs-target` = paste0("#", id), `aria-expanded` = "false",
                       `aria-controls` = id, shiny::span(class = "gd-more-arrow", "\u25b8"),
                       "More options", shiny::span(class = "gd-hint", paste0(" \u00b7 ", hint))),
    shiny::div(id = id, class = "collapse", shiny::div(class = "pt-2", ...))
  )
}

#' @noRd
.colour_dot <- function(id) {
  # Native <input type=color> instead of a picker package: no dependency, and
  # Shiny only hears about it once a colour is chosen, so "unset" stays NULL.
  # Double-click resets to the theme default.
  reset_js <- "this.value = '#000000'; Shiny.setInputValue(this.id, '');"
  bslib::tooltip(
    shiny::tags$input(type = "color", id = id, value = "#000000", class = "gd-dot",
                      onchange = "Shiny.setInputValue(this.id, this.value)",
                      ondblclick = reset_js, `aria-label` = "Text colour"),
    unname(.help_texts()["style.colour"]), placement = "top"
  )
}

# ============================================================================ #
# App Script                                                                   #
# ---------------------------------------------------------------------------- #
# client-side code: slider steps, server-driven ui updates, geom previews      #
# ============================================================================ #

#' @noRd
.app_js <- function() {
  # Rounds to the step grid so repeated clicks never drift (0.1 + 0.2 issue),
  # then triggers change so Shiny's slider binding reports the new value.
  "
  function gdStep(id, dir) {
    var el = $(document.getElementById(id));
    var s = el.data('ionRangeSlider');
    if (!s) return;
    var o = s.options;
    var v = Math.round((s.result.from + dir * o.step) / o.step) * o.step;
    v = parseFloat(Math.min(o.max, Math.max(o.min, v)).toFixed(10));
    s.update({from: v});
    el.trigger('change');
  }

  // Palette select: a colour strip before the name (selectize render hook);
  // window.gdPal maps each choice value to its hex colours.
  function gdSwatch(d, esc) {
    var c = (window.gdPal || {})[d.value] || [];
    var s = c.map(function(x) { return '<i style=\"background:' + x + '\"></i>'; }).join('');
    return '<div>' + (s ? '<span class=\"gd-swatch\">' + s + '</span>' : '') + esc(d.label) + '</div>';
  }

  // Required-aesthetic badges: text (empty hides it via CSS) and red while
  // the field is still missing. Registered on DOM ready, before Shiny
  // connects and sends the first one.
  $(function() {
    Shiny.addCustomMessageHandler('gd-required', function(m) {
      m.forEach(function(b) {
        var el = document.getElementById(b.id);
        if (!el) return;
        el.textContent = b.text;
        el.classList.toggle('gd-req-missing', !!b.missing);
      });
    });
    // Server-driven look of toolbar buttons and text fields: toggle classes
    // and set inline styles, so the UI mirrors the spec without re-rendering
    // (re-rendering an input would steal its focus mid-typing).
    Shiny.addCustomMessageHandler('gd-ui', function(m) {
      (m.classes || []).forEach(function(c) {
        var el = document.getElementById(c.id);
        if (el) el.classList.toggle(c.cls, !!c.on);
      });
      (m.css || []).forEach(function(c) {
        var el = document.getElementById(c.id);
        if (el) $(el).css(c.css);
      });
      (m.text || []).forEach(function(t) {
        var el = document.getElementById(t.id);
        if (el) el.textContent = t.text;
      });
    });
  });

  // Geom list: an example plot beside the hovered option, because the names
  // alone (area? col? tile?) are easy to forget. Fixed position so the
  // sidebar's overflow does not clip it; kept inside the window vertically.
  $(document).on('mouseenter', '.gd-geom .selectize-dropdown .option', function() {
    var r = this.getBoundingClientRect(), p = $('#gd-geom-preview');
    p.attr('src', 'gd-www/geoms/' + $(this).attr('data-value') + '.png')
     .css({left: r.right + 8, top: Math.min(r.top, window.innerHeight - 160)}).show();
  });
  $(document).on('mouseleave', '.gd-geom .selectize-dropdown', function() {
    $('#gd-geom-preview').hide();
  });
  $(document).on('change', '.gd-geom select', function() { $('#gd-geom-preview').hide(); });

  "
}

# nolint end
