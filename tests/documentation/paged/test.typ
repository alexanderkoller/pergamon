#import "/docs/manual.typ" as manual

// The shared manual must retain its original box and listing layout in PDF.
#context {
  let body = [Example output]
  assert.eq(measure(manual.layout(body)), measure(body))
  assert.eq(measure(manual.api(body)), measure(body))
  assert.eq(measure(manual.preview(body)), measure(box(stroke: 1pt, inset: 6pt, body)))

  let code = raw("abc", lang: "typ", block: true)
  for lang in ("document-example", "reference-example", "url-date-example", "name-example") {
    let snippet = raw("abc", lang: lang, block: true)
    assert.eq(measure(manual.examples("", "", snippet)), measure(manual.code(code)))
  }
  let bib = raw("@book{key}", lang: "bibtex", block: true)
  let snippet = raw(bib.text, lang: "shorthand-example", block: true)
  assert.eq(measure(manual.examples("", "", snippet)), measure(manual.code(bib)))
}
