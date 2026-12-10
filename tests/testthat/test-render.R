# graphdesignR tests - user-facing render problem messages
# Dennis Klingenspohr, 2026

# ============================================================================ #
# Pre-Render Checks                                                            #
# ---------------------------------------------------------------------------- #
# problems detectable from spec and data alone                                 #
# ============================================================================ #

spec_for <- function(geom, mapping) {
  s <- .new_spec("mtcars")
  s$layers[[1]] <- .new_layer(geom)
  s$mapping <- mapping
  s
}

test_that("valid specs report no problem", {
  expect_null(.render_problem(spec_for("point", list(x = "mpg", y = "cyl")), mtcars))
  expect_null(.render_problem(spec_for("histogram", list(x = "mpg")), mtcars))
})

test_that("missing required aesthetic is named", {
  msg <- .render_problem(spec_for("area", list(x = "mpg")), mtcars)
  expect_match(msg, "Area geom needs 'y'", fixed = TRUE)
})

test_that("y on an x-only geom is explained", {
  msg <- .render_problem(spec_for("histogram", list(x = "mpg", y = "cyl")), mtcars)
  expect_match(msg, "only takes x. Set 'y' to (none)", fixed = TRUE)
})

test_that("unknown column is named before anything else", {
  msg <- .render_problem(spec_for("area", list(x = "nope")), mtcars)
  expect_match(msg, "column 'nope' does not exist in mtcars", fixed = TRUE)
})

test_that("numeric column on shape is explained", {
  msg <- .render_problem(spec_for("point", list(x = "mpg", y = "cyl", shape = "hp")), mtcars)
  expect_match(msg, "shape needs a categorical column, but 'hp' is numeric", fixed = TRUE)
})

# ============================================================================ #
# Error Translation                                                            #
# ---------------------------------------------------------------------------- #
# real ggplot2 errors, so a reworded message in a new ggplot2 version shows up  #
# ============================================================================ #

gg_error <- function(p) {
  tryCatch({ ggplot2::ggplot_build(p); NA_character_ }, error = conditionMessage)
}

test_that("ggplot2 errors become hints", {
  gg <- ggplot2::ggplot
  a  <- ggplot2::aes
  expect_match(.explain_error(gg_error(gg(mtcars, a(mpg)) + ggplot2::geom_area())),
               "Cannot render: this geom needs y.", fixed = TRUE)
  expect_match(.explain_error(gg_error(gg(mtcars, a(mpg, cyl)) + ggplot2::geom_histogram())),
               "takes x or y, not both", fixed = TRUE)
  expect_match(.explain_error(gg_error(gg(mtcars, a(mpg, cyl, shape = hp)) + ggplot2::geom_point())),
               "shape needs a categorical column", fixed = TRUE)
  expect_match(.explain_error(gg_error(gg(iris, a(Species, Sepal.Length)) + ggplot2::geom_point() +
                                         ggplot2::scale_x_continuous())),
               "type does not fit", fixed = TRUE)
  expect_match(.explain_error(gg_error(gg(mtcars, a(nope, mpg)) + ggplot2::geom_point())),
               "'nope' was not found", fixed = TRUE)
})

test_that("unknown errors keep ggplot2's text without colour codes", {
  expect_identical(.explain_error("\033[1mSomething odd\033[22m\n  happened"),
                   "Cannot render: Something odd happened")
})
