#import "/lib.typ": *
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare
#add-bib-resource("@manual{ai,title={AI Handbook},date={2024}}")
#context {
  let alpha = format-citation-alphabetic()
  let ref = prepare(bibliography.get().ai)
  assert.eq((alpha.label-generator)(0, ref).first().label, "AI24")
}
