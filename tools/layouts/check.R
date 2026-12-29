# Re-run the standalone examples and compare every node and both coordinates.
work <- commandArgs(TRUE)[1]
suppressPackageStartupMessages(source("examples/layout-examples.R"))
ids <- readLines(file.path(work, "rows.txt"))
stopifnot(packageVersion("ggNetView") == "0.5.0", length(ids) == 92,
          setequal(ids[1:68], sub("^create_layout_", "", ls(asNamespace("ggNetView"),
                                                        pattern = "^create_layout_"))))
# Keep the arguments of the reader's plot function and inspect the returned data.
atlas_plot <- function(p, full) {
  p$return_layout <- TRUE
  do.call(ggNetView, p)$layout_data$graph_ly_final
}
for (id in ids) {
  for (item in readRDS(file.path(work, paste0(id, ".rds")))) {
    m <- item$stats
    d <- if (startsWith(id, "test-")) layout_test(sub("^test-", "", id)) else
      layout_example(m$layout, m$stage, full = startsWith(id, "full-"))
    stopifnot(identical(d$name, item$xy$name),
              max(abs(d$x - item$xy$x), abs(d$y - item$xy$y)) < 1e-8)
  }
  message("Reproduced ", id)
}
