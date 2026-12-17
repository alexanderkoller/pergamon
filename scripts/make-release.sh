#! /bin/bash

# For local testing, just run ./scripts/make-release.sh VERSION
# For a public release, add --update-docs to refresh the README and website.

set -eo pipefail

if (( $# < 1 || $# > 2 )) || [[ $# == 2 && $2 != --update-docs ]]; then
    echo "Usage: $0 VERSION [--update-docs]" >&2
    exit 1
fi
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
sed -i.bak "s/^version = \".*\"/version = \"$VERSION\"/" typst.toml
cp typst.toml $RELEASE_DIR


if [[ "$2" == "--update-docs" ]]; then
    tapa build --release "$VERSION"
    typst compile example.typ

    # Update occurrences of version in the README, but only if requested
    echo "Updating README to version $VERSION."
    sed -E -i.bak \
        -e "s|@preview/pergamon:[0-9.]+|@preview/pergamon:$VERSION|g" \
        -e "s@https://alexanderkoller[.]github[.]io/pergamon/([0-9]+[.][0-9]+[.][0-9]+/)?@https://alexanderkoller.github.io/pergamon/$VERSION/@g" \
        README.md

    # Update version in example.typ
    echo "Updating example.typ to version $VERSION."
    sed -i.bak -e "s/preview\/pergamon:[^\"]*/preview\/pergamon:$VERSION/" example.typ
fi

# Put together release
cp lib.typ $RELEASE_DIR/lib.typ
mkdir -p $RELEASE_DIR/src
cp src/*.typ $RELEASE_DIR/src
cp README.md "$RELEASE_DIR/"
cp LICENSE $RELEASE_DIR/

# Include README-linked documentation assets in the submitted package, but
# exclude them from package downloads.
mkdir -p $RELEASE_DIR/docs/materials
cp $DOCS_DIR/materials/example-output.png $RELEASE_DIR/docs/materials/
sed -e '/^\/\/ #import "@preview\/pergamon:/d' \
    -e "s|^#import \"lib.typ\"|#import \"@preview/pergamon:$VERSION\"|" \
    example.typ > "$RELEASE_DIR/example.typ"
cp example.pdf $RELEASE_DIR/
cat >> $RELEASE_DIR/typst.toml <<EOF

exclude = [
  "/docs/materials/example-output.png",
  "/example.typ",
  "/example.pdf",
]
EOF


echo "Package is ready for release in $RELEASE_DIR."
if [[ "$2" == "--update-docs" ]]; then
    echo "After reviewing the release, run"
    echo "git add -- typst.toml README.md example.typ example.pdf"
    echo "git add -f -A -- web/"
fi
