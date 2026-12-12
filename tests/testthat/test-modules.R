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
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(g1 = "histogram")
    expect_identical(spec()$layers[[1]]$geom, "histogram")
    session$setInputs(p1_histogram_bins = 20)
    expect_identical(spec()$layers[[1]]$params$bins, 20)
    session$setInputs(p1_histogram_bins = 30)
    expect_null(spec()$layers[[1]]$params$bins)
    # A stale input of another geom must not write into the current layer.
    session$setInputs(p1_point_size = 4)
    expect_null(spec()$layers[[1]]$params$size)
  })
})

test_that("layer list adds, moves, hides, copies, renames and deletes layers", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  sel  <- shiny::reactiveVal(1L)
  geoms <- function() vapply(spec()$layers, `[[`, "", "geom")
  shiny::testServer(.mod_layers_server, args = list(spec = spec, sel = sel), {
    session$flushReact()
    s <- spec(); s$layers[[1]]$geom <- "boxplot"; spec(s)
    session$setInputs(add = 1)
    expect_identical(sel(), 2L)
    s <- spec(); s$layers[[2]] <- .new_layer("jitter"); spec(s)
    session$setInputs(act = list(do = "move", i = 2, to = 1))
    expect_identical(geoms(), c("jitter", "boxplot"))
    expect_identical(sel(), 1L)  # the chosen layer moved along
    session$setInputs(act = list(do = "hide", i = 1))
    expect_no_match(.spec_to_code(spec()), "geom_jitter", fixed = TRUE)
    expect_match(.spec_to_code(spec()), "geom_blank(show.legend = FALSE)", fixed = TRUE)
    session$setInputs(act = list(do = "name", i = 2, v = " Boxes "))
    expect_identical(.layer_label(spec(), 2), "Boxes")
    session$setInputs(act = list(do = "dup", i = 2))
    expect_identical(geoms(), c("jitter", "boxplot", "boxplot"))
    expect_identical(spec()$layers[[3]]$name, "Boxes copy")
    expect_identical(sel(), 3L)
    session$setInputs(act = list(do = "del", i = 1))
    expect_identical(geoms(), c("boxplot", "boxplot"))
    expect_identical(sel(), 2L)
    session$setInputs(act = list(do = "sel", i = 9))  # stale row: ignored
    expect_identical(sel(), 2L)
  })
})

test_that("the geom menu edits only the chosen layer", {
  s <- .init_spec("mtcars", mtcars)
  s$layers <- list(.new_layer("point"), .new_layer("point"))
  spec <- shiny::reactiveVal(s)
  sel  <- shiny::reactiveVal(2L)
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars), sel = sel), {
    session$flushReact()
    session$setInputs(g2 = "jitter")
    session$setInputs(p2_jitter_width = 0.2)
    expect_identical(vapply(spec()$layers, `[[`, "", "geom"), c("point", "jitter"))
    expect_match(.spec_to_code(spec()), "geom_jitter(width = 0.2)", fixed = TRUE)
  })
})

test_that("every generic geom builds parseable code", {
  for (g in names(.generic_geoms())) {
    spec <- .new_spec()
    spec$layers[[1]] <- .new_layer(g)
    code <- .spec_to_code(spec)
    expect_no_error(parse(text = code))
    expect_s3_class(.eval_code(code, mtcars, "mtcars"), "ggplot")
  }
  # Generic controls come from the geom's own defaults.
  expect_identical(.generic_geoms()$step$params$direction, .ctl_select("hv", c("hv", "vh", "mid")))
  expect_identical(.generic_geoms()$dotplot$params$binaxis$type, "select")
  expect_identical(.ctl_value(.ctl_numeric(1), NA), NULL)
  expect_identical(.ctl_value(.ctl_text("hv"), ""), NULL)
})

test_that("geoms needing extra aesthetics render once those are mapped", {
  # One frame with every column the extra aesthetics need; z on a full grid.
  df <- expand.grid(a = 1:6, b = 1:6)
  df <- transform(df, lo = b - 1, hi = b + 1, ae = a + 1, be = b + 1, z = sin(a) * cos(b),
                  ang = a / 3, rad = 0.5)
  maps <- list(
    contour = list(z = "z"), contour_filled = list(z = "z"),
    crossbar = list(ymin = "lo", ymax = "hi"), errorbar = list(ymin = "lo", ymax = "hi"),
    linerange = list(ymin = "lo", ymax = "hi"), pointrange = list(ymin = "lo", ymax = "hi"),
    ribbon = list(ymin = "lo", ymax = "hi"), rect = list(xmin = "a", xmax = "ae", ymin = "b", ymax = "be"),
    segment = list(xend = "ae", yend = "be"), curve = list(xend = "ae", yend = "be"),
    spoke = list(angle = "ang", radius = "rad"), qq = list(sample = "b"), qq_line = list(sample = "b")
  )
  for (g in names(maps)) {
    expect_true(all(names(maps[[g]]) %in% .geom_info(g)$extra))
    spec <- .new_spec("df")
    spec$layers[[1]] <- .new_layer(g)
    xy <- if (g %in% c("qq", "qq_line", "rect")) list() else list(x = "a", y = "b")
    spec$mapping <- c(xy, maps[[g]])
    expect_null(.render_problem(spec, df))
    p <- .eval_code(.spec_to_code(spec), df, "df")
    expect_no_error(suppressWarnings(ggplot2::ggplot_build(p)))
  }
})

test_that("reference lines take their position from a number field", {
  spec <- .new_spec("mtcars")
  spec$layers[[1]] <- .new_layer("hline")
  expect_match(.render_problem(spec, mtcars), "Enter yintercept", fixed = TRUE)
  ctl <- .geom_info("hline")$params$yintercept
  expect_null(.ctl_value(ctl, NA))
  spec$layers[[1]]$params$yintercept <- .ctl_value(ctl, 20)
  expect_null(.render_problem(spec, mtcars))
  expect_match(.spec_to_code(spec), "geom_hline(yintercept = 20)", fixed = TRUE)
  expect_no_error(ggplot2::ggplot_build(.eval_code(.spec_to_code(spec), mtcars, "mtcars")))
})

test_that("extra columns show in a layer card only for chart types that need them", {
  expect_false("ymin" %in% unlist(.layer_aes("point", character(0))))
  expect_identical(.layer_aes("errorbar", character(0))$main, c("x", "y", "ymin", "ymax", "xmin", "xmax"))
  expect_identical(.layer_aes("qq", character(0))$main, "sample")
  expect_identical(.layer_aes("bar", character(0))$main, "x")
  expect_identical(.layer_aes("text", character(0))$more, "group")
  # A leftover mapping stays visible under More options so it can be cleared.
  expect_true("xend" %in% .layer_aes("point", "xend")$more)
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(g1 = "errorbar")
    session$setInputs(a1_ymin = "wt")
    expect_identical(spec()$mapping$ymin, "wt")
    expect_false("ymin" %in% .layer_state(spec(), 1)$missing)
    expect_true("ymax" %in% .layer_state(spec(), 1)$missing)
    # Switching away drops the column, so no stray ymin is left in the code.
    session$setInputs(g1 = "qq")
    expect_null(spec()$mapping$ymin)
    expect_null(spec()$mapping$x)
  })
})

test_that("required aesthetics are marked, alternatives filled by either", {
  need <- .aes_need(.geom_info("errorbar")$aes, "x")
  expect_false(need$x$missing)
  expect_true(need$ymin$missing && need$xmin$missing)
  expect_match(need$ymin$text, "or xmin", fixed = TRUE)
  expect_false(.aes_need(.geom_info("errorbar")$aes, c("x", "xmin"))$ymin$missing)
  expect_identical(.aes_need(.geom_info("qq_line")$aes, character(0))$sample$text, "required")
  expect_identical(.aes_need(c("x|y", "x"), character(0))$x$text, "required")
})

test_that("colour by maps colour or fill by chart type, palette and size by follow", {
  spec <- shiny::reactiveVal(.init_spec("mpg", ggplot2::mpg))
  shiny::testServer(.mod_colours_server, args = list(spec = spec, datasets = list(mpg = ggplot2::mpg)), {
    session$flushReact()
    session$setInputs(by = "drv")
    expect_identical(spec()$layers[[1]]$mapping$colour, "drv")
    expect_null(spec()$layers[[1]]$mapping$fill)
    session$setInputs(palette = "brewer:Set2", title = "Drive", size = "cyl")
    code <- .spec_to_code(spec())
    expect_match(code, 'scale_colour_brewer(palette = "Set2")', fixed = TRUE)
    expect_match(code, 'labs(colour = "Drive")', fixed = TRUE)
    expect_identical(spec()$layers[[1]]$mapping$size, "cyl")
    # Points become bars: the column, palette and title move to fill.
    s <- spec(); s$layers[[1]]$geom <- "boxplot"; spec(s)
    session$flushReact()
    expect_identical(spec()$layers[[1]]$mapping$fill, "drv")
    expect_null(spec()$layers[[1]]$mapping$colour)
    expect_null(spec()$scales$colour)
    expect_match(.spec_to_code(spec()), 'scale_fill_brewer(palette = "Set2")', fixed = TRUE)
    expect_identical(spec()$labs$fill, "Drive")
    session$setInputs(by = "")
    expect_null(spec()$layers[[1]]$mapping$fill)
    session$setInputs(one = "#ff0000")
    expect_identical(spec()$layers[[1]]$params$fill, "#ff0000")
  })
})

test_that("palette tiles send palette keys", {
  expect_identical(names(.palette_tiles(TRUE)), c("", "brewer:Set2", "brewer:Dark2", "viridis:viridis"))
  expect_true("brewer:Pastel1" %in% names(.palette_tiles(TRUE, "brewer:Pastel1")))
})

test_that("missing values get their own entry name", {
  d <- data.frame(x = 1:4, y = 1:4, g = c("a", "b", NA, "a"))
  expect_identical(.colour_values(d$g), c("a", "b", NA))
  spec <- shiny::reactiveVal(.init_spec("d", d))
  shiny::testServer(.mod_colours_server, args = list(spec = spec, datasets = list(d = d)), {
    session$flushReact()
    session$setInputs(by = "g")
    session$setInputs(entry_1 = "", entry_2 = "", entry_3 = "Missing")
    code <- .spec_to_code(spec())
    expect_match(code, 'labels = structure("Missing", names = NA_character_)', fixed = TRUE)
    p <- .eval_code(code, d, "d")
    expect_identical(as.vector(ggplot2::get_guide_data(ggplot2::ggplot_build(p), "colour")$.label), c("a", "b", "Missing"))
    expect_identical(.spec_from_ggplot(p)$scales$colour$labels, spec()$scales$colour$labels)
  })
})

test_that("colours follow the chosen layer, entry names reach the shared scale", {
  s <- .init_spec("mpg", ggplot2::mpg)
  s$layers <- list(.new_layer("point"), .new_layer("smooth"))
  spec <- shiny::reactiveVal(s)
  sel  <- shiny::reactiveVal(1L)
  shiny::testServer(.mod_colours_server, args = list(spec = spec, datasets = list(mpg = ggplot2::mpg), sel = sel), {
    session$flushReact()
    session$setInputs(by = "drv")
    expect_match(.spec_to_code(spec()), "geom_point(aes(colour = drv)) +\n  geom_smooth()", fixed = TRUE)
    sel(2L)
    session$flushReact()
    session$setInputs(by = "")         # what the switched select reports: no change
    session$setInputs(one = "#ff0000")
    expect_match(.spec_to_code(spec()), 'geom_smooth(colour = "#ff0000")', fixed = TRUE)
    expect_identical(spec()$layers[[1]]$mapping$colour, "drv")
    sel(1L)
    session$flushReact()
    session$setInputs(entry_1 = "4wd", entry_2 = "f", entry_3 = "")
    expect_match(.spec_to_code(spec()), 'scale_colour_discrete(labels = c("4" = "4wd"))', fixed = TRUE)
    session$setInputs(show = FALSE)
    expect_match(.spec_to_code(spec()), 'legend.position = "none"', fixed = TRUE)
    session$setInputs(show = TRUE, position = "inside")
    expect_match(.spec_to_code(spec()), 'legend.position = "inside", legend.justification.inside = c(1, 1)',
                 fixed = TRUE)
  })
  # An imported plot-wide colour moves into the layers once one is edited,
  # so the other keeps its colours; entry names survive the round trip.
  s$mapping$colour <- "drv"
  s$layers[[2]]$mapping$colour <- NA_character_
  s <- .set_layer_colour(s, 1L, "class", ggplot2::mpg)
  expect_null(s$mapping$colour)
  expect_identical(s$layers[[1]]$mapping$colour, "class")
  expect_null(s$layers[[2]]$mapping$colour)
  s <- .set_layer_colour(s, 2L, "drv", ggplot2::mpg)
  s <- .set_colour_scale(s, ggplot2::mpg, palette = "brewer:Set2", labels = c(`4` = "4wd"))
  back <- .spec_from_ggplot(.eval_code(.spec_to_code(s), ggplot2::mpg, "mpg"))
  expect_identical(back$scales$colour$labels, c(`4` = "4wd"))
  expect_identical(sub("^ggplot\\(data", "ggplot(mpg", .spec_to_code(back)), .spec_to_code(s))
})

test_that("colour by drops a fixed colour from the picker", {
  s <- .init_spec("mtcars", mtcars)
  s$layers[[1]]$params$colour <- "#ff0000"
  s <- .set_layer_colour(s, 1L, "cyl", mtcars)
  expect_null(s$layers[[1]]$params$colour)
  expect_no_match(.spec_to_code(s), "#ff0000", fixed = TRUE)
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_colours_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(one = "#ff0000")
    session$setInputs(by = "cyl")
    expect_no_match(.spec_to_code(spec()), "#ff0000", fixed = TRUE)
    session$setInputs(by = "")
    expect_match(.spec_to_code(spec()), "#ff0000", fixed = TRUE)
  })
})

test_that("each layer card sets its own columns, layer 1 the plot's", {
  s <- .init_spec("mtcars", mtcars)
  s$layers <- list(.new_layer("point"), .new_layer("smooth"))
  spec <- shiny::reactiveVal(s)
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    expect_identical(.layer_summary(spec(), 2), "same X and Y as layer 1")
    session$setInputs(a2_y = "hp")
    expect_identical(spec()$layers[[2]]$mapping$y, "hp")
    expect_match(.spec_to_code(spec()), "geom_smooth(aes(y = hp))", fixed = TRUE)
    expect_identical(.layer_summary(spec(), 2), "Y-Axis hp")
    session$setInputs(a1_x = "wt")
    expect_identical(spec()$mapping$x, "wt")
    expect_null(spec()$layers[[1]]$mapping$x)
    # Emptying a layer's field hands the column back to layer 1's.
    session$setInputs(a2_y = "")
    expect_null(spec()$layers[[2]]$mapping$y)
    # "(none)" drops the inherited column in this layer only.
    session$setInputs(a2_y = .no_column())
    expect_identical(spec()$layers[[2]]$mapping$y, NA_character_)
    expect_match(.spec_to_code(spec()), "geom_smooth(aes(y = NULL))", fixed = TRUE)
    expect_true("y" %in% .layer_state(spec(), 2)$missing)
    back <- .spec_from_ggplot(.eval_code(.spec_to_code(spec()), mtcars, "mtcars"))
    expect_identical(back$layers[[2]]$mapping$y, NA_character_)
  })
  expect_named(.layer_column_choices(mtcars, "mpg")[1:2], c("(none)", "(same as layer 1: mpg)"))
  expect_identical(.layer_column_choices(mtcars, "mpg")[[2]], "")
})

test_that("transparency in percent writes alpha, 0 % writes nothing", {
  expect_identical(.pct_to_alpha(20), 0.8)
  expect_null(.pct_to_alpha(0))
  expect_identical(.alpha_to_pct(0.8), 20)
  expect_identical(.alpha_to_pct(NULL), 0)
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(p1_point_alpha = 30)
    expect_match(.spec_to_code(spec()), "geom_point(alpha = 0.7)", fixed = TRUE)
    session$setInputs(p1_point_alpha = 0)
    expect_null(spec()$layers[[1]]$params$alpha)
  })
})

test_that("deleting down to one layer moves its mapping to the plot", {
  s <- .init_spec("mtcars", mtcars)
  s$layers <- list(.new_layer("point"), .new_layer("line"))
  s$layers[[2]]$mapping$colour <- "gear"
  spec <- shiny::reactiveVal(s)
  shiny::testServer(.mod_layers_server, args = list(spec = spec, sel = shiny::reactiveVal(1L)), {
    session$flushReact()
    session$setInputs(act = list(do = "del", i = 1))
    expect_identical(spec()$mapping$colour, "gear")
    expect_length(spec()$layers[[1]]$mapping, 0)
  })
})

test_that("text module writes titles and base size", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_text_server, args = list(spec = spec), {
    session$flushReact()
    session$setInputs(title = "Fuel", base_size = 14)
    code <- .spec_to_code(spec())
    expect_match(code, 'theme_grey(base_size = 14)', fixed = TRUE)
    expect_match(code, 'labs(title = "Fuel")', fixed = TRUE)
    session$setInputs(base_size = NA)
    expect_identical(spec()$theme$base_size, 14)
    # The field reports an integer when rebuilt (undo); that is no change.
    before <- spec()
    session$setInputs(base_size = 14L)
    expect_identical(spec(), before)
    # Typed values outside 6-30 are clamped.
    session$setInputs(base_size = -3)
    expect_identical(spec()$theme$base_size, 6)
  })
  expect_null(.label_preview(""))
  expect_identical(.label_preview("Fuel"), "Fuel")
})

test_that("style module: presets, custom rows, keep/discard and reset", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_style_server, args = list(spec = spec), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(preset = "theme_minimal", family = "serif")
    expect_match(.spec_to_code(spec()), 'theme_minimal(base_family = "serif")', fixed = TRUE)
    # Unchanged values from a freshly drawn table write nothing.
    session$setInputs(major_on = TRUE, major_num = 0.5, margin_num = 5.5, border_num = 0.5, ticks_num = 2.75)
    expect_false(.has_custom(spec()$theme))
    session$setInputs(major_on = FALSE, border_col = "#FF0000", ticks_num = 4, margin_num = 10)
    code <- .spec_to_code(spec())
    expect_match(code, "panel.grid.major = element_blank()", fixed = TRUE)
    expect_match(code, 'panel.border = element_rect(colour = "#ff0000", fill = NA, linewidth = 0.5)', fixed = TRUE)
    expect_match(code, 'axis.ticks = element_line(colour = "#333333"), axis.ticks.length = unit(4, "pt")', fixed = TRUE)
    expect_match(code, "plot.margin = margin(10, 10, 10, 10)", fixed = TRUE)
    session$setInputs(grid_dir = "horizontal")
    expect_match(.spec_to_code(spec()), "panel.grid.major.x = element_blank()", fixed = TRUE)
    # Preset switch with custom changes asks; Keep keeps, Discard drops.
    # Quick clicks on two tiles ask once, for the last tile; a second Keep
    # click changes nothing.
    session$setInputs(preset = "theme_light")
    session$setInputs(preset = "theme_bw")
    expect_identical(spec()$theme$base, "theme_minimal")
    session$setInputs(keep = 1)
    expect_identical(spec()$theme$base, "theme_bw")
    expect_true(.has_custom(spec()$theme))
    before <- spec()
    session$setInputs(keep = 2)
    expect_identical(spec(), before)
    session$setInputs(preset = "theme_dark")
    session$setInputs(discard = 1)
    expect_identical(spec()$theme$base, "theme_dark")
    expect_false(.has_custom(spec()$theme))
    # Off and on again brings the chosen colour back.
    session$setInputs(plot_bg_col = "#ff0000")
    session$setInputs(plot_bg_on = FALSE)
    expect_match(.spec_to_code(spec()), "plot.background = element_blank()", fixed = TRUE)
    session$setInputs(plot_bg_on = TRUE)
    expect_match(.spec_to_code(spec()), 'plot.background = element_rect(fill = "#ff0000", colour = NA)', fixed = TRUE)
    session$setInputs(reset = 1)
    expect_no_match(.spec_to_code(spec()), "theme(", fixed = TRUE)
  })
  # Code from Custom runs and the table reads it back.
  t <- .new_spec()$theme
  t$args <- c(.row_args(.custom_rows()[[3]], TRUE, "#ff0000", 1), list(legend.position = "bottom"))
  v <- .row_value(.custom_rows()[[3]], .built_theme(t))
  expect_identical(v, list(on = TRUE, col = "#ff0000", num = 1))
  expect_identical(names(.drop_custom(t$args)), "legend.position")
  expect_s3_class(.mod_style_presets_ui("style"), "shiny.tag.list")
})

test_that("labels module writes labs", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_labels_server, args = list(spec = spec, which = c("title", "x")), {
    session$flushReact()  # mimic the browser's initial input round
    session$setInputs(title = "Fuel use", x = "Weight")
    expect_match(.spec_to_code(spec()), 'labs(title = "Fuel use", x = "Weight")', fixed = TRUE)
  })
})

test_that("label toolbar builds one element_text per label", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_labels_server, args = list(spec = spec), {
    session$flushReact()
    # theme_grey title default is 13.2 pt: + steps from the rounded 13.
    for (i in 1:3) session$setInputs(title_plus = i)
    session$setInputs(title_bold = 1, title_center = 1, title_colour = "#336699")
    expect_match(.spec_to_code(spec()),
                 'plot.title = element_text(size = 16, colour = "#336699", face = "bold", hjust = 0.5)',
                 fixed = TRUE)
    session$setInputs(title_italic = 1)
    expect_identical(spec()$label_style$title$face, "bold.italic")
    # Back to defaults: left is the title default, bold+italic off, colour reset.
    session$setInputs(title_left = 1, title_bold = 2, title_italic = 2, title_colour = "")
    for (i in 1:3) session$setInputs(title_minus = i)
    expect_identical(spec()$label_style$title$size, 13)
    expect_null(spec()$label_style$title$face)
    expect_null(spec()$label_style$title$hjust)
  })
})

test_that("hiding a label blanks it but keeps its style", {
  spec <- shiny::reactiveVal(.new_spec())
  shiny::testServer(.mod_labels_server, args = list(spec = spec, which = .label_rows("axes")), {
    session$flushReact()
    session$setInputs(x_bold = 1, x_eye = 1)
    expect_match(.spec_to_code(spec()), "axis.title.x = element_blank()", fixed = TRUE)
    session$setInputs(x_eye = 2)
    expect_match(.spec_to_code(spec()), 'axis.title.x = element_text(face = "bold")', fixed = TRUE)
  })
})

test_that("tick labels turn, and rotated x ticks right-align until back at 0 degrees", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_axes_server, args = list(spec = spec), {
    session$flushReact()
    session$setInputs(x_ticks_bold = 1, x_rot = "45")
    expect_match(.spec_to_code(spec()),
                 'axis.text.x = element_text(face = "bold", hjust = 1, angle = 45)', fixed = TRUE)
    session$setInputs(x_rot = "custom", x_deg = 30)
    expect_identical(spec()$label_style$x_ticks$angle, 30)
    session$setInputs(x_rot = "0", x_ticks_bold = 2)
    expect_length(spec()$label_style$x_ticks, 0)
    # y ticks keep their alignment.
    session$setInputs(y_rot = "90")
    expect_identical(spec()$label_style$y_ticks, list(angle = 90))
    # The hidden angle field follows the preset, so Custom starts from it.
    session$setInputs(x_rot = "45")
    session$setInputs(x_deg = 45L, x_rot = "custom")
    expect_identical(spec()$label_style$x_ticks$angle, 45)
  })
})

test_that("axes module writes title, range, log, ticks and coordinates", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_axes_server, args = list(spec = spec), {
    session$flushReact()
    session$setInputs(y = "Miles", y_min = 10, y_max = NA, y_log = TRUE,
                      y_marks = "custom", y_breaks = "10 = ten\n20\nabc", swap = TRUE)
    code <- .spec_to_code(spec())
    expect_match(code, 'scale_y_continuous(breaks = c(10, 20), labels = c("ten", "20"), limits = c(10, NA), transform = "log10")',
                 fixed = TRUE)
    expect_match(code, "coord_flip()", fixed = TRUE)
    expect_match(code, 'y = "Miles"', fixed = TRUE)
    expect_s3_class(.eval_code(code, mtcars, "mtcars"), "ggplot")
    expect_identical(.axis_summary("y", spec()), "Miles, 10 \u2013 auto, log")
    expect_identical(.axis_direction("x", spec()), "now vertical")
    # Automatic ticks drop the breaks; polar replaces the swap.
    session$setInputs(y_min = NA, y_marks = "auto", polar = TRUE)
    expect_identical(spec()$scales$y, list(log = TRUE))
    expect_identical(spec()$coord$type, "polar")
    session$setInputs(polar = FALSE)
    expect_identical(spec()$coord$type, "cartesian")
  })
})

test_that("split into panels writes wrap and grid facets", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_facet_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(split = "gear", layout = "wrap", scales = "free")
    expect_match(.spec_to_code(spec()), 'facet_wrap(~gear, scales = "free")', fixed = TRUE)
    session$setInputs(layout = "rows", scales = "fixed")
    expect_match(.spec_to_code(spec()), "facet_grid(gear ~ .)", fixed = TRUE)
    session$setInputs(layout = "cols", by2 = "am")
    expect_match(.spec_to_code(spec()), "facet_grid(am ~ gear)", fixed = TRUE)
    session$setInputs(split = "")
    expect_no_match(.spec_to_code(spec()), "facet", fixed = TRUE)
  })
  # Every facet the import can produce maps to inputs and back unchanged.
  for (f in list(list(type = "none"), list(type = "wrap", var = "cyl", scales = "free_y"),
                 list(type = "grid", rows = "am"), list(type = "grid", rows = "am", cols = "gear"))) {
    v <- .facet_inputs(f)
    expect_identical(.facet_from_inputs(v$split, v$layout, v$by2, v$scales)[names(f)], f)
  }
})

test_that("breaks text parses values and optional labels", {
  expect_identical(.parse_breaks("1\n2 = two\n\nx"), list(breaks = c(1, 2), labels = c("1", "two")))
  expect_identical(.parse_breaks("1\n2"), list(breaks = c(1, 2), labels = NULL))
  expect_identical(.parse_breaks(""), list(breaks = NULL, labels = NULL))
  expect_identical(.format_breaks(c(1, 2), c("a", "b = c")), "1 = a\n2 = b = c")
  expect_identical(.parse_breaks(.format_breaks(c(1, 2), c("a", "b = c")))$labels, c("a", "b = c"))
})

test_that("label defaults follow the theme, also for blank theme_void axes", {
  d <- .label_defaults(list(base = "theme_grey", base_size = 11), "plot.caption")
  expect_equal(d$size, 8.8)
  expect_identical(d$hjust, 1)
  v <- .label_defaults(list(base = "theme_void", base_size = 14), "axis.title.x")
  expect_identical(v, list(size = 14, hjust = 0.5, face = "plain", colour = "black"))
})

test_that("only hex colours reach the generated code", {
  expect_null(.element_text_call(colour = "red); system('x')"))
  expect_identical(deparse1(.element_text_call(colour = "#AbCdEf")), 'element_text(colour = "#AbCdEf")')
})

test_that("switching to an x-only geom drops y", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(g1 = "histogram")
    expect_null(spec()$mapping$y)
    p <- .eval_code(.spec_to_code(spec()), mtcars, "mtcars")
    expect_no_error(ggplot2::ggplot_build(p))
  })
})

test_that("ansi colour codes are stripped from error messages", {
  expect_identical(.strip_ansi("\033[38;5;255mProblem\033[39m"), "Problem")
})

# ============================================================================ #
# History And Variants                                                         #
# ---------------------------------------------------------------------------- #
# undo restores settled specs, a loaded variant becomes the current spec       #
# ============================================================================ #

test_that("undo and redo walk the settled specs", {
  shiny::testServer(.app_server(list(mtcars = mtcars), FALSE), {
    # The debounce timer starts on the flush after a change, then elapses.
    settle <- function(title) {
      s <- spec(); s$labs$title <- title; spec(s)
      session$flushReact()
      session$elapse(400)
    }
    start <- spec()
    settle("One")
    settle("Two")
    session$setInputs(undo = 1)
    expect_identical(spec()$labs$title, "One")
    session$setInputs(undo = 2)
    expect_identical(spec(), start)
    session$setInputs(undo = 3)  # nothing left: stays at the start
    expect_identical(spec(), start)
    session$elapse(400)
    session$setInputs(redo = 1)
    session$setInputs(redo = 2)
    expect_identical(spec()$labs$title, "Two")
    # A new change after undo drops the redo branch.
    session$setInputs(undo = 4)
    session$elapse(400)
    settle("Other")
    session$setInputs(redo = 3)
    expect_identical(spec()$labs$title, "Other")
  })
})

test_that("saved variants can be loaded and deleted", {
  shiny::testServer(.app_server(list(mtcars = mtcars), FALSE), {
    s <- spec(); s$theme$base <- "theme_bw"; spec(s)
    session$setInputs(save_variant = 1)
    s <- spec(); s$theme$base <- "theme_classic"; spec(s)
    session$setInputs(save_variant = 2)
    expect_identical(output$variant_count, "(2)")
    session$setInputs(variant_load1 = 1)
    expect_identical(spec()$theme$base, "theme_bw")
    session$setInputs(variant_del1 = 1)
    expect_identical(output$variant_count, "(1)")
    session$setInputs(variant_load1 = 2)
    expect_identical(spec()$theme$base, "theme_classic")
  })
})

test_that("compare popup offers a colour-blind check per vision type", {
  html <- as.character(shiny::tagList(.cvd_filters(), .cvd_toggle()))
  for (m in c("deutan", "protan", "tritan", "achroma")) {
    expect_match(html, sprintf("<filter id=\"gd-%s\">", m), fixed = TRUE)
    expect_match(html, sprintf("dataset.cvd = &#39;%s&#39;", m), fixed = TRUE)
  }
  # 4 x 5 colour matrix, rows of the deuteranopia matrix with zero offsets.
  values <- regmatches(html, regexpr("values=\"[^\"]+\"", html))
  expect_length(strsplit(sub("values=\"(.*)\"", "\\1", values), " ")[[1]], 20)
  expect_match(values, "0.367322 0.860646 -0.227968 0 0", fixed = TRUE)
})

test_that("the returned plot is the ggplot of the current spec", {
  spec <- .init_spec("mtcars", mtcars)
  spec$labs$title <- "T"
  p <- .plot_from_spec(spec, list(mtcars = mtcars))
  expect_true(.is_ggplot(p))
  expect_identical(p$labels$title, "T")
  # The data lives in p$data only, not a second time in the plot environment.
  expect_false(exists("mtcars", envir = p$plot_env, inherits = FALSE))
  # Only the used columns travel with the plot.
  expect_identical(names(p$data), c("mpg", "cyl"))
  spec$layers[[1]]$mapping$colour <- "am"
  spec$facet <- list(type = "wrap", var = "gear")
  expect_setequal(names(.plot_from_spec(spec, list(mtcars = mtcars))$data), c("mpg", "cyl", "am", "gear"))
  spec$layers[[1]]$geom <- "no_such_geom"
  expect_null(.plot_from_spec(spec, list(mtcars = mtcars)))
})

test_that("the PNG and SVG returns are real files at the preview size", {
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg)) + ggplot2::geom_point()
  png <- .plot_to_file(p, 300, 200, "png")
  expect_s3_class(png, c("graphdesignR_png", "graphdesignR_file"))
  expect_identical(as.integer(png[2:4]), utf8ToInt("PNG"))
  expect_identical(c(attr(png, "width"), attr(png, "height")), c(600, 400))
  expect_output(print(png), "PNG file, 600 x 400 px")
  f <- tempfile(fileext = ".png")
  writeBin(as.vector(png), f)
  expect_identical(readBin(f, "raw", 8), as.vector(png)[1:8])
  expect_output(print(.plot_to_file(p, 360, 216, "svg")), "SVG file, 5.0 x 3.0 in")
  svg <- .plot_to_file(p, 300, 200, "svg")
  expect_match(rawToChar(as.vector(svg)[1:200]), "<svg", fixed = TRUE)
  expect_output(print(svg), "plot.svg")
})

test_that("legend titles, legend text style and direction reach the code", {
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_colours_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(by = "cyl", shape = "gear")
    session$setInputs(title = "Cylinders", title_shape = "Gears", legend_text_bold = 1,
                      position = "bottom", direction = "horizontal")
    code <- .spec_to_code(spec())
    expect_match(code, 'labs(colour = "Cylinders", shape = "Gears")', fixed = TRUE)
    expect_match(code, 'legend.text = element_text(face = "bold")', fixed = TRUE)
    expect_match(code, 'legend.position = "bottom", legend.direction = "horizontal"', fixed = TRUE)
    session$setInputs(position = "right", direction = "")
    expect_no_match(.spec_to_code(spec()), "legend.position", fixed = TRUE)
  })
  p <- ggplot2::ggplot(mtcars, ggplot2::aes(wt, mpg, colour = cyl)) + ggplot2::geom_point() +
    ggplot2::labs(colour = "Cyl") +
    ggplot2::theme(legend.direction = "horizontal", legend.title = ggplot2::element_text(face = "italic"))
  back <- .spec_from_ggplot(p)
  expect_identical(back$labs$colour, "Cyl")
  expect_identical(back$theme$args$legend.direction, "horizontal")
  expect_identical(back$label_style$legend, list(face = "italic"))
})

test_that("stat-computed fill (bin_2d) counts as a legend", {
  s <- .new_spec()
  s$layers[[1]]$geom <- "bin_2d"
  expect_true("fill" %in% .legend_aes_used(s))
  s$layers[[1]]$geom <- "point"
  expect_length(.legend_aes_used(s), 0)
})

test_that("column selects of an old dataset do not reach the spec", {
  # After a dataset switch or undo the old selects can still report once.
  expect_true(.foreign_column("carat", mtcars))
  expect_false(.foreign_column("mpg", mtcars))
  expect_false(.foreign_column("", mtcars))
  expect_false(.foreign_column(.no_column(), mtcars))
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    before <- spec()
    session$setInputs(a1_x = "carat")
    expect_identical(spec(), before)
  })
  shiny::testServer(.mod_facet_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    before <- spec()
    session$setInputs(split = "carat", layout = "wrap", by2 = "", scales = "fixed")
    expect_identical(spec(), before)
  })
  shiny::testServer(.mod_colours_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    before <- spec()
    session$setInputs(by = "carat", size = "depth")
    expect_identical(spec(), before)
  })
})

test_that("a card select's first report is not taken as a choice", {
  # With several card builds in flight, an outdated card reports the chart
  # type it was built with; .app_js marks that first report.
  spec <- shiny::reactiveVal(.init_spec("mtcars", mtcars))
  shiny::testServer(.mod_layer_server, args = list(spec = spec, datasets = list(mtcars = mtcars)), {
    session$flushReact()
    session$setInputs(g1 = "line")
    expect_identical(spec()$layers[[1]]$geom, "line")
    session$setInputs(g1 = "point@init")
    expect_identical(spec()$layers[[1]]$geom, "line")
    session$setInputs(a1_x = "hp@init")
    expect_identical(spec()$mapping$x, "mpg")
  })
})

test_that("chart types are grouped by purpose and each has a group", {
  ch <- .geom_choices()
  expect_null(ch$Other)  # every installed geom has a purpose
  all_geoms <- unlist(ch, use.names = FALSE)
  expect_setequal(all_geoms, c(names(.geom_catalog()), names(.generic_geoms()), names(.ext_geoms())))
  expect_false(anyDuplicated(all_geoms) > 0)
  expect_identical(unname(ch$Relationship[1:3]), c("point", "jitter", "smooth"))
  opts <- .geom_select_options()
  expect_identical(opts$searchField, c("label", "value"))
  expect_s3_class(opts$render, "AsIs")
  # The card itself must build with these options (selectInput has none).
  s <- .init_spec("mtcars", mtcars)
  card <- as.character(.layer_card(shiny::NS("layer"), 1L, s, mtcars))
  expect_match(card, "Search chart types", fixed = TRUE)
})

test_that("y comes back when switching from bars to points", {
  s <- .init_spec("mtcars", mtcars)
  s <- .switch_geom(s, 1, "bar", mtcars)
  expect_null(s$mapping$y)
  s <- .switch_geom(s, 1, "point", mtcars)
  expect_identical(s$mapping$y, "cyl")  # first numeric column that is not x
  expect_null(.render_problem(s, mtcars))
  # Types without y (density) leave it unset.
  expect_null(.switch_geom(.switch_geom(s, 1, "bar", mtcars), 1, "density", mtcars)$mapping$y)
})

test_that("the default mapping puts a date column on x", {
  expect_identical(.default_mapping(ggplot2::economics), list(x = "date", y = "pce"))
  expect_identical(.default_mapping(ggplot2::txhousing), list(x = "date", y = "sales"))
  expect_identical(.default_mapping(mtcars), list(x = "mpg", y = "cyl"))
})

test_that("bin_2d and hex get bins and binwidth fields", {
  for (g in c("bin_2d", "hex")) expect_true(all(c("bins", "binwidth") %in% names(.geom_info(g)$params)))
  s <- .init_spec("mtcars", mtcars)
  s$layers[[1]] <- modifyList(.new_layer("bin_2d"), list(params = list(bins = 10)))
  code <- .spec_to_code(s)
  expect_match(code, "geom_bin_2d(bins = 10)", fixed = TRUE)
  expect_no_error(ggplot2::ggplot_build(.eval_code(code, mtcars, "mtcars")))
  s$layers[[1]]$params <- list()
  expect_match(.spec_to_code(s), "geom_bin_2d()", fixed = TRUE)
})

test_that("axes: zoom and renaming categories", {
  s <- .init_spec("mpg", ggplot2::mpg)
  s$mapping <- list(x = "drv", y = "hwy")
  spec <- shiny::reactiveVal(s)
  shiny::testServer(.mod_axes_server, args = list(spec = spec, datasets = list(mpg = ggplot2::mpg)), {
    session$flushReact()
    session$setInputs(y_min = 15, y_max = 30, y_zoom = TRUE)
    expect_match(.spec_to_code(spec()), "coord_cartesian(ylim = c(15, 30))", fixed = TRUE)
    expect_identical(.axis_summary("y", spec()), "hwy, 15 \u2013 30, zoom")
    # Custom on a category axis lists the categories; an untouched list adds nothing.
    session$setInputs(x_marks = "custom", x_breaks = "")
    expect_null(spec()$scales$x)
    session$setInputs(x_breaks = "4 = 4\nf = Front\nr = r")
    expect_identical(spec()$scales$x$labels, c(f = "Front"))
    session$setInputs(x_marks = "auto")
    expect_null(spec()$scales$x)
  })
})

test_that("the dataset picker offers the caller's data frames first", {
  env <- new.env()
  env$my_df <- data.frame(a = 1:3)
  env$not_df <- 1:3
  expect_identical(names(.env_datasets(env)), "my_df")
  ch <- .dataset_choices(c("my_df", names(.example_datasets())))
  expect_identical(names(ch), c("Your Workspace", "Examples"))
  expect_identical(.dataset_choices(names(.example_datasets())), names(.example_datasets()))
})
