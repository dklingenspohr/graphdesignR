# graphdesignR tests - importing ggplot objects
# Dennis Klingenspohr, 2026

# ============================================================================ #
# Roundtrip                                                                    #
# ---------------------------------------------------------------------------- #
# spec -> code -> ggplot -> spec must give the spec back for every geom        #
# ============================================================================ #

roundtrip <- function(spec, data) {
  p <- .eval_code(.spec_to_code(spec), data, spec$data_name)
  .spec_from_ggplot(p, spec$data_name)
}

test_that("every catalog geom survives the roundtrip with a changed param", {
  df <- data.frame(a = 1:20, b = sin(1:20) + 1:20 / 5, l = letters[1:20])
  for (geom in names(.geom_catalog())) {
    spec <- .new_spec("df")
    spec$layers[[1]] <- .new_layer(geom)
    req <- .geom_catalog()[[geom]]$aes
    spec$mapping <- list(x = "a", y = "b", label = "l")[intersect(c("x", "y", "label"), req)]
    # Pick the first numeric control and move it off its default.
    ctls <- .geom_catalog()[[geom]]$params
    num  <- Filter(function(c) c$type == "num", ctls)
    if (length(num)) {
      spec$layers[[1]]$params[[names(num)[1]]] <- num[[1]]$min + num[[1]]$step
    }
    back <- roundtrip(spec, df)
    expect_identical(back$layers[[1]]$geom, geom, info = geom)
    expect_identical(back$mapping, spec$mapping, info = geom)
    expect_equal(back$layers[[1]]$params, spec$layers[[1]]$params, info = geom)
  }
})

test_that("labels and theme survive the roundtrip", {
  spec <- .new_spec("mtcars")
  spec$mapping <- list(x = "wt", y = "mpg")
  spec$labs$title <- "Fuel use"
  spec$labs$x     <- "Weight"
  spec$theme <- list(base = "theme_minimal", base_size = 14,
                     args = list(legend.position = "bottom", panel.grid = quote(element_blank())))
  back <- roundtrip(spec, mtcars)
  expect_identical(back$labs$title, "Fuel use")
  expect_identical(back$labs$x, "Weight")
  expect_identical(back$theme$base, "theme_minimal")
  expect_identical(back$theme$base_size, 14)
  expect_identical(back$theme$args$legend.position, "bottom")
  expect_identical(back$theme$args$panel.grid, quote(element_blank()))
})

test_that("a theme() tweak without complete theme stays on theme_grey", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point() +
    ggplot2::theme(legend.position = "top")
  th <- .spec_from_ggplot(p)$theme
  expect_identical(th$base, "theme_grey")
  expect_identical(th$args$legend.position, "top")
})

# ============================================================================ #
# Skipped Parts                                                                #
# ---------------------------------------------------------------------------- #
# everything the spec cannot hold is named in one warning                      #
# ============================================================================ #

test_that("unsupported parts are listed in a warning", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = factor(cyl))) +
    ggplot2::geom_point(stroke = 2) + ggplot2::geom_smooth() +
    ggplot2::facet_wrap(~gear) + ggplot2::coord_flip()
  expect_warning(spec <- .spec_from_ggplot(p), "aes\\(colour = factor\\(cyl\\)\\)")
  w <- tryCatch(.spec_from_ggplot(p), warning = conditionMessage)
  for (part in c("stroke = 2", "layers 2 to 2", "facets", "coordinate system")) {
    expect_match(w, part, fixed = TRUE)
  }
  expect_identical(spec$mapping, list(x = "wt", y = "mpg"))
})

test_that("unknown geoms fall back to points with a warning", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_step()
  expect_warning(spec <- .spec_from_ggplot(p), "GeomStep layer")
  expect_identical(spec$layers[[1]]$geom, "point")
})

# ============================================================================ #
# Data Name                                                                    #
# ---------------------------------------------------------------------------- #
# the generated code must name the user's data object                          #
# ============================================================================ #

test_that("data name is found in the caller environment or examples", {
  env <- new.env()
  assign("my_cars", head(mtcars), envir = env)
  expect_identical(.find_data_name(head(mtcars), env), "my_cars")
  expect_identical(.find_data_name(iris, new.env()), "iris")
  expect_identical(.find_data_name(data.frame(z = 1), new.env()), "data")
})

test_that("ui starts from an imported spec", {
  spec <- .new_spec("mtcars")
  spec$layers[[1]] <- .new_layer("histogram")
  spec$mapping <- list(x = "mpg")
  spec$labs$title <- "Imported"
  spec$theme$base <- "theme_bw"
  html <- as.character(.build_app_ui(list(mtcars = mtcars), FALSE, spec))
  expect_match(html, '<option value="histogram" selected>', fixed = TRUE)
  expect_match(html, 'value="Imported"', fixed = TRUE)
  expect_match(html, '<option value="theme_bw" selected>', fixed = TRUE)
})
