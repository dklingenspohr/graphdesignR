# graphdesignR tests - sidebar modules and geom catalog
# Dennis Klingenspohr, 2026

# ============================================================================ #
# Geom Catalog                                                                 #
# ---------------------------------------------------------------------------- #
# every curated geom must exist in ggplot2 and draw with its required aes      #
# ============================================================================ #

test_that("every catalog geom renders with its required aesthetics", {
  # 20 rows: loess in geom_smooth warns about singularities on tiny data.
  df <- data.frame(a = 1:20, b = sin(1:20) + 1:20 / 5, l = letters[1:20])
  for (geom in names(.geom_catalog())) {
    spec <- .new_spec("df")
    spec$layers[[1]] <- .new_layer(geom)
    req <- .geom_catalog()[[geom]]$aes
    spec$mapping <- list(x = "a", y = "b", label = "l")[intersect(c("x", "y", "label"), req)]
    p <- .eval_code(.spec_to_code(spec), df, "df")
    expect_no_error(ggplot2::ggplot_build(p))
  }
})

test_that("control values equal to the default become NULL", {
  ctl <- .ctl_select(19, c(Solid = 19, Triangle = 17))
  expect_null(.ctl_value(ctl, "19"))
  expect_identical(.ctl_value(ctl, "17"), 17)
  expect_null(.ctl_value(.ctl_num(1, 0, 1, 0.1), 1))
  expect_null(.ctl_value(.ctl_num(1, 0, 1, 0.1), 1L))  # sliders send whole numbers as integer
  expect_identical(.ctl_value(.ctl_num(30, 1, 200, 1), 20L), 20)
  expect_identical(.ctl_value(.ctl_check(FALSE), TRUE), TRUE)
})

# ============================================================================ #
# Module Servers                                                               #
# ---------------------------------------------------------------------------- #
# each module writes only its own part of the spec                             #
# ============================================================================ #

test_that("layer module switches geom and stores changed params only", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_layer_server, args = list(spec = spec), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(geom = "histogram")
    expect_identical(spec()$layers[[1]]$geom, "histogram")
    session$setInputs(p_histogram_bins = 20)
    expect_identical(spec()$layers[[1]]$params$bins, 20)
    session$setInputs(p_histogram_bins = 30)
    expect_null(spec()$layers[[1]]$params$bins)
    # A stale input of another geom must not write into the current layer.
    session$setInputs(p_point_size = 4)
    expect_null(spec()$layers[[1]]$params$size)
  })
})

test_that("aes module maps and unmaps columns", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_aes_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(colour = "cyl")
    expect_identical(spec()$mapping$colour, "cyl")
    session$setInputs(colour = "")
    expect_null(spec()$mapping$colour)
  })
})

test_that("theme module writes base, size and theme() args", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_theme_server, args = list(spec = spec), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(base = "theme_minimal", base_size = 14, legend = "bottom",
                      grid = FALSE, angle = 45)
    code <- .spec_to_code(spec())
    expect_match(code, "theme_minimal(base_size = 14)", fixed = TRUE)
    expect_match(code, 'legend.position = "bottom"', fixed = TRUE)
    expect_match(code, "panel.grid = element_blank()", fixed = TRUE)
    expect_match(code, "axis.text.x = element_text(angle = 45, hjust = 1)", fixed = TRUE)
    session$setInputs(legend = "right", grid = TRUE, angle = 0)
    expect_no_match(.spec_to_code(spec()), "theme(", fixed = TRUE)
  })
})

test_that("labels module writes labs", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_labels_server, args = list(spec = spec), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(title = "Fuel use", x = "Weight")
    expect_match(.spec_to_code(spec()), 'labs(title = "Fuel use", x = "Weight")', fixed = TRUE)
  })
})

test_that("label styles become one element_text per label", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_labels_server, args = list(spec = spec), {
    session$flushReact()
    session$setInputs(title_size = 16L, title_colour = "#336699", title_face = "bold",
                      title_align = "0.5")
    expect_match(.spec_to_code(spec()),
                 'plot.title = element_text(size = 16, colour = "#336699", face = "bold", hjust = 0.5)',
                 fixed = TRUE)
    session$setInputs(title_size = NA, title_colour = "", title_face = "", title_align = "")
    expect_no_match(.spec_to_code(spec()), "plot.title", fixed = TRUE)
  })
})

test_that("only hex colours reach the generated code", {
  expect_null(.element_text_call(colour = "red); system('x')"))
  expect_identical(deparse1(.element_text_call(colour = "#AbCdEf")), 'element_text(colour = "#AbCdEf")')
})

test_that("switching to an x-only geom drops y", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_layer_server, args = list(spec = spec), {
    session$flushReact()
    session$setInputs(geom = "histogram")
    expect_null(spec()$mapping$y)
    p <- .eval_code(.spec_to_code(spec()), mtcars, "mtcars")
    expect_no_error(ggplot2::ggplot_build(p))
  })
})

test_that("ansi colour codes are stripped from error messages", {
  expect_identical(.strip_ansi("\033[38;5;255mProblem\033[39m"), "Problem")
})
