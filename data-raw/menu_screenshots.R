# graphdesignR menu screenshots - renders the sidebar pictures of the README
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Menu Screenshots                                                             #
# ---------------------------------------------------------------------------- #
# one png per sidebar menu into man/figures; rerun after the menus change      #
# (run from the package root, needs chromote and Edge or Chrome)               #
# ============================================================================ #

port <- 8765
out  <- file.path("man", "figures")
edge <- "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
if (file.exists(edge)) Sys.setenv(CHROMOTE_CHROME = edge)

# The app runs in its own R process, as graphdesignR() blocks until it ends.
# A plot with two layers, a colour column and a title fills every menu.
app <- processx::process$new(
  file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript"),
  c("-e", sprintf(paste(
    "pkgload::load_all(quiet = TRUE); library(ggplot2);",
    "options(shiny.port = %d, shiny.launch.browser = FALSE);",
    "graphdesignR(ggplot(mpg, aes(displ, hwy, colour = drv)) + geom_point() +",
    "geom_smooth(method = 'lm') + labs(title = 'Fuel economy and engine size',",
    "x = 'Displacement (l)', y = 'Highway (mpg)') + theme_classic())"), port)),
  stdout = NULL, stderr = log <- tempfile(), cleanup_tree = TRUE
)
on.exit(app$kill_tree(), add = TRUE)

b <- chromote::ChromoteSession$new(width = 1600, height = 1800)
on.exit(b$close(), add = TRUE)
# Load the page once: closing or reloading it ends the app (Save and Exit).
for (i in 1:60) {
  up <- tryCatch({ close(url(sprintf("http://127.0.0.1:%d", port), open = "r")); TRUE }, error = function(e) FALSE)
  if (up) break
  Sys.sleep(1)
}
b$Page$navigate(sprintf("http://127.0.0.1:%d", port))
for (i in 1:30) {
  if (isTRUE(b$Runtime$evaluate("!!document.querySelector('aside.sidebar .nav-link')")$result$value)) break
  Sys.sleep(1)
}
Sys.sleep(3)
if (!isTRUE(b$Runtime$evaluate("!!document.querySelector('aside.sidebar')")$result$value)) {
  stop("the app did not start: ", paste(readLines(log), collapse = "\n"))
}

js <- function(code) b$Runtime$evaluate(code)
menus <- c(Layer = "layer", Geom = "geom", Colours = "colours", Axes = "axes", Text = "text", Style = "style")
for (m in names(menus)) {
  js(sprintf("document.querySelector('.nav-link[data-value=\"%s\"]').click()", m))
  Sys.sleep(1.5)
  # Axes: open the x axis card, so its settings are visible.
  if (m == "Axes") {
    js("document.querySelector('.tab-pane.active .gd-card-toggle')?.click()")
    Sys.sleep(1)
  }
  # Cut to the menu's content: the sidebar itself fills the window height.
  box <- js(paste(
    "(() => { const s = document.querySelector('aside.sidebar').getBoundingClientRect();",
    "const p = document.querySelector('aside.sidebar .tab-pane.active');",
    "const kids = [...p.querySelectorAll('*')].map(e => e.getBoundingClientRect()).filter(r => r.height > 0);",
    "const bottom = Math.max(...kids.map(r => r.bottom));",
    "return [s.left, s.top, s.width, bottom - s.top + 16].join(','); })()"))$result$value
  box <- as.numeric(strsplit(box, ",")[[1]])
  b$screenshot(file.path(out, paste0("menu_", menus[[m]], ".png")),
               cliprect = box, scale = 2)
}

# nolint end
