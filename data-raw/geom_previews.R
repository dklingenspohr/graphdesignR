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

# Pre-rendered instead of drawn at app start: thirteen plots would add a
# noticeable delay to every launch, and the pictures never change.
boxes <- subset(mpg, class %in% c("compact", "midsize", "suv", "pickup"))
bars  <- data.frame(x = c("A", "B", "C", "D"), y = c(3, 5, 2, 4))
grid  <- expand.grid(x = 1:12, y = 1:8)
grid$z <- with(grid, sin(x / 2) + cos(y / 2))
cars  <- head(mtcars[order(mtcars$wt), ], 8)
cars$name <- rownames(cars)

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
  text      = ggplot(cars, aes(wt, mpg, label = name)) + geom_text(size = 2.5)
)

# Axis text and titles only cost space at thumbnail size; the shape of the
# geom is what has to be recognisable.
thumb <- theme_grey(base_size = 8) +
  theme(axis.title = element_blank(), axis.text = element_blank(),
        axis.ticks = element_blank(), plot.margin = margin(4, 4, 4, 4))

set.seed(1)  # jitter: the same picture on every rerun
out <- file.path("inst", "www", "geoms")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
for (g in names(plots)) {
  ggsave(file.path(out, paste0(g, ".png")), plots[[g]] + thumb,
         width = 2.2, height = 1.5, dpi = 200)  # shown at 220px: sharp on HiDPI
}

# nolint end
