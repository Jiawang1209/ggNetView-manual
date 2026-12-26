# ggNetView <img src="man/figures/logo.png" align="right" width="240" alt="ggNetView logo" />

This manual uses **ggNetView v0.3.0** to build, analyze and visualize biological and ecological networks in R.

[User manual](https://jiawang1209.github.io/ggNetView-manual/) · [Compare Gephi and Pack layouts](#step-4-compare-network-layouts) · [Citation](#citation)

## Installation

You can install the development version of ggNetView from [GitHub](https://github.com/Jiawang1209/ggNetView) with either devtools or pak.

    # install.packages("devtools")
    devtools::install_github("Jiawang1209/ggNetView")

or

    # install.packages("pak")
    pak::pak("Jiawang1209/ggNetView")

## Example 1. Build and plot a network

### Step 1. Load the packages

``` r
library(ggNetView)
library(ggplot2)
library(ggnewscale)
packageVersion("ggNetView")
#> [1] ‘0.3.0’
```

### Step 2. Inspect the example data

The package provides raw counts (`otu_tab`), rarefied counts (`otu_rare`) and relative abundances after rarefaction (`otu_rare_relative`). The network below uses the relative abundances.

``` r
data("otu_tab")

otu_tab[1:5, 1:5]
#>        KO1  KO2  KO3  KO4  KO5
#> ASV_1 1113 1968  816 1372 1062
#> ASV_2 1922 1227 2355 2218 2885
#> ASV_3  568  460  899  902 1226
#> ASV_4 1433  400  535  759 1287
#> ASV_6  882  673  819  888 1475
```

``` r
data("otu_rare")

otu_rare[1:5, 1:5]
#>        KO1  KO2  KO3  KO4  KO5
#> ASV_1  992 1636  604 1084  806
#> ASV_2 1725 1018 1814 1743 2196
#> ASV_3  520  389  687  701  932
#> ASV_4 1280  328  425  580 1004
#> ASV_6  794  557  633  706 1142
```

``` r
data("otu_rare_relative")

otu_rare_relative[1:5, 1:5]
#>              KO1        KO2        KO3        KO4        KO5
#> ASV_1 0.03306667 0.05453333 0.02013333 0.03613333 0.02686667
#> ASV_2 0.05750000 0.03393333 0.06046667 0.05810000 0.07320000
#> ASV_3 0.01733333 0.01296667 0.02290000 0.02336667 0.03106667
#> ASV_4 0.04266667 0.01093333 0.01416667 0.01933333 0.03346667
#> ASV_6 0.02646667 0.01856667 0.02110000 0.02353333 0.03806667
```

The first column of `tax_tab` identifies the features to annotate.

``` r
data("tax_tab")

tax_tab[1:5, 1:5]
#> # A tibble: 5 × 5
#>   OTUID  Kingdom  Phylum          Class          Order
#>   <chr>  <chr>    <chr>           <chr>          <chr>
#> 1 ASV_2  Archaea  Thaumarchaeota  Unassigned     Nitrososphaerales
#> 2 ASV_3  Bacteria Verrucomicrobia Spartobacteria Unassigned
#> 3 ASV_31 Bacteria Actinobacteria  Actinobacteria Actinomycetales
#> 4 ASV_27 Archaea  Thaumarchaeota  Unassigned     Nitrososphaerales
#> 5 ASV_9  Bacteria Unassigned      Unassigned     Unassigned
```

### Step 3. Build the graph

``` r
obj <- build_graph_from_mat(
  mat = otu_rare_relative,
  transfrom.method = "none",
  method = "WGCNA",
  cor.method = "pearson",
  proc = "BH",
  r.threshold = 0.7,
  p.threshold = 0.05,
  node_annotation = tax_tab
)
```

### Step 4. Compare network layouts

Both plots use the same graph, colors and node sizes. With `layout_module = "adjacent"`, ggNetView places nodes from the same module near one another.

#### Gephi with adjacent modules

The `gephi` layout places nodes on concentric rings.

``` r
p1 <- ggNetView(
  graph_obj = obj,
  layout = "gephi",
  layout_module = "adjacent",
  group_by = "Modularity",
  node_fill = "Modularity",
  node_size_range = c(1, 5),
  center = FALSE,
  node_jitter = FALSE,
  shrink = 0.9,
  edge_alpha = 0.2,
  edge_color = "#d9d9d9"
)

p1
```

<img src="man/figures/README-unnamed-chunk-8-1.png" alt="Gephi layout with nodes on concentric rings, colored by module" width="100%" style="display: block; margin: auto;" />

#### Pack with adjacent modules

With `layout = "pack"`, the same 1,951 nodes form a compact disk. The graph still contains 8,732 edges.

``` r
p_pack <- ggNetView(
  graph_obj = obj,
  layout = "pack",
  layout_module = "adjacent",
  group_by = "Modularity",
  node_fill = "Modularity",
  node_size_range = c(1, 5),
  center = FALSE,
  node_jitter = FALSE,
  shrink = 0.9,
  edge_alpha = 0.2,
  edge_color = "#d9d9d9"
)

p_pack
```

<img src="man/figures/README-pack-adjacent-1.png" alt="Pack layout with nodes arranged in a compact disk, colored by module" width="100%" style="display: block; margin: auto;" />

#### Add module outlines and labels

These two plots use `layout_module = "random"` and color edges by the sign of the correlation. The first colors nodes by module and the second by phylum.

``` r
p2 <- ggNetView(
  graph_obj = obj,
  layout = "gephi",
  layout_module = "random",
  group_by = "Modularity",
  node_fill = "Modularity",
  node_size_range = c(1, 5),
  center = FALSE,
  node_jitter = TRUE,
  node_jitter_sd = 0.15,
  shrink = 0.9,
  edge_alpha = 0.2,
  edge_color = "corr_direction",
  module_outline = TRUE,
  module_label = TRUE
)

p2
```

<img src="man/figures/README-unnamed-chunk-9-1.png" alt="Network with module outlines and nodes colored by module" width="100%" style="display: block; margin: auto;" />

``` r
p3 <- ggNetView(
  graph_obj = obj,
  layout = "gephi",
  layout_module = "random",
  group_by = "Modularity",
  node_fill = "Phylum",
  node_size_range = c(1, 5),
  center = FALSE,
  node_jitter = TRUE,
  node_jitter_sd = 0.15,
  shrink = 0.9,
  edge_alpha = 0.2,
  edge_color = "corr_direction",
  module_outline = TRUE,
  module_label = TRUE
)

p3
```

<img src="man/figures/README-unnamed-chunk-10-1.png" alt="Network with module outlines and nodes colored by phylum" width="100%" style="display: block; margin: auto;" />

### Step 5. Save the plots

``` r
dir.create("Output", showWarnings = FALSE)
ggsave(filename = "Output/p1.pdf", plot = p1, height = 10, width = 10)
ggsave(filename = "Output/p_pack.pdf", plot = p_pack, height = 10, width = 10)
ggsave(filename = "Output/p2.pdf", plot = p2, height = 15, width = 15)
ggsave(filename = "Output/p3.pdf", plot = p3, height = 15, width = 15)
```

## Example 2. Link species to four environmental heatmaps

``` r
# load test data in ggNetView
data("Envdf_4st")
data("Spedf")
```

``` r
out1 <- gglink_heatmaps(
  env = Envdf_4st,
  spec = Spedf,
  env_select = list(Env01 = 1:14,
                    Env02 = 15:28,
                    Env03 = 29:42,
                    Env04 = 43:56),
  spec_select = list(Spec01 = 1:8),
  relation_method = "correlation",
  spec_layout = "circle_outline",
  cor.method = "pearson",
  cor.use = "pairwise",
  HeatmapLabelOrient = 45,
  HeatmapLabelSize = 4,
  r = 6,
  orientation = c("top_right", "bottom_right", "top_left", "bottom_left")
)

out1[[1]]
```

<img src="man/figures/README-unnamed-chunk-12-1.png" alt="Species network linked to four environmental heatmaps" width="100%" style="display: block; margin: auto;" />

## Example 3. Select three environmental groups

``` r
out2 <- gglink_heatmaps(
  env = Envdf_4st,
  spec = Spedf,
  env_select = list(Env01 = 1:14,
                    Env03 = 29:40,
                    Env04 = 43:50),
  spec_select = list(Spec01 = 1:8),
  relation_method = "correlation",
  spec_layout = "circle_outline",
  cor.method = "pearson",
  cor.use = "pairwise",
  HeatmapLabelOrient = 45,
  HeatmapLabelSize = 4,
  r = 6,
  orientation = c("top_right", "top_left", "bottom_left")
)

out2[[2]]
```

<img src="man/figures/README-unnamed-chunk-13-1.png" alt="Species network linked to three environmental heatmaps" width="100%" style="display: block; margin: auto;" />

## Session information

``` r
sessionInfo()
```

## Citation

Liu, Y., & Wang, C. (2026). ggNetView: An R package for reproducible biological network analysis and visualization. *Methods in Ecology and Evolution*, 17, 3405–3417. <https://doi.org/10.1111/2041-210x.70446>

Run `citation("ggNetView")` for the reference and BibTeX entry.

<h4 align="center">©微信公众号 RPython</h4>
