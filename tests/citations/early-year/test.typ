#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare
#add-bib-resource("@manual{early,author={Jane Doe},title={Work},date={0009}}")
#context {
  let alpha = format-citation-alphabetic()
  let ref = prepare(bibliography.get().early)
  assert.eq((alpha.label-generator)(0, ref).first().label, "Doe09")
}
