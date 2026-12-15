// Bibliography spacing applies only between entries. Surrounding text uses
// the document's paragraph spacing, even when there is no heading.
#import "/lib.typ": *
#set page(width: 290pt, height: auto, margin: 12pt)
#set text(size: 10pt, top-edge: 8pt, bottom-edge: -2pt)
#set par(spacing: 4pt, first-line-indent: 10pt)
#add-bib-resource("@manual{a,title={Graphs}} @manual{b,title={Trees}}")
#let line(body) = [M#metadata(0)<probe>#body]
#refsection(style: authoryear-style())[
  #line[Before]

  #print-bibliography(
    title: none, show-all: true, format-reference: ref => line(ref.fields.title),
  )

  #line[After]

  #line[Next]
]
#context {
  let points = query(<probe>).map(it => it.location().position())
  let (before, first, second, after, next) = points
  assert.eq(first.y - before.y, 14pt)
  assert.eq(second.y - first.y, 14pt)
  assert.eq(after.y - second.y, 14pt)
  assert.eq(after.x, before.x)
  assert.eq(next.x - after.x, 10pt)
}

// An explicit gap on a preceding block (for example a heading) takes
// precedence over the default paragraph gap. Keep both outer gaps distinct
// from the row gutter.
#pagebreak()
#set par(spacing: 12pt)
#refsection(style: authoryear-style())[
  #block(height: 10pt, below: 6pt)[]
  #[
    #set par(spacing: 5pt)
    #print-bibliography(
      title: none, show-all: true,
      format-reference: ref => [M#metadata(ref.derived.index)<entry>#ref.derived.index],
    )
  ]
  #block(height: 10pt, above: 3pt)[M#metadata(0)<following>End]
]
#context {
  let pos = it => it.location().position().y
  assert.eq(query(<entry>).map(pos), (36pt, 51pt))
  assert.eq(pos(query(<following>).first()), 64pt)
}
