#!/bin/sh
# Build from the manual root, with ggNetView 0.5.0 on the R library path.
set -eu
export RSCRIPT=${RSCRIPT:-Rscript}
if [ -z "${RSTUDIO_PANDOC:-}" ] && ! command -v pandoc >/dev/null 2>&1; then
  for dir in /Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/*; do
    if [ -x "$dir/pandoc" ]; then
      export RSTUDIO_PANDOC="$dir"
      break
    fi
  done
fi
"$RSCRIPT" --vanilla -e 'stopifnot(packageVersion("ggNetView") == "0.5.0", rmarkdown::pandoc_available())'
if [ "${REBUILD_ATLAS:-0}" = 1 ] || [ ! -s docs/layout-atlas.html ]; then
  sh tools/layouts/build.sh
fi
if [ "${REBUILD_RMT:-0}" = 1 ] || [ ! -s examples/rmt-scores.csv ]; then
  "$RSCRIPT" --vanilla tools/rmt-scores.R
fi
"$RSCRIPT" --vanilla tools/topology/build.R
"$RSCRIPT" --vanilla tools/analysis-examples.R
for fmt in bs4_book pdf_book epub_book gitbook; do
  "$RSCRIPT" --vanilla -e '
    options(tinytex.install_packages = FALSE)
    fmt <- commandArgs(TRUE)[1]
    bookdown::render_book("index.Rmd", paste0("bookdown::", fmt),
                          output_dir = if (fmt == "gitbook") "_book" else "docs")
  ' "$fmt"
done
"$RSCRIPT" --vanilla tools/book-assets.R
