# Building the manual with Tapa

Install [Tapa](https://github.com/alexanderkoller/tapa) by running
`./install.sh` in its checkout. This installs the CLI and links the local
Typst package used by `pergamon.typ`.

Run `tapa watch` from the Pergamon root to preview the
[guide](http://127.0.0.1:8798/), [style builder](http://127.0.0.1:8798/builder/)
and [PDF](http://127.0.0.1:8798/manual.pdf). The builder shares the example
editor's compiler and requires the default playground option.

## Publishing

- Run `tapa build` to update `web/dev/` from the working tree.
- Run `tapa build --release` on a release checkout to update the edition
  named in `typst.toml`. The release script does this with `--update-docs`.
- Tapa keeps other editions and serves the latest release at the root.
  Until the first release, the root shows development.

Review the output, including files used by runnable examples. Stage the
entire generated site with `git add -f -A -- web/` so new PDFs and Tapa's
hidden archive markers are included. Commit the site with the source edits.
Keep hand-written files outside `web/`, which Tapa replaces during a build.

Set GitHub Pages to **GitHub Actions**. The [deployment workflow](../.github/workflows/documentation.yml)
publishes the committed `web/` directory on pushes to `main` that change it.
Use **Actions → Documentation → Run workflow** to redeploy the same files.

## Editing the manual

[manual.typ](manual.typ) configures the guide and the named example fences.
Use `document-example` for snippets with the sample bibliography,
`citation-example` for author-year citations, `bibliography-example` for
a bibliography with three entries, or `reference-example` for arguments
to `format-reference`. Use `url-date-example` for the online entry with
an access date. For new setups, define a fence in `examples` with a
standalone `// example` line where Tapa should insert the snippet.

Run `tt run documentation/paged` to check PDF layout. The [style builder](builder/)
includes its own controls, preview template and tests.
