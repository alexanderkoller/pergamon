# Building the manual

Run `npm ci --prefix web` first. The [style builder](builder/README.md)
uses Node.js and Python 3.11+. Run `./web/build.sh` with Typst 0.15.0.
Typst downloads Citegeist 0.4.0 from Typst Universe on first use.

## Editing the manual

Run `./web/watch.sh` and open [the live preview](http://127.0.0.1:8795/dev/).
Use `--port 9000` to choose another port. Save a change to the manual,
library, bibliography, CSS or JavaScript to reload the development page
at the same scroll position. Reloading discards edits made in **Try it!**.
If compilation fails, check the terminal and save again. Stop with Ctrl-C.

The watcher checks for saved files every 200 ms and builds in a temporary
directory. It prepares the releases once, generates the PDF on demand
and skips the two-width validation of each listing. Run `./web/build.sh`
for a complete check before publishing.

## Serving a full build

- The site root serves the release named in [release.txt](release.txt).
- Each release also has a permanent URL such as `/pergamon/0.8.0/`. Both
  the manual and the builder offer a version picker.
- `dev/` uses the working tree, including local edits. Its PDF is rebuilt
  and its examples import the local library.

Serve the site with `python3 -m http.server 8794 --bind 127.0.0.1 --directory web/dist`.
Open the [development manual](http://127.0.0.1:8794/dev/) or the
[release manual](http://127.0.0.1:8794/). The editor needs HTTP.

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

Both build modes split the chapter wrapped in `#manual.api[...]` into
an [API index](http://127.0.0.1:8795/dev/api/) and a page for each documented
function or variable. The short citation commands share the `cite/` page.
`web/pages.mjs` groups entries by heading, rewrites links to the guide and
generates stable anchors such as `api/print-bibliography/#sorting`. It also
handles frozen manuals from before the wrapper. Keep the chapter in
`pergamon.typ` so it remains part of the continuous PDF. The full build
runs `node web/check-pages.mjs` to check the generated pages and links.

`web/content.typ` includes `pergamon.typ` when generating an edition.
`web/index.typ` supplies the shared page template during site assembly. The helpers in `web/manual.typ` adapt code listings,
example figures and Tidy output to the export target. Each example is typeset
at two widths so phone readers can see the whole bibliography. The script
builds navigation and search from the rendered headings. Keep asset URLs
relative so the same build works locally and under the Pages project path.

## Editable examples

Write the complete program in a single raw block. The same helper works in
`pergamon.typ` and in Tidy comments (prefix each line with `///`).

````typ
#example(```typ
#import "lib.typ": *
#add-bib-resource(read("bibliography.bib"))
#refsection(style: numeric-style())[
  #cite("bender20:_climb_nlu")
  // begin
  #set par(spacing: 0.5em)
  #print-bibliography()
  // end
]
```)
````

The PDF and collapsed HTML show the lines between standalone `// begin`
and `// end` comments, with common indentation removed. Use more pairs
for separate excerpts or omit both markers to show the entire program.
The editor highlights the excerpts in the full program. The markers never
appear in the editor or download. Release builds substitute the package
import for `#import "lib.typ"` automatically.

The default `bibliography.bib` contains Bender and Koller (2020). Pass
`bib:` with a raw block or string to replace it. Use `show-bib: true` to
display that file and open its editor tab first. The build compiles each
program at two widths and stops on errors.

In Tidy comments, use `#api-link("format-reference")[default reference style]`
for a link to a function with custom text. The same link works in the PDF
and on the individual HTML pages.

**Try it!** loads the edition's examples, CodeMirror and the shared Typst
worker on demand. The editor and builder show compiler download progress
after 250 ms, followed by an indeterminate bar during initialization.
The worker uses only the edition's bundled files. Each run replaces the
document and bibliography. Stop terminates the worker, and the next edit
starts a fresh one. Edits persist in memory until the page reloads. Downloads contain main.typ and
bibliography.bib. Development downloads also include the local library,
dependencies and license notices.

Run `tt run documentation/paged` from the root. With the local server running,
run `node check.mjs` in web/examples and again in web/builder using Chrome,
Typst, Python and pdftotext. Set BUILDER_URL to another site root with a
trailing slash to test a different port or a project subdirectory.

## GitHub Pages

In the repository's **Settings → Pages → Build and deployment**, set **Source**
to **GitHub Actions**. The [Documentation workflow](../.github/workflows/documentation.yml)
runs only when started manually. To publish to Pages, select
**Actions → Documentation → Run workflow** on the default branch.
Other branches build without deploying. The deployment job reports the published URL.

The Libertinus Serif font comes from Typst's bundled fonts and is distributed
under the [SIL Open Font License](fonts/OFL.txt).
