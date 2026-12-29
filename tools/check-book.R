# Run from the manual root after tools/book-assets.R.
# Check local resources without contacting the published site.
stopifnot(packageVersion("ggNetView") == "0.5.0")
library(xml2)
chapters <- c("network-topology-information", "network-stability",
              "network-perturbation", "network-turnover", "differential-analysis")
standalone <- c("topology-lab.html", "layout-atlas.html")

check_html <- function(dir) {
  pages <- setdiff(list.files(dir, pattern = "[.]html$"), standalone)
  stopifnot(all(paste0(chapters, ".html") %in% pages))
  ids <- links <- math <- list()
  for (page in pages) {
    doc <- read_html(file.path(dir, page),
                     options = c("NONET", "RECOVER", "NOERROR", "NOWARNING"))
    ids[[page]] <- xml_attr(xml_find_all(doc, "//*[@id]"), "id")
    links[[page]] <- unique(c(
      xml_attr(xml_find_all(doc, "//a[@href] | //link[@href]"), "href"),
      xml_attr(xml_find_all(doc, "//img[@src] | //script[@src]"), "src")
    ))
    math[[page]] <- xml_text(xml_find_all(doc, "//math//annotation"))
    if (length(xml_find_all(doc, "//math")) != length(math[[page]]))
      stop("Missing equation source in ", page)
  }
  for (page in pages) {
    local <- links[[page]]
    local <- local[!grepl("^([a-zA-Z]+:|/|$)", local)]
    for (url in local) {
      file <- utils::URLdecode(sub("[?#].*$", "", url))
      if (!nzchar(file)) file <- page
      if (file == "./") file <- "index.html"
      if (!file.exists(file.path(dir, file))) stop(page, " links to missing ", url)
      if (file %in% pages && grepl("#.", url)) {
        anchor <- utils::URLdecode(sub("^[^#]*#", "", url))
        if (!anchor %in% ids[[file]]) stop(page, " links to missing section ", url)
      }
    }
  }
  stopifnot(all(lengths(math[paste0(chapters, ".html")]) > 0))
  atlas <- links[["network-layout.html"]]
  expected <- unique(subset(read.csv("examples/layout-metrics.csv"), example == layout)$layout)
  stopifnot(all(paste0("layout-atlas.html?layout=", expected) %in% atlas))
  equations <- sort(trimws(unlist(math, use.names = FALSE)))
  message(dir, " — ", length(pages), " pages, ", length(equations), " equations")
  equations
}
stopifnot(identical(check_html("docs"), check_html("_book")))
for (name in c(standalone, "ggNetView-manual.pdf", "ggNetView-manual.epub",
               list.files("examples", pattern = "[.](R|csv)$", full.names = TRUE))) {
  paths <- file.path(c("docs", "_book"), name)
  if (startsWith(name, "examples/")) paths <- c(paths, name)
  stopifnot(all(file.exists(paths)), length(unique(tools::md5sum(paths))) == 1L)
}
message("All internal links, formulas and copies of the downloads agree.")
