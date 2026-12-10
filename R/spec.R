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
    labs      = list(title = NULL, subtitle = NULL, caption = NULL, x = NULL, y = NULL),
    theme     = list(base = "theme_grey", base_size = 11, args = list()),
    # Per-label font style (size, colour, face, hjust, hidden); kept apart
    # from theme$args so hiding a label does not lose its style.
    label_style = list(),
    facet     = list(type = "none"),
    coord     = list(type = "cartesian"),
    scales    = list()
  )
}

#' @noRd
.new_layer <- function(geom = "point") {
  list(geom = geom, mapping = list(), params = list())
}

# nolint end
