#!/bin/sh
# Baut die Browser-Version nach docs/ (GitHub Pages tauglich). Aufruf: GODOT=/pfad/zu/godot sh web/bauen.sh
set -e
cd "$(dirname "$0")/.."; mkdir -p docs; touch docs/.gdignore docs/.nojekyll; rm -f docs/index.*
"${GODOT:-godot}" --headless --path . --export-release Web docs/index.html
gzip -9 -c docs/index.wasm > docs/index.wasm.bin; rm docs/index.wasm
split -n 2 --numeric-suffixes=1 -a 1 --additional-suffix=.bin docs/index.pck docs/index.daten; rm docs/index.pck
"${GODOT:-godot}" --headless --path . -s werkzeuge/pakete.gd
