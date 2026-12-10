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
    "section.Layers"     = "Choose the geometric object that draws the data and tune how it looks.",
    "section.Aesthetics" = "Map data columns to visual properties such as position, colour or size.",
    "section.Scales"     = "Control how data values become axes, colours and sizes (coming later).",
    "section.Theme"      = "Overall look of the plot: background, fonts, legend and grid lines.",
    "section.Labels"     = "Titles and axis labels, each with its own font styling.",
    "dataset"            = "Example data to try the app with.",
    "geom"               = "Geometric object that represents each observation.",
    "param.size"         = "Size of points or text.",
    "param.alpha"        = "Opacity from 0 (fully transparent) to 1 (solid).",
    "param.shape"        = "Symbol used for each point.",
    "param.linewidth"    = "Thickness of lines.",
    "param.linetype"     = "Pattern of lines: solid, dashed, dotted and so on.",
    "param.width"        = "Bar width relative to the space between bars.",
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
    "aes.label"          = "Column with the text to print; needed by the Text geom.",
    "theme.base"         = "Complete theme that sets the overall look.",
    "theme.base_size"    = "Base font size in points; all text scales with it.",
    "theme.legend"       = "Where the legend is placed, or hide it.",
    "theme.grid"         = "Show or hide the background grid lines.",
    "theme.angle"        = "Rotate the tick labels on the x axis, useful for long category names.",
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
    "style.hidden"       = "Show or hide this label in the plot; the text is kept."
  )
}

#' @noRd
.with_tip <- function(label, key, placement = "right") {
  tip <- .help_texts()[key]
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

  // Show the required-aesthetic stars named in m.on, hide the others.
  // Registered on DOM ready, before Shiny connects and sends the first one.
  $(function() {
    Shiny.addCustomMessageHandler('gd-required', function(m) {
      m.all.forEach(function(id) {
        var el = document.getElementById(id);
        if (el) el.style.display = m.on.indexOf(id) >= 0 ? '' : 'none';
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
