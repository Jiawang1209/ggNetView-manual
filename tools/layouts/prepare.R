# Assemble a standalone script so that readers need only the installed packages.
sources <- file.path("tools/layouts", c("networks.R", "settings.R", "experiments.R", "replay.R"))
dir.create("examples", showWarnings = FALSE)
lines <- unlist(lapply(sources, function(path) c(readLines(path), "")))
writeLines(head(lines, -1), "examples/layout-examples.R")
