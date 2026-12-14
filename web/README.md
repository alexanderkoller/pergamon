# Building the manual

Run `npm ci --prefix web` first. The [style builder](builder/README.md)
uses Node.js and Python 3.11+. Run `./web/build.sh` with Typst 0.15.0 and
the same local Citegeist package used by Pergamon.

- The site root serves the release named in [release.txt](release.txt).
- Each release also has a permanent URL such as `/pergamon/0.8.0/`. Both
  the manual and the builder offer a version picker.
- `dev/` uses the working tree, including local edits. Its PDF is rebuilt
  and its examples import the local library.

Serve the site with `python3 -m http.server 8794 --bind 127.0.0.1 --directory web/dist`.
Open the [development manual](http://127.0.0.1:8794/dev/#try-first) or the
[release manual](http://127.0.0.1:8794/#try-first). The editor needs HTTP.

## Promoting a release

For local packaging, run `./scripts/make-release.sh 0.9.0`. It updates the
manifest and prepares the package using existing assets. It leaves the
manual, README, example sources, PDFs and website untouched.

1. For a public release, run `./scripts/make-release.sh 0.9.0 --update-docs`
   with the intended version. This refreshes the PDFs, updates the README
   links and imports, generates `web/versions/0.9.0/` and advances
   `web/release.txt`. The package receives the same versioned README.
2. Run `./web/build.sh` and review the new release, the previous release
   and development. The release script prints the Git commands for staging
   the files. It never changes the Git index.
3. After review, run the printed commands, commit the changes and tag the
   commit with the version. Publish the site when the release is available
   on Universe.

Each edition has five files. Development uses the same generator in a
temporary directory.

- `manual.html` holds the manual body with sized illustration placeholders.
- `illustrations.json.gz` holds both widths of the figures and a shared
  set of SVG glyph definitions.
- `examples.json` contains editable documents and bibliography data.
- `schema.json` describes the style builder options.
- `sources.json.gz` contains the Typst sources, plugin paths and licenses.

The site build supplies navigation, the editor, style builder, fonts,
compiler and WebAssembly plugins. It copies both gzip files unchanged.
The browser decompresses the illustrations when opening the manual and
the Typst sources when starting the compiler. Reading the text requires
no JavaScript. The linked PDF also contains the illustrations.

## Rendering

`web/content.typ` includes `pergamon.typ` when generating an edition.
`web/index.typ` supplies the shared page template during site assembly. The helpers in `web/manual.typ` adapt code listings,
example figures and Tidy output to the export target. Each example is typeset
at two widths so phone readers can see the whole bibliography. The script
builds navigation and search from the rendered headings. Keep asset URLs
relative so the same build works locally and under the Pages project path.

## Editable examples

Use `manual.example(zebraw, id, kind, source)` in pergamon.typ for a runnable
listing. Choose a stable lowercase identifier with optional hyphens. The
URL fragment will be `#try-` followed by the identifier. A listing may
also supply `bib:` with BibTeX text. The paged manual passes the same raw source to its highlighter.

The context in [examples/build.py](examples/build.py) supplies any surrounding
code. Use `document` for a complete program, `imports` for a program missing
its import, `body` or `collection` for code needing one or several entries,
`citation` for a citation call, `reference` for a formatter expression,
`bibliography` for a show-all call, and `bib` for a BibTeX listing.
The build compiles every marked listing with native Typst at two widths.
It stops on errors and discards the rendered output.

**Try it!** loads the edition's examples, CodeMirror and the shared Typst
worker on demand. The editor and builder show compiler download progress
after 250 ms, followed by an indeterminate bar during initialization.
The worker uses only the edition's bundled files. Each run replaces the
document and bibliography. Stop terminates the worker, and the next edit
starts a fresh one. Edits persist in memory until the page reloads. The editor opens main.typ and highlights the example in its surrounding document. Downloads contain main.typ and
bibliography.bib. Development downloads also include the local library,
dependencies and license notices.

Run `tt run documentation/paged` from the root. With the local server running,
run `node check.mjs` in web/examples and again in web/builder using Chrome,
Typst, Python and pdftotext. Set BUILDER_URL to another site root with a
trailing slash to test a different port or a project subdirectory.

## GitHub Pages

In the repository's **Settings → Pages → Build and deployment**, set **Source**
to **GitHub Actions**. The [Documentation workflow](../.github/workflows/documentation.yml)
builds on pushes and manual runs. Only the default branch deploys to Pages.
The deployment job reports the published URL. To republish without a new
commit, select **Actions → Documentation → Run workflow** on the default branch.

The workflow builds Citegeist 0.4.0 from its release commit while Pergamon
imports it from `@local`. Remove the Citegeist checkout, build step and
`TYPST_PACKAGE_PATH` override when that import changes to `@preview`.

The Libertinus Serif font comes from Typst's bundled fonts and is distributed
under the [SIL Open Font License](fonts/OFL.txt).
