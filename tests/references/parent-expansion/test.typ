#import "/src/bib-util.typ": expand-parent-references
#let bib = (
  a: (fields: (crossref: "p", xref: "q, r")),
  b: (fields: (crossref: "p", xref: "q")),
  c: (fields: (crossref: "p", xref: "r")),
  d: (fields: (xref: "p")),
  p: (fields: (:)), q: (fields: (:)), r: (fields: (:)),
)
#let expand(keys, ..opts) = expand-parent-references(keys, bib, ..opts)
#assert.eq(expand(("a",)), ("a",))
#assert.eq(expand(("a","b")), ("a","b","p","q"))
#assert.eq(expand(("a","b","c")), ("a","b","c","p","q","r"))
#assert.eq(expand(("p","a","b")), ("p","a","b","q"))
#assert.eq(expand(("a","d")), ("a","d"))
#assert.eq(expand(("a","b"), mincrossrefs: 3), ("a","b","q"))
#assert.eq(expand(("a","b"), minxrefs: 3), ("a","b","p"))
// The public selection path deduplicates citations before expansion.
#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata
#add-bib-resource("@manual{child,title={Child},xref={parent}} @manual{orphan,title={Orphan},xref={missing}}")
#add-bib-resource("@manual{parent,title={Parent}}")
#refsection(style: numeric-style())[
  #cite("child") #cite("child")
  #print-bibliography()
]
#refsection(style: numeric-style())[
  #cite("child", "orphan")
  #print-bibliography(minxrefs: 1)
]
#context assert.eq(reference-metadata().map(it => it.key), ("child", "child", "orphan", "parent"))

// A threshold counts distinct children, even with repeated links.
#assert.eq(expand(("a", "a")), ("a",))
#assert.eq(expand-parent-references(("x",), (
  x: (fields: (xref: "p, p")), p: (fields: (:)),
)), ("x",))
