# graphdesignR geom previews - renders the hover thumbnails of the geom list
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Geom Preview Thumbnails                                                      #
# ---------------------------------------------------------------------------- #
# one small png per catalog geom into inst/www/geoms; rerun after adding a     #
# geom to R/geom_catalog.R                                                     #
# ============================================================================ #

library(ggplot2)

# Pre-rendered instead of drawn at app start: forty-odd plots would add a
# noticeable delay to every launch, and the pictures never change.
set.seed(1)  # jitter, ribbon: the same picture on every rerun
boxes <- subset(mpg, class %in% c("compact", "midsize", "suv", "pickup"))
bars  <- data.frame(x = c("A", "B", "C", "D"), y = c(3, 5, 2, 4))
grid  <- expand.grid(x = 1:12, y = 1:8)
grid$z <- with(grid, sin(x / 2) + cos(y / 2))
cars  <- head(mtcars[order(mtcars$wt), ], 8)
cars$name <- rownames(cars)
t      <- seq(0, 4 * pi, length.out = 200)
spiral <- data.frame(x = t * cos(t), y = t * sin(t))
poly   <- data.frame(x = c(1, 3, 4, 2.5, 0.5), y = c(1, 0.5, 2.5, 4, 3))
ranges <- data.frame(x = c("A", "B", "C", "D"), y = c(3, 5, 2, 4), lo = c(2, 3.8, 1.2, 3),
                     hi = c(4.2, 6, 3, 5.3))
band   <- data.frame(x = 1:30, y = cumsum(c(5, rnorm(29, sd = 0.6))))
rects  <- data.frame(x0 = c(1, 2, 4, 1.5), x1 = c(3, 5, 6, 2.5), y0 = c(1, 3, 0.5, 4),
                     y1 = c(2.5, 5, 2, 6))
segs   <- data.frame(x = c(1, 2, 3, 1.5), y = c(1, 4, 2, 3), xend = c(3, 4, 5, 4.5),
                     yend = c(3, 2, 5, 1))

plots <- list(
  point     = ggplot(mtcars, aes(wt, mpg)) + geom_point(),
  jitter    = ggplot(boxes, aes(class, hwy)) + geom_jitter(width = 0.25, height = 0),
  line      = ggplot(economics, aes(date, unemploy)) + geom_line(),
  col       = ggplot(bars, aes(x, y)) + geom_col(),
  bar       = ggplot(mpg, aes(class)) + geom_bar(),
  histogram = ggplot(faithful, aes(eruptions)) + geom_histogram(bins = 20),
  boxplot   = ggplot(boxes, aes(class, hwy)) + geom_boxplot(),
  violin    = ggplot(boxes, aes(class, hwy)) + geom_violin(),
  density   = ggplot(faithful, aes(eruptions)) + geom_density(),
  area      = ggplot(economics, aes(date, unemploy)) + geom_area(),
  smooth    = ggplot(mtcars, aes(wt, mpg)) + geom_point(colour = "grey70") +
                geom_smooth(method = "loess", formula = y ~ x),
  tile      = ggplot(grid, aes(x, y, fill = z)) + geom_tile(show.legend = FALSE),
  text      = ggplot(cars, aes(wt, mpg, label = name)) + geom_text(size = 2.5),

  # generic geoms (all other ggplot2 geoms, see .generic_geoms())
  abline         = ggplot(mtcars, aes(wt, mpg)) + geom_point(colour = "grey70") +
                     geom_abline(intercept = 37, slope = -5),
  hline          = ggplot(mtcars, aes(wt, mpg)) + geom_point(colour = "grey70") +
                     geom_hline(yintercept = 20),
  vline          = ggplot(mtcars, aes(wt, mpg)) + geom_point(colour = "grey70") +
                     geom_vline(xintercept = 3.5),
  bin_2d         = ggplot(diamonds, aes(carat, price)) + geom_bin_2d(bins = 25, show.legend = FALSE),
  hex            = ggplot(diamonds, aes(carat, price)) + geom_hex(bins = 20, show.legend = FALSE),
  count          = ggplot(mpg, aes(cty, hwy)) + geom_count(show.legend = FALSE),
  density_2d     = ggplot(faithful, aes(eruptions, waiting)) + geom_density_2d(),
  density_2d_filled = ggplot(faithful, aes(eruptions, waiting)) +
                     geom_density_2d_filled(show.legend = FALSE),
  contour        = ggplot(faithfuld, aes(waiting, eruptions, z = density)) + geom_contour(),
  contour_filled = ggplot(faithfuld, aes(waiting, eruptions, z = density)) +
                     geom_contour_filled(show.legend = FALSE),
  raster         = ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
                     geom_raster(show.legend = FALSE),
  path           = ggplot(spiral, aes(x, y)) + geom_path(),
  polygon        = ggplot(poly, aes(x, y)) + geom_polygon(fill = "grey50"),
  step           = ggplot(head(economics, 40), aes(date, unemploy)) + geom_step(),
  rug            = ggplot(mtcars, aes(wt, mpg)) + geom_point() + geom_rug(),
  quantile       = ggplot(mpg, aes(displ, hwy)) + geom_point(colour = "grey70") +
                     geom_quantile(formula = y ~ x, quantiles = c(0.1, 0.5, 0.9)),
  label          = ggplot(cars, aes(wt, mpg, label = name)) + geom_label(size = 2),
  dotplot        = ggplot(mtcars, aes(mpg)) + geom_dotplot(binwidth = 1.5),
  freqpoly       = ggplot(faithful, aes(eruptions)) + geom_freqpoly(bins = 20),
  crossbar       = ggplot(ranges, aes(x, y, ymin = lo, ymax = hi)) + geom_crossbar(width = 0.5),
  errorbar       = ggplot(ranges, aes(x, y, ymin = lo, ymax = hi)) + geom_errorbar(width = 0.3),
  linerange      = ggplot(ranges, aes(x, y, ymin = lo, ymax = hi)) + geom_linerange(),
  pointrange     = ggplot(ranges, aes(x, y, ymin = lo, ymax = hi)) + geom_pointrange(),
  ribbon         = ggplot(band, aes(x, ymin = y - 1, ymax = y + 1)) + geom_ribbon(fill = "grey60") +
                     geom_line(aes(y = y)),
  rect           = ggplot(rects, aes(xmin = x0, xmax = x1, ymin = y0, ymax = y1)) +
                     geom_rect(fill = "grey50", colour = "white"),
  segment        = ggplot(segs, aes(x, y, xend = xend, yend = yend)) + geom_segment(),
  curve          = ggplot(segs, aes(x, y, xend = xend, yend = yend)) + geom_curve(),
  spoke          = ggplot(subset(grid, x %% 2 == 0 & y %% 2 == 0),
                          aes(x, y, angle = z, radius = 0.8)) + geom_spoke(),
  qq             = ggplot(mtcars, aes(sample = mpg)) + geom_qq(),
  qq_line        = ggplot(mtcars, aes(sample = mpg)) + geom_qq() + geom_qq_line(),
  # ggdist (Suggests): only drawn when it is installed
  halfeye        = ggplot(boxes, aes(class, hwy)) + ggdist::stat_halfeye(),
  slab           = ggplot(boxes, aes(class, hwy)) + ggdist::stat_slab(),
  dots           = ggplot(boxes, aes(class, hwy)) + ggdist::stat_dots(),
  pointinterval  = ggplot(boxes, aes(class, hwy)) + ggdist::stat_pointinterval()
)

# Axis text and titles only cost space at thumbnail size; the shape of the
# geom is what has to be recognisable.
thumb <- theme_grey(base_size = 8) +
  theme(axis.title = element_blank(), axis.text = element_blank(),
        axis.ticks = element_blank(), plot.margin = margin(4, 4, 4, 4))

# every geom of the app's list needs a picture (run from the package root)
pkgload::load_all(quiet = TRUE)
missing <- setdiff(unlist(.geom_choices()), names(plots))
if (length(missing)) warning("no preview for: ", paste(missing, collapse = ", "))

out <- file.path("inst", "www", "geoms")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
for (g in names(plots)) {
  ggsave(file.path(out, paste0(g, ".png")), plots[[g]] + thumb,
         width = 2.2, height = 1.5, dpi = 200)  # shown at 220px: sharp on HiDPI
}

# nolint end
