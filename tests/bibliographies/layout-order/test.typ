// Reversal changes display order only. Empty lists may have a heading but
// consume neither a row nor a number. Shorthands consume only a row.
#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata
#add-bib-resource("@manual{c,title={C}} @manual{a,title={A}} @manual{b,title={B},shorthand={S}} @manual{d,title={D}}")
#let rows = print-bibliography.with(show-all: true, sorting: r => r.entry_key, title: none)
#refsection(style: numeric-style())[
  #rows(filter: r => r.entry_key != "d", reversed: true, resume-after: 8)
  #rows(filter: r => false, resume-after: auto, title: [Empty])
  #rows(filter: r => r.entry_key == "d", resume-after: auto)
]
#refsection(style: numeric-style())[
  #rows(filter: r => r.entry_key == "a", resume-after: auto)
]
#context {
  let data = reference-metadata()
  assert.eq(data.map(row => row.key), ("c", "b", "a", "d", "a"))
  assert.eq(data.map(row => row.index), (10, 9, 8, 11, 0))
  assert.eq(data.map(row => row.reference.derived.label_key), ("10", "S", "9", "11", "1"))
  assert.eq(query(heading).map(h => h.body), ([Empty],))
}
