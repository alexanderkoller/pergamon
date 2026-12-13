// The widest label gets a larger font. The other entry is unlabelled but
// shares the same slot. A zero-width star must appear only in the output.
#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata
#set page(width: 350pt, margin: 20pt)
#set text(size: 10pt)
#add-bib-resource("@manual{a,title={First}} @manual{b,title={Second}}")

#let marker(i, ref) = {
  assert.eq(i, ref.derived.index)
  if i == 0 { [WWW] }
}
#let citation = format-citation-numeric() + (reference-label: marker)
#let describe(ref) = [M#metadata(ref.derived.index)<probe>#ref.fields.title]
#let large(body) = text(size: 16pt, weight: "bold", body)
#let decorate(rendered, ref) = {
  if ref.derived.index == 0 {
    box(width: 0pt, move(dx: -1em, [#metadata(0)<star>★]))
    large(rendered)
  } else {
    rendered
  }
}
#let rows = print-bibliography.with(title: none, show-all: true, sorting: ref => ref.entry_key)
#refsection(style: (citation-style: citation, reference-style: describe))[
  #rows(highlight: decorate)
]
// A fixed width bypasses the label-only call, even on a labelled entry.
#refsection[
  #rows(label-width: 3em, highlight: (rendered, ref) => {
    assert.ne(rendered, [WWW])
    rendered
  })
]
#context {
  assert.eq(query(<star>).len(), 1)
  let probes = query(<probe>)
  assert.eq(probes.map(p => p.value), (0, 1, 0, 1))
  let auto-width = measure(large([WWW])).width
  for (i, probe) in probes.enumerate() {
    let width = if i < 2 { auto-width } else { 30pt }
    let glyph = if i == 0 { large([M]) } else { [M] }
    let expected = 20pt + width + 8pt + measure(glyph).width
    assert(calc.abs(probe.location().position().x - expected) < 0.001pt)
  }
  for row in reference-metadata() {
    assert.eq(row.index, row.reference.derived.index)
  }
}
