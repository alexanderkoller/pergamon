#! /bin/bash

# For local testing, just run ./scripts/make-release.sh VERSION
# For a public release, --update-readme also advances the documentation picker.

set -eo pipefail

VERSION=$1

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]];
then
    echo "Specify a version number such as 0.9.0."
    exit 1
fi


# Prepare release directory
RELEASE_DIR=release/preview/pergamon/$VERSION
DOCS_DIR=docs

rm -rf $RELEASE_DIR
mkdir -p $RELEASE_DIR


# Update typst.toml
sed -i '.bak' "s/^version = \".*\"/version = \"$VERSION\"/" typst.toml
# -i .bak is Mac-specific
cp typst.toml $RELEASE_DIR


# Generate up-to-date documentation (using new version)
typst compile pergamon.typ
typst compile example.typ
mkdir -p $DOCS_DIR
cp pergamon.pdf $DOCS_DIR/pergamon-$VERSION.pdf
cp $DOCS_DIR/pergamon-$VERSION.pdf $DOCS_DIR/pergamon-latest.pdf


if [[ "$2" == "--update-readme" ]]; then
    # Update occurrences of version in the README, but only if requested
    echo "Updating README to version $VERSION."
    sed -i '.bak' -e "s/pergamon-.*.pdf/pergamon-$VERSION.pdf/" -e "s/preview\/pergamon:[^\"]*/preview\/pergamon:$VERSION/" README.md

    # Update version in example.typ
    echo "Updating example.typ to version $VERSION."
    sed -i '.bak' -e "s/preview\/pergamon:[^\"]*/preview\/pergamon:$VERSION/" example.typ
fi

# Put together release
cp lib.typ $RELEASE_DIR/lib.typ
mkdir -p $RELEASE_DIR/src
cp src/*.typ $RELEASE_DIR/src
cp README.md $RELEASE_DIR/
cp LICENSE $RELEASE_DIR/

# Include README-linked documentation assets in the submitted package, but
# exclude them from package downloads.
mkdir -p $RELEASE_DIR/docs/materials
cp $DOCS_DIR/pergamon-$VERSION.pdf $RELEASE_DIR/docs/
cp $DOCS_DIR/materials/example-output.png $RELEASE_DIR/docs/materials/
sed -e '/^\/\/ #import "@preview\/pergamon:/d' \
    -e "s|^#import \"lib.typ\"|#import \"@preview/pergamon:$VERSION\"|" \
    example.typ > "$RELEASE_DIR/example.typ"
cp example.pdf $RELEASE_DIR/
cat >> $RELEASE_DIR/typst.toml <<EOF

exclude = [
  "/docs/pergamon-$VERSION.pdf",
  "/docs/materials/example-output.png",
  "/example.typ",
  "/example.pdf",
]
EOF


echo "Package is ready for release in $RELEASE_DIR."
if [[ "$2" == "--update-readme" ]]; then
    # Only promote a completed public build. The site reads the PDF from its tag.
    git add -f -- "$DOCS_DIR/pergamon-$VERSION.pdf"
    printf '%s\n' "$VERSION" > web/release.txt
    git add -- web/release.txt
    echo "Staged the release PDF and documentation version $VERSION."
    echo "Tag the release commit as $VERSION and push the tag with or before main once published."
fi
