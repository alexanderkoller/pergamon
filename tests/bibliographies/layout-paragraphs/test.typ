#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata

#add-bib-resource("@book{a,author={Alex Smith},title={One},year={2020}} @book{b,author={Alex Smith},title={Two},year={2021}}")
#set par(hanging-indent: 1em, first-line-indent: 1em)
#show grid: it => panic("Unexpected grid in paged bibliography")
#show par: it => {
  [#metadata(it.hanging-indent)<indent>]
  it
}
#for style in (authoryear-style(), numeric-style(), alphabetic-style()) {
  refsection(style: style)[
    #print-bibliography(title: none, show-all: true, spacing: 0.6em)
  ]
}
#context {
  assert.eq(reference-metadata().len(), 6)
  let indents = query(<indent>).map(x => x.value)
  assert.eq(indents.len(), 6)
  assert.eq(indents.first(), 1em)
  assert(indents.last().to-absolute() > 1em.to-absolute())
}
