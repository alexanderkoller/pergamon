# Style builder

Run `tapa watch` from the project root and open
[the builder](http://127.0.0.1:8798/builder/). Tapa includes these files in
each interactive edition alongside the guide and API reference.

`schema.typ` extracts control defaults and descriptions from Pergamon's Tidy
comments. `controls.js` groups the settings and generates the style. The
builder passes the preview template, generated style and bibliography to
Tapa's browser compiler. The compiler loads the same edition's library and
dependencies from the example bundle. Custom BibTeX stays in the browser.

Development downloads import `/lib.typ` from the local checkout. Release
downloads use the matching `@preview/pergamon` version. Only the base style
and changed options go into shared links.

## Checks

After `tapa build`, run `node check-options.mjs` here to compile generated
styles with Typst. Release checks use the corresponding Universe package.

With `tapa watch` running, run `node check.mjs` here to exercise the editor,
compare the preview with native Typst output and verify downloads. The test
needs Chrome, `playwright-core`, Typst and pdftotext. Set `BUILDER_URL` to
test another site root with a trailing slash.
