# graphdesignR tests - entry point and app server
# Dennis Klingenspohr, 2026

# ============================================================================ #
# Input Validation                                                             #
# ---------------------------------------------------------------------------- #
# graphdesignR() must refuse what it cannot handle before starting shiny       #
# ============================================================================ #

test_that("invalid input is rejected", {
  expect_error(graphdesignR(1:3), "data frame or NULL")
  expect_error(graphdesignR(ggplot2::ggplot(mtcars)), "not supported yet")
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

# ============================================================================ #
# Server Behaviour                                                             #
# ---------------------------------------------------------------------------- #
# spec changes must reach the code output after the debounce                   #
# ============================================================================ #

test_that("changing aesthetics updates the code", {
  shiny::testServer(.app_server(list(mtcars = mtcars), picker = FALSE), {
    session$elapse(301)
    expect_match(output$code, "aes(x = mpg, y = cyl)", fixed = TRUE)
    session$setInputs(x = "hp", y = "")
    session$elapse(301)
    expect_match(output$code, "aes(x = hp)", fixed = TRUE)
  })
})

test_that("switching dataset resets the spec", {
  shiny::testServer(.app_server(.example_datasets(), picker = TRUE), {
    session$setInputs(dataset = "mtcars")
    session$setInputs(dataset = "iris")
    session$elapse(301)
    expect_match(output$code, "ggplot(iris, aes(x = Sepal.Length, y = Sepal.Width))",
                 fixed = TRUE)
  })
})

test_that("broken code becomes a validation message, not an error", {
  expect_error(.render_or_explain("ggplot(df) + geom_nope()", mtcars, "df"),
               class = "shiny.silent.error")
})
