# ggNetView user manual <img src="man/figures/logo.png" align="right" width="146" alt="ggNetView logo" />

**ggNetView v0.5.0** · Build a biological network in R, check its topology, measure stability and test differences between groups. The walkthroughs use data included with the package.

[**Read online**](https://jiawang1209.github.io/ggNetView-manual/) · [PDF](docs/ggNetView-manual.pdf) · [EPUB](docs/ggNetView-manual.epub) · [Package source](https://github.com/Jiawang1209/ggNetView) · [Release notes](https://github.com/Jiawang1209/ggNetView/blob/main/NEWS.md) · [Zenodo](https://doi.org/10.5281/zenodo.20175075)

[**Reproduce the layout experiments**](https://jiawang1209.github.io/ggNetView-manual/gallery-of-reproducible-examples.html#gallery-layouts) · [Interactive atlas of 68 layouts](https://jiawang1209.github.io/ggNetView-manual/layout-atlas.html) · [R examples](examples/layout-examples.R) · [Measurements](examples/layout-metrics.csv)

## Network analysis in 0.5.0

| Question | Manual | Reproduce it |
|:--|:--|:--|
| How does one network produce 24 statistics? | [Topology formulas](https://jiawang1209.github.io/ggNetView-manual/network-topology-information.html#topology-formulas) and [an interactive node removal experiment](https://jiawang1209.github.io/ggNetView-manual/topology-lab.html) | [Check all 24 values](examples/topology-check.R) |
| Which edges and hubs return when samples change? | [Threshold scans, resampling and topology ranges](https://jiawang1209.github.io/ggNetView-manual/network-stability.html) | [stability.R](examples/stability.R) |
| What changes when a node or a family is removed? | [Attack curves, critical points and matched nulls](https://jiawang1209.github.io/ggNetView-manual/network-perturbation.html) | [perturbation.R](examples/perturbation.R) |
| Which changes involve nodes found in both groups? | [Overlap, rewiring, module preservation and role transitions](https://jiawang1209.github.io/ggNetView-manual/network-turnover.html) | [turnover.R](examples/turnover.R) |
| Do correlations or network properties differ between groups? | [Exact, sampled and restricted permutations](https://jiawang1209.github.io/ggNetView-manual/differential-analysis.html) | [differential.R](examples/differential.R) |
| How can groups share positions and scales? | [Three grouped layouts](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#grouped-layouts), [fixed coordinates](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#layout-reference) and [density maps](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#network-density) | [Explore the new layouts](https://jiawang1209.github.io/ggNetView-manual/layout-atlas.html?family=recent) |

Run each analysis script in a fresh R session with ggNetView 0.5.0. The [build guide](tools/README.md) explains how to regenerate the scripts, diagrams and [RMT score table](examples/rmt-scores.csv).

[![Two seven-edge networks share four links. One shared link changes sign.](docs/ggNetView-manual_files/figure-html/turnover-diagram-1.png)](https://jiawang1209.github.io/ggNetView-manual/network-turnover.html#network-rewiring)

Each network has seven edges. Four connections are shared, including one with a sign reversal. Of the six edges found in only one network, four connect shared nodes and two involve a change in node membership. The [worked example](https://jiawang1209.github.io/ggNetView-manual/network-turnover.html#network-rewiring) separates these contributions to dissimilarity, giving **6/14 = 4/14 + 2/14**.

## One network, two layouts

| [ForceAtlas2](#forceatlas2-and-automatic-node-spacing) | [WGCNA with ordered modules](#wgcna-with-ordered-modules) |
|:---:|:---:|
| [![ForceAtlas2 uses all edges and a gentle pull toward module centers](man/figures/README-forceatlas2-1.png)](#forceatlas2-and-automatic-node-spacing) | [![WGCNA packs each module into a disk](man/figures/README-wgcna-order-1.png)](#wgcna-with-ordered-modules) |

Both views use **1,951 nodes and 8,732 edges**. On the left, edges and a small pull toward assigned modules shape the layout. On the right, each module occupies a disk sized by its node count. The colors mean the same thing in both views.

**Layout controls** · [Tune module attraction](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#module-attraction) · [Separate crowded nodes](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#node-spacing) · [Export fixed coordinates](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#fixed-coordinates) · [Check all nine new arguments](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#layout-controls) · [Browse 68 layouts](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#layout-index)

**Try one comparison** · Run this from the manual repository with ggNetView 0.5.0 installed. The two plots use the same 210 nodes and 716 edges. The second adds node separation after attraction, shrink and jitter.

``` r
source("examples/layout-examples.R")
layout_example("forceatlas2", stage = 3)
layout_example("forceatlas2", stage = 4)
```

## Quick start

[Install ggNetView](#installation), [choose a graph builder](#choosing-a-graph-builder), then follow [Example 1](#example-1-building-and-plotting-a-network) from the bundled data to a PDF. The examples share a single R session.

| Task | Examples |
|----|----|
| Build and inspect a network | [1. Plot a network](#example-1-building-and-plotting-a-network) · [Module outlines](#module-outlines) · [2. Extract a subgraph](#example-2-extracting-a-subgraph) |
| Choose a layout and control spacing | [Rings and packed disks](#plot-the-network) · [ForceAtlas2 and automatic node spacing](#forceatlas2-and-automatic-node-spacing) · [WGCNA + order](#wgcna-with-ordered-modules) · [Layout gallery](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#layout-index) |
| Explore environmental associations | [3. Pearson correlations](#example-3-species-and-environmental-variables) · [4. Filter links](#example-4-filtering-links-and-changing-colors) · [5. Module correlations and Mantel tests](#example-5-modules-and-the-environment) |
| Compare and analyze networks | [6. Compare groups](#example-6-comparing-networks-across-groups) · [7. Network topology](#example-7-network-topology-and-robustness) · [8. Zi-Pi roles](#example-8-zi-pi-node-roles) · [9. RMT threshold](#example-9-selecting-a-correlation-threshold) |

## Citation

> Liu, Y., & Wang, C. (2026). **ggNetView: An R package for reproducible biological network analysis and visualization.** *Methods in Ecology and Evolution*, **17**, 3405–3417.
>
> <https://doi.org/10.1111/2041-210x.70446>

Run `citation("ggNetView")` in R for the reference and BibTeX entry.

## Installation

Use **R 4.2 or later** and a C++ toolchain for source installation. These examples use ggNetView 0.5.0. For a local install, run `R CMD INSTALL .` in the **ggNetView package** directory containing [DESCRIPTION](https://github.com/Jiawang1209/ggNetView/blob/main/DESCRIPTION) after installing its dependencies. This repository contains the manual.

To install from GitHub, run the following in R. Restart R after upgrading and check `packageVersion("ggNetView")` and `find.package("ggNetView")` if the new arguments are unavailable.

``` r
if (!requireNamespace("remotes", quietly = TRUE)) install.packages("remotes")
remotes::install_github("Jiawang1209/ggNetView", upgrade = "never")
```

<details>

<summary>

Install dependencies separately or add optional tools
</summary>

To prepare an R library in advance, install any missing dependencies from CRAN. If WGCNA reports missing Bioconductor dependencies, install `impute` and `preprocessCore` with BiocManager first.

``` r
cran_pkgs <- c(  # Required CRAN packages
  "dplyr", "FNN", "future", "future.apply", "ggforce", "ggnewscale",
  "ggplot2", "ggraph", "ggrepel", "huge", "igraph", "lifecycle", "magrittr",
  "mascarade", "MASS", "Matrix", "patchwork", "progressr", "psych", "purrr",
  "Rcpp", "RcppArmadillo", "readr", "rlang", "scales", "scatterpie",
  "stringr", "tibble", "tidygraph", "tidyr", "vegan", "WGCNA"
)
new_pkgs <- setdiff(
  cran_pkgs,                      # Required packages
  rownames(installed.packages())  # Exclude packages already installed
)
if (length(new_pkgs)) install.packages(new_pkgs)  # Install missing packages
```

The following packages support optional analyses, vignettes and tests. This README uses `ragg` to render the module heatmaps in Example 5.

``` r
optional <- c(  # Packages for optional analyses, documentation and tests
  "boot", "devtools", "dynamicTreeCut", "Hmisc", "influential", "qgraph",
  "RobustRankAggreg", "knitr", "ragg", "rmarkdown", "testthat"
)
missing_pkgs <- setdiff(
  optional,                       # Optional packages
  rownames(installed.packages())  # Exclude packages already installed
)
if (length(missing_pkgs)) install.packages(missing_pkgs)  # Install missing packages
```

</details>

## Choosing a graph builder

ggNetView exports **15** functions in the `build_graph_from_*` family. Choose one based on your input and whether you already have module assignments.

### Feature matrices

Arrange **features in rows** and **samples in columns**. Give each feature a unique ID across all matrices. If you supply `node_annotation`, put these IDs in its first column.

| Input | Function | How modules are assigned |
|----|----|----|
| One matrix | `build_graph_from_mat()` | Detect communities in a single network |
| Two matrices with the same samples | `build_graph_from_double_mat()` | Detect communities across both feature sets |
| Two matrices with known modules | `build_graph_from_double_mat_with_module()` | Read the `Modularity` column of `node_annotation` |
| Two or more matrices | `build_graph_from_multi_mat()` | Align shared samples and detect communities across feature sets |

The two-matrix and multi-matrix builders default to Pearson correlations between matrices with both filters off. Set `edge_scope = "all"` to include within-matrix pairs. Set `r.threshold` for absolute correlation and `p.threshold` for adjusted p-values. The adjustment specified by `proc` applies to all unique pairs in scope before filtering.

Use `keep_stats = TRUE` in any of the four matrix builders to retain the construction settings and observation counts. With correlation methods, use `get_info_from_graph()` to [check raw and adjusted p-values](https://jiawang1209.github.io/ggNetView-manual/get-network-information.html#edge-statistics).

These four builders support `"cor"`, `"WGCNA"`, `"Hmisc"`, `"SPARCC"` and `"SpiecEasi"`. SPIEC-EASI keeps nonzero model estimates and ignores `r.threshold`, `p.threshold` and `proc`. It returns no pairwise p-values. For multiple inputs, use `transfrom.method` to specify one transformation per matrix. Inspect `matrix_source` on nodes and `p_value` and `p_adjusted` on edges. See [Example 1](#example-1-building-and-plotting-a-network) for a single matrix and the [network construction guide](https://jiawang1209.github.io/ggNetView-manual/multi-omics-network-analysis.html) for multiple matrices.

### Adjacency matrices and existing networks

| Input | Function | When to use it |
|----|----|----|
| One adjacency matrix | `build_graph_from_adj_mat()` | Detect communities from existing connections |
| Adjacency matrix and module labels | `build_graph_from_adj_mat_module()` | Use the `Modularity` column of `node_annotation` |
| Several adjacency matrices for the same features | `build_graph_from_consensus()` | Combine results from multiple inference methods |
| Edge list | `build_graph_from_df()` | Detect communities from `from`, `to` and optional `weight` columns |
| Edge list and module labels | `build_graph_from_module()` | Use the `Modularity` column of `node_annotation` |
| Separate node and edge tables | `build_graph_from_node_edge()` | Keep every listed node, including isolated nodes |
| An igraph object | `build_graph_from_igraph()` | Reuse vertex module labels or detect communities |

For example, the bundled protein interaction data have separate tables for proteins and interactions. Keep all proteins in the node table, even those without an interaction.

``` r
data(
  "ppi_example",         # Protein annotations and interactions
  package = "ggNetView"  # Load the bundled example before attaching the package
)
ppi_graph <- ggNetView::build_graph_from_node_edge(
  node = ppi_example$annotation,  # Protein IDs and group labels
  edge = ppi_example$ppi          # Interaction endpoints and weights
)
```

### Specialized inputs and plots

| Input | Function | When to use it |
|----|----|----|
| WGCNA topological overlap (TOM) edges and modules | `build_graph_from_wgcna()` | Supply long-format edges and a module table with `ID` and `Module` |
| STRING interaction file or data frame | `build_graph_from_stringdb()` | Build a protein interaction network from STRING scores |
| GO enrichment results from clusterProfiler | `build_graph_from_enrichGO()` | Connect ontology categories to enriched GO terms |
| Edge list and node composition data | `build_graph_from_pie()` | Prepare a network with pie charts as nodes |

## Example 1. Building and plotting a network

### Load the packages

``` r
library(ggplot2)     # Plot and export the figures
library(ggnewscale)  # Use separate color scales for different layers
library(ggNetView)   # Load the network functions and datasets
```

### Inspect the data

Rows in `otu_rare_relative` are features, and columns are samples. The first column in `tax_tab` supplies the matching feature IDs.

``` r
data("otu_rare_relative")
data("tax_tab")
otu_rare_relative[1:5, 1:5]
tax_tab[1:5, 1:5]
```

### Build the graph

Keep pairs with an absolute Pearson correlation of at least 0.7 and a Benjamini–Hochberg adjusted p-value below 0.05. The argument name `transfrom.method` follows the package API. Use `"none"` here because the input already contains relative abundances.

``` r
obj <- build_graph_from_mat(
  mat = otu_rare_relative,    # Features in rows, samples in columns
  transfrom.method = "none",  # Use the relative abundances as supplied
  method = "WGCNA",           # Compute correlations with WGCNA
  cor.method = "pearson",     # Use Pearson correlations
  proc = "BH",                # Control the false discovery rate with BH
  r.threshold = 0.7,          # Minimum absolute correlation for an edge
  p.threshold = 0.05,         # Require an adjusted p-value below 0.05
  node_annotation = tax_tab   # Match feature IDs in the first taxonomy column
)

obj
#> # A tbl_graph: 1951 nodes and 8732 edges
```

### Plot the network

Both plots use `layout_module = "adjacent"` to keep nodes from the same module close together. The first uses `layout = "gephi"` to place nodes on concentric rings.

``` r
p1 <- ggNetView(
  graph_obj = obj,             # Use the graph built from relative abundances
  layout = "gephi",            # Arrange positions on concentric rings
  layout_module = "adjacent",  # Place nodes from the same module together
  group_by = "Modularity",     # Group nodes by their module assignments
  node_fill = "Modularity",    # Color nodes by module
  node_size_range = c(1, 5),   # Map degree to this range of point sizes
  center = FALSE,              # Allow a random starting position
  node_jitter = FALSE,         # Keep positions free of random offsets
  shrink = 0.9,                # Keep 90% of the within-module spread
  edge_alpha = 0.2,            # Keep edges faint so nodes stand out
  edge_color = "#d9d9d9"       # Draw the edges in light gray
)

p1
```

<img src="man/figures/README-p1-gephi-adjacent-d56fce16.png" alt="Network with nodes colored by module and gray edges" width="100%" style="display: block; margin: auto;" />

Change only `layout` to `"pack"` to arrange the same nodes in a compact disk. The colors still identify the same modules. See the [layout gallery](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#layout-index) for more options.

``` r
p1_pack <- ggNetView(
  graph_obj = obj,             # Use the graph built from relative abundances
  layout = "pack",             # Fill a disk with node positions
  layout_module = "adjacent",  # Place nodes from the same module together
  group_by = "Modularity",     # Group nodes by their module assignments
  node_fill = "Modularity",    # Color nodes by module
  node_size_range = c(1, 5),   # Map degree to this range of point sizes
  center = FALSE,              # Allow a random starting position
  node_jitter = FALSE,         # Keep positions free of random offsets
  shrink = 0.9,                # Keep 90% of the within-module spread
  edge_alpha = 0.2,            # Keep edges faint so nodes stand out
  edge_color = "#d9d9d9"       # Draw the edges in light gray
)

p1_pack
```

<img src="man/figures/README-p1-pack-adjacent-4358be95.png" alt="Network packed into a disk with neighboring nodes from the same module shown in the same color" width="100%" style="display: block; margin: auto;" />

Save the two plots as separate PDFs in the `Output` directory.

``` r
dir.create(
  "Output",             # Folder for the exported figures
  recursive = TRUE,     # Create missing parent directories
  showWarnings = FALSE  # Stay quiet if the directory already exists
)
ggsave(
  filename = "Output/p1.pdf",  # Save the plot as a PDF
  plot = p1,                   # Export the ring layout
  height = 10,                 # Page height in inches
  width = 10                   # Page width in inches
)
ggsave(
  filename = "Output/p1_pack.pdf",  # Save the plot as a PDF
  plot = p1_pack,                   # Export the packed disk
  height = 10,                      # Page height in inches
  width = 10                        # Page width in inches
)
```

### Shared colors for ForceAtlas2 and WGCNA

The next two layouts use the same 1,951 nodes, 8,732 edges and module assignments as the ring and disk layouts above. Run this block once to give each module the same color in both plots.

The 15 main modules each have a distinct color. Edges within a module share its color, so you can follow the gray-blue links between groups. Gray nodes belong to smaller modules grouped under `Others`.

``` r
module_colors <- setNames(
  c(  # Colors for modules 1 to 15 and Others
    "#2367AB", "#EF8F20", "#009C8D", "#DB4662", "#785BB9",
    "#28ACCE", "#BF509D", "#67A03D", "#F0693C", "#98664C",
    "#464CA2", "#C49323", "#207764", "#8F458D", "#9EBF42", "#A3B3C3"
  ),
  c(1:15, "Others")  # Match the palette to the group names
)
link_colors <- c(
  module_colors,       # Match edges within each group to its nodes
  between = "#465F7B"  # Draw links between groups in gray-blue
)

# Give each edge a color group without changing the original graph.
links <- igraph::as_edgelist(
  obj,           # Read the original network
  names = FALSE  # Return numeric vertex indices
)
module <- as.character(igraph::V(obj)$Modularity)  # Read the module IDs as text
left <- module[links[, 1]]  # Group at the first endpoint of each edge
right <- module[links[, 2]]  # Group at the second endpoint of each edge
module_graph <- igraph::set_edge_attr(
  obj,              # Read the original network
  "link_group",     # Name the new edge attribute
  value = ifelse(   # Set one color group per edge
    left == right,  # Check whether the endpoint groups match
    left,           # Use the shared group ID if they match
    "between"       # Otherwise use the between-group color
  )
)
```

### ForceAtlas2 and automatic node spacing

In the [left panel](#one-network-two-layouts), connected nodes attract each other and all nodes repel each other. The [shared colors](#shared-colors-for-forceatlas2-and-wgcna) let you follow connections between the densely linked parts of each module.

``` r
p_fa2 <- ggNetView(
  graph_obj = module_graph,           # Use the graph with edge color groups
  layout = "forceatlas2",             # Position nodes using attraction and repulsion
  seed = 28,                          # Reproduce the initial node positions
  iterations = 800,                   # Run 800 force updates
  strong_gravity = TRUE,              # Increase the pull with distance from the origin
  gravity = 0.125,                    # Control the strength of the inward pull
  group_by = "Modularity",            # Group nodes by their module assignments
  module_strength = 0.25,             # Gently pull nodes toward their module centers
  node_fill = "Modularity",           # Color nodes by module
  node_fill_values = module_colors,   # Match colors to module IDs
  node_size_range = c(0.75, 2.15),    # Map degree to this range of point sizes
  node_color = "white",               # Separate adjacent colors with white borders
  node_stroke = 0.16,                 # Set the width of the node borders
  edge_color = "link_group",          # Color edges by the groups at their endpoints
  edge_color_values = link_colors,    # Use the shared edge palette
  edge_width = 0.16,                  # Set the line width for all edges
  edge_alpha = 0.16,                  # Keep edges faint so nodes stand out
  prevent_overlap = TRUE,             # Separate nodes when the plot is drawn
  overlap_padding = 0.25              # Leave a 0.25 mm gap between node borders
) +
  labs(title = NULL) +                # Omit the automatic title
  theme(
    legend.position = "none",         # Hide the legend for this dense network
    plot.margin = margin(0, 0, 0, 0)  # Remove the outer plot margins
  )

p_fa2
```

`module_strength = 0.25` adds a gentle pull toward the center of each assigned module. Try `0.5` for tighter groups or `0` to let the layout ignore module labels. See the [parameter guide](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#layout-controls) for gravity, repulsion and LinLog settings. The geometric `"gephi"` layout still draws concentric rings.

You can also use `prevent_overlap = TRUE` with other layouts. After any jitter, ggNetView uses the panel dimensions, node sizes and strokes to separate nodes. Here the requested gap is 0.25 mm. Saving the same plot at a new size recalculates that spacing without repeating the simulation.

``` r
for (side in c(12, 18)) {
  ggsave(sprintf("Output/forceatlas2-%dcm.pdf", side),
         p_fa2, height = side, width = side, units = "cm")
}
```

Leave `overlap_span_mm` unset for automatic spacing. If the panel is too small, reduce `node_size_range` or enlarge the output.

For [fixed coordinates](https://jiawang1209.github.io/ggNetView-manual/network-layout.html#fixed-coordinates), use `return_layout = TRUE` together with `prevent_overlap = TRUE` and a positive `overlap_span_mm`. With automatic spacing, the returned data precede draw-time adjustments.

### WGCNA with ordered modules

The [right panel](#one-network-two-layouts) uses `layout = "WGCNA"` to lay out each module independently and pack the modules into disks. Each disk has an area proportional to its node count. With `layout_module = "order"`, ggNetView places the largest modules first and `Others` last. The gray-blue edges show connections between disks, but they do not determine how close the disks are.

This example reuses the [same graph and colors](#shared-colors-for-forceatlas2-and-wgcna). You can use this layout with a graph built from a feature matrix, even without a WGCNA results file.

``` r
p_wgcna <- ggNetView(
  graph_obj = module_graph,           # Reuse the network from the ForceAtlas2 plot
  layout = "WGCNA",                   # Lay out each module in its own disk
  layout_module = "order",            # Match nodes to disks in module size order
  group_by = "Modularity",            # Use the existing module assignments
  seed = 1115,                        # Reproduce the layout inside each disk
  inner_shrink = 0.95,                # Leave a little space around each group
  angle = 38,                         # Rotate the packed disks by 38 degrees
  node_fill = "Modularity",           # Color nodes by module
  node_fill_values = module_colors,   # Keep module colors consistent across plots
  node_size_range = c(0.75, 2.15),    # Use the same degree scale as ForceAtlas2
  node_color = "white",               # Separate neighboring nodes with white borders
  node_stroke = 0.16,                 # Set the width of the node borders
  edge_color = "link_group",          # Distinguish links within and between modules
  edge_color_values = link_colors,    # Use the shared edge palette
  edge_width = 0.16,                  # Set the line width for all edges
  edge_alpha = 0.13,                  # Soften the edges inside dense disks
  prevent_overlap = TRUE,             # Separate nodes when the plot is drawn
  overlap_padding = 0.32              # Leave a 0.32 mm gap between node borders
) +
  labs(title = NULL) +                # Omit the automatic title
  theme(
    legend.position = "none",         # Hide the legend for this dense network
    plot.margin = margin(0, 0, 0, 0)  # Remove the outer plot margins
  )

p_wgcna
```

### Module outlines

`ggNetView()` leaves module outlines off by default. Set `module_outline = TRUE` to draw the default **spline** boundary around each eligible module. In this plot, edge colors show the sign of the correlation and labels identify modules.

``` r
p2 <- ggNetView(
  graph_obj = obj,                # Use the graph built from relative abundances
  layout = "gephi",               # Arrange positions on concentric rings
  layout_module = "adjacent",     # Place nodes from the same module together
  group_by = "Modularity",        # Group nodes by their module assignments
  node_fill = "Modularity",       # Color nodes by module
  node_size_range = c(1, 5),      # Map degree to this range of point sizes
  center = FALSE,                 # Allow a random starting position
  node_jitter = TRUE,             # Add small random offsets to node positions
  node_jitter_sd = 0.15,          # Set the standard deviation of the offsets
  edge_color = "corr_direction",  # Color edges by correlation sign
  shrink = 0.9,                   # Keep 90% of the within-module spread
  edge_alpha = 0.2,               # Keep edges faint so nodes stand out
  module_outline = TRUE,          # Draw a boundary around each main module
  module_label = TRUE             # Show the module names
)

p2
```

<img src="man/figures/README-p2-module-outlines-e39a57a7.png" alt="Labeled modules with spline boundaries and edges colored by correlation sign" width="100%" style="display: block; margin: auto;" />

``` r
ggsave(
  filename = "Output/p2.pdf",  # Save the plot as a PDF
  plot = p2,                   # Export the module outlines
  height = 15,                 # Page height in inches
  width = 15                   # Page width in inches
)
```

| `module_outline_method` | Boundary | Tuning |
|----|----|----|
| `"spline"` (default) | A smooth curve around each module | `module_outline_q` sets the radial quantile |
| `"kde"` | A density contour that can split into several regions | `module_outline_q` sets coverage and `module_outline_bandwidth` controls smoothing |
| `"mascarade"` | Boundaries computed jointly by `mascarade::generateMask()`, including separate regions and holes | Ignores the quantile and bandwidth settings |

`module_outline_expand` scales each polygon about its centroid. Use 1 for the original size or 1.1 to move the vertices 10% farther out. The following call opts into `"mascarade"` and draws dashed boundaries.

``` r
ggNetView(
  graph_obj = obj,                      # Use the graph built from relative abundances
  layout = "gephi",                     # Arrange positions on concentric rings
  layout_module = "adjacent",           # Place nodes from the same module together
  module_outline = TRUE,                # Draw a boundary around each main module
  module_outline_method = "mascarade",  # Estimate boundaries for all modules together
  module_outline_expand = 1.1,          # Expand each boundary by 10%
  module_outline_linetype = 2,          # Use dashed boundaries
  module_outline_width = 1.25           # Set the width of the module boundaries
)
```

<img src="man/figures/README-mascarade-outline-1.png" alt="Joint module boundaries drawn with dashed lines using mascarade" width="100%" style="display: block; margin: auto;" />

`ggNetView_multi_link()` draws circles by default. Set `module_outline = "manual"` there to use the selected method. `network_outline` controls the outer boundary of the entire network separately.

### Color nodes by taxonomy

Keep the module labels and boundaries while mapping the node fill to `Phylum`.

``` r
p3 <- ggNetView(
  graph_obj = obj,                   # Use the graph built from relative abundances
  layout = "gephi",                  # Arrange positions on concentric rings
  layout_module = "adjacent",        # Place nodes from the same module together
  group_by = "Modularity",           # Group nodes by their module assignments
  node_fill = "Phylum",              # Color nodes by phylum
  node_size_range = c(1, 5),         # Map degree to this range of point sizes
  center = FALSE,                    # Allow a random starting position
  node_jitter = TRUE,                # Add small random offsets to node positions
  node_jitter_sd = 0.15,             # Set the standard deviation of the offsets
  edge_color = "corr_direction",     # Color edges by correlation sign
  shrink = 0.9,                      # Keep 90% of the within-module spread
  edge_alpha = 0.2,                  # Keep edges faint so nodes stand out
  module_outline = TRUE,             # Draw a boundary around each main module
  module_outline_method = "spline",  # Fit a smooth curve to each module
  module_label = TRUE                # Show the module names
)

p3
```

<img src="man/figures/README-p3-phylum-fill-af8e9d80.png" alt="Nodes filled by phylum within labeled modules" width="100%" style="display: block; margin: auto;" />

``` r
ggsave(
  filename = "Output/p3.pdf",  # Save the plot as a PDF
  plot = p3,                   # Export the phylum fills
  height = 15,                 # Page height in inches
  width = 15                   # Page width in inches
)
```

Map both the fill and the border of each node to `Phylum`.

``` r
p4 <- ggNetView(
  graph_obj = obj,                   # Use the graph built from relative abundances
  layout = "gephi",                  # Arrange positions on concentric rings
  layout_module = "adjacent",        # Place nodes from the same module together
  group_by = "Modularity",           # Group nodes by their module assignments
  node_fill = "Phylum",              # Color nodes by phylum
  node_color = "Phylum",             # Match the border to the phylum
  node_size_range = c(1, 5),         # Map degree to this range of point sizes
  center = FALSE,                    # Allow a random starting position
  node_jitter = TRUE,                # Add small random offsets to node positions
  node_jitter_sd = 0.15,             # Set the standard deviation of the offsets
  edge_color = "corr_direction",     # Color edges by correlation sign
  shrink = 0.9,                      # Keep 90% of the within-module spread
  edge_alpha = 0.2,                  # Keep edges faint so nodes stand out
  module_outline = TRUE,             # Draw a boundary around each main module
  module_outline_method = "spline",  # Fit a smooth curve to each module
  module_label = TRUE                # Show the module names
)

p4
```

<img src="man/figures/README-p4-phylum-border-c4f07057.png" alt="Node fills and borders colored by phylum" width="100%" style="display: block; margin: auto;" />

``` r
ggsave(
  filename = "Output/p4.pdf",  # Save the plot as a PDF
  plot = p4,                   # Export the phylum fills and borders
  height = 15,                 # Page height in inches
  width = 15                   # Page width in inches
)
```

### Label high-degree nodes

Use `node_label = "top1"` to label one node with the highest degree in each group. `module_label` controls the module labels independently.

``` r
p5 <- ggNetView(
  graph_obj = obj,                   # Use the graph built from relative abundances
  layout = "gephi",                  # Arrange positions on concentric rings
  layout_module = "adjacent",        # Place nodes from the same module together
  group_by = "Modularity",           # Group nodes by their module assignments
  node_fill = "Modularity",          # Color nodes by module
  node_size_range = c(1, 5),         # Map degree to this range of point sizes
  center = FALSE,                    # Allow a random starting position
  node_jitter = TRUE,                # Add small random offsets to node positions
  node_jitter_sd = 0.15,             # Set the standard deviation of the offsets
  edge_color = "corr_direction",     # Color edges by correlation sign
  shrink = 0.9,                      # Keep 90% of the within-module spread
  edge_alpha = 0.2,                  # Keep edges faint so nodes stand out
  module_outline = TRUE,             # Draw a boundary around each main module
  module_outline_method = "spline",  # Fit a smooth curve to each module
  module_label = TRUE,               # Show the module names
  node_label = "top1"                # Label the highest-degree node in each module
)

p5
```

<img src="man/figures/README-p5-high-degree-labels-2fe2abdd.png" alt="Module labels and one highest-degree node label per group" width="100%" style="display: block; margin: auto;" />

``` r
ggsave(
  filename = "Output/p5.pdf",  # Save the plot as a PDF
  plot = p5,                   # Export the labeled network
  height = 15,                 # Page height in inches
  width = 15                   # Page width in inches
)
```

## Example 2. Extracting a subgraph

Select module `"1"` from `obj` in Example 1 and inspect the components returned by `get_subgraph()`.

``` r
Sub_module_1 <- get_subgraph(
  graph_obj = obj,     # Use the graph built from relative abundances
  select_module = "1"  # Extract the nodes and edges of module 1
)
#>    Module Number
#> 1       1    357
#> 2       4    268
#> 3       3    142
#> 4       6    124
#> 5       2     96
#> 6       5     96
#> 7       7     91
#> 8       9     80
#> 9       8     78
#> 10     12     68
#> 11     10     67
#> 12     14     52
#> 13     15     50
#> 14     13     37
#> 15     11     34
#> 16 Others    311

names(Sub_module_1)  # Inspect the components of the extracted subgraph
#> [1] "sub_graph_all"    "stat_module"      "sub_graph_select"
```

## Example 3. Species and environmental variables

Use `gglink_heatmaps()` to link eight species variables to four groups of environmental variables. These two tables have samples in rows. This example uses Pearson correlations and displays the first plot with straight links.

``` r
data("Envdf_4st")  # Environmental measurements for the species table
data("Spedf")      # Samples in rows and species in columns
```

``` r
out1 <- gglink_heatmaps(
  env = Envdf_4st,                  # Environmental measurements by sample
  spec = Spedf,                     # Species measurements by sample
  env_select = list(                # Assign columns to heatmap panels
    Env01 = 1:14,                   # Upper-right panel
    Env02 = 15:28,                  # Lower-right panel
    Env03 = 29:42,                  # Upper-left panel
    Env04 = 43:56                   # Lower-left panel
  ),
  spec_select = list(               # Choose the species to plot at the center
    Spec01 = 1:8                    # Use the first eight species columns
  ),
  relation_method = "correlation",  # Correlate species with each variable
  spec_layout = "circle_outline",   # Arrange the species on a circle
  cor.method = "pearson",           # Use Pearson correlations
  cor.use = "pairwise",             # Use complete observations for each pair
  HeatmapLabelOrient = 45,          # Rotate column labels by 45 degrees
  r = 6,                            # Set the radius of the species circle
  distance = 1,                     # Gap between the network and heatmaps
  orientation = c(                  # Place panels in the order of env_select
    "top_right",                    # Position of Env01
    "bottom_right",                 # Position of Env02
    "top_left",                     # Position of Env03
    "bottom_left"                   # Position of Env04
  )
)

out1[[1]]  # Show straight links
```

<img src="man/figures/README-unnamed-chunk-15-1.png" alt="Pearson correlations between species and four groups of environmental variables" width="100%" style="display: block; margin: auto;" />

## Example 4. Filtering links and changing colors

Reuse `Envdf_4st` and `Spedf` from Example 3. Keep links with p-values at or below 0.05, choose a color scale for each environmental block and display the second plot with curved links.

``` r
out2 <- gglink_heatmaps(
  env = Envdf_4st,                  # Environmental measurements by sample
  spec = Spedf,                     # Species measurements by sample
  env_select = list(                # Assign columns to heatmap panels
    Env01 = 1:14,                   # Upper-right panel
    Env03 = 29:40,                  # Upper-left panel
    Env04 = 43:50                   # Lower-left panel
  ),
  spec_select = list(               # Choose the species to plot at the center
    Spec01 = 1:8                    # Use the first eight species columns
  ),
  relation_method = "correlation",  # Correlate species with each variable
  spec_layout = "circle_outline",   # Arrange the species on a circle
  cor.method = "pearson",           # Use Pearson correlations
  cor.use = "pairwise",             # Use complete observations for each pair
  drop_nonsig = TRUE,               # Show only links with p <= 0.05
  HeatmapColorBar = list(           # Low and high colors in panel order
    c("#2166ac", "#b2182b"),        # Color range for Env01
    c("#1b7837", "#762a83"),        # Color range for Env03
    c("#4393c3", "#d6604d")         # Color range for Env04
  ),
  HeatmapPointFill = "#8c6bb1",     # Color link endpoints on the heatmaps
  CorePointFill = "#225ea8",        # Color the central species nodes
  HeatmapLabelOrient = 45,          # Rotate column labels by 45 degrees
  r = 6,                            # Set the radius of the species circle
  distance = 1,                     # Gap between the network and heatmaps
  orientation = c(                  # Place panels in the order of env_select
    "top_right",                    # Position of Env01
    "top_left",                     # Position of Env03
    "bottom_left"                   # Position of Env04
  )
)

out2[[2]]  # Show curved links
```

<img src="man/figures/README-unnamed-chunk-16-1.png" alt="Curved links for significant correlations with three environmental groups" width="100%" style="display: block; margin: auto;" />

## Example 5. Modules and the environment

Build a network with a 0.75 correlation cutoff. The first two plots compare `center = TRUE` and `center = FALSE`. With adjacent placement, this changes where the first module starts.

``` r
data("otu_rare_relative")  # Relative abundances after rarefaction
data("tax_tab")            # Taxonomy keyed by feature ID
data("Envdf_4st_2")        # Environmental measurements for the network samples

graph_obj <- build_graph_from_mat(
  mat = otu_rare_relative,        # Features in rows, samples in columns
  transfrom.method = "none",      # Use the relative abundances as supplied
  node_annotation = tax_tab,      # Match feature IDs in the first taxonomy column
  p.threshold = 0.05,             # Require an adjusted p-value below 0.05
  r.threshold = 0.75,             # Minimum absolute correlation for an edge
  method = "WGCNA",               # Compute correlations with WGCNA
  proc = "BH",                    # Control the false discovery rate with BH
  module.method = "Fast_greedy",  # Detect modules by greedy modularity optimization
  top_modules = 15,               # Keep the 15 largest modules distinct
  seed = 1115                     # Make module detection reproducible
)

graph_obj
#> # A tbl_graph: 1951 nodes and 8732 edges

# Start near the center.
p_sub <- ggNetView(
  graph_obj = graph_obj,       # Use the network built above
  layout = "gephi",            # Arrange positions on concentric rings
  center = TRUE,               # Start the first module near the center
  layout_module = "adjacent",  # Place nodes from the same module together
  group_by = "Modularity",     # Group nodes by their module assignments
  node_fill = "Modularity"     # Color nodes by module
)

p_sub
```

<img src="man/figures/README-unnamed-chunk-17-1.png" alt="Network with a central starting position" width="100%" style="display: block; margin: auto;" />

``` r

# Allow a different starting position.
p_sub2 <- ggNetView(
  graph_obj = graph_obj,       # Use the network built above
  layout = "gephi",            # Arrange positions on concentric rings
  center = FALSE,              # Allow a random starting position
  layout_module = "adjacent",  # Place nodes from the same module together
  group_by = "Modularity",     # Group nodes by their module assignments
  node_fill = "Modularity"     # Color nodes by module
)

p_sub2
```

<img src="man/figures/README-unnamed-chunk-17-2.png" alt="Network with a random starting position" width="100%" style="display: block; margin: auto;" />

Both plots use `module_strength = 0.5` to bring nodes closer to their own module centers. Then `module_outline_method = "mascarade"` estimates all module boundaries together. These settings affect only the plot.

`res[[1]]` shows correlations between module eigengenes (first principal components) and environmental variables with straight links. `res2[[2]]` shows Mantel test results with curved links. By default, each Mantel test compares distances based on all features in one module with distances for one environmental variable. Both `res[[3]]` and `res2[[3]]` contain the full results before significance filtering.

``` r
# Correlations with module eigengenes
res <- ggnetview_modularity_heatmaps(
  graph_obj = graph_obj,                # Use the network built above
  env = Envdf_4st_2,                    # Environmental measurements by sample
  otu_mat = otu_rare_relative,          # Feature abundances for the same samples
  env_select = list(                    # Assign columns to heatmap panels
    Env01 = 1:14,                       # Upper-right panel
    Env02 = 15:28,                      # Lower-right panel
    Env03 = 29:42,                      # Upper-left panel
    Env04 = 43:56                       # Lower-left panel
  ),
  drop_nonsig = TRUE,                   # Show only links with p <= 0.05
  r = 35,                               # Set the radius of the central network
  distance = 5,                         # Gap between the network and heatmaps
  HeatmapLabelOrient = 45,              # Rotate column labels by 45 degrees
  HeatmapLabelSize = 4,                 # Keep long variable names inside the figure
  module_index = "eigengene",           # Use each module's first principal component
  relation_method = "correlation",      # Correlate eigengenes with each variable
  HeatmapColorBar = list(               # Low and high colors in panel order
    c("#2166ac", "#b2182b"),            # Color range for Env01
    c("#1b7837", "#762a83"),            # Color range for Env02
    c("#4393c3", "#d6604d"),            # Color range for Env03
    c("#92c5de", "#f4a582")             # Color range for Env04
  ),
  layout = "gephi",                     # Arrange positions on concentric rings
  layout_module = "adjacent",           # Place nodes from the same module together
  k_nn = 12,                            # Check 12 neighbors during adjacent placement
  module_strength = 0.5,                # Bring nodes closer to their module centers
  shrink = 0.65,                        # Keep 65% of the within-module spread
  node_jitter = TRUE,                   # Add small random offsets to node positions
  node_jitter_sd = 0.1,                 # Set the standard deviation of the offsets
  node_size = 2,                        # Use small points in densely packed groups
  node_stroke = 0.25,                   # Set the width of the node borders
  module_outline = TRUE,                # Draw a boundary around each main module
  module_outline_method = "mascarade",  # Estimate boundaries for all modules together
  module_outline_expand = 1,            # Leave the joint boundaries unscaled
  module_outline_width = 0.65,          # Set the width of the module boundaries
  HeatmapScale = 1.5,                   # Scale the heatmap layout by 1.5
  network_outline = TRUE,               # Draw a circle around the entire network
  module_label = FALSE                  # Leave room for the environmental links
)

res[[1]]  # Show correlations with straight links
```

<img src="man/figures/README-module-heatmaps-1.png" alt="Environmental correlations with module eigengenes" width="100%" style="display: block; margin: auto;" />

``` r

# Mantel tests with module abundance
res2 <- ggnetview_modularity_heatmaps(
  graph_obj = graph_obj,                # Use the network built above
  env = Envdf_4st_2,                    # Environmental measurements by sample
  otu_mat = otu_rare_relative,          # Feature abundances for the same samples
  env_select = list(                    # Assign columns to heatmap panels
    Env01 = 1:14,                       # Upper-right panel
    Env02 = 15:28,                      # Lower-right panel
    Env03 = 29:42,                      # Upper-left panel
    Env04 = 43:56                       # Lower-left panel
  ),
  drop_nonsig = TRUE,                   # Show only links with p <= 0.05
  r = 35,                               # Set the radius of the central network
  distance = 5,                         # Gap between the network and heatmaps
  HeatmapLabelOrient = 45,              # Rotate column labels by 45 degrees
  HeatmapLabelSize = 4,                 # Keep long variable names inside the figure
  module_index = "abundance",           # Use totals for the module summary
  relation_method = "mantel",           # Compare distances using all module features
  HeatmapColorBar = list(               # Low and high colors in panel order
    c("#2166ac", "#b2182b"),            # Color range for Env01
    c("#1b7837", "#762a83"),            # Color range for Env02
    c("#4393c3", "#d6604d"),            # Color range for Env03
    c("#92c5de", "#f4a582")             # Color range for Env04
  ),
  layout = "gephi",                     # Arrange positions on concentric rings
  layout_module = "adjacent",           # Place nodes from the same module together
  k_nn = 12,                            # Check 12 neighbors during adjacent placement
  module_strength = 0.5,                # Bring nodes closer to their module centers
  shrink = 0.65,                        # Keep 65% of the within-module spread
  node_jitter = TRUE,                   # Add small random offsets to node positions
  node_jitter_sd = 0.1,                 # Set the standard deviation of the offsets
  node_size = 2,                        # Use small points in densely packed groups
  node_stroke = 0.25,                   # Set the width of the node borders
  module_outline = TRUE,                # Draw a boundary around each main module
  module_outline_method = "mascarade",  # Estimate boundaries for all modules together
  module_outline_expand = 1,            # Leave the joint boundaries unscaled
  module_outline_width = 0.65,          # Set the width of the module boundaries
  HeatmapScale = 1.5,                   # Scale the heatmap layout by 1.5
  network_outline = TRUE,               # Draw a circle around the entire network
  module_label = FALSE                  # Leave room for the environmental links
)

res2[[2]]  # Show Mantel results with curved links
```

<img src="man/figures/README-module-heatmaps-2.png" alt="Module Mantel tests with curved links" width="100%" style="display: block; margin: auto;" />

## Example 6. Comparing networks across groups

See [ForceAtlas2 for linked networks](https://jiawang1209.github.io/ggNetView-manual/multi-network-and-comparison.html#multi-forceatlas2) to change node spacing within each group.

`ggNetView_multi_link()` uses `otu_sample` to split the samples from Example 1 into groups. It builds a network for each group and arranges the networks around a circle. The first call preserves their relative sizes. Inspect `out1$info` for module overlap across groups.

``` r
data("otu_sample")  # Sample IDs and their group assignments

out1 <- ggNetView_multi_link(
  mat = otu_rare_relative,        # Features in rows, samples in columns
  group_info = otu_sample,        # Match each sample to its network group
  transfrom.method = "none",      # Use the relative abundances as supplied
  r.threshold = 0.7,              # Minimum absolute correlation for an edge
  p.threshold = 0.05,             # Require an adjusted p-value below 0.05
  method = "WGCNA",               # Compute correlations with WGCNA
  cor.method = "pearson",         # Use Pearson correlations
  proc = "BH",                    # Control the false discovery rate with BH
  module.method = "Fast_greedy",  # Detect modules by greedy modularity optimization
  layout_module = "adjacent",     # Place nodes from the same module together
  center = TRUE,                  # Start the first module near the center
  top_modules = 15,               # Keep the 15 largest modules distinct
  layout = "gephi",               # Arrange positions on concentric rings
  shrink = 0.5,                   # Keep 50% of the within-module spread
  scale_groups = FALSE,           # Preserve relative network sizes
  node_jitter = TRUE,             # Add small random offsets to node positions
  node_jitter_sd = 0.3,           # Set the standard deviation of the offsets
  anchor_dist = 30,               # Set the radius of the circle of group centers
  group_label_offset = 4,         # Leave room for labels above each group
  seed = 1115,                    # Make the group layouts reproducible
  orientation = "up",             # Orient the layout upward
  angle = 0                       # Apply no additional rotation
)

p1 <- out1[["p"]]  # Extract the plot at the original group scales
p1
```

<img src="man/figures/README-unnamed-chunk-18-1.png" alt="Linked group networks retaining their relative sizes" width="100%" style="display: block; margin: auto;" />

``` r

out1$info  # Inspect module overlap across groups
#> # A tibble: 18 × 11
#>    modA   modB   overlap sizeA sizeB overlap_coef  pvalue   FDR Group    GroupA GroupB
#>    <chr>  <chr>    <int> <int> <int>        <dbl>   <dbl> <dbl> <chr>    <chr>  <chr>
#>  1 1      3            2    15     7        0.286 0.0307  1     KO_to_OE KO     OE
#>  2 49     6            1     4     3        0.333 0.0333  1     KO_to_OE KO     OE
#>  3 2      8            2    20     3        0.667 0.00867 0.984 KO_to_OE KO     OE
#>  4 7      8            1     4     3        0.333 0.0333  1     KO_to_OE KO     OE
#>  5 11     9            2    13     5        0.4   0.0115  0.984 KO_to_OE KO     OE
#>  6 49     11           1     4     4        0.25  0.0443  1     KO_to_OE KO     OE
#>  7 5      15           2    29     3        0.667 0.0182  1     KO_to_OE KO     OE
#>  8 Others Others     179   219   276        0.817 0.00896 0.984 KO_to_OE KO     OE
#>  9 1      55           4    28    27        0.148 0.0452  1     KO_to_WT KO     WT
#> 10 2      2            4    30    22        0.182 0.0286  1     KO_to_WT KO     WT
#> 11 97     2            2     8    22        0.25  0.0387  1     KO_to_WT KO     WT
#> 12 1      1            5    28    24        0.208 0.00568 0.647 KO_to_WT KO     WT
#> 13 4      4            2    18    11        0.182 0.0488  1     KO_to_WT KO     WT
#> 14 3      6            2    18     8        0.25  0.0264  1     KO_to_WT KO     WT
#> 15 8      16           2    11     7        0.286 0.00759 0.647 KO_to_WT KO     WT
#> 16 Others Others     231   309   378        0.748 0.00660 0.647 KO_to_WT KO     WT
#> 17 3      55           2     6    12        0.333 0.0233  1     OE_to_WT OE     WT
#> 18 9      9            1     3     2        0.5   0.0215  1     OE_to_WT OE     WT
```

Set `scale_groups = TRUE` to put the groups on a common scale. The smaller anchor distance, label offset and jitter match the new scale.

``` r
out2 <- ggNetView_multi_link(
  mat = otu_rare_relative,        # Features in rows, samples in columns
  group_info = otu_sample,        # Match each sample to its network group
  transfrom.method = "none",      # Use the relative abundances as supplied
  r.threshold = 0.7,              # Minimum absolute correlation for an edge
  p.threshold = 0.05,             # Require an adjusted p-value below 0.05
  method = "WGCNA",               # Compute correlations with WGCNA
  cor.method = "pearson",         # Use Pearson correlations
  proc = "BH",                    # Control the false discovery rate with BH
  module.method = "Fast_greedy",  # Detect modules by greedy modularity optimization
  layout_module = "adjacent",     # Place nodes from the same module together
  center = TRUE,                  # Start the first module near the center
  top_modules = 15,               # Keep the 15 largest modules distinct
  layout = "gephi",               # Arrange positions on concentric rings
  shrink = 0.5,                   # Keep 50% of the within-module spread
  scale_groups = TRUE,            # Normalize the networks to a common scale
  node_jitter = TRUE,             # Add small random offsets to node positions
  node_jitter_sd = 0.01,          # Set the standard deviation of the offsets
  anchor_dist = 1,                # Set the radius of the circle of group centers
  seed = 1115,                    # Make the group layouts reproducible
  orientation = "up",             # Orient the layout upward
  angle = 0                       # Apply no additional rotation
)

p2 <- out2[["p"]]  # Extract the plot at the common scale
p2
```

<img src="man/figures/README-unnamed-chunk-19-1.png" alt="Linked group networks on a common scale" width="100%" style="display: block; margin: auto;" />

## Example 7. Network topology and robustness

This network uses a Bonferroni correction. Pass the same abundance matrix, thresholds and correction to `get_network_topology()` to calculate cohesion, robustness and stability. The random-network comparison leaves some of these fields empty by design.

``` r
graph_obj <- build_graph_from_mat(
  mat = otu_rare_relative,    # Features in rows, samples in columns
  transfrom.method = "none",  # Use the relative abundances as supplied
  method = "WGCNA",           # Compute correlations with WGCNA
  proc = "bonferroni",        # Adjust p-values with Bonferroni correction
  r.threshold = 0.7,          # Minimum absolute correlation for an edge
  p.threshold = 0.05,         # Require an adjusted p-value below 0.05
  node_annotation = tax_tab,  # Match feature IDs in the first taxonomy column
  top_modules = 15,           # Keep the 15 largest modules distinct
  seed = 1115                 # Make module detection reproducible
)

graph_obj
#> # A tbl_graph: 236 nodes and 924 edges

topology_with_mat <- get_network_topology(
  graph_obj = graph_obj,      # Use the network built above
  mat = otu_rare_relative,    # Features in rows, samples in columns
  transfrom.method = "none",  # Use the relative abundances as supplied
  method = "WGCNA",           # Compute correlations with WGCNA
  proc = "bonferroni",        # Adjust p-values with Bonferroni correction
  r.threshold = 0.7,          # Match the cutoff used to build the graph
  p.threshold = 0.05,         # Require an adjusted p-value below 0.05
  bootstrap = 100             # Run 100 robustness and random-network trials
)

print(topology_with_mat$topology, n = 24, width = 78)
#> # A tibble: 24 × 3
#>    Topology                Target_network Random_nerwork
#>    <chr>                            <dbl>          <dbl>
#>  1 Node                        236             236
#>  2 Edge                        924             924
#>  3 Degree                        7.83            7.83
#>  4 Distance                      1.53            2.87
#>  5 Diameter                      5               5.11
#>  6 Density                       0.0333          0.0333
#>  7 Transitivity_global           0.849           0.0330
#>  8 Transitivity_local            0.809           0.0336
#>  9 Betweenness                   3.56          220.
#> 10 Betweenness_edge              2.63           86.1
#> 11 Closeness                     0.172           0.00149
#> 12 Eigen_centrality              0.107           0.420
#> 13 Modularity                    0.806           0.318
#> 14 K_core_mean                   6.25            4.80
#> 15 K_core_max                   19               5
#> 16 K_core_min                    1               1.45
#> 17 Network_efficiency            0.0445          0.379
#> 18 Network_info.centrality       0.126           0.203
#> 19 Cohension_Positive            0.000448       NA
#> 20 Cohension_Negative           NA              NA
#> 21 Robustness_weight             0.418          NA
#> 22 Robustness_unweight           0.418          NA
#> 23 Vulenrability                 0.0255          0.00608
#> 24 Stability                     0.418          NA
```

The mean path length of 1.53 counts only connected pairs. Efficiency also includes disconnected pairs, which contribute zero. The two summaries describe different aspects of this fragmented network. The [formula guide](https://jiawang1209.github.io/ggNetView-manual/network-topology-information.html#topology-formulas) walks through the denominators on a smaller graph. Use `topology_with_mat$Robustness` to inspect the 40 removal means.

## Example 8. Zi-Pi node roles

Return to `obj` from Example 1. The within-module degree z-score (Zi) and participation coefficient (Pi) separate peripheral nodes, connectors, module hubs and network hubs. The role counts show why the upper-right quadrant is empty for this dataset.

``` r
nodes_bulk <- get_graph_nodes(obj)      # Get the original node attributes
adj_mat    <- get_graph_adjacency(obj)  # Read the corresponding adjacency matrix

role_palette <- c(
  "Peripherals" = "#377eb8",  # Low Zi and low Pi
  "Connectors" = "#4daf4a",   # Low Zi and high Pi
  "Module hubs" = "#e41a1c",  # High Zi and low Pi
  "Network hubs" = "#ff7f00"  # High Zi and high Pi
)

zp <- ggnetview_zipi(
  nodes_bulk = nodes_bulk,        # Node table with IDs, modules and degrees
  z_bulk_mat = adj_mat,           # Treat nonzero entries as edges
  modularity_col = "Modularity",  # Column containing module assignments
  degree_col = "Degree",          # Validate degrees in the node table
  zi_threshold = 2.5,             # Within-module degree cutoff for hubs
  pi_threshold = 0.62,            # Participation cutoff for cross-module roles
  na.rm = FALSE,                  # Keep nodes with undefined Zi or Pi
  point_colors = role_palette,    # Color points by their assigned roles
  bg_colors = c(                  # Shade the four role regions
    "Peripherals" = "#f0f0f0",    # Low Zi and low Pi
    "Connectors" = "#d9f0d3",     # Low Zi and high Pi
    "Module hubs" = "#fde0dd",    # High Zi and low Pi
    "Network hubs" = "#fee8c8"    # High Zi and high Pi
  ),
  label_colors = role_palette,    # Match role labels to their point colors
  label_size = 5,                 # Set the size of the four role labels
  bg_alpha = 0.35                 # Control the opacity of the shaded regions
)

class(zp)  # Check the result type
#> [1] "list"

names(zp)            # Locate the data and plot components
#> [1] "data" "plot"
table(zp$data$type)  # Count nodes assigned to each role
#>
#>  Peripherals   Connectors  Module hubs Network hubs
#>         1901            8           42            0

zp$plot  # Display the four node roles
```

<img src="man/figures/README-unnamed-chunk-21-1.png" alt="Node roles classified by within-module degree and participation coefficient" width="100%" style="display: block; margin: auto;" />

## Example 9. Selecting a correlation threshold

`ggNetView_RMT()` scans candidate absolute correlation cutoffs using random matrix theory (RMT). It scores the eigenvalue spacing distribution and the effective matrix size at each cutoff. The full scan on `otu_rare_relative` can take several minutes.

Use `out$chosen_threshold` as a candidate for `r.threshold` in `build_graph_from_mat()`. Check the scores in `out$scores` before choosing a cutoff for your own data.

``` r
out <- ggNetView_RMT(
  mat = otu_rare_relative,     # Features in rows, samples in columns
  transfrom.method = "none",   # Use the relative abundances as supplied
  method = "WGCNA",            # Estimate the correlation matrix with WGCNA
  cor.method = "pearson",      # Use Pearson correlations
  unfold.method = "gaussian",  # Unfold eigenvalues with a Gaussian kernel
  bandwidth = "nrd0",          # Select the density bandwidth with nrd0
  nr.fit.points = 20,          # Used only for spline unfolding
  discard.outliers = TRUE,     # Remove outlying eigenvalues using the IQR
  discard.zeros = TRUE,        # Drop rows and columns with no remaining links
  min.mat.dim = 40,            # Stop when fewer than 40 features remain
  max.ev.spacing = 3,          # Limit the spacing range used to score the fit
  save_plots = FALSE,          # Skip diagnostic PNG files
  out_dir = "RMT_plots",       # Destination if plot saving is enabled
  verbose = TRUE,              # Report scan progress in the R console
  seed = 1115                  # Fix the random seed for this scan
)

out$chosen_threshold  # Read the candidate absolute correlation cutoff
#> [1] 0.82
```

## Session information

<details>

<summary>

R version, platform and packages used for these examples
</summary>

``` r
sessionInfo()  # Record the R session and package versions
#> R version 4.6.1 (2026-06-24)
#> Platform: aarch64-apple-darwin23
#> Running under: macOS Tahoe 26.3.1
#>
#> Matrix products: default
#> BLAS:   /Library/Frameworks/R.framework/Versions/4.6/Resources/lib/libRblas.0.dylib
#> LAPACK: /Library/Frameworks/R.framework/Versions/4.6/Resources/lib/libRlapack.dylib;  LAPACK version 3.12.1
#>
#> locale:
#> [1] C.UTF-8/C.UTF-8/C.UTF-8/C/C.UTF-8/C.UTF-8
#>
#> time zone: Asia/Shanghai
#> tzcode source: internal
#>
#> attached base packages:
#> [1] stats     graphics  grDevices utils     datasets  methods   base
#>
#> other attached packages:
#> [1] future_1.70.0    ggNetView_0.5.0  ggnewscale_0.5.2 ggplot2_4.0.3
#>
#> loaded via a namespace (and not attached):
#>   [1] mnormt_2.1.2           deldir_2.0-4           gridExtra_2.3.1
#>   [4] permute_0.9-10         rlang_1.3.0            magrittr_2.0.5
#>   [7] otel_0.2.0             matrixStats_1.5.0      compiler_4.6.1
#>  [10] spatstat.geom_3.8-1    mgcv_1.9-4             systemfonts_1.3.2
#>  [13] vctrs_0.7.3            polylabelr_1.0.0       stringr_1.6.0
#>  [16] pkgconfig_2.0.3        fastmap_1.2.0          backports_1.5.1
#>  [19] labeling_0.4.3         ggraph_2.2.2           utf8_1.2.6
#>  [22] rmarkdown_2.31         preprocessCore_1.74.0  ragg_1.5.2
#>  [25] purrr_1.2.2            xfun_0.60              cachem_1.1.0
#>  [28] goftest_1.2-3          spatstat.utils_3.2-3   tweenr_2.0.3
#>  [31] psych_2.6.5            parallel_4.6.1         cluster_2.1.8.2
#>  [34] R6_2.6.1               stringi_1.8.7          RColorBrewer_1.1-3
#>  [37] spatstat.data_3.1-9    parallelly_1.48.0      spatstat.univar_3.2-0
#>  [40] rpart_4.1.27           Rcpp_1.1.2             iterators_1.0.14
#>  [43] knitr_1.51             future.apply_1.20.2    tensor_1.5.1
#>  [46] WGCNA_1.74             base64enc_0.1-6        FNN_1.1.4.1
#>  [49] Matrix_1.7-5           splines_4.6.1          nnet_7.3-20
#>  [52] igraph_2.3.3           tidyselect_1.2.1       rstudioapi_0.19.0
#>  [55] dichromat_2.0-0.1      abind_1.4-8            viridis_0.6.5
#>  [58] vegan_2.7-5            doParallel_1.0.17      codetools_0.2-20
#>  [61] spatstat.random_3.5-0  spatstat.explore_3.8-1 listenv_1.0.0
#>  [64] lattice_0.22-9         tibble_3.3.1           withr_3.0.3
#>  [67] S7_0.2.2               evaluate_1.0.5         foreign_0.8-91
#>  [70] survival_3.8-6         polyclip_1.10-7        pillar_1.11.1
#>  [73] checkmate_2.3.4        foreach_1.5.2          generics_0.1.4
#>  [76] scales_1.4.0           globals_0.19.1         glue_1.8.1
#>  [79] Hmisc_5.2-6            tools_4.6.1            data.table_1.18.4
#>  [82] fastcluster_1.3.0      graphlayouts_1.2.4     tidygraph_1.3.1
#>  [85] grid_4.6.1             impute_1.86.0          tidyr_1.3.2
#>  [88] colorspace_2.1-3       nlme_3.1-169           ggforce_0.5.0
#>  [91] htmlTable_2.5.0        Formula_1.2-5          cli_3.6.6
#>  [94] spatstat.sparse_3.2-0  textshaping_1.0.5      mascarade_0.4.4
#>  [97] viridisLite_0.4.3      dplyr_1.2.1            gtable_0.3.6
#> [100] dynamicTreeCut_1.63-1  digest_0.6.39          ggrepel_0.9.8
#> [103] htmlwidgets_1.6.4      farver_2.1.2           memoise_2.0.1
#> [106] htmltools_0.5.9        lifecycle_1.0.5        MASS_7.3-65
```

</details>

[GitHub repository](https://github.com/Jiawang1209/ggNetView) · [User manual](https://jiawang1209.github.io/ggNetView-manual/) · [Report an issue](https://github.com/Jiawang1209/ggNetView/issues)

<h4 align="center">

©微信公众号 RPython
</h4>
