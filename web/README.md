# Building the manual

Run `./web/build.sh` from the repository root with Typst 0.15.0 and the same
local Citegeist package used by Pergamon. Open `web/dist/index.html` to preview
the manual. The adjacent `pergamon.pdf` is the printable edition. Generated
files stay out of version control.

Edit `pergamon.typ` for both editions. The HTML entry point in `web/index.typ`
includes that document. The helpers in `web/manual.typ` adapt code listings,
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
