# Perturbation and node removal
# ggNetView 0.5.0. Run in a fresh R session.
stopifnot(packageVersion("ggNetView") == "0.5.0")

# removal-example
library(ggNetView)
library(ggplot2)

vertices9 <- data.frame(
  name = letters[1:9],
  guild = c("Rim", "Rim", "Gate", "Span", "Center",
            "Span", "Gate", "Rim", "Rim"),
  x = c(0, 0, 1:5, 6, 6),
  y = c(1, -1, 0, 0, 0, 0, 0, 1, -1)
)
links9 <- data.frame(
  from = c("a", "a", "b", "c", "d", "e", "f", "g", "g", "h"),
  to   = c("b", "c", "c", "d", "e", "f", "g", "h", "i", "i"),
  weight = 1
)
g9 <- tidygraph::tbl_graph(vertices9, links9, directed = FALSE)


# removal-diagram
start9 <- match(links9$from, vertices9$name)
end9 <- match(links9$to, vertices9$name)
ggplot(vertices9, aes(x, y)) +
  geom_segment(
    data = links9, colour = "#556B7E",
    aes(x = vertices9$x[start9], y = vertices9$y[start9],
        xend = vertices9$x[end9], yend = vertices9$y[end9])
  ) +
  geom_point(size = 9, colour = ifelse(vertices9$name == "e",
                                       "#C54C1F", "#245574")) +
  geom_text(aes(label = name), colour = "white", size = 4.5) +
  coord_equal(clip = "off") + theme_void()


# removal-individual
single9 <- get_node_robustness(g9, target = c("a", "c", "e"))
single9$node_info[, c("name", "delta_lcc", "delta_components",
                      "delta_connectivity", "delta_efficiency")]


# removal-check
cut9 <- get_network_perturbation(
  g9, strategy = "manual", target = "e", return_graph = TRUE
)
stopifnot(
  isTRUE(all.equal(subset(single9$topology, name == "e")$loss,
                   cut9$topology$loss)),
  isTRUE(all.equal(sort(igraph::components(cut9$graph)$csize), c(4, 4)))
)
cut9$removed_edges[, c("from", "to")]


# removal-attacks
attack9 <- function(strategy, adaptive = FALSE) {
  get_network_perturbation(
    g9, strategy = strategy, fractions = (1:9) / 9,
    centrality = "degree", adaptive = adaptive,
    bootstrap = 39, seed = 1115, return_graph = TRUE, plot = FALSE
  )
}
random9 <- attack9("random")
fixed9 <- attack9("targeted")
adaptive9 <- attack9("targeted", adaptive = TRUE)

subset(fixed9$removed_nodes, n_removed == 3)$name
subset(adaptive9$removed_nodes, n_removed == 3)$name


# removal-curve
# Label the two targeted series separately in the plotting copy.
curves9 <- rbind(
  transform(random9$curve, strategy = "Random"),
  transform(fixed9$curve, strategy = "Fixed degree"),
  transform(adaptive9$curve, strategy = "Adaptive degree")
)
# Draw a ribbon only for the simulated series.
curves9$value_se[curves9$strategy != "Random"] <- 0
cols9 <- c(Random = "#127E74", "Fixed degree" = "#315EAA",
           "Adaptive degree" = "#C54C1F")
ggnetview_perturbation_curve(curves9, metric = "LCC_fraction") +
  scale_colour_manual(values = cols9) + scale_fill_manual(values = cols9) +
  scale_x_continuous(breaks = (0:9) / 9, labels = 0:9) +
  labs(x = "Number of nodes selected for removal",
       y = "Largest component / 9", colour = NULL, fill = NULL) +
  theme(aspect.ratio = 0.52, legend.position = "top")


# removal-area
lcc9 <- subset(adaptive9$curve, metric == "LCC_fraction")
area9 <- sum(diff(lcc9$fraction) *
             (head(lcc9$value, -1) + tail(lcc9$value, -1)) / 2)
stopifnot(isTRUE(all.equal(area9, adaptive9$robustness_index$R_index)))
c(fixed = fixed9$robustness_index$R_index, adaptive = area9)


# removal-critical
points9 <- get_network_critical_point(
  adaptive9, metric = "LCC_fraction", method = "all", threshold = 0.5
)
points9[, c("method", "previous_fraction", "fraction", "value", "status")]


# removal-union
joint9 <- get_network_perturbation(
  g9, strategy = "module", module_col = "guild",
  target = c("Gate", "Span"), return_graph = TRUE
)
joint9$removed_nodes[, c("name", "guild")]


# removal-families
data("otu_rare_relative")
data("otu_sample")
data("tax_tab")

family_mat <- as.matrix(otu_rare_relative)
top80 <- order(rowSums(family_mat), decreasing = TRUE)[1:80]
family_mat <- family_mat[top80, , drop = FALSE]
family_tax <- tax_tab[tax_tab$OTUID %in% rownames(family_mat), ]
family_groups <- c("WT", "KO", "OE")

family_graphs <- setNames(lapply(family_groups, function(group) {
  ids <- otu_sample$Sample[otu_sample$Group == group]
  build_graph_from_mat(
    mat = family_mat[, ids, drop = FALSE],
    method = "cor", cor.method = "spearman",
    r.threshold = 0.6, p.threshold = 0.05, proc = "none",
    node_annotation = family_tax, module.method = "Fast_greedy",
    seed = 1115
  )
}), family_groups)

families <- get_network_perturbation(
  graph_obj_list = family_graphs, strategy = "group",
  group_by = "Family", target = "all", return_graph = TRUE
)
vapply(family_graphs, igraph::vcount, numeric(1))


# removal-heatmap
ggnetview_perturbation_heatmap(
  families, metric = "Natural_connectivity",
  value = "relative_loss", digits = 3
) + labs(title = "Natural connectivity after family removal",
         fill = "Relative loss")


# removal-ko
subset(families$topology,
       metric == "Natural_connectivity" & network == "KO" &
         target %in% c("Gaiellaceae", "Cryptosporangiaceae"),
       select = c(target, n_removed, before, after, relative_loss))


# removal-survivor-graph
ko_after <- families$graph$KO$Gaiellaceae
igraph::vcount(ko_after)
with(subset(families$removed_nodes,
            network == "KO" & target == "Gaiellaceae"), table(reason))


# removal-null
matched9 <- get_network_perturbation(
  g9, strategy = "group", group_by = "guild",
  null_model = "degree", bootstrap = 99, seed = 1115
)
subset(matched9$topology, metric == "LCC_fraction",
       select = c(target, loss, null_mean, null_sd, SES, p_value, FDR))


# removal-press
spread9 <- get_node_influence(g9, source = "e", alpha = 0.5)
press9 <- press_perturbation(g9, source = "e")
stopifnot(press9$stable, abs(press9$eigen_real_max + 1) < 1e-8)
merge(get_graph_nodes(spread9)[, c("name", "Influence")],
      press9$response, by = "name")
