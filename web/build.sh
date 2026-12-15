#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

mkdir -p web/dist/fonts
printf '*\n' > web/dist/.gitignore
python3 -B web/site.py
typst compile --input edition=dev pergamon.typ web/dist/dev/pergamon.pdf
node web/check-pages.mjs
