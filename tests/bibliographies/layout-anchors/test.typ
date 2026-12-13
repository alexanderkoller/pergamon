// The PDF link destination belongs at the top left of each row. Moving
// metadata to the text baseline is invisible in a raster comparison.
#import "/lib.typ": *
#import "/tests/helpers.typ": reference-anchors
#set page(width: 240pt, height: 100pt, margin: 10pt)
#set text(size: 10pt, top-edge: 8pt, bottom-edge: -2pt)
#set par(spacing: 3pt)
#add-bib-resource("@book{a,author={Alex Smith},title={One},year=2020} @book{b,author={Bea Li},title={Two},year=2021}")
#show link: it => [#metadata(it.dest)<citation-target>#it]
#for (i, style) in (authoryear-style(), numeric-style(), alphabetic-style()).enumerate() {
  if i > 0 { pagebreak() }
  refsection(style: style)[
    #print-bibliography(
      title: none, show-all: true, resume-after: 8,
      sorting: r => r.entry_key, spacing: 5pt,
    )
    #cite("b") #cite("a")
  ]
}
#context {
  let anchors = reference-anchors()
  let targets = query(<citation-target>).map(m => m.value)
  assert.eq(targets.len(), 6)
  assert.eq(anchors.len(), 6)
  for (i, anchor) in anchors.enumerate() {
    let pos = anchor.location().position()
    assert.eq(pos.page, calc.floor(i / 2) + 1)
    assert.eq(pos.x, 10pt)
    assert.eq(pos.y, if calc.even(i) { 10pt } else { 25pt })
    let target = targets.at(if calc.even(i) { i + 1 } else { i - 1 })
    assert.eq(target, anchor.label)
    assert.eq(query(target).len(), 1)
  }
}
