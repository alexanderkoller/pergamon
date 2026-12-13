#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

mkdir -p web/dist/fonts
printf '*\n' > web/dist/.gitignore
typst compile --root . --features html web/index.typ web/dist/index.html
typst compile pergamon.typ web/dist/pergamon.pdf
cp web/manual.css web/manual.js web/library.svg web/dist/
cp web/fonts/*.otf web/fonts/OFL.txt web/dist/fonts/
