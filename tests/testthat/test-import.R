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
    ggplot2::facet_wrap(~factor(gear)) + ggplot2::coord_radial() +
    ggplot2::scale_size_area() + ggplot2::scale_colour_brewer(palette = "Set2", name = "Cyl")
  expect_warning(spec <- .spec_from_ggplot(p), "aes\\(colour = factor\\(cyl\\)\\)")
  w <- tryCatch(.spec_from_ggplot(p), warning = conditionMessage)
  for (part in c("stroke = 2", "facets by several columns or expressions",
                 "coordinate system", "scale_size_area()", "scale_colour_brewer(name)")) {
    expect_match(w, part, fixed = TRUE)
  }
  expect_identical(spec$mapping, list(x = "wt", y = "mpg"))
})

test_that("a constant mapping is reported, not a crash", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point(ggplot2::aes(y = 1))
  expect_warning(.spec_from_ggplot(p), "aes(y = 1)", fixed = TRUE)
})

test_that("a continuous scale on a text column is dropped", {
  p <- ggplot2::ggplot(iris, ggplot2::aes(Sepal.Length, Species)) +
    ggplot2::geom_point(ggplot2::aes(y = 1)) + ggplot2::scale_y_continuous(breaks = 1)
  spec <- suppressWarnings(.spec_from_ggplot(p))
  expect_null(spec$scales$y)
})

test_that("scales, coord, facets and text styles are imported", {
  # Shaped like a real thesis plot: every part of it has a control now.
  d <- data.frame(country = rep(c("GER", "USA"), 10), t = rep(1:5, 4))
  p <- ggplot2::ggplot(d, ggplot2::aes(country, t, colour = country)) +
    ggplot2::geom_point() +
    ggplot2::scale_color_brewer(palette = "Set2") +
    ggplot2::scale_y_continuous(breaks = 1:2, labels = c("early", "late"), limits = c(0, 6)) +
    ggplot2::labs(title = "", x = "", y = "") +
    ggplot2::coord_flip() + ggplot2::facet_grid(country ~ ., scales = "free_y") +
    ggplot2::theme_minimal(base_family = "serif") +
    ggplot2::theme(axis.text.x = ggplot2::element_text(angle = 30, hjust = 1, family = "Times", colour = "grey30"),
                   plot.title = ggplot2::element_text(size = 16, face = "bold"),
                   panel.grid.major = ggplot2::element_blank(), panel.grid.minor = ggplot2::element_blank(),
                   plot.background = ggplot2::element_blank())
  spec <- .spec_from_ggplot(p, "d")
  expect_identical(spec$scales$colour, list(palette = "brewer:Set2", discrete = TRUE))
  expect_identical(spec$scales$y, list(limits = c(0, 6), breaks = c(1, 2), labels = c("early", "late")))
  expect_identical(spec$coord$type, "flip")
  expect_identical(spec$facet, list(type = "grid", rows = "country", scales = "free_y"))
  expect_identical(spec$theme$base_family, "serif")
  expect_identical(spec$theme$args$panel.grid, quote(element_blank()))
  expect_identical(spec$theme$args$plot.background, quote(element_blank()))
  expect_identical(spec$label_style$x_ticks,
                   list(colour = "#4D4D4D", hjust = 1, angle = 30, family = "Times"))
  expect_identical(spec$label_style$title, list(size = 16, face = "bold"))
  expect_true(spec$label_style$x$hidden)
  expect_null(spec$labs$title)
  # And back: the generated code rebuilds the same spec.
  expect_identical(.spec_to_code(roundtrip(spec, d)), .spec_to_code(spec))
})

test_that("a log axis and viridis palettes are imported", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = hp)) + ggplot2::geom_point() +
    ggplot2::scale_x_log10() + ggplot2::scale_colour_viridis_c(option = "A") +
    ggplot2::facet_wrap(~gear)
  spec <- .spec_from_ggplot(p)
  expect_identical(spec$scales$x, list(log = TRUE))
  expect_identical(spec$scales$colour, list(palette = "viridis:magma", discrete = FALSE))
  expect_identical(spec$facet, list(type = "wrap", var = "gear"))
})

test_that("unknown geoms fall back to points with a warning", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt)) + ggplot2::stat_ecdf()
  expect_warning(spec <- .spec_from_ggplot(p), "GeomStep layer")
  expect_identical(spec$layers[[1]]$geom, "point")
})

test_that("several layers, jitter and generic geoms are imported", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(factor(cyl), mpg)) +
    ggplot2::geom_boxplot(notch = TRUE) +
    ggplot2::geom_jitter(ggplot2::aes(colour = gear), width = 0.45, height = 0.5, alpha = 0.5) +
    ggplot2::geom_step(direction = "vh") +
    ggplot2::geom_bar(position = "dodge", stat = "identity")
  w <- tryCatch(.spec_from_ggplot(p), warning = conditionMessage)
  expect_match(w, "dodge position of the col layer", fixed = TRUE)
  spec <- suppressWarnings(.spec_from_ggplot(p))
  expect_identical(vapply(spec$layers, `[[`, "", "geom"), c("boxplot", "jitter", "step", "col"))
  expect_identical(spec$layers[[2]]$params, list(width = 0.45, height = 0.5, alpha = 0.5))
  expect_identical(spec$layers[[2]]$mapping, list(colour = "gear"))
  expect_identical(spec$layers[[3]]$params, list(direction = "vh"))
  expect_true(spec$layers[[1]]$params$notch)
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
  expect_match(html, 'value="Imported"', fixed = TRUE)
  expect_match(html, 'value="theme_bw" checked', fixed = TRUE)
})

test_that("custom style elements come back as Custom rows", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(mpg, wt)) + ggplot2::geom_point() +
    ggplot2::theme_minimal() +
    ggplot2::theme(panel.border = ggplot2::element_rect(colour = "red", fill = NA, linewidth = 1),
                   plot.margin = ggplot2::margin(9, 9, 9, 9))
  spec <- .spec_from_ggplot(p)
  expect_identical(spec$theme$base, "theme_minimal")
  code <- .spec_to_code(spec)
  expect_match(code, 'panel.border = element_rect(colour = "#ff0000", fill = NA, linewidth = 1)', fixed = TRUE)
  expect_match(code, "plot.margin = margin(9, 9, 9, 9)", fixed = TRUE)
})

test_that("a raincloud-style plot imports without losses", {
  p <- ggplot2::ggplot(ggplot2::mpg, ggplot2::aes(class, hwy)) +
    ggplot2::geom_boxplot(width = 0.2, fill = "#21908C", colour = "grey20") +
    ggplot2::geom_point(colour = "#440154", alpha = 0.5) +
    ggplot2::scale_y_continuous(name = NULL) +
    ggplot2::theme_minimal() +
    ggplot2::theme(panel.grid.major.y = ggplot2::element_blank(),
                   panel.grid.minor.y = ggplot2::element_blank())
  expect_no_warning(spec <- .spec_from_ggplot(p, "mpg"))
  expect_identical(spec$layers[[1]]$params[c("width", "colour", "fill")],
                   list(width = 0.2, colour = "#333333", fill = "#21908c"))
  expect_identical(spec$layers[[2]]$params$colour, "#440154")
  expect_true(spec$label_style$y$hidden)
  expect_identical(.grid_dir(.built_theme(spec$theme)), "vertical")

  # Same picture: layer data and the axis title's absence match the original.
  q  <- .eval_code(.spec_to_code(spec), ggplot2::mpg, "mpg")
  bp <- ggplot2::ggplot_build(p)
  bq <- ggplot2::ggplot_build(q)
  for (i in 1:2) {
    cols <- c("x", "y", "colour", "fill", "alpha", "xmin", "xmax")
    cols <- intersect(cols, names(bp$data[[i]]))
    # Colours compare as RGB: "grey20" and "#333333" are the same colour.
    norm <- function(d) {
      for (k in intersect(c("colour", "fill"), names(d))) d[[k]] <- vapply(d[[k]], .hex_colour, "")
      d
    }
    expect_equal(norm(bq$data[[i]][cols]), norm(bp$data[[i]][cols]), ignore_attr = TRUE)
  }
  expect_true(.is_blank(ggplot2::calc_element("axis.title.y.left", ggplot2::theme_minimal() + q$theme)))
})

test_that("each kind of lost part gets its own line in the warning", {
  w <- function(p) tryCatch({ .spec_from_ggplot(p); NULL }, warning = conditionMessage)
  base <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg))
  expect_match(w(base), "the plot has no layer; a point layer was added", fixed = TRUE)
  pt <- base + ggplot2::geom_point()
  expect_match(w(pt + ggplot2::labs(tag = "A")), "labels for tag", fixed = TRUE)
  expect_match(w(pt + ggplot2::theme(legend.key.size = ggplot2::unit(2, "cm"))),
               "theme(legend.key.size)", fixed = TRUE)
  expect_match(w(pt + ggplot2::scale_x_sqrt()), "x transformation sqrt", fixed = TRUE)
  # rel() sizes are not points the app can edit.
  expect_match(w(pt + ggplot2::theme(plot.title = ggplot2::element_text(size = ggplot2::rel(2)))),
               "theme(plot.title: size)", fixed = TRUE)
  # A layerless plot still opens with something to draw.
  spec <- suppressWarnings(.spec_from_ggplot(base))
  expect_length(spec$layers, 1)
})
