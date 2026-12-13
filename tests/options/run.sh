#!/usr/bin/env bash
# Check the diagnostic as well as the exit status. An unrelated compilation
# error must never count as a successful negative test.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
cd "$ROOT"
OUT=$(mktemp -d "${TMPDIR:-/tmp}/pergamon-options.XXXXXX")
trap 'rm -rf "$OUT"' EXIT

compile_fails() {
  local file=$1 expected=$2
  shift 2
  if typst compile --root . "$@" "tests/options/$file/fail.typ" "$OUT/test.pdf" >"$OUT/log" 2>&1; then
    echo "Expected compile failure for $file $*" >&2
    exit 1
  fi
  if ! grep -Fq -- "$expected" "$OUT/log"; then
    echo "Wrong diagnostic for $file $*" >&2
    cat "$OUT/log" >&2
    exit 1
  fi
}

typst compile --root . tests/options/on-duplicate/success/test.typ "$OUT/duplicates.pdf"
typst compile --root . tests/options/missing-citation/placeholder/test.typ "$OUT/placeholders.pdf"
compile_fails on-duplicate/error-cross-source "Duplicate definition of bibliography key 'duplicate'"
compile_fails on-duplicate/error-same-source 'duplicate key "dup"'
for style in numeric alphabetic authoryear; do
  compile_fails "missing-citation/error-$style" "Undefined citation key 'missing'"
done
compile_fails generator "A citation style must provide exactly one of label-generator and global-label-generator" --input case=conflict
compile_fails generator "must return one label per reference" --input case=count
compile_fails generator "must return an integer next-index" --input case=advance
compile_fails generator "Label style data must be a dictionary" --input case=data
compile_fails generator "A label key must be a string" --input case=key
compile_fails generator "must provide exactly one of label-generator and global-label-generator" --input case=missing
compile_fails generator "Reference label for 'x' must be inline content or none" --input case=marker
compile_fails generator "Reference style for 'x' must return inline content" --input case=body
