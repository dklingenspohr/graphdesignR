# graphdesignR tests - entry point and app server
# Dennis Klingenspohr, 2026

# ============================================================================ #
# Input Validation                                                             #
# ---------------------------------------------------------------------------- #
# graphdesignR() must refuse what it cannot handle before starting shiny       #
# ============================================================================ #

test_that("invalid input is rejected", {
  expect_error(graphdesignR(1:3), "data frame, a ggplot object or NULL")
  expect_error(graphdesignR(ggplot2::ggplot() + ggplot2::geom_point()), "must have its data")
  expect_error(graphdesignR(data.frame()), "at least one column")
})

test_that("default mapping prefers numeric columns", {
  expect_identical(.default_mapping(iris), list(x = "Sepal.Length", y = "Sepal.Width"))
  expect_identical(.default_mapping(data.frame(a = "x")), list(x = "a", y = NULL))
})

test_that("ui builds with and without dataset picker", {
  expect_s3_class(.build_app_ui(.example_datasets(), picker = TRUE), "shiny.tag.list")
  expect_s3_class(.build_app_ui(list(df = mtcars), picker = FALSE), "shiny.tag.list")
})

test_that("sidebar has the six menus in work order, size and layer sit above the plot", {
  html <- as.character(.build_app_ui(list(df = mtcars), picker = FALSE))
  tabs <- regmatches(html, gregexpr("(?<=data-value=\")[A-Za-z]+", html, perl = TRUE))[[1]]
  expect_identical(unique(tabs), c("Layer", "Geom", "Colours", "Axes", "Text", "Style"))
  # Size and the layer button sit in the plot toolbar, between redo and save variant.
  pos <- sapply(c("redo", "plot_w", "gd-lpick", "save_variant"), function(i) regexpr(sprintf("id=\"%s\"", i), html))
  expect_false(is.unsorted(pos))
})

# ============================================================================ #
# Server Behaviour                                                             #
# ---------------------------------------------------------------------------- #
# spec changes must reach the code output after the debounce                   #
# ============================================================================ #

test_that("changing aesthetics updates the code", {
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE), {
    session$elapse(301)
    expect_match(output$code, "aes(x = mpg, y = cyl)", fixed = TRUE)
    session$setInputs(`layer-a1_x` = "hp", `layer-a1_y` = "")
    session$elapse(301)
    expect_match(output$code, "aes(x = hp)", fixed = TRUE)
  })
})

test_that("the toolbar picks the layer that geom and colours edit", {
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE), {
    session$flushReact()
    session$setInputs(`layers-add` = 1)
    session$setInputs(layer_pick = 1)
    session$setInputs(`colours-by` = "gear")
    session$setInputs(layer_pick = 2)
    session$setInputs(`layer-g2` = "line")
    session$elapse(301)
    expect_match(output$code, "geom_point(aes(colour = gear)) +\n  geom_line()", fixed = TRUE)
    session$setInputs(layer_pick = 7)  # stale pick: ignored
    session$setInputs(`layers-act` = list(do = "del", i = 2))
    session$setInputs(`colours-by` = "")
    session$elapse(301)
    expect_no_match(output$code, "geom_line", fixed = TRUE)
    expect_no_match(output$code, "gear", fixed = TRUE)
  })
})

test_that("switching dataset resets mappings but keeps design choices", {
  shiny::testServer(.app_server(.example_datasets(), picker = TRUE), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(dataset = "mtcars", `style-preset` = "theme_minimal",
                      `text-title` = "Kept")
    session$setInputs(dataset = "iris")
    session$elapse(301)
    expect_match(output$code, "ggplot(iris, aes(x = Sepal.Length, y = Sepal.Width))",
                 fixed = TRUE)
    expect_match(output$code, "theme_minimal()", fixed = TRUE)
    expect_match(output$code, 'title = "Kept"', fixed = TRUE)
  })
})

test_that("broken code becomes a validation message, not an error", {
  spec <- .new_spec("df")
  spec$mapping <- list(x = "mpg", y = "cyl")
  expect_error(.render_or_explain(spec, "ggplot(df) + geom_nope()", mtcars),
               class = "shiny.silent.error")
})

test_that("column descriptions come from the examples or label attributes", {
  ex <- .example_datasets()
  for (n in names(ex)) expect_setequal(names(.column_descriptions(ex[[n]], n)), names(ex[[n]]))
  d <- data.frame(a = 1:2, b = 3:4)
  attr(d$a, "label") <- "Age in years"
  expect_identical(.column_descriptions(d, "d"), list(a = "Age in years"))
  # A user's own data called mtcars does not get the example's texts.
  expect_length(.column_descriptions(head(mtcars), "mtcars"), 0)
})

test_that("the returned plot is visible and the message tells how to keep it", {
  expect_message(out <- withVisible(.returned(42)), "p <- .Last.value")
  expect_true(out$visible)
  expect_silent(.returned(NULL))
  expect_message(.returned(42), "ggsave", fixed = TRUE)
  f <- structure(as.raw(1:3), class = c("graphdesignR_png", "graphdesignR_file"), type = "png")
  expect_message(.returned(f), 'writeBin(as.vector(p), "plot.png")', fixed = TRUE)
})

# ============================================================================ #
# Entry Routing                                                                #
# ---------------------------------------------------------------------------- #
# graphdesignR() hands the right datasets, picker and spec to the app          #
# ============================================================================ #

test_that("graphdesignR() routes data, NULL and ggplot input to the app", {
  got <- NULL
  local_mocked_bindings(.run_app = function(datasets, picker, spec = NULL) {
    got <<- list(datasets = datasets, picker = picker, spec = spec)
    NULL
  })
  # A plain object name becomes the data name in the code, no picker.
  my_cars <- head(mtcars)
  graphdesignR(my_cars)
  expect_identical(names(got$datasets), "my_cars")
  expect_false(got$picker)
  # An expression has no name to reuse.
  graphdesignR(head(mtcars))
  expect_identical(names(got$datasets), "data")
  # Without data: the caller's data frames first, then the examples.
  graphdesignR()
  expect_true(got$picker)
  expect_identical(names(got$datasets)[1], "my_cars")
  expect_true(all(names(.example_datasets()) %in% names(got$datasets)))
  # A ggplot: its data under the caller's name and the imported spec.
  graphdesignR(ggplot2::ggplot(my_cars, ggplot2::aes(wt, mpg)) + ggplot2::geom_line())
  expect_identical(names(got$datasets), "my_cars")
  expect_false(got$picker)
  expect_identical(got$spec$data_name, "my_cars")
  expect_identical(got$spec$layers[[1]]$geom, "line")
})

# ============================================================================ #
# Save and Exit                                                                #
# ---------------------------------------------------------------------------- #
# the done buttons end the app with the plot, a file, or not at all           #
# ============================================================================ #

test_that("Save and Exit returns the plot as ggplot or file", {
  got <- list()
  local_mocked_bindings(stopApp = function(returnValue = invisible()) got[[length(got) + 1]] <<- returnValue,
                        .package = "shiny")
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE), {
    session$flushReact()
    session$setInputs(done = 1)
    # 50 px is below the minimum: the file is drawn at 100 px, PNG doubled.
    session$setInputs(plot_w = 50, plot_h = 200, done_png = 1)
    session$setInputs(done_svg = 1)
  })
  expect_true(ggplot2::is_ggplot(got[[1]]))
  expect_s3_class(got[[2]], "graphdesignR_png")
  expect_identical(attr(got[[2]], "width"), 200)
  expect_identical(attr(got[[2]], "height"), 400)
  expect_identical(as.vector(got[[2]][2:4]), charToRaw("PNG"))
  expect_s3_class(got[[3]], "graphdesignR_svg")
  expect_match(rawToChar(as.vector(got[[3]])), "<svg", fixed = TRUE)
})

test_that("Save and Exit with a broken plot keeps the app open", {
  stopped <- FALSE
  local_mocked_bindings(stopApp = function(...) stopped <<- TRUE, .package = "shiny")
  local_mocked_bindings(.plot_from_spec = function(spec, datasets) NULL)
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE), {
    session$flushReact()
    session$setInputs(done = 1)
  })
  expect_false(stopped)
})

test_that("plot size is clamped to 100..3000 px, NA falls back", {
  expect_identical(.clamp_px(NA, 700), 700)
  expect_identical(.clamp_px(NULL, 450), 450)
  expect_identical(.clamp_px(5, 700), 100)
  expect_identical(.clamp_px(9999, 700), 3000)
  expect_identical(.clamp_px(640, 700), 640)
})

test_that("parts lost on import are listed in a notification at start", {
  shown <- list()
  local_mocked_bindings(showNotification = function(ui, ..., type = "default") {
    shown[[length(shown) + 1]] <<- list(html = as.character(ui), type = type)
  }, .package = "shiny")
  spec <- suppressWarnings(.spec_from_ggplot(
    ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point() + ggplot2::labs(tag = "A"),
    "mtcars"))
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE, spec = spec), session$flushReact())
  expect_length(shown, 1)
  expect_identical(shown[[1]]$type, "warning")
  expect_match(shown[[1]]$html, "Not imported from your plot:", fixed = TRUE)
  expect_match(shown[[1]]$html, "<li>labels for tag</li>", fixed = TRUE)
  # A plot without losses opens without a notification.
  shown <- list()
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE), session$flushReact())
  expect_length(shown, 0)
})
