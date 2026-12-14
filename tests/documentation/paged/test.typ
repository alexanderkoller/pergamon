#import "/web/manual.typ" as manual

// The shared manual must retain its original box and listing layout in PDF.
#context {
  let body = [Example output]
  assert.eq(measure(manual.preview(body)), measure(box(stroke: 1pt, inset: 6pt, body)))

  let code = raw("abc", lang: "typ", block: true)
  let highlight(source, lang: true) = {
    assert.eq(lang, false)
    assert.eq(source, code)
    box(inset: 10pt, source)
  }
  assert.eq(measure(manual.listing(highlight, code)), measure(highlight(code, lang: false)))
  assert.eq(
    measure(manual.example(highlight, "first", "document", code)),
    measure(highlight(code, lang: false)),
  )
}
