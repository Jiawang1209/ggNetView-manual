# Link each exact name in Chapter 6 to its five panels. Keep plain code in print.
metrics <- read.csv("examples/layout-metrics.csv", stringsAsFactors = FALSE)
layouts <- unique(metrics$layout[metrics$example == metrics$layout])
stopifnot(length(layouts) == 68L, nrow(metrics) == 370L)
for (dir in c("docs", "_book")) {
  path <- file.path(dir, "network-layout.html")
  html <- readLines(path, warn = FALSE)
  start <- grep('id="layout-index"', html, fixed = TRUE)
  stopifnot(length(start) == 1)
  idx <- start:length(html)
  for (id in layouts) {
    href <- sprintf('href="layout-atlas.html?layout=%s"', id)
    if (any(grepl(href, html[idx], fixed = TRUE))) next
    code <- paste0("<code>", id, "</code>")
    line <- idx[which(grepl(code, html[idx], fixed = TRUE))[1]]
    if (is.na(line)) stop("Layout missing from chapter index: ", id)
    link <- sprintf('<a %s title="View the five steps for %s">%s</a>', href, id, code)
    html[line] <- sub(code, link, html[line], fixed = TRUE)
  }
  writeLines(html, path)
  path <- file.path(dir, "gallery-of-reproducible-examples.html")
  html <- readLines(path, warn = FALSE)
  html <- sub("The atlas includes both drawings for each row.",
              'The <a href="layout-atlas.html#large">large-network atlas</a> includes both drawings for each row.',
              html, fixed = TRUE)
  writeLines(html, path)
}
# Pandoc can shorten alt="" to a bare alt attribute on plots without a caption.
# Restore valid XHTML in place, preserving the EPUB's uncompressed mimetype entry.
fix_epub <- function(path) {
  path <- normalizePath(path, mustWork = TRUE)
  tmp <- tempfile("book-xhtml-")
  dir.create(tmp)
  old <- setwd(tmp)
  on.exit({ setwd(old); unlink(tmp, recursive = TRUE) })
  pages <- grep("[.]xhtml$", utils::unzip(path, list = TRUE)$Name, value = TRUE)
  utils::unzip(path, files = pages)
  changed <- character()
  for (page in pages) {
    original <- readLines(page, warn = FALSE)
    valid <- gsub("<img alt ", '<img alt="" ', original, fixed = TRUE)
    if (!identical(original, valid)) {
      writeLines(valid, page)
      changed <- c(changed, page)
    }
    xml2::read_xml(page, options = "NONET")
  }
  if (length(changed)) stopifnot(utils::zip(path, changed, flags = "-q") == 0)
}
fix_epub("docs/ggNetView-manual.epub")

# GitBook can also be opened or distributed as a standalone directory.
files <- c("ggNetView-manual.pdf", "ggNetView-manual.epub",
           "layout-atlas.html", "topology-lab.html")
stopifnot(all(file.copy(file.path("docs", files), "_book", overwrite = TRUE)))

# Console tables often end with padded spaces. Keep them out of generated diffs.
for (dir in c("docs", "_book")) {
  files <- list.files(dir, pattern = "[.](html|tex)$", full.names = TRUE)
  dest <- file.path(dir, "examples")
  dir.create(dest, showWarnings = FALSE)
  scripts <- list.files("examples", pattern = "[.](R|csv)$", full.names = TRUE)
  stopifnot(all(file.copy(scripts, dest, overwrite = TRUE)))
  for (path in setdiff(files, file.path(dir, c("layout-atlas.html", "topology-lab.html")))) {
    lines <- readLines(path, warn = FALSE)
    if (any(grepl("[ \t]+$", lines))) writeLines(sub("[ \t]+$", "", lines), path)
  }
}
