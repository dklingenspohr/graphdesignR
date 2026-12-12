# graphdesignR tests - spec to code
# Dennis Klingenspohr, 2026

# ============================================================================ #
# Minimal Spec                                                                 #
# ---------------------------------------------------------------------------- #
# the default spec must produce the shortest possible code                     #
# ============================================================================ #

test_that("default spec yields bare ggplot plus geom", {
  expect_identical(.spec_to_code(.new_spec()), "ggplot(mtcars) +\n  geom_point()")
})

test_that("global mapping becomes aes() with bare symbols", {
  spec <- .new_spec()
  spec$mapping <- list(x = "wt", y = "mpg", colour = NULL)
  expect_identical(.spec_to_code(spec),
                   "ggplot(mtcars, aes(x = wt, y = mpg)) +\n  geom_point()")
})

# ============================================================================ #
# Field Types                                                                  #
# ---------------------------------------------------------------------------- #
# each spec field once, including default suppression                          #
# ============================================================================ #

test_that("layer params drop NULL and constant defaults", {
  spec <- .new_spec()
  spec$layers[[1]]$params <- list(size = 3, alpha = NA, na.rm = FALSE, colour = NULL)
  expect_match(.spec_to_code(spec), "geom_point(size = 3)", fixed = TRUE)
})

test_that("layer mapping comes before params", {
  spec <- .new_spec()
  spec$layers[[1]] <- list(geom = "histogram", mapping = list(x = "mpg"),
                           params = list(bins = 20))
  expect_match(.spec_to_code(spec), "geom_histogram(aes(x = mpg), bins = 20)", fixed = TRUE)
})

test_that("labs skip NULL and empty strings", {
  spec <- .new_spec()
  spec$labs$title <- "Fuel use"
  spec$labs$x     <- ""
  expect_match(.spec_to_code(spec), 'labs(title = "Fuel use")', fixed = TRUE)
  expect_no_match(.spec_to_code(spec), "x =", fixed = TRUE)
})

test_that("theme base, size and args appear only when non-default", {
  spec <- .new_spec()
  expect_no_match(.spec_to_code(spec), "theme")
  spec$theme <- list(base = "theme_grey", base_size = 14,
                     args = list(legend.position = "bottom",
                                 axis.text.x = quote(element_text(angle = 45))))
  code <- .spec_to_code(spec)
  expect_match(code, "theme_grey(base_size = 14)", fixed = TRUE)
  expect_match(code, 'theme(legend.position = "bottom", axis.text.x = element_text(angle = 45))',
               fixed = TRUE)
  spec$theme$base_size <- 11
  spec$theme$base      <- "theme_minimal"
  expect_match(.spec_to_code(spec), "theme_minimal()", fixed = TRUE)
})

# ============================================================================ #
# Parse & Eval                                                                 #
# ---------------------------------------------------------------------------- #
# generated code must always run, also with awkward column names               #
# ============================================================================ #

test_that("full spec parses and evaluates to a ggplot", {
  spec <- .new_spec()
  spec$mapping <- list(x = "wt", y = "mpg", colour = "cyl")
  spec$layers[[1]]$params <- list(size = 2)
  spec$labs$title <- "A \"quoted\" title"
  spec$theme$base <- "theme_bw"
  code <- .spec_to_code(spec)
  expect_no_error(parse(text = code))
  expect_s3_class(.eval_code(code, mtcars, "mtcars"), "ggplot")
})

test_that("scales, coord and facets come between layers and labs", {
  spec <- .new_spec()
  spec$mapping <- list(x = "wt", y = "mpg", colour = "cyl", fill = "gear")
  spec$scales  <- list(colour = list(palette = "viridis:magma", discrete = FALSE),
                       fill   = list(palette = "brewer:Set2", discrete = TRUE),
                       x      = list(log = TRUE))
  spec$coord$type <- "polar"
  spec$facet <- list(type = "wrap", var = "am", rows = "gear")
  spec$labs$title <- "T"
  code <- .spec_to_code(spec)
  expect_identical(code, paste(
    "ggplot(mtcars, aes(x = wt, y = mpg, colour = cyl, fill = gear))", "geom_point()",
    'scale_colour_viridis_c(option = "magma")', 'scale_fill_brewer(palette = "Set2")',
    "scale_x_log10()", "coord_polar()", "facet_wrap(~am)", 'labs(title = "T")', sep = " +\n  "))
  spec$facet <- list(type = "grid", var = "am", cols = "gear", scales = "free_x")
  expect_match(.spec_to_code(spec), 'facet_grid(. ~ gear, scales = "free_x")', fixed = TRUE)
  expect_s3_class(.eval_code(.spec_to_code(spec), mtcars, "mtcars"), "ggplot")
})

test_that("non-syntactic column and data names get backticks", {
  df <- data.frame(`miles per gallon` = 1:3, `if` = 3:1, check.names = FALSE)
  spec <- .new_spec("my data")
  spec$mapping <- list(x = "miles per gallon", y = "if")
  code <- .spec_to_code(spec)
  expect_match(code, "ggplot(`my data`, aes(x = `miles per gallon`, y = `if`))", fixed = TRUE)
  p <- .eval_code(code, df, "my data")
  expect_s3_class(p, "ggplot")
  expect_no_error(ggplot2::ggplot_build(p))
})

test_that("a hidden layer keeps the axes as geom_blank()", {
  spec <- .new_spec("mpg")
  spec$mapping <- list(x = "displ", y = "hwy")
  spec$layers <- list(modifyList(.new_layer("point"), list(mapping = list(y = "cty"), hidden = TRUE,
                                                         params = list(colour = "red"))),
                      modifyList(.new_layer("smooth"), list(params = list(method = "lm"))))
  code <- .spec_to_code(spec)
  expect_match(code, "geom_blank(aes(y = cty), show.legend = FALSE)", fixed = TRUE)
  range_y <- function(code) ggplot2::ggplot_build(.eval_code(code, ggplot2::mpg, "mpg"))$layout$panel_params[[1]]$y.range
  spec$layers[[1]]$hidden <- FALSE
  expect_equal(range_y(code), range_y(.spec_to_code(spec)))

  # Stat and its params carry over, geom params do not.
  spec$layers <- list(modifyList(.new_layer("smooth"), list(params = list(method = "lm", colour = "red"), hidden = TRUE)))
  expect_match(.spec_to_code(spec), 'geom_blank(stat = "smooth", method = "lm", show.legend = FALSE)', fixed = TRUE)

  # A hidden layer that could not render is left out.
  spec$layers <- list(.new_layer("point"), modifyList(.new_layer("hline"), list(hidden = TRUE)))
  expect_no_match(.spec_to_code(spec), "geom_blank", fixed = TRUE)
})
