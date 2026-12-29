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
