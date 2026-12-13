#import "/lib.typ": *
#add-bib-resource("@manual{li, author={Li, Wei}, title={Manual}, date={2024}}")
#import "/src/bibtypst.typ": bibliography
#import "/tests/helpers.typ": prepare
#context {
  let alpha = format-citation-alphabetic()
  let ref = prepare(bibliography.get().li)
  assert.eq((alpha.label-generator)(0, ref).first().label, "Li24")
}

// A combining accent belongs to the preceding letter, including at a cut.
#import "/src/names.typ": labelalpha-name
#assert.eq(labelalpha-name((family: "E\u{301}cole"), family-width: 3), "E\u{301}co")
#assert.eq(labelalpha-name((family: "Jose\u{301}"), family-width: 4), "Jose\u{301}")
