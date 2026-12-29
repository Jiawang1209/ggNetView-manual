# Run from the manual root. Keep the example graph in one place.
stopifnot(packageVersion("ggNetView") == "0.5.0")
chapter <- readLines("06c-perturbation.Rmd", encoding = "UTF-8")
start <- grep("^```\\{r removal-example,", chapter)
stopifnot(length(start) == 1L)
end <- min(which(seq_along(chapter) > start & chapter == "```"))
example <- chapter[(start + 1L):(end - 1L)]
suppressPackageStartupMessages(eval(parse(text = example)))
ids <- vertices9$name
n <- length(ids)
stopifnot(n == 9L, igraph::ecount(g9) == 10L, identical(ids, letters[1:9]))
scan9 <- get_node_robustness(g9, keep_isolates = TRUE)$topology
base <- subset(scan9, name == ids[1], select = c(metric, before))
stopifnot(nrow(scan9) == 72L, nrow(base) == 8L, !anyDuplicated(base$metric))

# Metric values come directly from the package. Component membership, pair
# counts and the terms of the equations are shown alongside the returned data.
snapshot <- function(graph, tab) {
  cc <- igraph::components(graph)
  m <- igraph::vcount(graph)
  q <- igraph::ecount(graph)
  pairs <- m * (m - 1)
  lengths <- igraph::distances(graph, weights = NA)
  lengths <- lengths[row(lengths) != col(lengths)]
  inv <- sum(1 / lengths)
  # Number of distinct ordered pairs at each finite shortest-path distance.
  paths <- as.data.frame(table(distance = lengths[is.finite(lengths)]))
  paths$distance <- as.numeric(as.character(paths$distance))
  stopifnot(sum(paths$Freq) + sum(!is.finite(lengths)) == pairs,
            abs(sum(paths$Freq / paths$distance) - inv) < 1e-12)
  tri <- length(igraph::triangles(graph)) / 3
  triples <- sum(choose(igraph::degree(graph), 2))
  values <- setNames(tab$after, tab$metric)
  check <- function(x, y) stopifnot(abs(x - y) < 1e-12)
  check(values["LCC_fraction"], max(cc$csize) / n)
  check(values["N_components"], cc$no)
  check(values["Efficiency"], inv / pairs)
  check(values["Mean_degree"], 2 * q / m)
  check(values["Density"], 2 * q / pairs)
  check(values["Transitivity_global"], 3 * tri / triples)
  stopifnot(all(is.finite(tab$after)), all(is.finite(tab$relative_loss)))
  list(metrics = tab, members = as.list(cc$membership), nodes = m, edges = q,
       largest = max(cc$csize), pairs = pairs, unreachable = sum(is.infinite(lengths)),
       reciprocal = inv, paths = paths, triangles = tri, triples = triples)
}
states <- list(intact = snapshot(g9, transform(base, after = before,
                                              loss = 0, relative_loss = 0)))
for (id in ids) {
  result <- get_network_perturbation(g9, strategy = "manual", target = id,
                                     keep_isolates = TRUE, return_graph = TRUE,
                                     plot = FALSE)
  tab <- result$topology
  scan <- subset(scan9, name == id)
  stopifnot(identical(tab$metric, scan$metric), identical(tab$metric, base$metric),
            max(abs(tab$before - scan$before), abs(tab$after - scan$after),
                abs(tab$loss - scan$loss)) < 1e-12,
            setequal(igraph::V(result$graph)$name, setdiff(ids, id)))
  states[[id]] <- snapshot(result$graph,
                           tab[c("metric", "before", "after", "loss", "relative_loss")])
}
stopifnot(states$a$largest == 8L, states$e$largest == 4L,
          states$e$pairs == 56, states$e$unreachable == 32)
payload <- list(nodes = vertices9, edges = links9, states = states,
                version = as.character(packageVersion("ggNetView")),
                igraph = as.character(packageVersion("igraph")),
                example = paste(example, collapse = "\n"))
json <- jsonlite::toJSON(payload, auto_unbox = TRUE, digits = NA)
template <- readLines("tools/topology/lab.html", encoding = "UTF-8")
stopifnot(sum(template == "@@DATA@@") == 1L, !grepl("</script", json, ignore.case = TRUE))
template[template == "@@DATA@@"] <- json
dir.create("docs", showWarnings = FALSE)
writeLines(template, "docs/topology-lab.html", useBytes = TRUE)
message("Verified nine independent removals and eight metrics per node.")
