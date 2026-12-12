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

test_that("zoom writes coord_cartesian and keeps the data", {
  spec <- .init_spec("mtcars", mtcars)
  spec$scales$y <- list(limits = c(NA, 25), zoom = TRUE)
  code <- .spec_to_code(spec)
  expect_match(code, "coord_cartesian(ylim = c(NA, 25))", fixed = TRUE)
  expect_no_match(code, "scale_y_continuous", fixed = TRUE)
  spec$coord$type <- "flip"
  expect_match(.spec_to_code(spec), "coord_flip(ylim = c(NA, 25))", fixed = TRUE)
  # A box plot's statistics stay those of all data when zoomed.
  spec$coord$type <- "cartesian"
  spec$data_name <- "mpg"
  spec$mapping <- list(x = "drv", y = "hwy")
  spec$layers[[1]]$geom <- "boxplot"
  med <- function(s) ggplot2::ggplot_build(.eval_code(.spec_to_code(s), ggplot2::mpg, "mpg"))$data[[1]]$middle
  full <- spec; full$scales <- list()
  expect_equal(med(spec), med(full))
})

test_that("category names write scale_x_discrete", {
  spec <- .init_spec("mpg", ggplot2::mpg)
  spec$mapping <- list(x = "drv", y = "hwy")
  spec$scales$x <- list(labels = c(f = "Front", `4` = "4WD"))
  code <- .spec_to_code(spec)
  expect_match(code, 'scale_x_discrete(labels = c(f = "Front", "4" = "4WD"))', fixed = TRUE)
  p <- ggplot2::ggplot_build(.eval_code(code, ggplot2::mpg, "mpg"))
  expect_identical(as.vector(p$layout$panel_params[[1]]$x$get_labels()), c("4WD", "Front", "r"))
  expect_identical(.parse_level_labels("f = Front\n4 = 4WD\nr = r\nzz = Nope", c("4", "f", "r")),
                   c(f = "Front", `4` = "4WD"))
  expect_identical(.format_breaks(NULL, c(f = "Front")), "f = Front")
  expect_identical(.axis_levels(spec, "x", list(mpg = ggplot2::mpg)), c("4", "f", "r"))
  expect_null(.axis_levels(spec, "y", list(mpg = ggplot2::mpg)))
  # Numbers on the axis again: explained instead of a ggplot2 error.
  spec$mapping$x <- "displ"
  expect_match(.render_problem(spec, ggplot2::mpg), "new names for categories")
})

test_that("zoom and category names import", {
  p <- ggplot2::ggplot(ggplot2::mpg, ggplot2::aes(drv, hwy)) + ggplot2::geom_boxplot() +
    ggplot2::scale_x_discrete(labels = c(f = "Front")) + ggplot2::coord_cartesian(ylim = c(10, 30))
  expect_no_warning(spec <- .spec_from_ggplot(p, "mpg"))
  expect_identical(spec$scales$x$labels, c(f = "Front"))
  expect_identical(spec$scales$y, list(limits = c(10, 30), zoom = TRUE))
  expect_match(.spec_to_code(spec), "coord_cartesian(ylim = c(10, 30))", fixed = TRUE)
})

test_that("reference lines take their position from a column", {
  df <- data.frame(x = 1:10, y = 1:10, cut = c(3, 7))
  spec <- .new_spec("df")
  spec$mapping <- list(x = "x", y = "y")
  spec$layers <- list(.new_layer("point"),
                      modifyList(.new_layer("hline"), list(mapping = list(yintercept = "cut"),
                                                           params = list(yintercept = 5))))
  expect_null(.render_problem(spec, df))
  code <- .spec_to_code(spec)
  expect_match(code, "geom_hline(aes(yintercept = cut))", fixed = TRUE)
  expect_true("yintercept" %in% .geom_info("hline")$extra)
  expect_length(.geom_info("hline")$aes, 0)
  b <- ggplot2::ggplot_build(.eval_code(code, df, "df"))
  expect_setequal(b$data[[2]]$yintercept, c(3, 7))
  # Neither number nor column: explained.
  spec$layers[[2]] <- .new_layer("hline")
  expect_match(.render_problem(spec, df), "or pick a column")
})

test_that("ggdist chart types write pkg:: calls and render", {
  skip_if_not_installed("ggdist")
  spec <- .new_spec("penguins")
  spec$mapping <- list(x = "species", y = "body_mass")
  spec$layers <- list(modifyList(.new_layer("halfeye"), list(params = list(adjust = 0.5, .width = 0.95, side = "both"))),
                      .new_layer("dots"), .new_layer("slab"), .new_layer("pointinterval"))
  code <- .spec_to_code(spec)
  expect_match(code, 'ggdist::stat_halfeye(adjust = 0.5, .width = 0.95, side = "both")', fixed = TRUE)
  expect_match(code, "ggdist::stat_dots()", fixed = TRUE)
  expect_no_match(code, "library(", fixed = TRUE)
  expect_null(.render_problem(spec, datasets::penguins))
  attached <- "package:ggdist" %in% search()
  expect_no_error(suppressWarnings(ggplot2::ggplot_build(.eval_code(code, datasets::penguins, "penguins"))))
  expect_identical("package:ggdist" %in% search(), attached)  # nothing attached
  # Package defaults stay out of the code; the select's "" is the default.
  expect_null(.ctl_value(.ext_geoms()$halfeye$params$.width, ""))
  expect_identical(.ctl_value(.ext_geoms()$halfeye$params$.width, "0.8"), 0.8)
  # Import back, including the package default .width = c(0.66, 0.95).
  p <- ggplot2::ggplot(datasets::penguins, ggplot2::aes(species, body_mass)) + ggdist::stat_halfeye(side = "both")
  expect_no_warning(s2 <- .spec_from_ggplot(p, "penguins"))
  expect_identical(s2$layers[[1]][c("geom", "params")], list(geom = "halfeye", params = list(side = "both")))
  expect_true(all(c("halfeye", "slab", "dots", "pointinterval") %in% .geom_choices()$Distribution))
})

test_that("a chart type of a missing package says how to install it", {
  local_mocked_bindings(.ext_geoms = function() list(fake = list(label = "Fake (nopkgx)", pkg = "nopkgx",
                                                                  fn = "stat_fake", aes = "y", params = list())))
  spec <- .init_spec("mtcars", mtcars)
  spec$layers[[1]]$geom <- "fake"
  expect_match(.render_problem(spec, mtcars), 'install.packages("nopkgx")', fixed = TRUE)
  expect_match(.spec_to_code(spec), "nopkgx::stat_fake()", fixed = TRUE)
})
