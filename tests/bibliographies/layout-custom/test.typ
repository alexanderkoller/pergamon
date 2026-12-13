// The widest label is in the middle and styled by the caller. Probe both
// columns between glyphs so the probes stay on the text baseline.
#import "/lib.typ": *
#set page(width: 260pt, margin: 10pt)
#set text(size: 10pt)
#add-bib-resource("@manual{a,title={A}} @manual{b,title={B}} @manual{c,title={C}}")
#let markers = ([1], strong([Widest]), [22])
#let marker(i, ref) = [#markers.at(i)#metadata(i)<marker-probe>M]
#let citation = format-citation-numeric() + (reference-label: marker)
#let format(ref) = [M#metadata(ref.entry_key)<body-probe>M]
#refsection(style: (citation-style: citation, reference-style: format))[
  #print-bibliography(
    title: none, show-all: true, sorting: r => r.entry_key, reversed: true,
    label-sep: 13pt,
  )
]
#context {
  let labels = query(<marker-probe>)
  let bodies = query(<body-probe>)
  assert.eq(labels.map(m => m.value), (2, 1, 0))
  assert.eq(bodies.map(m => m.value), ("c", "b", "a"))
  let glyph-width = measure([M]).width
  let right-edge = 10pt + measure(markers.at(1)).width + glyph-width
  for (marker, body) in labels.zip(bodies) {
    let a = marker.location().position()
    let b = body.location().position()
    assert(calc.abs(a.x - (right-edge - glyph-width)) < 0.001pt)
    assert(calc.abs(b.x - (right-edge + 13pt + glyph-width)) < 0.001pt)
    assert(calc.abs(a.y - b.y) < 0.001pt)
  }
}
