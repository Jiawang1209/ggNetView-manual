# Keep the analysis downloads identical to the code that runs in the book.
stopifnot(packageVersion("ggNetView") == "0.5.0")
chapters <- c("06b-stability.Rmd", "06c-perturbation.Rmd",
              "08b-turnover.Rmd", "08c-differential.Rmd")
paths <- file.path("examples", sub("[.]Rmd$", ".R", sub("^[^-]+-", "", chapters)))
for (i in seq_along(chapters)) {
  chapter <- chapters[i]
  path <- paths[i]
  tmp <- tempfile(fileext = ".R")
  knitr::purl(chapter, output = tmp, documentation = 1, quiet = TRUE)
  code <- readLines(tmp, warn = FALSE)
  code <- sub("[[:space:]]+$", "", code)
  code <- sub("^## ----([^, ]+?)(, .*|-{2,})$", "# \\1", code, perl = TRUE)
  code <- code[seq_len(max(which(nzchar(code))))]
  title <- sub(" \\{#.*", "", readLines(chapter, n = 1L))
  writeLines(c(title, "# ggNetView 0.5.0. Run in a fresh R session.",
               'stopifnot(packageVersion("ggNetView") == "0.5.0")', "", code), path)
  parse(file = path)
  unlink(tmp)
}
for (path in c("examples/topology-check.R", paths)) {
  for (dir in c("docs", "_book")) {
    dest <- file.path(dir, "examples")
    dir.create(dest, showWarnings = FALSE, recursive = TRUE)
    stopifnot(file.copy(path, dest, overwrite = TRUE))
  }
}
