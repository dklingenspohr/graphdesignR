# graphdesignR plot specification - the single source of truth
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Spec Constructor                                                             #
# ---------------------------------------------------------------------------- #
# every field the ui may write to, with the default that generates no code     #
# ============================================================================ #

#' @noRd
.new_spec <- function(data_name = "mtcars") {
  # Every field must exist with a default here — codegen and modules rely on
  # the full shape and never test for missing fields.
  list(
    data_name = data_name,
    mapping   = list(),
    layers    = list(.new_layer()),
    labs      = list(title = NULL, subtitle = NULL, caption = NULL, x = NULL, y = NULL,
                     colour = NULL, fill = NULL, size = NULL, shape = NULL),
    theme     = list(base = "theme_grey", base_size = 11, base_family = "", args = list()),
    # Per-label font style (size, colour, face, hjust, angle, family, hidden);
    # kept apart from theme$args so hiding a label does not lose its style.
    label_style = list(),
    # facet: type none / wrap (var) / grid (rows, cols), scales = "free"...
    facet     = list(type = "none"),
    coord     = list(type = "cartesian"),
    # scales: colour/fill = list(palette = "brewer:Set2", discrete = TRUE),
    # x/y = list(limits, log, breaks, labels)
    scales    = list()
  )
}

#' @noRd
.new_layer <- function(geom = "point") {
  # name only lives in the app: "" shows "Layer 2: Points". A hidden layer is
  # written as geom_blank(): not drawn, but the axes keep its range.
  list(geom = geom, mapping = list(), params = list(), name = "", hidden = FALSE)
}

# nolint end
