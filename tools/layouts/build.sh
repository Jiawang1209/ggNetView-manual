#!/bin/sh
# Run from the manual root. Only the intermediate positions and rasters are temporary.
set -eu
work=$(mktemp -d "${TMPDIR:-/tmp}/ggNetView-layouts.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
rscript=${RSCRIPT:-Rscript}
"$rscript" --vanilla -e 'stopifnot(packageVersion("ggNetView") == "0.5.0", nzchar(Sys.which("cwebp")))'
for step in prepare render check overview sheets atlas; do
  "$rscript" --vanilla "tools/layouts/$step.R" "$work"
done
