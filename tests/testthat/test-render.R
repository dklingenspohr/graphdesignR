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
  expect_match(msg, "chart type Area needs 'y'", fixed = TRUE)
})

test_that("y on an x-only geom is explained", {
  msg <- .render_problem(spec_for("histogram", list(x = "mpg", y = "cyl")), mtcars)
  expect_match(msg, "only takes x. Set 'y' to (none)", fixed = TRUE)
})

test_that("unknown column is named before anything else", {
  msg <- .render_problem(spec_for("area", list(x = "nope")), mtcars)
  expect_match(msg, "column 'nope' does not exist in mtcars", fixed = TRUE)
  msg <- .render_problem(spec_for("point", list(x = "nope", y = "nix")), mtcars)
  expect_match(msg, "columns 'nope' and 'nix' do not exist", fixed = TRUE)
})

test_that("a log axis with a range at or below 0 is explained", {
  spec <- spec_for("point", list(x = "mpg", y = "cyl"))
  spec$scales$x <- list(limits = c(0, 30), log = TRUE)
  expect_match(.render_problem(spec, mtcars), "logarithmic x axis needs a range above 0", fixed = TRUE)
  spec$scales$x$limits <- c(10, NA)
  expect_null(.render_problem(spec, mtcars))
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
  # ggplot2 wraps this message across lines; the hint must keep it whole.
  expect_match(.explain_error(gg_error(gg(mtcars, a(mpg, cyl)) + ggplot2::geom_errorbar())),
               "needs ymin and ymax or xmin and xmax.", fixed = TRUE)
  expect_match(.explain_error(gg_error(gg(mtcars, a(mpg, cyl)) + ggplot2::geom_rect())),
               "needs two of xmin, xmax, x, or width", fixed = TRUE)
  expect_match(.explain_error("there is no package called 'hexbin'"),
               'install.packages("hexbin")', fixed = TRUE)
})

test_that("an aesthetic dropped by the stat is not reported as unset", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg, wt)) + ggplot2::geom_dotplot()
  err <- suppressWarnings(suppressMessages(gg_error(p)))
  expect_match(.explain_error(err, mapped = c("x", "y")), "'y' is set, but this layer drops it", fixed = TRUE)
  expect_match(.explain_error(err), "this geom needs y", fixed = TRUE)
})

test_that("unknown errors keep ggplot2's text without colour codes", {
  expect_identical(.explain_error("\033[1mSomething odd\033[22m\n  happened"),
                   "Cannot render: Something odd happened")
})

test_that("ggplot2 warnings are translated", {
  expect_match(.explain_warning("Removed 11 rows containing missing values or values outside the scale range\n(`geom_point()`)."),
               "^11 rows are not drawn")
  expect_match(.explain_warning("Continuous x aesthetic\n\u2139 did you forget `aes(group = ...)`?"),
               "^x is a number column")
  expect_match(.explain_warning("The following aesthetics were dropped during statistical transformation: fill.\n\u2139 This can happen"),
               "^fill was ignored")
  expect_identical(.explain_warning("Something new"), "Something new")
})

test_that("render hands warnings to on_warn, cleared when the plot fails", {
  got <- NULL
  spec <- .init_spec("mtcars", mtcars)
  spec$mapping <- list(x = "cyl", y = "mpg")
  spec$layers[[1]]$geom <- "boxplot"
  grDevices::png(tempfile()); on.exit(grDevices::dev.off())
  .render_or_explain(spec, .spec_to_code(spec), mtcars, on_warn = function(w) got <<- w)
  expect_true(any(grepl("^x is a number column", got)))
  spec$layers[[1]]$geom <- "point"
  .render_or_explain(spec, .spec_to_code(spec), mtcars, on_warn = function(w) got <<- w)
  expect_length(got, 0)
  got <- "stale"
  spec$mapping$y <- "nope"  # cannot draw: the old warnings must go
  try(.render_or_explain(spec, .spec_to_code(spec), mtcars, on_warn = function(w) got <<- w), silent = TRUE)
  expect_identical(got, character(0))
})
