#import "/docs/manual.typ" as manual

// The shared manual must retain its original box and listing layout in PDF.
#context {
  let body = [Example output]
  assert.eq(measure(manual.layout(body)), measure(body))
  assert.eq(measure(manual.api(body)), measure(body))
  assert.eq(measure(manual.preview(body)), measure(box(stroke: 1pt, inset: 6pt, body)))

  let code = raw("abc", lang: "typ", block: true)
  let source = raw("#import \"lib.typ\": *\n// begin\nabc\n// end", block: true)
  assert.eq(measure(manual.example(source)), measure(manual.code(code)))
  let bib = raw("@book{key}", lang: "bibtex", block: true)
  assert.eq(
    measure(manual.example(source, bib: bib, show-bib: true)),
    measure(manual.code(bib)),
  )
  let snippet = raw("abc", lang: "document-example", block: true)
  assert.eq(measure(manual.examples("", "", snippet)), measure(manual.code(code)))
}

// Ranges refer to the marker-free program, including the hidden lines.
#let program = manual.split-example("setup\n // begin\n  a\n    b\n // end\nhidden\n// begin\nc\n// end")
#assert.eq(program.main, "setup\n  a\n    b\nhidden\nc")
#assert.eq(program.excerpt, "a\n  b\n\nc")
#assert.eq(program.focus, ((2, 3), (5, 5)))
#assert.eq(manual.split-example("x // begin").excerpt, "x // begin")
