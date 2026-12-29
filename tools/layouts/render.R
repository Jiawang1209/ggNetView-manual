# Run from the manual root. Optional first argument is a scratch directory.
# The five cumulative settings and the connected samples follow the supplied
# ggNetView layout study. All positions and images are computed by 0.5.0.
stopifnot(packageVersion("ggNetView") == "0.5.0")
suppressPackageStartupMessages(source("tools/layouts/networks.R"))
stopifnot(igraph::vcount(network) == 1951, igraph::ecount(network) == 8732,
          igraph::ecount(graphs[["5"]]) == 716)
args <- commandArgs(TRUE)
work <- if (length(args)) args[1] else "layout-build"
dir.create(work, showWarnings = FALSE, recursive = TRUE)

layouts <- sub("^create_layout_", "", ls(asNamespace("ggNetView"), pattern = "^create_layout_"))
featured <- c("forceatlas2", "pack", "fr", "gephi", "WGCNA", "circlepack")
priority <- c("forceatlas2", "multipartite_linear", "circular_modules_centered",
              "core_periphery", featured[-1L], "multirings", "dendrogram")
layouts <- c(priority, setdiff(sort(layouts), priority))
stopifnot(length(layouts) == 68L, !anyDuplicated(layouts))
span <- function(d) max(diff(range(d$x)), diff(range(d$y)))

family <- function(id) {
  if (id %in% c("forceatlas2", "fr", "fr1", "fr2", "kk", "lgl", "nicely", "nicely1", "stress")) return("force")
  if (id %in% c("dendrogram", "multirings", "core_periphery")) return("tree")
  if (grepl("partite", id)) return("blocks")
  if (grepl("^circular_modules_", id)) return(if (grepl("_equal_", id)) "equal" else "circular")
  if (grepl("^consensus|^WGCNA$|^circlepack$", id)) return("disks")
  "geometry"
}

source("tools/layouts/settings.R")
source("tools/layouts/experiments.R")
render_row <- function(id, full = FALSE, experiment = NULL) {
  key <- if (full) "full" else if (id == "dendrogram") "tree" else
    if (grepl("bipartite", id)) "2" else if (grepl("tripartite", id)) "3" else
      if (grepl("quadripartite", id)) "4" else "5"
  graph <- graphs[[key]]
  p <- base_settings(id, full)
  prefix <- if (full) paste0("full-", id) else id
  if (!is.null(experiment)) {
    p <- utils::modifyList(p, experiments()[[experiment]])
    prefix <- paste0("test-", experiment)
  }
  previous <- NULL
  steps <- list()
  stages <- if (!is.null(experiment)) 0 else if (full) c(0, 4) else 0:4
  for (stage in stages) {
    if (stage >= 1) p$module_strength <- 0.5
    if (stage >= 2) p$shrink <- 0.9
    if (stage == 3 || (stage == 4 && full)) {
      p$node_jitter <- TRUE
      p$node_jitter_sd <- span(previous) * if (full) 0.0015 else 0.005
    }
    if (stage == 4) p$prevent_overlap <- TRUE
    warning_text <- character()
    out <- withCallingHandlers(
      do.call(ggNetView, c(list(graph_obj = graph, return_layout = TRUE), p)),
      warning = function(w) {
        warning_text <<- c(warning_text, conditionMessage(w))
      }
    )
    d <- out$layout_data$graph_ly_final
    e <- out$layout_data$ggplot_data$ggplot_edge_df
    stopifnot(nrow(d) == igraph::vcount(graph), nrow(e) == igraph::ecount(graph),
              all(is.finite(c(d$x, d$y))), !anyDuplicated(d$name))
    for (end in c("from", "to")) {
      j <- match(e[[paste0(end, "_id")]], d$name)
      stopifnot(all(d$x[j] == e[[paste0(end, "_x")]]),
                all(d$y[j] == e[[paste0(end, "_y")]]))
    }
    plot <- out$plot + labs(title = NULL, subtitle = NULL) +
      theme(legend.position = "none", plot.margin = margin(0, 0, 0, 0))
    pad <- if (full) 0.025 else 0.04
    plot <- suppressMessages(plot +
      scale_x_continuous(expand = expansion(mult = pad)) +
      scale_y_continuous(expand = expansion(mult = pad)))
    dots <- Filter(function(z) "shape" %in% names(z), ggplot_build(plot)$data)[[1]]
    stopifnot(nrow(dots) == nrow(d),
              isTRUE(all.equal(sort(dots$x), sort(d$x))),
              isTRUE(all.equal(sort(dots$y), sort(d$y))))
    radius <- (dots$size + dots$stroke) / 2
    gap <- as.matrix(dist(dots[, c("x", "y")])) * p$overlap_span_mm / span(dots) -
      outer(radius, radius, "+")
    diag(gap) <- Inf
    same <- NA_real_
    if (key != "tree") {
      nb <- FNN::get.knn(as.matrix(d[, c("x", "y")]), k = 10)$nn.index
      m <- as.character(d$Modularity)
      same <- 100 * mean((matrix(m[nb], nrow(d), 10) == m)[m != "Others", ])
    }
    moved <- NA_integer_
    if (stage > 0) {
      j <- match(d$name, previous$name)
      stopifnot(!anyNA(j))
      moved <- sum(sqrt((d$x - previous$x[j])^2 + (d$y - previous$y[j])^2) > 1e-8 * span(d))
    }
    stats <- data.frame(layout = id, family = family(id), input = key,
                        stage, nodes = nrow(d), edges = nrow(e), span_mm = p$overlap_span_mm,
                        overlaps = sum(gap < -1e-5) / 2, gap_mm = min(gap),
                        same10 = same, moved, jitter_sd = if (stage >= 3) p$node_jitter_sd else 0)
    stats$warning <- paste(warning_text, collapse = " | ")
    image <- paste0(prefix, "-", stage, ".png")
    side <- if (full) 1260 else 660
    dpi <- side * 25.4 / ((1 + 2 * pad) * p$overlap_span_mm)
    ragg::agg_png(file.path(work, image), width = side, height = side,
                  res = dpi, background = "white")
    tryCatch(print(plot), finally = dev.off())
    steps[[length(steps) + 1]] <- list(stats = stats, image = image, args = p,
                                       xy = d[, c("name", "x", "y")])
    previous <- d
  }
  saveRDS(steps, file.path(work, paste0(prefix, ".rds")))
  message(prefix, "  ", paste(vapply(steps, function(x) x$stats$overlaps, 0), collapse = " / "))
}

rows <- c(layouts, paste0("full-", featured), paste0("test-", names(experiments())))
writeLines(rows, file.path(work, "rows.txt"))
selected <- if (length(args) > 1) args[-1] else rows
if (identical(selected, "tests")) selected <- grep("^test-", rows, value = TRUE)
for (name in selected) {
  if (startsWith(name, "test-")) {
    key <- sub("^test-", "", name)
    render_row(experiments()[[key]]$layout, TRUE, key)
  } else {
    render_row(sub("^full-", "", name), startsWith(name, "full-"))
  }
}
