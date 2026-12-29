# Rebuilding the manual

Run commands from the manual repository root. Use R with ggNetView 0.5.0, the example dependencies listed in the manual, bookdown, xml2, Pandoc, XeLaTeX and the `zip` command. To select a separate R library, set `R_LIBS_USER` before running any command. Check the selected installation with `Rscript --vanilla -e 'packageVersion("ggNetView"); find.package("ggNetView")'`.

- `sh _build.sh` renders the Bootstrap site, PDF and EPUB into `docs/` and a standalone GitBook into `_book/`. Set `RSCRIPT=/usr/local/bin/Rscript` to choose a specific installation. The build refreshes the analysis scripts and node removal lab. It reuses the checked-in atlas and threshold scans.
- `REBUILD_RMT=1 sh _build.sh` reruns the two full RMT scans before rendering. To refresh only the table, run `Rscript --vanilla tools/rmt-scores.R`. This reads the exact WGCNA and cor calls from `02-RMT.Rmd` and can take several minutes per scan. Refresh after changing those calls or the example matrix. Each format recomputes the composite scores from the saved components and checks them within `1e-8`.
- `REBUILD_ATLAS=1 sh _build.sh` also recalculates the layout experiments before building the books. Use `sh tools/layouts/build.sh` to regenerate just the atlas, reader script, CSV and chapter illustrations.
- Run `Rscript --vanilla tools/book-assets.R` after separate bookdown builds. It links the 68 layout names, validates EPUB chapter XML and synchronizes the downloads and interactive pages across both HTML editions.
- Run `Rscript --vanilla tools/check-book.R` to check local links, chapter anchors, MathML sources and matching downloads in the two HTML editions. This check works offline.

## Analysis examples

`Rscript --vanilla tools/analysis-examples.R` extracts the four analysis chapters with knitr and copies them alongside the hand-written `examples/topology-check.R` into both HTML editions. Edit the R Markdown chapters to change the extracted scripts. Run each script in its own R session. The topology check uses the fitted fast-greedy partition and reconstructs the 24 observed statistics, including the removal simulations.

`Rscript --vanilla tools/topology/build.R` uses the nine-node example in `06c-perturbation.Rmd` to generate `docs/topology-lab.html`. The page includes all ten graph states, the calculations and R code. It works offline.

## Layout experiments

The atlas build additionally uses `ragg`, `png`, `FNN`, `jsonlite`, `base64enc`, `qgraph` and the `cwebp` executable. It needs no external data files. The study uses the sampling and comparison settings from `ggNetView-layouts/proof`. Coordinates, metrics and plots are computed with the release package.

Edit the files in `tools/layouts/`. The reader script `examples/layout-examples.R` combines `networks.R`, `settings.R`, `experiments.R` and `replay.R`. The build checks the graph sizes and edge endpoints, then replays the reader script and checks every coordinate to within `1e-8` layout units. The crowded size test deliberately triggers the package's warning about residual overlap.

In `examples/layout-metrics.csv`, `example` identifies the experiment. Steps 0–4 describe the cumulative changes for the small networks. The six `full-` rows of comparisons use steps 0 and 4. Each `test-` case is a separate configuration with one result. `overlaps` counts intersecting pairs at the stated span. `same10` is a percentage. `moved` compares positions with the previous panel in the same sequence.
