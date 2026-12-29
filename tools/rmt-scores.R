# Compute both full scans once, then reuse their tables in all four formats.
# Keep calls in 02-RMT.Rmd as the single source of truth.
stopifnot(packageVersion("ggNetView") == "0.5.0")
library(ggNetView)
data("otu_rare_relative")
rmt_call <- function(object) {
  chapter <- readLines("02-RMT.Rmd", warn = FALSE)
  first <- which(chapter == paste0(object, " <- ggNetView_RMT("))
  stopifnot(length(first) == 1L)
  last <- min(which(seq_along(chapter) > first & chapter == ")"))
  parse(text = chapter[first:last])[[1]][[3]]
}
save_rmt_scores <- function(scans, path = "examples/rmt-scores.csv") {
  stopifnot(identical(names(scans), c("out", "out2")))
  rows <- lapply(names(scans), function(key) {
    fit <- scans[[key]]
    call <- rmt_call(key)
    stopifnot(identical(fit$call, call), fit$value$meta$N == nrow(otu_rare_relative))
    scores <- fit$value$scores
    chosen <- scores$threshold == fit$value$chosen_threshold
    stopifnot(sum(chosen) == 1L, chosen[which.max(scores$auto_score)])
    data.frame(method = call$method, chosen = chosen, scores)
  })
  write.csv(do.call(rbind, rows), path, row.names = FALSE)
}
if (sys.nframe() == 0L) {
  scans <- lapply(c(out = "out", out2 = "out2"), function(key) {
    call <- rmt_call(key)
    list(call = call, value = eval(call))
  })
  save_rmt_scores(scans)
}
