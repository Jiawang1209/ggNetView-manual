# Rebuilding the manual

Run commands from the manual repository root. Use R with ggNetView 0.4.0, the example dependencies listed in the manual, bookdown, xml2, Pandoc, XeLaTeX and the `zip` command. To select a separate R library, set `R_LIBS_USER` before running any command. Check the selected installation with `Rscript --vanilla -e 'packageVersion("ggNetView"); find.package("ggNetView")'`.

- `sh _build.sh` renders the Bootstrap site, PDF and EPUB into `docs/` and a standalone GitBook into `_book/`. It reuses the checked-in atlas.
- `REBUILD_ATLAS=1 sh _build.sh` also recalculates the layout experiments before building the books. Use `sh tools/layouts/build.sh` to regenerate just the atlas, reader script, CSV and chapter illustrations.
- `Rscript --vanilla tools/book-assets.R` refreshes links in the two HTML editions after a separate bookdown build.

## Layout experiments

The atlas build additionally uses `ragg`, `png`, `FNN`, `jsonlite`, `base64enc`, `qgraph` and the `cwebp` executable. It needs no external data files. The study uses the sampling and comparison settings from `ggNetView-layouts/proof`. Coordinates, metrics and plots are computed with the release package.

Edit the files in `tools/layouts/`. The reader script `examples/layout-examples.R` combines `networks.R`, `settings.R`, `experiments.R` and `replay.R`. The build checks the graph sizes and edge endpoints, then replays the reader script and checks every coordinate to within `1e-8` layout units. The crowded size test deliberately triggers the package's warning about residual overlap.

In `examples/layout-metrics.csv`, `example` identifies the experiment. Steps 0–4 describe the cumulative changes for the small networks. The six `full-` rows of comparisons use steps 0 and 4. Each `test-` case is a separate configuration with one result. `overlaps` counts intersecting pairs at the stated span. `same10` is a percentage. `moved` compares positions with the previous panel in the same sequence.
