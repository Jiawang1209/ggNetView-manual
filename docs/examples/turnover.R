# Network overlap and rewiring
# ggNetView 0.5.0. Run in a fresh R session.
stopifnot(packageVersion("ggNetView") == "0.5.0")

# turnover-setup
library(ggNetView)
make_example <- function(edges, signs, ids, modules) {
  vertices <- data.frame(name = ids, Modularity = modules)
  igraph::graph_from_data_frame(
    data.frame(from = substr(edges, 1, 1), to = substr(edges, 2, 2),
               correlation = 0.8 * signs),
    directed = FALSE, vertices = vertices
  )
}
before <- make_example(c("ab", "bc", "cd", "ad", "ef", "ex", "be"),
                       rep(1, 7), c(letters[1:6], "x"),
                       rep(c("North", "South"), c(4, 3)))
after <- make_example(c("ab", "ac", "cd", "bd", "ef", "ey", "be"),
                      c(-1, rep(1, 6)), c(letters[1:6], "y"),
                      rep(c("I", "II", "III"), c(2, 2, 3)))
pair <- list(Before = before, After = after)
overlap <- get_network_overlap(pair)
rw <- get_network_rewiring(pair)


# turnover-diagram
xy_t <- data.frame(name = c(letters[1:6], "x", "y"),
                   x = c(0, 1.5, 1.5, 0, 3, 4.5, 3, 3),
                   y = c(1.5, 1.5, 0, 0, 1.5, 1.5, 0, 0))
draw_t <- function(k) {
  p <- xy_t[xy_t$name %in% igraph::V(pair[[k]])$name, ]
  d <- rw$edge_info[overlap$edge_presence[, k], ]
  d$kind <- ifelse(d$sign_flip %in% TRUE, "Sign reversal", d$change)
  d$x <- p$x[match(d$from, p$name)]
  d$y <- p$y[match(d$from, p$name)]
  d$u <- p$x[match(d$to, p$name)]
  d$v <- p$y[match(d$to, p$name)]
  ggplot2::ggplot(p, ggplot2::aes(x, y)) +
    ggplot2::geom_segment(data = d, linewidth = 1.3,
      ggplot2::aes(xend = u, yend = v, colour = kind)) +
    ggplot2::geom_point(size = 8.2, colour = "#1C3448") +
    ggplot2::geom_text(ggplot2::aes(label = name), colour = "white",
                       size = 4.2, fontface = "bold") +
    ggplot2::scale_colour_manual(NULL, values = c(retained = "#8698A8",
      rewiring = "#008575", turnover = "#CA6E19", "Sign reversal" = "#A13E70"),
      breaks = c("retained", "Sign reversal", "rewiring", "turnover"),
      labels = c("Same sign", "Sign reversal", "Rewiring", "Turnover")) +
    ggplot2::coord_equal(xlim = c(-0.25, 4.75), ylim = c(-0.3, 1.8)) +
    ggplot2::ggtitle(names(pair)[k]) + ggplot2::theme_void() +
    ggplot2::theme(plot.title = ggplot2::element_text(hjust = 0.5, face = "bold"))
}
patchwork::wrap_plots(draw_t(1), draw_t(2), guides = "collect") &
  ggplot2::theme(legend.position = "bottom")


# turnover-overlap
overlap$similarity
overlap$edge_info[, c("from", "to", "core", "unique_to", "sign_changed")]
stopifnot(overlap$similarity$node_jaccard == 6/8,
          overlap$similarity$edge_jaccard == 4/10,
          overlap$similarity$sign_flips == 1)
igraph::V(overlap$unique_graph$Before)$name


# turnover-decomposition
rw$edge_info[, c("from", "to", "status", "change", "sign_flip")]
with(rw$summary, stopifnot(beta_total == 6/14, beta_rewiring == 4/14,
                           beta_turnover == 2/14))
subset(rw$node_info, name %in% c("b", "e"),
       select = c(name, retained, gained, lost, neighbor_jaccard, rewiring))


# turnover-modules
mp <- get_module_preservation(pair, min_shared = 2, min_overlap = 0.5)
mp$module_info[, c("side", "module", "n_nodes", "n_shared",
                   "n_matches", "event_id", "status")]
subset(mp$overlap, matched,
       select = c(modA, modB, overlap, overlap_coef, retention_a,
                  retention_b, FDR))


# turnover-hypergeometric
south <- subset(mp$overlap, modA == "South" & modB == "III")
p_south <- phyper(2 - 1, 2, 6 - 2, 2, lower.tail = FALSE)
stopifnot(abs(south$pvalue - p_south) < 1e-12,
          isTRUE(all.equal(mp$overlap$FDR, p.adjust(mp$overlap$pvalue, "BH"))))
c(p = p_south, adjusted = south$FDR, hub_retention = south$hub_retention)
get_module_preservation(pair, min_shared = 2, alpha = 0.05)$summary


# turnover-roles
roles <- get_node_role_transition(pair)
subset(roles$transitions, status != "retained",
       select = c(name, role_a, role_b, status, pi_a, pi_b))
stopifnot(sum(roles$counts$n) == 8, abs(sum(roles$counts$fraction) - 1) < 1e-12)
ggnetview_role_transition(roles, type = "flow") +
  ggplot2::theme(legend.position = "bottom")


# turnover-microbial
data("otu_rare_relative")
data("otu_sample")
data("tax_tab")
ab <- as.matrix(otu_rare_relative)
ab <- ab[order(rowSums(ab), decreasing = TRUE)[1:80], , drop = FALSE]
taxa <- tax_tab[tax_tab$OTUID %in% rownames(ab), ]
groups <- c("WT", "KO", "OE")
nets <- setNames(lapply(groups, function(group) {
  ids <- otu_sample$Sample[otu_sample$Group == group]
  build_graph_from_mat(
    ab[, ids, drop = FALSE], method = "cor", cor.method = "spearman",
    r.threshold = 0.6, p.threshold = 0.05, proc = "none",
    node_annotation = taxa, module.method = "Fast_greedy",
    keep_stats = TRUE, seed = 1115
  )
}), groups)
three_way <- get_network_overlap(nets, reference = "WT")
three_way$similarity
c(nodes = sum(three_way$node_info$core), edges = sum(three_way$edge_info$core))
get_network_rewiring(nets, reference = "WT")$summary


# turnover-role-matrix
wt_roles <- get_node_role_transition(nets, reference = "WT")
ggnetview_role_transition(wt_roles, type = "heatmap", ncol = 2)
get_module_preservation(nets, reference = "WT", min_shared = 3)$summary
