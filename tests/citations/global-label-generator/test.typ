// Both generator interfaces share the two-pass labeling pipeline.
#import "/lib.typ": *
#import "/src/bibtypst.typ": label-sort-deduplicate, per-reference

#let numeric = numeric-style().citation-style
#assert("global-label-generator" in numeric and "label-generator" not in numeric)
#assert.eq(((), 7), (numeric.global-label-generator)(7, ()))

#let row-label(index, reference) = ((number: index + 1), str(index + 1))
#let rows = (
  (entry_key: "z", fields: (shorthand: "S"), derived: (:)),
  (entry_key: "a", fields: (:), derived: (:)),
)

#{
  // Both phases must count the shorthand row, even when sorting moves it.
  let (sorted, next) = label-sort-deduplicate(rows, per-reference(row-label), r => {
    assert.eq(r.style.number, if r.entry_key == "z" { 6 } else { 7 })
    r.entry_key
  }, 5)
  assert.eq(next, 7)
  assert.eq(sorted.map(r => r.style.number), (6, 7))
  assert(sorted.all(r => "extradate" not in r.derived))

  // A custom generator can inspect the whole sequence and change the
  // advance after sorting. Only the final pass determines continuation.
  let generate(start, refs) = {
    assert.eq(start, 5)
    let labels = refs.map(r => ((first: refs.first().entry_key), "shared"))
    (labels, start + if refs.first().entry_key == "a" { 4 } else { 1 })
  }
  let (sorted, next) = label-sort-deduplicate(rows, generate, r => r.entry_key, 5)
  assert.eq(next, 9)
  assert.eq(sorted.map(r => r.style.first), ("a", "a"))
  assert.eq(sorted.map(r => r.derived.extradate), (0, 1))
}

#add-bib-resource(```
@misc{s, author={Doe}, title={S}, shorthand={S}}
@misc{a, author={Doe}, title={A}}
@misc{b, author={Doe}, title={B}}
@misc{c, author={Doe}, title={C}}
```.text)

#let print-rows = print-bibliography.with(show-all: true, sorting: none, title: none)
#refsection(style: numeric-style())[
  #print-rows(filter: r => r.entry_key in ("s", "a"))
  #print-rows(filter: r => r.entry_key == "b", resume-after: auto)
  #print-rows(filter: r => r.entry_key == "c", resume-after: auto)
]

// A per-row generator gets row positions, including shorthand rows.
#let custom = format-citation-authoryear() + (label-generator: row-label)
#let describe(ref) = {
  assert.eq(ref.derived.index + 1, ref.style.number)
  [#ref.derived.index]
}
#refsection(style: (citation-style: custom, reference-style: describe))[
  #print-rows(filter: r => r.entry_key in ("s", "a"))
]

// A global generator controls numbering independently of row positions.
#let formatted = numeric + (global-label-generator: numeric.global-label-generator.with(format-string: "J{:02}"))
#refsection(style: (citation-style: formatted, reference-style: format-reference()))[
  #let render = print-rows.with(format-reference: r => {
    assert.eq(r.derived.index, ("s", "a", "b", "c").position(key => key == r.entry_key) + 5)
    [#r.derived.index]
  })
  #render(filter: r => r.entry_key == "s", resume-after: 5)
  #render(filter: r => r.entry_key != "s", resume-after: auto)
]

#context {
  let refs = query(metadata).map(it => it.value).filter(v =>
    type(v) == dictionary and v.at("kind", default: none) == "reference-data"
  )
  assert.eq(refs.map(v => v.index), (0, 1, 2, 3, 0, 1, 5, 6, 7, 8))
  assert.eq(refs.map(v => v.reference.derived.label_key), ("S", "1", "2", "3", "1", "2", "S", "6", "7", "8"))
  assert(refs.all(v => "extradate" not in v.reference.derived))
  assert.eq(refs.last().reference.style, (kind: "number", index: 8, format-string: "J{:02}"))
}
