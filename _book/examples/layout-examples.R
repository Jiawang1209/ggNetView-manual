# Recreate the atlas inputs from the data shipped with ggNetView 0.5.0.
library(ggNetView)
library(ggplot2)
data("otu_rare_relative")
data("tax_tab")
network <- build_graph_from_mat(
  otu_rare_relative, transfrom.method = "none",
  method = "WGCNA", cor.method = "pearson", proc = "BH",
  r.threshold = 0.7, p.threshold = 0.05,
  node_annotation = tax_tab, top_modules = 15, seed = 1115
)

# Grow a connected sample from five modules. Each prefix supplies one
# multipartite example. Keep all original edges between the chosen nodes.
sample_networks <- function(network) {
  groups <- c("1", "4", "6", "3", "2")
  sizes <- c(56, 49, 42, 35, 28)
  ids <- which(as.character(igraph::V(network)$Modularity) %in% groups)
  h <- igraph::induced_subgraph(network, ids)
  cc <- igraph::components(h)
  h <- igraph::induced_subgraph(h, which(cc$membership == which.max(cc$csize)))
  modules <- as.character(igraph::V(h)$Modularity)
  adj <- lapply(igraph::as_adj_list(h), as.integer)
  grow <- function() {
    selected <- integer()
    for (i in seq_along(groups)) {
      pool <- which(modules == groups[i])
      for (j in seq_len(sizes[i])) {
        near <- if (!length(selected)) pool else {
          intersect(pool, unique(unlist(adj[selected])))
        }
        if (!length(near)) return(NULL)
        v <- near[sample.int(length(near), 1)]
        selected <- c(selected, v)
        pool <- setdiff(pool, v)
      }
    }
    selected
  }
  set.seed(1115)
  for (attempt in 1:500) {
    selected <- grow()
    if (length(selected)) break
  }
  stopifnot(length(selected) == sum(sizes))
  graphs <- list()
  for (k in 2:5) {
    take <- selected[seq_len(sum(sizes[seq_len(k)]))]
    g <- igraph::induced_subgraph(h, take)
    groups_kept <- factor(as.character(igraph::V(g)$Modularity),
                          levels = groups[seq_len(k)], ordered = TRUE)
    g <- igraph::set_vertex_attr(g, "Modularity", value = groups_kept)
    g <- igraph::set_vertex_attr(g, "Degree", value = igraph::degree(g))
    stopifnot(igraph::is_connected(g))
    graphs[[as.character(k)]] <- tidygraph::as_tbl_graph(g)
  }
  # A simulated GO hierarchy for the circular dendrogram.
  graphs$tree <- build_graph_from_enrichGO(data.frame(
    ONTOLOGY = rep(c("BP", "CC", "MF"), c(14, 11, 9)),
    ID = sprintf("T%02d", 1:34), Count = rep(1:9, length.out = 34)
  ))
  graphs
}
graphs <- sample_networks(network)
graphs$full <- network

base_settings <- function(id, full) {
  p <- list(layout = id, seed = 1115, node_stroke = 0.14, node_color = "white",
            node_fill_values = c("1" = "#176FAB", "4" = "#E69C21", "6" = "#009A80",
                                 "3" = "#D44367", "2" = "#7C51B6"),
            node_size_range = c(1.7, 5.8), edge_color = "#284D6F",
            edge_alpha = 0.23, edge_width = 0.24,
            overlap_span_mm = 135, overlap_padding = 0.28)
  if (full) {
    p$node_fill_values <- setNames(
      c("#166EA5", "#D18812", "#00987D", "#D94759", "#7551AD", "#009FBD",
        "#B54585", "#548326", "#E87336", "#835139", "#5559A2", "#BF8923",
        "#08776C", "#9759AD", "#90AA37", "#AAB5C3"), c(1:15, "Others")
    )
    p$node_size_range <- c(0.67, 2.4)
    p$node_stroke <- 0.07
    p$edge_color <- "#385875"
    p$edge_alpha <- 0.19
    p$edge_width <- 0.15
    p$overlap_span_mm <- 173
    p$overlap_padding <- 0.19
  }
  if (id == "forceatlas2") {
    p$strong_gravity <- TRUE
    p$gravity <- 0.025
    p$iterations <- 800L
  } else if (id == "dendrogram") {
    p$node_color_values <- c("#647787", unname(p$node_fill_values[1:3]))
    p$node_fill_values <- NULL
    p$edge_alpha <- 0.65
  } else if (id %in% c("fr", "fr1", "fr2", "nicely", "nicely1", "kk", "lgl",
                       "stress", "gephi", "pack", "randomly")) {
    p$layout_module <- "adjacent"
    p$center <- FALSE
    p$k_nn <- if (full) switch(id, fr = 52, 12) else
      switch(id, fr = 80, fr1 = 160, kk = 125, lgl = 209, nicely = 80,
             nicely1 = 80, randomly = 125, stress = 160, 60)
  } else if (id != "circlepack") {
    p$layout_module <- "order"
  }
  if (id == "multipartite_linear") p$anchor_dist <- 14
  if (id == "circular_modules_centered") p$center_module <- "4"
  if (id == "core_periphery") p$core_by <- "Degree"
  p
}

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
