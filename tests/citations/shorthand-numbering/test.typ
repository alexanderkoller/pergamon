// #192: Sorting, filtering and reversing must preserve the association
// between shorthand rows, numeric labels and bibliography metadata.
#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography, construct-sorting
#import "/tests/helpers.typ": prepare, labeled, citation, reference-metadata

#add-bib-resource(```
@manual{b,title={Beta},label={Z}}
@manual{s,title={Gamma},shorthand={S},label={Ignore}}
@manual{a,title={Alpha},author={Jane Doe}}
@manual{t,title={Delta},shorthand={T}}
@manual{c,title={Omega}}
@manual{d,title={Sigma}}
@manual{e,title={Tau}}
```.text)
#let style = format-citation-numeric(compact: true, compact-separator: "-")
#let generate = style.global-label-generator.with(format-string: "J{:02}")
#let customized = style + (global-label-generator: generate)
#refsection(style: (citation-style: customized, reference-style: format-reference()))[
  #cite("s","b","a","t","c","d","e")
  #let print = print-bibliography.with(sorting: "t", resume-after: auto)
  #print(filter: r => r.entry_key in ("s","t"), resume-after: 5)
  #print(filter: r => false)
  #print(filter: r => r.entry_key in ("a","b","c"), reversed: true)
  #print(filter: r => r.entry_key in ("d","e"))
]
#context {
  let rows = reference-metadata()
  assert.eq(rows.map(r => r.key), ("t","s","c","b","a","d","e"))
  assert.eq(rows.map(r => r.index), (5,6,9,8,7,10,11))
  for (r, expected) in rows.zip(("T","S","J08","J07","J06","J09","J10")) {
    assert.eq(citation(style, (r.reference,), "n"), expected)
    assert.eq(content-to-string((style.reference-label)(r.index, r.reference)), "[" + expected + "]")
  }
  let refs = rows.map(r => r.reference)
  let cite-keys(..keys) = citation(style, keys.pos().map(k => refs.find(r => r.entry_key == k)), "n")
  assert.eq(cite-keys("a","b","c","s","t","d","e"), "J06-J08, S, T, J09, J10")
  assert.eq(cite-keys("s","a","b","t","c","d","e","s"), "S, J06, J07, T, J08-J10, S")
  assert.eq(cite-keys("a","b","c","d","e"), "J06-J10")
  let sorted = labeled(style, bibliography.get().values().map(prepare), sort: construct-sorting("t"))
  assert.eq(citation(style, sorted, "n"), "1, 2, T, S, 3-5")
}
