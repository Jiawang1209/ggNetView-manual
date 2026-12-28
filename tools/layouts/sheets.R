# Produce the case figures used in the HTML, PDF and EPUB chapters.
library(grid)
work <- commandArgs(TRUE)[1]
dest <- "man/figures/cases"
dir.create(dest, recursive = TRUE, showWarnings = FALSE)
rows <- readLines(file.path(work, "rows.txt"))
cases <- setNames(lapply(rows, function(n) readRDS(file.path(work, paste0(n, ".rds")))), rows)
ink <- "#15334a"
muted <- "#456276"
accent <- "#00786f"
text_at <- function(x, y, label, size, color = ink, bold = FALSE, align = "centre") {
  grid.text(label, x, 1-y, just = c(align, "centre"),
            gp = gpar(col = color, fontsize = size, fontface = if (bold) "bold" else "plain"))
}
rule <- function(y) grid.lines(c(.005, .995), rep(1-y, 2), gp = gpar(col = "#c4d4dc", lwd = 1.8))
picture <- function(item, x, y, w, h) {
  img <- png::readPNG(file.path(work, item$image), native = TRUE)
  grid.raster(img, x = x, y = 1-y, width = w, height = h)
}
sheet <- function(key, ratio) {
  ragg::agg_jpeg(file.path(dest, paste0(key, ".jpg")), width = 1760,
                 height = round(1760 * ratio), res = 115.2,
                 background = "white", quality = 87)
  grid.newpage()
}

get_case <- function(key) cases[[paste0("test-", key)]][[1]]
compare <- function(name, titles, items, size_test = FALSE) {
  nr <- ceiling(length(items)/2)
  rowheight <- .574
  ratio <- nr * rowheight
  sheet(name, ratio)
  for (i in seq_along(items)) {
    item <- items[[i]]
    x <- .25 + (i - 1) %% 2 * .5
    y <- (i - 1) %/% 2 * rowheight
    if (i %% 2 == 1) rule(y/ratio)
    text_at(x, (y + .029)/ratio, titles[i], 21, ink, TRUE)
    picture(item, x, (y+.288)/ratio, .47, .47/ratio)
    metric <- sprintf("%.2f%% same module     /     %s overlaps", item$stats$same10,
                      prettyNum(item$stats$overlaps, big.mark = ","))
    text_at(x, (y+.544)/ratio, metric, 17, if (size_test && i == 1) muted else accent, TRUE)
  }
  dev.off()
}
for (ids in list(c("pack", "forceatlas2"), c("fr", "gephi"), c("circlepack", "WGCNA"))) {
  compare(paste0("full-", ids[1]), as.vector(rbind(paste(ids, " /  Original"), paste(ids, " /  Four controls"))),
          c(cases[[paste0("full-", ids[1])]], cases[[paste0("full-", ids[2])]]))
}
compare("forces-large", c("A   Linear", "B   LinLog", "C   Module strength 0.5", "D   Module strength 1.25"),
        lapply(c("natural", "linlog", "guided", "firm"), get_case))
compare("overlap", c("Separation off", "Separation on"), lapply(c("normal_off", "normal"), get_case))
compare("size", c("Size 1 to 10   /   180 mm", "Size 1 to 10   /   360 mm"),
        lapply(c("crowded", "wide"), get_case), TRUE)
