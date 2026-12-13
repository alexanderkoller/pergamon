#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare, labeled, citation, reference-metadata

#add-bib-resource(```
@manual{a, author={Doe and Fox and Quinn}, title={A}, date={2020-01}}
@manual{b, author={Doe and Liu and Young}, title={B}, date={2020-02}}
@manual{c, author={Doe and Ford and Quill}, title={C}, date={2020-01}}
```.text)
#context {
  let refs = bibliography.get().values().map(prepare)
  let ay = format-citation-authoryear()
  let year = format-citation-authoryear(format-date: (date, ..args) => str(date.start.year))
  let alpha = format-citation-alphabetic()
  let extras(style) = labeled(style, refs).map(r => r.derived.at("extradate", default: none))
  assert.eq(extras(ay), (0, none, 1))
  assert.eq(extras(year), (0, 1, 2))
  assert.eq(extras(alpha), (0, none, 1))
  assert.eq(citation(alpha, labeled(alpha, refs), "n"), "DFQ20a, DLY20, DFQ20b")
  let many = range(28).map(i => refs.first() + (entry_key: str(i)))
  assert.eq(labeled(year, many).slice(25).map(r => r.style.extradate), ("z", "aa", "ab"))
}
#for reversed in (false,true) {
  refsection(style: authoryear-style())[
    #print-bibliography(show-all: true, sorting: "t", reversed: reversed)
  ]
}
#refsection(style: authoryear-style())[
  #print-bibliography(show-all: true, filter: r => r.entry_key != "a")
]
#context {
  let rows = reference-metadata()
  assert.eq(rows.map(r => r.key), ("a","b","c","c","b","a","b","c"))
  assert.eq(rows.map(r => r.reference.style.extradate), ("a",none,"b","b",none,"a",none,none))
}
