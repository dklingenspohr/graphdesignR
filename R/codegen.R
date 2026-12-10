# graphdesignR code generation - spec in, parseable ggplot2 code out
# Dennis Klingenspohr, 2026
# nolint start

# ============================================================================ #
# Spec To Code                                                                 #
# ---------------------------------------------------------------------------- #
# assembles the ggplot2 call chain, emitting only non-default arguments        #
# ============================================================================ #

#' @noRd
.spec_to_code <- function(spec) {
  # The displayed code is exactly what gets evaluated, so every part here must
  # be valid R on its own — parts are joined with "+" and nothing else.
  head  <- paste0("ggplot(", paste(c(.fmt_name(spec$data_name),
                                      .fmt_aes(spec$mapping)), collapse = ", "), ")")
  parts <- c(head,
             vapply(spec$layers, .fmt_layer, character(1)),
             .fmt_labs(spec$labs),
             .fmt_theme(spec$theme, spec$label_style))
  # ponytail: facet, coord and scales are ignored until stage 08 adds them.
  paste(parts, collapse = " +\n  ")
}

# ============================================================================ #
# Part Builders                                                                #
# ---------------------------------------------------------------------------- #
# one formatter per ggplot2 component, each returning character(0) if empty    #
# ============================================================================ #

#' @noRd
.fmt_aes <- function(mapping) {
  mapping <- .drop_empty(mapping)
  if (length(mapping) == 0) return(character(0))
  # Mappings hold column names as strings; they become bare symbols in aes().
  paste0("aes(", .fmt_args(lapply(mapping, \(col) as.name(col))), ")")
}

#' @noRd
.fmt_layer <- function(layer) {
  params <- .drop_defaults(.drop_empty(layer$params), .geom_defaults(layer$geom))
  args   <- c(.fmt_aes(layer$mapping), if (length(params)) .fmt_args(params))
  paste0("geom_", layer$geom, "(", paste(args, collapse = ", "), ")")
}

#' @noRd
.fmt_labs <- function(labs) {
  labs <- .drop_empty(labs)
  if (length(labs) == 0) return(character(0))
  paste0("labs(", .fmt_args(labs), ")")
}

#' @noRd
.fmt_theme <- function(theme, label_style = list()) {
  # theme_grey(base_size = 11) is what ggplot2 draws anyway, so it adds no code.
  base <- character(0)
  if (theme$base != "theme_grey" || theme$base_size != 11) {
    size <- if (theme$base_size != 11) paste0("base_size = ", theme$base_size) else ""
    base <- paste0(theme$base, "(", size, ")")
  }
  # Label styles join the theme() call; they target their own elements
  # (plot.title, axis.title.x, ...) so nothing in theme$args is overwritten.
  args <- theme$args
  styled <- .label_style_args(label_style)
  args[names(styled)] <- styled
  args <- .drop_empty(args)
  c(base, if (length(args)) paste0("theme(", .fmt_args(args), ")"))
}

#' @noRd
.label_style_args <- function(label_style) {
  els <- .label_elements()
  out <- list()
  for (l in intersect(names(label_style), names(els))) {
    st <- label_style[[l]]
    out[els[[l]]$element] <- list(
      if (isTRUE(st$hidden)) quote(element_blank())
      else .element_text_call(size = st$size, colour = st$colour, face = st$face, hjust = st$hjust)
    )
  }
  out
}

# ============================================================================ #
# Formatting Helpers                                                           #
# ---------------------------------------------------------------------------- #
# value and name formatting shared by all part builders                        #
# ============================================================================ #

#' @noRd
.fmt_args <- function(args) {
  # deparse1() covers strings, numbers, logicals and language objects alike,
  # so theme elements can be stored as quote(element_text(angle = 45)).
  vals <- vapply(args, \(v) if (is.name(v)) .fmt_name(as.character(v)) else deparse1(v),
                 character(1))
  paste(paste(names(args), "=", vals), collapse = ", ")
}

#' @noRd
.fmt_name <- function(x) {
  # Non-syntactic column names (spaces, reserved words) need backticks to parse.
  if (make.names(x) == x) x else paste0("`", gsub("`", "\\\\`", x), "`")
}

#' @noRd
.drop_empty <- function(x) {
  Filter(\(v) !is.null(v) && !identical(v, ""), x)
}

#' @noRd
.drop_defaults <- function(params, defaults) {
  keep <- vapply(names(params),
                 \(n) !(n %in% names(defaults) && identical(params[[n]], defaults[[n]])),
                 logical(1))
  params[keep]
}

#' @noRd
.geom_defaults <- function(geom) {
  # Only constant defaults can be compared: ggplot2 >= 4.0 derives most
  # aesthetics from the theme (from_theme()), those stay in the code if set.
  fn    <- get(paste0("geom_", geom), envir = asNamespace("ggplot2"))
  vals  <- c(as.list(formals(fn)), as.list(fn()$geom$default_aes))
  const <- vapply(vals, \(v) is.atomic(v) && length(v) == 1, logical(1))
  vals[const]
}

# ============================================================================ #
# Code Evaluation                                                              #
# ---------------------------------------------------------------------------- #
# evaluates generated code against the user's data without touching globalenv  #
# ============================================================================ #

#' @noRd
.eval_code <- function(code, data, data_name) {
  # Parent is the ggplot2 namespace so the code runs without library(ggplot2)
  # and never sees or modifies the user's global environment.
  env <- new.env(parent = asNamespace("ggplot2"))
  assign(data_name, data, envir = env)
  eval(parse(text = code), envir = env)
}

# nolint end
