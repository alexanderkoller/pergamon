# Building the manual

Run `npm ci --prefix web/builder` first. The [style builder](builder/README.md)
uses Node.js and Python 3.11+. Run `./web/build.sh` with Typst 0.15.0, Git, and the same local Citegeist
package used by Pergamon. The version picker links two editions.

- **Release** (`web/dist/index.html`) uses the Git tag named in [release.txt](release.txt).
  Its manual, examples, bibliography data and API sources come from that tag.
  Its PDF is the original release PDF.
- **Development** (`web/dist/dev/index.html`) uses the working tree, including local
  edits. Its PDF is rebuilt and its examples import the local library.

Generated files stay out of version control. To preview changes to the manual,
open `web/dist/dev/index.html`. Both editions use the current web template,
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
