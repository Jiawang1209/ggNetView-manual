# Run a single panel. The defaults show the fifth step of a small network.
# Examples:
# layout_example("forceatlas2", 2)
# layout_example("WGCNA", full = TRUE)
# layout_test("linlog")
layout_example <- function(layout, stage = 4, full = FALSE) {
  stopifnot(length(stage) == 1, stage %in% 0:4)
  if (full) {
    stopifnot(layout %in% c("pack", "forceatlas2", "fr", "gephi", "circlepack", "WGCNA"),
              stage %in% c(0, 4))
  }
  key <- if (full) "full" else if (layout == "dendrogram") "tree" else
    if (grepl("bipartite", layout)) "2" else if (grepl("tripartite", layout)) "3" else
      if (grepl("quadripartite", layout)) "4" else "5"
  p <- base_settings(layout, full)
  p$graph_obj <- graphs[[key]]
  before <- p
  if (stage >= 1) p$module_strength <- 0.5
  if (stage >= 2) p$shrink <- 0.9
  if (stage >= 3) {
    prior <- if (full) before else p
    prior$return_layout <- TRUE
    d <- do.call(ggNetView, prior)$layout_data$graph_ly_final
    p$node_jitter <- TRUE
    p$node_jitter_sd <- max(diff(range(d$x)), diff(range(d$y))) *
      if (full) 0.0015 else 0.005
  }
  if (stage == 4) p$prevent_overlap <- TRUE
  atlas_plot(p, full)
}

layout_test <- function(name) {
  settings <- experiments()[[name]]
  if (is.null(settings)) stop("Choose a name from names(experiments())")
  p <- utils::modifyList(base_settings(settings$layout, TRUE), settings)
  p$graph_obj <- network
  atlas_plot(p, TRUE)
}

atlas_plot <- function(p, full) {
  pad <- if (full) 0.025 else 0.04
  plot <- do.call(ggNetView, p) + labs(title = NULL, subtitle = NULL) +
    theme(legend.position = "none", plot.margin = margin(0, 0, 0, 0))
  suppressMessages(plot +
    scale_x_continuous(expand = expansion(mult = pad)) +
    scale_y_continuous(expand = expansion(mult = pad)))
}
