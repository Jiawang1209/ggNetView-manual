# Print-friendly atlas excerpt. Run after render.R from the manual root.
library(grid)
work <- commandArgs(TRUE)[1]
ids <- c("forceatlas2", "pack", "WGCNA", "multirings")
file <- "man/figures/layout-steps.png"
ragg::agg_png(file, width = 2400, height = 1936, res = 144, background = "white")
grid.newpage()
ink <- "#163449"
muted <- "#4A6274"
accent <- "#00786F"
label <- function(x, y, value, size, color = ink, bold = FALSE, align = "centre") {
  grid.text(value, x, 1-y, just = c(align, "centre"),
            gp = gpar(col = color, fontsize = size, fontface = if (bold) "bold" else "plain"))
}
xs <- seq(.211, .909, length.out = 5)
titles <- c("Original", "Attraction", "Shrink", "Jitter", "Separation")
for (j in 1:5) label(xs[j], .034, titles[j], 19, if (j == 5) accent else ink, TRUE)
for (i in seq_along(ids)) {
  id <- ids[i]
  y <- .066 + (i - 1) * .232
  grid.lines(c(.008, .992), rep(1 - y, 2), gp = gpar(col = "#BFCFD7", lwd = 1.6))
  label(.005, y + .099, id, 16, ink, TRUE, "left")
  steps <- readRDS(file.path(work, paste0(id, ".rds")))
  for (j in 1:5) {
    step <- steps[[j]]
    im <- png::readPNG(file.path(work, step$image), native = TRUE)
    grid.raster(im, x = xs[j], y = 1 - y - .098, width = .154, height = .154 * 2400/1936)
    label(xs[j], y + .207, paste(step$stats$overlaps, if (step$stats$overlaps == 1) "pair" else "pairs"), 15,
          if (j == 5) accent else muted, j == 5)
  }
}
dev.off()
