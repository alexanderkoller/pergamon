#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

mkdir -p web/dist/fonts
printf '*\n' > web/dist/.gitignore
python3 -B web/site.py
typst compile --input edition=dev pergamon.typ web/dist/dev/pergamon.pdf
cp web/manual.css web/manual.js web/pergamon-altar.svg web/dist/
cp web/fonts/*.otf web/fonts/OFL.txt web/dist/fonts/

web/node_modules/.bin/esbuild web/examples/editor.js \
  --bundle --format=esm --minify --legal-comments=linked --outfile=web/dist/runtime/editor.js
