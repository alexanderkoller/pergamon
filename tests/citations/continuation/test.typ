// A body override preserves the generator and both offsets reset by section.
#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata
#add-bib-resource("@manual{s,title={S},shorthand={X}} @manual{a,title={A}} @manual{b,title={B}}")
#let rows = print-bibliography.with(show-all: true, resume-after: auto, title: none)
#refsection(style: numeric-style())[
  #rows(filter: r => r.entry_key == "s", resume-after: 8)
  #rows(filter: r => r.entry_key == "a",
    format-reference: ref => [#ref.derived.index])
  #rows(filter: r => r.entry_key == "b")
]
#refsection(style: numeric-style())[
  #rows(filter: r => r.entry_key == "a")
]
#context {
  let data = reference-metadata()
  assert.eq(data.map(row => row.index), (8, 9, 10, 0))
  assert.eq(data.map(row => row.reference.derived.label_key), ("X", "9", "10", "1"))
}
