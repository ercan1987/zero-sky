#!/bin/sh
# Baut die Browser-Version nach docs/ (GitHub Pages tauglich). Aufruf: GODOT=/pfad/zu/godot sh web/bauen.sh
set -e
cd "$(dirname "$0")/.."; mkdir -p docs; touch docs/.gdignore docs/.nojekyll; rm -f docs/index.*
"${GODOT:-godot}" --headless --path . --export-release Web docs/index.html
# Versionsnummer an die Daten haengen, sonst zeigt der Browser alte Staende aus dem Zwischenspeicher
F=$(cat docs/index.pck docs/index.wasm | sha1sum | cut -c1-10); sed -i "s/__FASSUNG__/$F/g; s/index\.js\"/index.js?v=$F\"/" docs/index.html
gzip -9 -n -c docs/index.wasm > docs/index.wasm.bin; rm docs/index.wasm
split -n 2 --numeric-suffixes=1 -a 1 --additional-suffix=.bin docs/index.pck docs/index.daten; rm docs/index.pck
"${GODOT:-godot}" --headless --path . -s werkzeuge/pakete.gd
