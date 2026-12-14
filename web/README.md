# Building the manual

Run `npm ci --prefix web` first. The [style builder](builder/README.md)
uses Node.js and Python 3.11+. Run `./web/build.sh` with Typst 0.15.0, Git, and the same local Citegeist
package used by Pergamon. The version picker links two editions.

- **Release** (`web/dist/index.html`) uses the Git tag named in [release.txt](release.txt).
  Its manual, examples, bibliography data and API sources come from that tag.
  Its PDF is the original release PDF.
- **Development** (`web/dist/dev/index.html`) uses the working tree, including local
  edits. Its PDF is rebuilt and its examples import the local library.

Serve the site with `python3 -m http.server 8794 --bind 127.0.0.1 --directory web/dist`.
Open the [development manual](http://127.0.0.1:8794/dev/#try-first) or the
[release manual](http://127.0.0.1:8794/#try-first). The editor needs HTTP.

Both editions use the current web template,
styles and navigation. The build stops if the release tag or its PDF is missing
or the tagged package version disagrees with the pin.

## Promoting a release

1. Run `./scripts/make-release.sh 0.9.0 --update-readme` with the intended
   version. After packaging succeeds, the script updates `web/release.txt`
   and stages it together with `docs/pergamon-0.9.0.pdf`. Omitting
   `--update-readme` keeps the picker on the published release for local tests.
2. Review and commit the release changes, including the staged files, then
   tag that commit with the same version, for example `git tag 0.9.0`.
   Run `./web/build.sh` and check both editions.
3. Once the package is published on Typst Universe, push the tag before or
   together with the release commit on the default branch. The Pages build
   needs the tag as soon as the new pin reaches that branch.

For a shallow clone, fetch the release with
`git fetch origin tag "$(cat web/release.txt)"`.

The 0.8.0 tag predates HTML support. Its small sed adapter changes presentation
only in a temporary directory. Remove the adapter and its build step when
the release pin advances to a version with the shared manual helpers.

## Rendering

The HTML entry point in `web/index.typ`
includes `pergamon.typ`. The helpers in `web/manual.typ` adapt code listings,
example figures and Tidy output to the export target. Each example is typeset
at two widths so phone readers can see the whole bibliography. The script
builds navigation and search from the rendered headings. Keep asset URLs
relative so the same build works locally and under the Pages project path.

## Editable examples

Use `manual.example(zebraw, id, kind, source)` in pergamon.typ for a runnable
listing. Choose a stable lowercase identifier with optional hyphens. The
URL fragment will be `#try-` followed by the identifier. A listing may
also supply `bib:` with BibTeX text. Set `output: false` when a nearby figure already shows
the result. The paged manual passes the same raw source to its highlighter.

The context in [examples/build.py](examples/build.py) supplies any surrounding
code. Use `document` for a complete program, `imports` for a program missing
its import, `body` or `collection` for code needing one or several entries,
`citation` for a citation call, `reference` for a formatter expression,
`bibliography` for a show-all call, and `bib` for a BibTeX listing.
The build compiles every marked listing with native Typst at two widths.
It stops on errors. The frozen 0.8.0 tag uses a temporary annotation pass
in [examples/legacy.py](examples/legacy.py).

The manual loads CodeMirror and the shared Typst worker on the first edit.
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
