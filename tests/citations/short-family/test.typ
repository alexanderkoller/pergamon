#import "/lib.typ": *
#add-bib-resource("@manual{li, author={Li, Wei}, title={Manual}, date={2024}}")
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare
#context {
  let alpha = format-citation-alphabetic()
  let ref = prepare(bibliography.get().li)
  assert.eq((alpha.label-generator)(0, ref).first().label, "Li24")
}
