# Extracted from test-render.R:63

# prequel ----------------------------------------------------------------------
spec_for <- function(geom, mapping) {
  s <- .new_spec("mtcars")
  s$layers[[1]] <- .new_layer(geom)
  s$mapping <- mapping
  s
}
gg_error <- function(p) {
  tryCatch({ ggplot2::ggplot_build(p); NA_character_ }, error = conditionMessage)
}

# test -------------------------------------------------------------------------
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
