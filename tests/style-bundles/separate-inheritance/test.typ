#import "/lib.typ": *
#import "/tests/helpers.typ": reference-metadata

#add-bib-resource("@manual{x,author={Jane Doe},title={Test},date={2020}}")

// A separate citation style replaces the entire previous bundle.
#refsection(style: alphabetic-style())[]
#refsection(format-citation: format-citation-numeric())[
  #cite("x")
  #print-bibliography(format-reference: ref => ref.fields.title)
]
#refsection[
  #cite("x")
  #print-bibliography(format-reference: format-reference())
]
#context {
  let refs = reference-metadata().map(row => row.reference)
  assert.eq(refs.map(ref => ref.style.index), (1, 1))
}
