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
