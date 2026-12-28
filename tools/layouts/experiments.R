# Additional controlled comparisons on the complete network.
experiments <- function() {
  fa <- list(layout = "forceatlas2", iterations = 800, strong_gravity = TRUE,
             gravity = 0.025, scaling_ratio = 2, prevent_overlap = TRUE)
  options <- list(
    natural = c(fa, list(module_strength = 0)),
    linlog = c(fa, list(module_strength = 0, linlog = TRUE)),
    guided = c(fa, list(module_strength = 0.5)),
    firm = c(fa, list(module_strength = 1.25))
  )
  for (id in c("pack", "gephi", "WGCNA", "fr", "circlepack")) {
    settings <- list(layout = id)
    if (id %in% c("pack", "gephi")) settings$shrink <- 0.9
    if (id == "WGCNA") settings$inner_shrink <- 0.9
    options[[id]] <- settings
    options[[paste0(id, "_new")]] <- c(settings, list(module_strength = 0.5,
                                                     prevent_overlap = TRUE))
  }
  normal <- function(size, span, separate = TRUE) {
    list(layout = "forceatlas2", iterations = 1000, gravity = 1, strong_gravity = FALSE,
         scaling_ratio = 2, linlog = FALSE, module_strength = 0.5, shrink = 0.9,
         node_size_range = c(1, size), node_stroke = 0.3, prevent_overlap = separate,
         overlap_padding = 0.1, overlap_span_mm = span)
  }
  c(options, list(normal_off = normal(5, 180, FALSE), normal = normal(5, 180),
                  crowded = normal(10, 180), wide = normal(10, 360)))
}
