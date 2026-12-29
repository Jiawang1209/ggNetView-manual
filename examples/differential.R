# Differential networks and topology
# ggNetView 0.5.0. Run in a fresh R session.
stopifnot(packageVersion("ggNetView") == "0.5.0")

# diff-edge-fit
library(ggNetView)
data("otu_rare_relative")
data("otu_sample")
dx <- otu_rare_relative[1:8, , drop = FALSE]
de <- get_differential_network(
  dx, otu_sample, groups = c("WT", "KO"),
  cor.method = "spearman", transfrom.method = "none",
  proc = "BH", p.threshold = 0.05,
  permutations = 999, bootstrap = 199, seed = 1115
)
de$sample_counts
de$settings[c("permutation_type", "permutations")]


# diff-edge-table
et <- de$edge_info
largest <- head(order(abs(et$delta), decreasing = TRUE), 4)
cols <- c("from", "to", "r1", "r2", "delta", "p_value", "p_adjusted")
print(et[largest, cols], digits = 3, row.names = FALSE)
c(features = igraph::vcount(de$graph), hits = igraph::ecount(de$graph))


# diff-scatter
ggnetview_differential(de, type = "scatter", top_n = 3) +
  ggplot2::theme(legend.key.width = grid::unit(1.2, "cm"))


# diff-check-exact
xy <- as.matrix(dx[c("ASV_1", "ASV_9"), de$group_info$Sample])
rho <- function(k) stats::cor(xy[1, k], xy[2, k], method = "spearman")
ko <- which(de$group_info$Group == "KO")
observed <- rho(ko) - rho(-ko)
null <- utils::combn(12, 6, function(k) abs(rho(k) - rho(-k)))
valid <- sum(is.finite(null))
extreme <- sum(null >= abs(observed) - 1e-12, na.rm = TRUE)
one <- subset(et, from == "ASV_1" & to == "ASV_9")
stopifnot(abs(observed - one$delta) < 1e-12,
          valid == one$valid_permutations,
          abs(extreme / valid - one$p_value) < 1e-12)
c(extreme = extreme, valid = valid, raw = extreme / valid,
  adjusted = one$p_adjusted)


# diff-intervals
ggnetview_differential(de, type = "interval", top_n = 6)


# diff-network
ggnetview_differential(
  de, type = "network", significant_only = FALSE, top_n = 7,
  node_label = "ALL", node_size = 14
) +
  ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = 0.10)) +
  ggplot2::scale_y_continuous(expand = ggplot2::expansion(mult = 0.10))


# diff-topology-fit
dt <- get_differential_topology(
  dx, otu_sample, groups = c("WT", "KO"),
  method = "WGCNA", cor.method = "spearman",
  r.threshold = 0.7, p.threshold = 0.05, proc = "none",
  topology.proc = "BH", topology.p.threshold = 0.05,
  permutations = 99, topology.bootstrap = 2, seed = 1115
)
tt <- dt$topology
stopifnot(nrow(tt) == 24,
          isTRUE(all.equal(tt$p_adjusted,
                           stats::p.adjust(tt$p_value, "BH", n = 24))))
show <- c("Node", "Edge", "Degree", "Density")
print(tt[tt$Topology %in% show,
         c("Topology", "difference", "valid_permutations",
           "p_value", "p_adjusted")], digits = 3, row.names = FALSE)


# diff-topology-plot
ggnetview_differential(dt, topology = show)


# diff-mc-check
mx <- as.matrix(dx[, dt$group_info$Sample])
avg_degree <- function(j) {
  r <- stats::cor(t(mx[, j]), method = "spearman")
  p <- WGCNA::corPvalueStudent(r, 6)
  adj <- abs(r) >= 0.7 & p < 0.05
  diag(adj) <- FALSE
  sum(adj) / sum(rowSums(adj) > 0)
}
set.seed(1115)
degrees <- replicate(99, {
  j <- sort(sample.int(12, 6))
  abs(avg_degree(j) - avg_degree(-j))
})
target <- subset(tt, Topology == "Degree")
v <- sum(is.finite(degrees))
cutoff <- abs(target$difference) - 1.5e-12
e <- sum(degrees >= cutoff, na.rm = TRUE)
stopifnot(v == target$valid_permutations,
          abs((e + 1) / (v + 1) - target$p_value) < 1e-12)
c(extreme = e, valid = v, raw = (e + 1) / (v + 1))


# diff-paired
set.seed(42)
xm <- matrix(rexp(36), nrow = 3,
             dimnames = list(letters[1:3], paste0("s", 1:12)))
subjects <- data.frame(
  Sample = colnames(xm), Group = rep(c("A", "B", "C"), 4),
  Subject = rep(1:4, each = 3)
)
contrasts_ab_ac <- list(c("A", "B"), c("A", "C"))
dm <- get_differential_network(
  xm, subjects, groups = c("A", "B", "C"),
  comparisons = contrasts_ab_ac, block = "Subject", paired = TRUE,
  permutations = 199, bootstrap = 199, seed = 1115
)
print(dm$overall, digits = 3, row.names = FALSE)
dm$comparisons
dm$settings[c("permutation_type", "permutations")]
dm$pairwise[[1]]$settings[c("permutation_type", "permutations")]


# diff-pairwise-check
all_pairs <- do.call(rbind, lapply(dm$pairwise, function(z) z$edge_info))
bh <- stats::p.adjust(all_pairs$p_value, "BH", n = 6)
stopifnot(isTRUE(all.equal(bh, all_pairs$p_adjusted)))
print(all_pairs[, c("from", "to", "delta", "p_value", "p_adjusted")],
      digits = 3)


# diff-paired-topology
tm <- get_differential_topology(
  xm, subjects, groups = c("A", "B", "C"),
  comparisons = contrasts_ab_ac, block = "Subject", paired = TRUE,
  r.threshold = 0.7, p.threshold = 1, proc = "none",
  permutations = 16, topology.bootstrap = 0, seed = 1115
)
subset(tm$estimates, Topology == "Edge")
subset(tm$overall, Topology == "Edge")
