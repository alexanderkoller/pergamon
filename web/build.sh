#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

release=$(cat web/release.txt)
tag="refs/tags/$release"
git rev-parse --verify "$tag^{commit}" >/dev/null || {
  echo "Missing Pergamon $release. Run git fetch origin tag $release." >&2
  exit 1
}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Keep the release's manual, examples and API sources isolated from development.
git archive "$tag" pergamon.typ typst.toml LICENSE lib.typ src bibs "docs/pergamon-$release.pdf" > "$tmp/release.tar"
tar -xf "$tmp/release.tar" -C "$tmp"
mkdir -p "$tmp/web"
cp web/index.typ web/manual.typ web/release.txt "$tmp/web/"

# 0.8.0 predates the shared HTML helpers. Adapt only its presentation.
if [ "$release" = 0.8.0 ]; then
  sed -f web/legacy-0.8.0.sed "$tmp/pergamon.typ" > "$tmp/manual.typ"
  mv "$tmp/manual.typ" "$tmp/pergamon.typ"
  python3 web/examples/legacy.py "$tmp/pergamon.typ"
fi

mkdir -p web/dist/fonts web/dist/dev
printf '*\n' > web/dist/.gitignore
typst compile --root "$tmp" --features html --input edition=release \
  "$tmp/web/index.typ" web/dist/index.html
cp "$tmp/docs/pergamon-$release.pdf" web/dist/pergamon.pdf

typst compile --root . --features html --input edition=dev web/index.typ web/dist/dev/index.html
typst compile --input edition=dev pergamon.typ web/dist/dev/pergamon.pdf
cp web/manual.css web/manual.js web/library.svg web/dist/
cp web/fonts/*.otf web/fonts/OFL.txt web/dist/fonts/

python3 web/builder/build.py "$tmp" web/dist/builder
python3 web/builder/build.py . web/dist/dev/builder
python3 web/runtime/build.py "$tmp" web/dist/packages
python3 web/runtime/build.py . web/dist/dev/packages
python3 web/examples/build.py "$tmp" web/dist
python3 web/examples/build.py . web/dist/dev
web/node_modules/.bin/esbuild web/examples/editor.js \
  --bundle --format=esm --minify --legal-comments=linked --outfile=web/dist/runtime/editor.js
