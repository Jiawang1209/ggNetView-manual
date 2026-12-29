# Package the R-rendered panels as a single offline HTML atlas.
work <- commandArgs(TRUE)[1]
ids <- readLines(file.path(work, "rows.txt"))
rows <- setNames(lapply(ids, function(id) readRDS(file.path(work, paste0(id, ".rds")))), ids)
measurements <- do.call(rbind, lapply(ids, function(id) {
  do.call(rbind, lapply(rows[[id]], function(item) data.frame(example = id, item$stats)))
}))
stopifnot(length(ids) == 92, nrow(measurements) == 370,
          all(measurements$overlaps[measurements$stage == 4] == 0),
          identical(measurements$example[nzchar(measurements$warning)], "test-crowded"))
write.csv(measurements, "examples/layout-metrics.csv", row.names = FALSE, na = "")
webp <- Sys.which("cwebp")
stopifnot(nzchar(webp))
encode <- function(item) {
  img <- file.path(work, item$image)
  dest <- sub("[.]png$", ".webp", img)
  if (!file.exists(dest) || file.mtime(img) > file.mtime(dest)) {
    status <- system2(webp, c("-quiet", "-q", "87", "-sharp_yuv", shQuote(img),
                              "-o", shQuote(dest)))
    stopifnot(status == 0)
  }
  m <- item$stats
  code <- c(paste0('  graph_obj = graphs[["', m$input, '"]]'),
            vapply(names(item$args), function(key) {
              value <- paste(deparse(item$args[[key]], width.cutoff = 64L,
                                     control = c("keepInteger", "keepNA", "niceNames")),
                             collapse = "\n    ")
              paste0("  ", key, " = ", value)
            }, ""))
  list(stage = m$stage, overlaps = m$overlaps, moved = m$moved,
       gap = m$gap_mm, same = m$same10, span = m$span_mm,
       code = paste0("ggNetView(\n", paste(code, collapse = ",\n"), "\n)"),
       image = base64enc::base64encode(dest))
}
atlas <- lapply(ids, function(id) {
  steps <- rows[[id]]
  m <- steps[[1]]$stats
  list(id = id, family = m$family, layout = m$layout,
       nodes = m$nodes, edges = m$edges, steps = lapply(steps, encode))
})
payload <- list(rows = atlas,
                source = paste(readLines("examples/layout-examples.R"), collapse = "\n"),
                csv = paste(readLines("examples/layout-metrics.csv"), collapse = "\n"))
data <- jsonlite::toJSON(payload, auto_unbox = TRUE, digits = 12, na = "null")
writeLines(data, file.path(work, "atlas.json"))
template <- readLines("tools/layouts/atlas.html")
stopifnot(sum(template == "@@ATLAS@@") == 1)
template[template == "@@ATLAS@@"] <- data
dir.create("docs", showWarnings = FALSE)
writeLines(template, "docs/layout-atlas.html")
