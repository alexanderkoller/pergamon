// Three one-line rows per page. An anchor must travel with the first line,
// even if an unlabelled entry starts immediately after a page break.
#import "/lib.typ": *
#import "/tests/helpers.typ": reference-anchors
#set page(width: 180pt, height: 65pt, margin: 10pt)
#set text(size: 10pt, top-edge: 8pt, bottom-edge: -2pt)
#set par(spacing: 2pt)
#add-bib-resource(range(7).map(i => "@manual{k" + str(i) + ",title={Item}}").join("\n"))
#refsection(style: authoryear-style())[
  #print-bibliography(
    title: none, show-all: true, sorting: r => r.entry_key,
    spacing: 5pt,
    format-reference: ref => [Entry #metadata(ref.derived.index)<line>#ref.derived.index],
  )
]
#context {
  let anchors = reference-anchors()
  let lines = query(<line>)
  assert.eq(anchors.len(), 7)
  assert.eq(lines.len(), 7)
  for (anchor, line) in anchors.zip(lines) {
    let pos = anchor.location().position()
    let baseline = line.location().position()
    assert.eq(anchor.value.index, line.value)
    assert.eq(pos.page, 1 + calc.floor(line.value / 3))
    assert.eq(pos.page, baseline.page)
    assert.eq(pos.y + 8pt, baseline.y)
  }
}
