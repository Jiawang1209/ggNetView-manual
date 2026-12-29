# Recalculate the 24 target rows of get_network_topology() in ggNetView 0.5.0.
# Run this file in a fresh R session. It uses only the bundled example data.
# The formulas below assume this simple undirected graph and nonnegative inputs.
stopifnot(packageVersion("ggNetView") == "0.5.0")
library(ggNetView)
data("otu_rare_relative")
x <- as.matrix(otu_rare_relative[1:40, ])
g <- build_graph_from_mat(x, method = "WGCNA", cor.method = "pearson",
                          proc = "BH", r.threshold = 0.7, p.threshold = 0.05,
                          seed = 1115, keep_stats = TRUE)
B <- 5L
target <- get_network_topology(g, mat = x, method = "WGCNA",
                               cor.method = "pearson", proc = "BH",
                               r.threshold = 0.7, p.threshold = 0.05,
                               seed = 1115, bootstrap = B)

# Recreate signed Pearson estimates from the data in feature order.
r <- cor(t(x))
df <- ncol(x) - 2
take <- upper.tri(r)
p <- 2 * pt(-abs(r[take]) * sqrt(df / (1 - r[take]^2)), df)
q <- matrix(0, nrow(x), nrow(x))
q[take] <- p.adjust(p, "BH")
diag(r) <- 0
r[abs(r) < 0.7 | (q + t(q)) >= 0.05] <- 0
active <- rowSums(abs(r)) > 0
A <- r[active, active]
abundance <- rowMeans(x[active, ])
W <- abs(A)
H <- 1 * (W > 0)
n <- nrow(H)
k <- rowSums(H)
m <- sum(k) / 2
ids <- rownames(A)
stopifnot(isTRUE(all.equal(W, get_graph_adjacency(g)[ids, ids],
                           tolerance = 1e-12)))

# Floyd-Warshall on unweighted adjacency. Unreachable pairs stay infinite.
paths <- function(H) {
  D <- H
  D[H == 0] <- Inf
  diag(D) <- 0
  for (i in seq_len(nrow(D))) D <- pmin(D, outer(D[, i], D[i, ], "+"))
  D
}
eff <- function(D) mean(1 / D[upper.tri(D)])
D <- paths(H)
d <- D[upper.tri(D) & is.finite(D)]
sums <- rowSums(replace(D, !is.finite(D), 0))
E <- eff(D)
impact <- vapply(seq_len(n), function(i) {
  (E - eff(paths(H[-i, -i]))) / E
}, numeric(1))

# Count triangles, solve the weighted eigenproblem and evaluate modularity.
tri <- diag(H %*% H %*% H) / 2
triples <- choose(k, 2)
vec <- abs(eigen(W, symmetric = TRUE)$vectors[, 1])
# Use precisely the partition chosen by igraph in the original vertex order.
# Membership detection is shared. The score is evaluated from its formula.
part <- igraph::membership(igraph::cluster_fast_greedy(g))[ids]
strength <- rowSums(W)
vol <- sum(strength)
Q <- sum((W - outer(strength, strength) / vol) * outer(part, part, "==")) / vol

# Repeatedly peel vertices whose current degree is below the required order.
core <- integer(n)
for (order_k in seq_len(max(k))) {
  kept <- seq_len(n)
  while (length(kept)) {
    eligible <- rowSums(H[kept, kept, drop = FALSE]) >= order_k
    if (all(eligible)) break
    kept <- kept[eligible]
  }
  core[kept] <- order_k
}

# Same degree denominator for both signs. Exclude zero contributions per sign.
cohesion <- function(part) {
  values <- abundance * rowSums(part) / k
  if (any(values != 0)) mean(values[values != 0]) else NA_real_
}

# Reproduce the order of random draws but sum only the surviving submatrix.
# In this example transfrom.method = "none" consumes no random numbers.
survival <- function(weights) {
  vapply(seq(0.05, 1, by = 0.05), function(f) {
    mean(replicate(B, {
      keep <- setdiff(seq_len(n), sample.int(n, round(f * n)))
      contributions <- A[keep, keep, drop = FALSE] * weights[keep]
      sum(colSums(contributions) > 0) / n
    }))
  }, numeric(1))
}
set.seed(1115)
weighted <- survival(abundance)
unweighted <- survival(rep(1, n))
stopifnot(max(abs(c(weighted, unweighted) - target$Robustness$remain.mean)) < 1e-12)

# Across all shortest paths of length d, the fractions for interior vertices
# sum to d - 1, and those for edges sum to d, even when shortest paths tie.
replay <- c(
  Node = n, Edge = m, Degree = mean(k), Distance = mean(d),
  Diameter = max(d), Density = m / choose(n, 2),
  Transitivity_global = sum(tri) / sum(triples),
  Transitivity_local = mean(tri[triples > 0] / triples[triples > 0]),
  Betweenness = sum(d - 1) / n, Betweenness_edge = sum(d) / m,
  Closeness = mean(1 / sums[sums > 0]),
  Eigen_centrality = mean(vec / max(vec)), Modularity = Q,
  K_core_mean = mean(core), K_core_max = max(core), K_core_min = min(core),
  Network_efficiency = E, Network_info.centrality = sum(impact),
  Cohension_Positive = cohesion(pmax(A, 0)),
  Cohension_Negative = cohesion(pmin(A, 0)),
  Robustness_weight = mean(weighted), Robustness_unweight = mean(unweighted),
  Vulenrability = max(impact), Stability = mean(c(weighted, unweighted))
)
tt <- target$topology
stopifnot(length(replay) == 24L, identical(names(replay), tt$Topology))
check24 <- data.frame(Topology = tt$Topology, package = tt$Target_network,
                      formula = unname(replay),
                      absolute_error = unname(abs(replay - tt$Target_network)))
print(check24, digits = 6, row.names = FALSE)
stopifnot(all(is.finite(check24$absolute_error)), max(check24$absolute_error) < 1e-8)
