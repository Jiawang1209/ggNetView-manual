# Network stability
# ggNetView 0.5.0. Run in a fresh R session.
stopifnot(packageVersion("ggNetView") == "0.5.0")

# stability-scan
library(ggNetView)
data("otu_rare_relative")
x <- as.matrix(otu_rare_relative[1:40, ])
cuts <- c(0.4, 0.5, 0.6, 0.7, 0.8, 0.9)
sweep_r <- get_network_sensitivity(
  x, r.threshold = cuts, p.threshold = 0.05, proc = "BH",
  method = "WGCNA", cor.method = "pearson", seed = 1115
)
sweep_r$summary[, c("r.threshold", "nodes", "edges", "modules",
                    "components", "highest_degree", "highest_nodes")]
patchwork::wrap_plots(
  ggnetview_stability(sweep_r, "edges"),
  ggnetview_stability(sweep_r, "rank", top_n = 3),
  nrow = 1
) & ggplot2::theme(legend.position = "bottom")


# stability-scan-check
pairs_full <- sweep_r$edge_info
recount <- vapply(cuts, function(t) {
  with(pairs_full, sum(is.finite(correlation) & correlation != 0 &
    abs(correlation) >= t & is.finite(p_adjusted) & p_adjusted < 0.05))
}, integer(1))
stopifnot(all(recount == sweep_r$summary$edges),
          sum(pairs_full$n_selected) == sum(recount))


# stability-refits
stable <- get_network_stability(
  x, r.threshold = 0.7, p.threshold = 0.05, proc = "BH",
  method = "WGCNA", cor.method = "pearson",
  bootstrap = 30, replace = FALSE, fraction = 0.8, seed = 1115,
  topology = TRUE, topology.bootstrap = 5, conf.level = 0.90
)
stable$reference
dim(stable$sample_index)
colnames(x)[stable$sample_index[, 1]]


# stability-one-edge
edges <- stable$edge_info
one <- subset(edges, from == "ASV_2" & to == "ASV_33")
one[, c("correlation", "selected", "n_valid", "n_selected", "n_positive")]
one[, c("n_comparable", "n_same_module", "module_frequency")]
with(one, c(selection = selection_frequency, sign = sign_consistency))
ggnetview_stability(stable, "edges") +
  ggplot2::geom_point(data = one, shape = 21, size = 4,
                      fill = "#E59A38", colour = "#503719")


# stability-replay-pair
replay_pair <- function(idx) {
  r <- stats::cor(t(x[, idx, drop = FALSE]))
  df <- length(idx) - 2
  z <- abs(r) * sqrt(df / (1 - r^2))
  p <- 2 * stats::pt(z, df = df, lower.tail = FALSE)
  upper <- upper.tri(r)
  q <- matrix(NA_real_, nrow(x), nrow(x), dimnames = dimnames(r))
  q[upper] <- stats::p.adjust(p[upper], "BH")
  value <- r["ASV_2", "ASV_33"]
  keep <- abs(value) >= 0.7 && q["ASV_2", "ASV_33"] < 0.05
  c(used = keep, positive = keep && value > 0)
}
votes <- apply(stable$sample_index, 2, replay_pair)
rowSums(votes)
stopifnot(sum(votes["used", ]) == one$n_selected,
          sum(votes["positive", ]) == one$n_positive)


# stability-hubs
hubs <- stable$node_info
head(hubs[order(hubs$rank), c("name", "Degree", "rank", "n_present",
                               "degree_median", "rank_median")])
ggnetview_stability(stable, "rank", top_n = 8)


# stability-topology
metrics <- c("Node", "Edge", "Modularity", "Cohension_Negative",
             "Robustness_weight", "Stability")
stopifnot(nrow(stable$topology) == 24L,
          all(stable$topology_draws$Edge == stable$summary$edges))
ggnetview_stability(stable, metric = "topology", topology = metrics)


# stability-topology-check
d <- stable$topology_draws$Edge
row <- subset(stable$topology, Topology == "Edge")
stopifnot(isTRUE(all.equal(
  unname(quantile(d, c(0.05, 0.95))), c(row$lower, row$upper)
)))
