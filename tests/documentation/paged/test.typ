#import "/web/manual.typ" as manual

// The shared manual must retain its original box and listing layout in PDF.
#context {
  let body = [Example output]
  assert.eq(measure(manual.api(body)), measure(body))
  assert.eq(measure(manual.preview(body)), measure(box(stroke: 1pt, inset: 6pt, body)))

  let code = raw("abc", lang: "typ", block: true)
  let highlight(source, lang: true) = {
    assert.eq(lang, false)
    assert.eq(source, code)
    box(inset: 10pt, source)
  }
  assert.eq(measure(manual.listing(highlight, code)), measure(highlight(code, lang: false)))
  assert.eq(
    measure(manual.example(highlight, "lib.typ", "", code)),
    measure(highlight(code, lang: false)),
  )
}

// Ranges refer to the marker-free program, including the hidden lines.
#let program = manual.split-example("setup\n // begin\n  a\n    b\n // end\nhidden\n// begin\nc\n// end")
#assert.eq(program.main, "setup\n  a\n    b\nhidden\nc")
#assert.eq(program.excerpt, "a\n  b\n\nc")
#assert.eq(program.focus, ((2, 3), (5, 5)))
#assert.eq(manual.split-example("x // begin").excerpt, "x // begin")
